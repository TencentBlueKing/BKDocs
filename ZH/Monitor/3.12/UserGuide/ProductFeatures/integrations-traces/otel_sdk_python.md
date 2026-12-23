# 使用 OpenTelemetry 接入 Python 服务

本例启动一个只处理一次请求的本地 HTTP 服务。收到请求后，服务会记录入口 Span `GET /demo` 和子 Span `inventory.check`，再通过 OTLP/HTTP 或 OTLP/gRPC 将它们上报到同一个 APM 应用。

## 准备应用与依赖

在目标业务中[创建或选择 APM 应用](../scene-apm/apm_monitor_overview.md)，确认已开启调用链上报。在「接入服务」中获取应用令牌和对应协议的上报地址。点击「Quick Start」，填写服务名并选择 Python。

在独立的 Python 环境中，按上报协议选择一条安装命令。示例采用手动埋点。为现有框架接入时，可按需选择 [Python 自动埋点插件](https://github.com/open-telemetry/opentelemetry-python-contrib/tree/main/instrumentation)。

**OTLP/HTTP**

```bash
python3 -m pip install opentelemetry-api opentelemetry-sdk opentelemetry-exporter-otlp-proto-http
```

**OTLP/gRPC**

```bash
python3 -m pip install opentelemetry-api opentelemetry-sdk opentelemetry-exporter-otlp-proto-grpc
```

## 配置示例

在启动进程的环境中设置以下变量。通过受控的凭据管理方式注入 `TOKEN`，避免将令牌写入源码、命令历史或日志。

| 变量 | 填写内容 |
| --- | --- |
| `SERVICE_NAME` | 接入面板中填写的服务名，对应 `service.name`。 |
| `TOKEN` | 当前 APM 应用的上报令牌，对应 `bk.data.token`。 |
| `EXPORTER` | 已安装的导出器，填写 `http` 或 `grpc`。 |
| `OTLP_ENDPOINT` | 与协议匹配的上报地址。保留 `https://` 或 `http://` 前缀。HTTP 可填写基础地址或以 `/v1/traces` 结尾的完整地址。gRPC 使用无路径的服务地址。 |

将以下代码保存为 `demo.py`。程序先根据 `EXPORTER` 调用 `http_instrument()` 或 `grpc_instrument()`，再注册导出器并获取 Tracer。请使用独立进程运行，避免重复初始化已有服务的 TracerProvider。

```python
import os
from urllib.parse import urlsplit
from wsgiref.simple_server import make_server

from opentelemetry import trace
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor


def required(name):
    value = os.getenv(name, "").strip()
    if not value:
        raise SystemExit(f"Set {name} before starting the example")
    return value


def http_instrument(endpoint):
    from opentelemetry.exporter.otlp.proto.http.trace_exporter import OTLPSpanExporter

    if not endpoint.endswith("/v1/traces"):
        endpoint += "/v1/traces"
    return OTLPSpanExporter(endpoint=endpoint)


def grpc_instrument(endpoint):
    from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter

    if urlsplit(endpoint).path:
        raise SystemExit("Use the gRPC endpoint without a path")
    return OTLPSpanExporter(endpoint=endpoint, insecure=endpoint.startswith("http://"))


def main():
    service = required("SERVICE_NAME")
    token = required("TOKEN")
    protocol = required("EXPORTER")
    endpoint = required("OTLP_ENDPOINT").rstrip("/")
    url = urlsplit(endpoint)
    if (
        url.scheme not in ("http", "https")
        or not url.hostname
        or url.username is not None
        or url.query
        or url.fragment
    ):
        raise SystemExit("Use an HTTP or HTTPS URL without credentials, query or fragment")

    if protocol == "http":
        exporter = http_instrument(endpoint)
    elif protocol == "grpc":
        exporter = grpc_instrument(endpoint)
    else:
        raise SystemExit("Set EXPORTER to http or grpc")

    resource = Resource.create({"service.name": service, "bk.data.token": token})
    provider = TracerProvider(resource=resource)
    provider.add_span_processor(BatchSpanProcessor(exporter))
    trace.set_tracer_provider(provider)
    tracer = trace.get_tracer("checkout-demo")

    def handle_request(environ, start_response):
        with tracer.start_as_current_span("GET /demo", kind=trace.SpanKind.SERVER) as root:
            with tracer.start_as_current_span("inventory.check"):
                body = b"OK\n"
            print(f"Trace ID: {root.get_span_context().trace_id:032x}")
            start_response("200 OK", [("Content-Type", "text/plain")])
            return [body]

    try:
        with make_server("localhost", 8000, handle_request) as server:
            print("Ready for one request at http://localhost:8000/demo")
            server.handle_request()
        if not provider.force_flush(timeout_millis=10000):
            raise SystemExit("Timed out while flushing spans")
    finally:
        provider.shutdown()


if __name__ == "__main__":
    main()
```

## 发起请求并验证

1. 在已设置上述变量的终端运行 `python3 demo.py`，等到出现 `Ready` 提示。
2. 在另一终端运行 `curl http://localhost:8000/demo`。服务返回 `OK`。第一终端会打印 Trace ID，等待批量导出完成后退出。请同时检查有无导出错误。
3. 打开[数据探索 → Tracing 检索](../data-visualization/explore_traces.md)，选择目标业务、应用和覆盖请求时间的时段。按刚才的 Trace ID 查询，核对服务名，再确认 `inventory.check` 位于 `GET /demo` 下方。
4. 本地返回 `OK` 仅说明示例处理了请求。若平台未找到这条链路，请按 [Trace 接入排查](./otel_sdk_faq.md)核对上报和采样。每次重新测试前先重启示例。
