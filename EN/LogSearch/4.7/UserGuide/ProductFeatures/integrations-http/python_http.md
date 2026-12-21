# Logs - Python (HTTP)

## 1. Prerequisites

### 1.1 Terminology

* [Custom Log HTTP Reporting](README.md)

* [Logs (OTel Logs)](https://opentelemetry.io/docs/concepts/signals/logs/): The signal type in OpenTelemetry used to describe discrete log events.

* [Logs Data Model (OTel Logs Data Model)](https://opentelemetry.io/docs/specs/otel/logs/data-model/): Defines the semantics of fields such as `resourceLogs`, `scopeLogs`, `logRecords`, `body`, `attributes`, and `severityNumber`.

* [OTLP/HTTP (OpenTelemetry HTTP Protocol)](https://opentelemetry.io/docs/specs/otlp/#otlphttp): Defines how OTel data is reported over HTTP. This example reports logs via `/v1/logs`.

### 1.2 Getting the Example

```shell
git clone https://github.com/TencentBlueKing/bkmonitor-ecosystem.git
cd bkmonitor-ecosystem/examples/logs/http/python
```

- *[1] Git is used to clone the example, and Docker (or a compatible container runtime) is used to build and run the containerized example for quick verification only.*
- *[2] Log reporting does not depend on Git or Docker. You can refer to the example code or reporting protocol below to implement reporting in your own way.*

## 2. Quick Start

### 2.1 Create an Application

Refer to [Custom Log HTTP Reporting](README.md) to create a custom log data source with the `JSON` reporting protocol, and note the two configuration parameters provided after creation:

* `TOKEN`: The log data source Token. Must be passed via the `x-bk-token` header when reporting.

* `API_URL`: Obtain the reporting endpoint from the Custom Reporting onboarding guide in BKLog (for example, `http://<ENDPOINT>/v1/logs`).

### 2.2 Example Runtime Parameters

Runtime parameter reference:

| Parameter | Required | Description |
| --- | --- | --- |
| `API_URL` | Yes | ❗❗[Important] Log reporting endpoint URL (`Access URL`). Fill it in according to the console onboarding guide; if the console provides the root OTLP HTTP Endpoint URL, append `/v1/logs` to the end. |
| `TOKEN` | Yes | ❗❗[Important] Log data source Token. Must be passed via the `x-bk-token` header when reporting. |

### 2.3 Run the Example

The example code is also available in the repository [bkmonitor-ecosystem/examples/logs/http/python](https://github.com/TencentBlueKing/bkmonitor-ecosystem/tree/master/examples/logs/http/python).

Build an image named `logs-http-python` using `docker build` and run the container with `docker run`, passing `TOKEN` and `API_URL` via environment variables to periodically report logs:

```bash
docker build -t logs-http-python .

docker run -e TOKEN="fixme" \
 -e API_URL="http://<ENDPOINT>/v1/logs" \
 logs-http-python
```

Expected output:

```bash
2026-06-23 11:50:30,515 - INFO - Starting log reporter (press Ctrl+C to stop)...
2026-06-23 11:50:30,515 - INFO - Sending log level: ERROR (17)
2026-06-23 11:50:30,569 - INFO - response.status_code=200, body={}
2026-06-23 11:50:30,669 - INFO - Sending log level: INFO (9)
2026-06-23 11:50:30,713 - INFO - response.status_code=200, body={}
2026-06-23 11:50:30,813 - INFO - Sending log level: DEBUG (5)
2026-06-23 11:50:30,847 - INFO - response.status_code=200, body={}
2026-06-23 11:50:30,947 - INFO - Sending log level: WARN (13)
2026-06-23 11:50:30,987 - INFO - response.status_code=200, body={}
...
```

### 2.4 Example Code

Reporting example code:

```python
import logging
import os
import random
import time

import requests

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s",
)

# ---------- 日志级别映射 ----------
LOG_LEVELS = [
    {"severityNumber": 5, "severityText": "DEBUG", "message": "debug log from python http"},
    {"severityNumber": 9, "severityText": "INFO", "message": "info log from python http"},
    {"severityNumber": 13, "severityText": "WARN", "message": "warn log from python http"},
    {"severityNumber": 17, "severityText": "ERROR", "message": "error log from python http"},
]

def get_current_nano_timestamp() -> str:
    """返回当前UTC时间的纳秒级Unix时间戳字符串"""
    return str(int(time.time() * 1_000_000_000))

def get_random_level() -> dict:
    """随机返回一个日志级别，用于演示 DEBUG、INFO、WARN、ERROR 日志上报。"""
    return random.choice(LOG_LEVELS)

def build_payload() -> dict:
    """构造 OTLP LogRecord 请求体"""
    current_nano = get_current_nano_timestamp()
    level = get_random_level()

    return {
        "resourceLogs": [
            {
                "resource": {
                    "attributes": [
                        {"key": "service.name", "value": {"stringValue": "custom-log-demo"}},
                        {"key": "deployment.environment.name", "value": {"stringValue": "local"}},
                    ]
                },
                "scopeLogs": [
                    {
                        "scope": {"name": "python-http-demo"},
                        "logRecords": [
                            {
                                "timeUnixNano": current_nano,
                                "observedTimeUnixNano": current_nano,
                                "severityNumber": level["severityNumber"],
                                "severityText": level["severityText"],
                                "body": {"stringValue": level["message"]},
                                "attributes": [
                                    {"key": "demo.source", "value": {"stringValue": "python"}},
                                ],
                            }
                        ],
                    }
                ],
            }
        ]
    }

def do_post(payload: dict) -> None:
    log_record = payload["resourceLogs"][0]["scopeLogs"][0]["logRecords"][0]
    logging.info("Sending log level: %s (%s)", log_record["severityText"], log_record["severityNumber"])

    # ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
    token = os.environ.get("TOKEN", "fixme")
    # IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide (e.g., http://<ENDPOINT>/v1/logs), 
    # Follow the on-page ingestion guide for your environment
    api_url = os.environ.get("API_URL", "http://<ENDPOINT>/v1/logs")

    headers = {
        "Content-Type": "application/json",
        "x-bk-token": token,
    }

    try:
        resp = requests.post(api_url, json=payload, headers=headers, timeout=10)
        logging.info("response.status_code=%s, body=%s", resp.status_code, resp.text)
    except requests.RequestException as e:
        logging.error("failed to post request: %s", e)

def main():
    logging.info("Starting log reporter (press Ctrl+C to stop)...")
    try:
        while True:
            payload = build_payload()
            do_post(payload)
            time.sleep(0.1)  # 每 0.1 秒上报一条随机级别的日志
    except KeyboardInterrupt:
        logging.info("Received keyboard interrupt, exiting...")

if __name__ == "__main__":
    main()
```

## 3. Learn More

Learn more about the following topics:

* Perform [Log Search](../data-visualization/query_log.md).

* Read the [Container Log Custom Reporting Guide](../integrations-k8s/container_custom_report.md).

* Learn about [Container Log Collector Installation](../integrations-k8s/container_collector_install.md).
