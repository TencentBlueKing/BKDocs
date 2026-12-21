# Python-日志（SDK）上报

## 1. 前置准备

### 1.1 术语介绍

* [自定义日志 OpenTelemetry SDK 上报](README.md)

* [Logs（OTel 日志）](https://opentelemetry.io/docs/concepts/signals/logs/)：OpenTelemetry 中用于描述离散日志事件的信号类型。

* [Logs Data Model（OTel 日志数据模型）](https://opentelemetry.io/docs/specs/otel/logs/data-model/)：定义 `resourceLogs`、`scopeLogs`、`logRecords`、`body`、`attributes`、`severityNumber` 等字段含义。

* [OTLP/HTTP（OpenTelemetry HTTP 上报协议）](https://opentelemetry.io/docs/specs/otlp/#otlphttp)：定义通过 HTTP 上报 OTel 数据的协议方式，Python SDK 通过 `/v1/logs` 上报日志。

### 1.2 接入样例获取

```shell
git clone https://github.com/TencentBlueKing/bkmonitor-ecosystem.git
cd bkmonitor-ecosystem/examples/logs/sdks/python
```

- *[1] Git 用于获取样例，Docker（或兼容容器工具）用于构建和运行容器样例，仅供快速验证。*
- *[2] 数据上报不依赖 Git 或 Docker，业务可参考后文代码或上报协议，自行组织上报方式。*

## 2. 快速接入

### 2.1 创建应用

参考 [自定义日志 OpenTelemetry SDK 上报](README.md) 创建一个自定义日志数据源，关注创建后提供的两个配置项：

* `TOKEN`：日志数据源 Token，上报时必须通过 `x-bk-token` Header 传递。

* `API_URL`：请根据蓝鲸日志平台自定义上报页面中的接入指引填写实际的上报地址（示例：`http://<ENDPOINT>/v1/logs`）。

### 2.2 样例运行参数

运行参数说明：

| 配置 | 必填 | 说明 |
| --- | --- | --- |
| `API_URL` | 是 | ❗❗【非常重要】日志上报接口地址（`Access URL`），请根据页面接入指引填写；如果页面提供的是 OTLP HTTP Endpoint 根地址，请在末尾追加 `/v1/logs`。 |
| `TOKEN` | 是 | ❗❗【非常重要】日志数据源 Token，上报时必须通过 `x-bk-token` Header 传递。 |

#### 2.2.1 关键配置

使用 OpenTelemetry Python SDK 进行日志上报时，需正确配置以下核心参数：

```python
from opentelemetry.sdk._logs import LoggerProvider, LoggingHandler
from opentelemetry.sdk._logs.export import BatchLogRecordProcessor
from opentelemetry.exporter.otlp.proto.http._log_exporter import OTLPLogExporter
from opentelemetry.sdk.resources import Resource

# ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
token = os.environ.get("TOKEN", "fixme")
# ❗❗【非常重要】上报地址，上报地址请根据蓝鲸日志平台自定义上报页面接入指引填写（如 `http://<ENDPOINT>/v1/logs`），
# 请根据页面接入指引填写实际地址
api_url = os.environ.get("API_URL", "http://<ENDPOINT>/v1/logs")

# 创建 OTLP HTTP Log Exporter，注入认证 Header
log_exporter = OTLPLogExporter(
    endpoint=api_url,
    headers={"x-bk-token": token},
)

# 创建 LoggerProvider，关联资源属性（服务名、环境等）
logger_provider = LoggerProvider(
    resource=Resource.create({
        "service.name": "custom-log-sdk-demo",
        "deployment.environment.name": "local",
    })
)
logger_provider.add_log_record_processor(BatchLogRecordProcessor(log_exporter))

# 将 Python 标准 logging 桥接到 OTel LoggerProvider
handler = LoggingHandler(level=logging.NOTSET, logger_provider=logger_provider)
logging.getLogger("otel").addHandler(handler)
```

### 2.3 运行样例

示例代码也可以在样例仓库 [bkmonitor-ecosystem/examples/logs/sdks/python](https://github.com/TencentBlueKing/bkmonitor-ecosystem/tree/master/examples/logs/sdks/python) 中找到。

通过 docker build 构建名为 logs-sdk-python 的镜像，并使用 docker run 运行容器，同时通过环境变量 TOKEN、API_URL 传递配置参数，实现周期上报日志：

```bash
docker build -t logs-sdk-python .

docker run -e TOKEN="fixme" \
 -e API_URL="http://<ENDPOINT>/v1/logs" \
 logs-sdk-python
```

运行输出：

```bash
2026-09-18 11:50:30,515 - INFO - Starting log reporter (press Ctrl+C/SIGTERM to stop)...
2026-09-18 11:50:30,523 - INFO - info log from python sdk
2026-09-18 11:50:30,632 - WARNING - warn log from python sdk
2026-09-18 11:50:30,741 - ERROR - error log from python sdk
2026-09-18 11:50:30,844 - DEBUG - debug log from python sdk
2026-09-18 11:50:30,952 - INFO - info log from python sdk
...
```

### 2.4 样例代码

该样例使用 OpenTelemetry Python SDK，通过 OTLP/HTTP（Protobuf）协议上报日志。代码集成 `opentelemetry-sdk` 和 `opentelemetry-exporter-otlp-proto-http`，将 Python 标准 `logging` 模块桥接到 OTel LoggerProvider，实现自动采集与上报。

```python
import logging
import os
import random
import signal
import threading

from opentelemetry.exporter.otlp.proto.http._log_exporter import OTLPLogExporter
from opentelemetry.sdk._logs import LoggerProvider, LoggingHandler
from opentelemetry.sdk._logs.export import BatchLogRecordProcessor
from opentelemetry.sdk.resources import Resource

# ---------- 基础配置 ----------
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s",
)
logger = logging.getLogger("otel")
logger.setLevel(logging.DEBUG)

# ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
TOKEN = os.environ.get("TOKEN", "fixme")
# ❗❗【非常重要】上报地址，上报地址请根据蓝鲸日志平台自定义上报页面接入指引填写（如 `http://<ENDPOINT>/v1/logs`），
# 请根据页面接入指引填写实际地址
API_URL = os.environ.get("API_URL", "http://<ENDPOINT>/v1/logs")

# ---------- 初始化 OTel LoggerProvider ----------
log_exporter = OTLPLogExporter(
    endpoint=API_URL,
    headers={"x-bk-token": TOKEN},
)

logger_provider = LoggerProvider(
    resource=Resource.create({
        "service.name": "custom-log-sdk-demo",
        "deployment.environment.name": "local",
    })
)
logger_provider.add_log_record_processor(BatchLogRecordProcessor(log_exporter))

# 将 Python logging 桥接到 OpenTelemetry
handler = LoggingHandler(level=logging.NOTSET, logger_provider=logger_provider)
logger.addHandler(handler)

LOG_LEVELS = [
    (logging.DEBUG, "debug log from python sdk"),
    (logging.INFO, "info log from python sdk"),
    (logging.WARNING, "warn log from python sdk"),
    (logging.ERROR, "error log from python sdk"),
]

def main():
    logger.info("Starting log reporter (press Ctrl+C/SIGTERM to stop)...")
    stop_event = threading.Event()
    signal.signal(signal.SIGTERM, lambda *_: stop_event.set())

    try:
        while not stop_event.is_set():
            level, message = random.choice(LOG_LEVELS)
            logger.log(level, message)
            stop_event.wait(0.1)  # 每 0.1 秒上报一条随机级别的日志
    except KeyboardInterrupt:
        logger.info("Received keyboard interrupt, exiting...")
    finally:
        logger_provider.shutdown()

if __name__ == "__main__":
    main()
```

## 3. 了解更多

进一步了解以下内容：

* 进行 [日志检索](../data-visualization/query_log.md)。

* 了解 [容器日志自定义上报使用文档](../integrations-k8s/container_custom_report.md)。

* 了解 [容器日志采集器安装](../integrations-k8s/container_collector_install.md)。
