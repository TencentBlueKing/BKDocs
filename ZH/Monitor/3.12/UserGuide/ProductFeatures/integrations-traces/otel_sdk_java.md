# 使用 OpenTelemetry 接入 Java 服务

Java Agent 可为支持的框架自动记录请求。需要额外记录业务步骤时，可以在应用中使用 OpenTelemetry API 创建 Span。

## 准备应用和服务信息

1. 在目标业务下[创建或选择 APM 应用](../scene-apm/apm_monitor_overview.md)，确认调用链上报已开启。
2. 从应用接入指引获取应用 Token（SecureKey）和 OTLP 上报地址。选择与导出器一致的 HTTP 或 gRPC 地址。
3. 为服务指定稳定的 `service.name`。同一应用的不同服务用不同名称。将 Token 作为 `bk.data.token` 传入 Resource，通过部署环境注入，避免写入源码、日志和截图。

![创建 APM 应用](media/16613330035765.jpg)

![按协议核对 gRPC 与 HTTP 地址和路径](../../assets/monitor-312/figures/otlp-protocols.png)

*历史界面示例展示了不同协议的上报地址。接入时请使用当前应用提供的地址。*

## 运行接入样例

如果接入指引提供了 `bkmonitor-ecosystem` 样例，先用 Git 取得指引中的仓库，在仓库根目录运行以下命令。需要 Docker 或兼容的容器工具。

样例从环境变量 `TOKEN`、`SERVICE_NAME` 和 `OTLP_ENDPOINT` 读取应用 Token、服务名和 OTLP **HTTP** 上报地址。先设置这三个变量。只验证链路时开启 `ENABLE_TRACES`，其余信号按需启用。

```bash
cd examples/java-examples/helloworld
docker build -t helloworld-java:local .
docker run --rm -e TOKEN -e SERVICE_NAME -e OTLP_ENDPOINT \
  -e ENABLE_TRACES=true -e ENABLE_METRICS=false \
  -e ENABLE_LOGS=false -e ENABLE_PROFILING=false helloworld-java:local
```

样例会定时发起请求。记录运行时段和服务名，稍后用它们查找链路。如果指引没有提供样例仓库，可直接给自己的服务埋点并触发一次测试请求。

## 使用 Java Agent 启动服务

