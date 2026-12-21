# Logs - Python (SDK)

## 1. Prerequisites

### 1.1 Terminology

* [Custom Log Reporting via OpenTelemetry SDK](README.md)

* [Logs (OTel Logs)](https://opentelemetry.io/docs/concepts/signals/logs/): The signal type in OpenTelemetry used to describe discrete log events.

* [Logs Data Model (OTel Logs Data Model)](https://opentelemetry.io/docs/specs/otel/logs/data-model/): Defines the semantics of fields such as `resourceLogs`, `scopeLogs`, `logRecords`, `body`, `attributes`, and `severityNumber`.

* [OTLP/HTTP (OpenTelemetry HTTP Protocol)](https://opentelemetry.io/docs/specs/otlp/#otlphttp): Defines how OTel data is reported over HTTP. The Python SDK reports logs via `/v1/logs`.

### 1.2 Getting the Example

```shell
git clone https://github.com/TencentBlueKing/bkmonitor-ecosystem.git
cd bkmonitor-ecosystem/examples/logs/sdks/python
```

- *[1] Git is used to clone the example, and Docker (or a compatible container runtime) is used to build and run the containerized example for quick verification only.*
- *[2] Log reporting does not depend on Git or Docker. You can refer to the example code or reporting protocol below to implement reporting in your own way.*

## 2. Quick Start

### 2.1 Create an Application

Refer to [Custom Log Reporting via OpenTelemetry SDK](README.md) to create a custom log data source, and note the two configuration parameters provided after creation:

* `TOKEN`: The log data source Token. Must be passed via the `x-bk-token` header when reporting.

* `API_URL`: Obtain the reporting endpoint from the Custom Reporting onboarding guide in BKLog (for example, `http://<ENDPOINT>/v1/logs`).

### 2.2 Example Runtime Parameters

Runtime parameter reference:

| Parameter | Required | Description |
| --- | --- | --- |
| `API_URL` | Yes | ❗❗[Important] Log reporting endpoint URL (`Access URL`). Fill it in according to the console onboarding guide; if the console provides the root OTLP HTTP Endpoint URL, append `/v1/logs` to the end. |
| `TOKEN` | Yes | ❗❗[Important] Log data source Token. Must be passed via the `x-bk-token` header when reporting. |

#### 2.2.1 Key Configuration

When reporting logs using the OpenTelemetry Python SDK, configure the following core parameters properly:

```python
from opentelemetry.sdk._logs import LoggerProvider, LoggingHandler
from opentelemetry.sdk._logs.export import BatchLogRecordProcessor
from opentelemetry.exporter.otlp.proto.http._log_exporter import OTLPLogExporter
from opentelemetry.sdk.resources import Resource

# ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
token = os.environ.get("TOKEN", "fixme")
# IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide (e.g., http://<ENDPOINT>/v1/logs), 
# Follow the on-page ingestion guide for your environment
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

### 2.3 Run the Example

The example code is also available in the repository [bkmonitor-ecosystem/examples/logs/sdks/python](https://github.com/TencentBlueKing/bkmonitor-ecosystem/tree/master/examples/logs/sdks/python).

Build an image named `logs-sdk-python` using `docker build` and run the container with `docker run`, passing `TOKEN` and `API_URL` via environment variables to periodically report logs:

```bash
docker build -t logs-sdk-python .

docker run -e TOKEN="fixme" \
 -e API_URL="http://<ENDPOINT>/v1/logs" \
 logs-sdk-python
```

Expected output:

```bash
2026-09-18 11:50:30,515 - INFO - Starting log reporter (press Ctrl+C/SIGTERM to stop)...
2026-09-18 11:50:30,523 - INFO - info log from python sdk
2026-09-18 11:50:30,632 - WARNING - warn log from python sdk
2026-09-18 11:50:30,741 - ERROR - error log from python sdk
2026-09-18 11:50:30,844 - DEBUG - debug log from python sdk
2026-09-18 11:50:30,952 - INFO - info log from python sdk
...
```

### 2.4 Example Code

This example uses the OpenTelemetry Python SDK to report logs over the OTLP/HTTP (Protobuf) protocol. It integrates `opentelemetry-sdk` and `opentelemetry-exporter-otlp-proto-http`, bridging Python's standard `logging` module to the OTel `LoggerProvider` for automatic log collection and reporting.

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
# IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide (e.g., http://<ENDPOINT>/v1/logs), 
# Follow the on-page ingestion guide for your environment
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

## 3. Learn More

Learn more about the following topics:

* Perform [Log Search](../data-visualization/query_log.md).

* Read the [Container Log Custom Reporting Guide](../integrations-k8s/container_custom_report.md).

* Learn about [Container Log Collector Installation](../integrations-k8s/container_collector_install.md).