从 [Java Agent 发布页](https://github.com/open-telemetry/opentelemetry-java-instrumentation/releases)下载与运行环境兼容的 `opentelemetry-javaagent.jar`。旧版接入使用 JDK 8 及以上版本。下面的 HTTP 客户端示例使用 JDK 11 及以上版本。

将 `AGENT_PATH` 和 `APP_JAR` 设为 Agent 与应用的 JAR 路径。以下示例沿用前面的环境变量，用 HTTP 上报链路。

```bash
export OTEL_SERVICE_NAME="$SERVICE_NAME"
export OTEL_RESOURCE_ATTRIBUTES="bk.data.token=$TOKEN"
export OTEL_EXPORTER_OTLP_ENDPOINT="$OTLP_ENDPOINT"
export OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf
export OTEL_TRACES_EXPORTER=otlp
export OTEL_METRICS_EXPORTER=none
export OTEL_LOGS_EXPORTER=none
java -javaagent:"$AGENT_PATH" -jar "$APP_JAR"
```

如果选择 gRPC，将 `OTEL_EXPORTER_OTLP_PROTOCOL` 改为 `grpc`，同时替换成应用提供的 gRPC URL。若已有 `OTEL_RESOURCE_ATTRIBUTES`，请把 `bk.data.token` 合入现有属性。也可按 [Agent 配置说明](https://opentelemetry.io/docs/zero-code/java/agent/configuration/)通过 JVM 系统属性、配置文件或 SPI 配置，避免同一参数出现多个不同值。

## 记录 Java HTTP Client 调用

在项目中加入与 Agent 兼容的 `io.opentelemetry:opentelemetry-api`。以下方法把 HTTP 请求放在 `inventory.check` 业务 Span 下。使用当前 Agent 提供的 Tracer，避免为同一操作重复创建 HTTP 客户端 Span。

```java
import io.opentelemetry.api.GlobalOpenTelemetry;
import io.opentelemetry.api.trace.Span;
import io.opentelemetry.api.trace.StatusCode;
import io.opentelemetry.context.Scope;
import java.io.IOException;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

class Inventory {
    static int check(HttpClient client, HttpRequest request)
            throws IOException, InterruptedException {
        Span span = GlobalOpenTelemetry.getTracer("inventory")
                .spanBuilder("inventory.check").startSpan();
        try (Scope scope = span.makeCurrent()) {
            span.setAttribute("inventory.operation", "check");
            int code = client.send(request, HttpResponse.BodyHandlers.discarding())
                    .statusCode();
            span.setAttribute("inventory.response_code", (long) code);
            span.addEvent("response.received");
            if (code >= 500) {
                span.setStatus(StatusCode.ERROR, "upstream error");
            }
            return code;
        } catch (IOException | InterruptedException e) {
            span.recordException(e);
            span.setStatus(StatusCode.ERROR, "request failed");
            throw e;
        } finally {
            span.end();
        }
    }
}
```

应用调用 `Inventory.check` 后，查询 `inventory.check`。收到响应时能记录响应码和事件，遇到异常时分别记录异常和错误状态。示例把 5xx 视为业务步骤失败，可按接口约定调整。

## 验证上报结果

1. 进入[调用链检索](../data-visualization/explore_traces.md)，选择刚才的业务、应用和请求时段。在 Span 视角按服务名过滤，检查操作名和耗时。
2. 打开一条结果的 Trace ID，核对上下游关系、属性、事件和状态。服务拓扑需要汇总数据，可以先从单条链路验证。
3. 查不到结果时，先确认请求实际执行、Span 已结束，再检查采样设置、上报协议、地址和应用 Token 是否匹配。短时进程退出前应完成导出。

![Span 视角的筛选条件与操作列表](../../assets/monitor-312/span.png)

如需验证其他信号，在应用中启用对应接入并配置各自的导出器，再开启样例的 `ENABLE_METRICS` 或 `ENABLE_LOGS`。在[指标检索](../data-visualization/explore_metrics.md)查看计数器、直方图等指标，在[日志检索](../data-visualization/explore_logs.md)按时段和服务标识核对日志。每种信号都需要单独确认。

在 APM 应用的拓扑和服务列表中核对服务关系。旧版示例的聚合统计约需 10 分钟，实际以当前环境为准。

![应用拓扑中的服务节点、调用方向及请求量](../../assets/monitor-312/figures/application-topology.png)

## 调整埋点与排查问题

- 对照 [Agent 支持的库](https://github.com/open-telemetry/opentelemetry-java-instrumentation/blob/main/docs/supported-libraries.md)核对框架、版本及默认启用状态。可用 `-Dotel.instrumentation.<name>.enabled=false` 关闭指定埋点。
- 引入与 Agent 匹配的注解依赖后，可用 `@WithSpan` 跟踪方法。扩展 JAR 可通过 `-Dotel.javaagent.extensions=extension.jar` 加载。
- 临时开启 `-Dotel.javaagent.debug=true` 检查 Agent 启动和埋点信息。分享日志前移除敏感数据。支持 MDC 的日志框架可在格式中加入 `trace_id=%mdc{trace_id} span_id=%mdc{span_id} trace_flags=%mdc{trace_flags}`，便于对照链路。

### 历史基准测试

[Agent 1.14.0 的基准测试](https://github.com/open-telemetry/opentelemetry-java-instrumentation/tree/main/benchmark-overhead)中，启动时间、内存使用量、GC 耗时和循环耗时分别增加约 9%、17%、8% 和 1.6%，HTTP 平均耗时和 P95 分别增加约 0.5% 和 1.5%。这些结果仅适用于当时的版本和负载。请在自己的环境中复测。
