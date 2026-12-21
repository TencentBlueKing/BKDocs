# Logs - Java (SDK)

## 1. Prerequisites

### 1.1 Terminology

* [Custom Log Reporting via OpenTelemetry SDK](README.md)

* [Logs (OTel Logs)](https://opentelemetry.io/docs/concepts/signals/logs/): The signal type in OpenTelemetry used to describe discrete log events.

* [Logs Data Model (OTel Logs Data Model)](https://opentelemetry.io/docs/specs/otel/logs/data-model/): Defines the semantics of fields such as `resourceLogs`, `scopeLogs`, `logRecords`, `body`, `attributes`, and `severityNumber`.

* [OTLP/HTTP (OpenTelemetry HTTP Protocol)](https://opentelemetry.io/docs/specs/otlp/#otlphttp): Defines how OTel data is reported over HTTP. The Java SDK reports logs via `/v1/logs`.

### 1.2 Getting the Example

```shell
git clone https://github.com/TencentBlueKing/bkmonitor-ecosystem.git
cd bkmonitor-ecosystem/examples/logs/sdks/java
```

- *[1] Git is used to clone the example, and Docker (or a compatible container runtime) is used to build and run the containerized example for quick verification only.*
- *[2] Log reporting does not depend on Git or Docker. You can refer to the example code or reporting protocol below to implement reporting in your own way.*

## 2. Quick Start

### 2.1 Create an Application

Refer to [Custom Log Reporting via OpenTelemetry SDK](README.md) to create a custom log data source with the `JSON` reporting protocol, and note the two configuration parameters provided after creation:

* `TOKEN`: The log data source Token. Must be passed via the `x-bk-token` header when reporting.

* `API_URL`: Obtain the reporting endpoint from the Custom Reporting onboarding guide in BKLog (for example, `http://<ENDPOINT>/v1/logs`).

### 2.2 Example Runtime Parameters

Runtime parameter reference:

| Parameter | Required | Description |
| --- | --- | --- |
| `API_URL` | Yes | ❗❗[Important] Log reporting endpoint URL (`Access URL`). Fill it in according to the console onboarding guide; if the console provides the root OTLP HTTP Endpoint URL, append `/v1/logs` to the end. |
| `TOKEN` | Yes | ❗❗[Important] Log data source Token. Must be passed via the `x-bk-token` header when reporting. |

#### 2.2.1 Key Configuration

When reporting logs using the OpenTelemetry Java SDK, configure the following core parameters properly:

```java
import io.opentelemetry.api.common.Attributes;
import io.opentelemetry.api.common.AttributeKey;
import io.opentelemetry.exporter.otlp.http.logs.OtlpHttpLogRecordExporter;
import io.opentelemetry.sdk.logs.SdkLoggerProvider;
import io.opentelemetry.sdk.logs.export.BatchLogRecordProcessor;
import io.opentelemetry.sdk.resources.Resource;
import io.opentelemetry.semconv.ResourceAttributes;

// ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
String token = System.getenv().getOrDefault("TOKEN", "fixme");
// IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide (e.g., http://<ENDPOINT>/v1/logs), 
// Follow the on-page ingestion guide for your environment
String apiUrl = System.getenv().getOrDefault("API_URL", "http://<ENDPOINT>/v1/logs");

// 创建 OTLP HTTP Log Exporter，注入认证 Header
OtlpHttpLogRecordExporter exporter = OtlpHttpLogRecordExporter.builder()
        .setEndpoint(apiUrl)
        .addHeader("x-bk-token", token)
        .build();

// 创建 LoggerProvider，关联资源属性（服务名、环境等）
SdkLoggerProvider loggerProvider = SdkLoggerProvider.builder()
        .setResource(Resource.getDefault().merge(
                Resource.create(Attributes.of(
                        ResourceAttributes.SERVICE_NAME, "custom-log-sdk-demo",
                        AttributeKey.stringKey("deployment.environment.name"), "local"
                ))
        ))
        .addLogRecordProcessor(BatchLogRecordProcessor.builder(exporter).build())
        .build();

// 获取 OpenTelemetry Logger
io.opentelemetry.api.logs.Logger otelLogger = loggerProvider.get("otel");
```

### 2.3 Run the Example

The example code is also available in the repository [bkmonitor-ecosystem/examples/logs/sdks/java](https://github.com/TencentBlueKing/bkmonitor-ecosystem/tree/master/examples/logs/sdks/java).

Build an image named `logs-sdk-java` using `docker build` and run the container with `docker run`, passing `TOKEN` and `API_URL` via environment variables to periodically report logs:

```bash
docker build -t logs-sdk-java .

docker run -e TOKEN="fixme" \
 -e API_URL="http://<ENDPOINT>/v1/logs" \
 logs-sdk-java
```

Expected output:

```bash
Picked up JAVA_TOOL_OPTIONS: -Dfile.encoding=UTF-8 -Dsun.stdout.encoding=UTF-8 -Dsun.stderr.encoding=UTF-8
Oct 21, 2026 7:39:05 PM com.tencent.bkm.demo.Main main
INFO: Starting log reporter (press Ctrl+C to stop)...
Oct 21, 2026 7:39:05 PM com.tencent.bkm.demo.Main main
SEVERE: error log from java sdk
Oct 21, 2026 7:39:06 PM com.tencent.bkm.demo.Main main
INFO: info log from java sdk
Oct 21, 2026 7:39:06 PM com.tencent.bkm.demo.Main main
WARNING: warn log from java sdk
Oct 21, 2026 7:39:06 PM com.tencent.bkm.demo.Main main
INFO: info log from java sdk
...
```

### 2.4 Example Code

This example uses the OpenTelemetry Java SDK to report logs over the OTLP/HTTP protocol. It integrates `opentelemetry-sdk-logs` and `opentelemetry-exporter-otlp`, using `SdkLoggerProvider` to construct and batch-report OTel `LogRecord` entries.

```java
package com.tencent.bkm.demo;

import io.opentelemetry.api.common.Attributes;
import io.opentelemetry.api.common.AttributeKey;
import io.opentelemetry.api.logs.Severity;
import io.opentelemetry.exporter.otlp.http.logs.OtlpHttpLogRecordExporter;
import io.opentelemetry.sdk.logs.SdkLoggerProvider;
import io.opentelemetry.sdk.logs.export.BatchLogRecordProcessor;
import io.opentelemetry.sdk.resources.Resource;
import io.opentelemetry.semconv.ResourceAttributes;

import java.time.Instant;
import java.util.Random;
import java.util.concurrent.TimeUnit;
import java.util.logging.Logger;

public class Main {

    private static final Logger consoleLogger = Logger.getLogger("otel");

    private static final LogLevel[] LOG_LEVELS = {
            new LogLevel(Severity.DEBUG, "DEBUG", "debug log from java sdk"),
            new LogLevel(Severity.INFO, "INFO", "info log from java sdk"),
            new LogLevel(Severity.WARN, "WARN", "warn log from java sdk"),
            new LogLevel(Severity.ERROR, "ERROR", "error log from java sdk")
    };

    private static final Random RANDOM = new Random();

    public static void main(String[] args) {
        // ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
        String token = System.getenv().getOrDefault("TOKEN", "fixme");
        /* IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide, 
         * Follow the on-page ingestion guide for your environment
         */
        String apiUrl = System.getenv().getOrDefault("API_URL", "http://127.0.0.1:4318/v1/logs");

        OtlpHttpLogRecordExporter exporter = OtlpHttpLogRecordExporter.builder()
                .setEndpoint(apiUrl)
                .addHeader("x-bk-token", token)
                .build();

        Resource resource = Resource.getDefault().merge(
                Resource.create(Attributes.of(
                        ResourceAttributes.SERVICE_NAME, "custom-log-sdk-demo",
                        AttributeKey.stringKey("deployment.environment.name"), "local"
                ))
        );

        SdkLoggerProvider loggerProvider = SdkLoggerProvider.builder()
                .setResource(resource)
                .addLogRecordProcessor(BatchLogRecordProcessor.builder(exporter).build())
                .build();

        Runtime.getRuntime().addShutdownHook(new Thread(loggerProvider::close));

        io.opentelemetry.api.logs.Logger otelLogger = loggerProvider.get("otel");

        consoleLogger.info("Starting log reporter (press Ctrl+C to stop)...");

        boolean interrupted = false;
        try {
            while (true) {
                LogLevel level = LOG_LEVELS[RANDOM.nextInt(LOG_LEVELS.length)];

                long epochNanos = Instant.now().toEpochMilli() * 1_000_000L;
                otelLogger.logRecordBuilder()
                        .setTimestamp(epochNanos, TimeUnit.NANOSECONDS)
                        .setObservedTimestamp(epochNanos, TimeUnit.NANOSECONDS)
                        .setSeverity(level.severity)
                        .setSeverityText(level.severityText)
                        .setBody(level.message)
                        .setAllAttributes(Attributes.of(
                                AttributeKey.stringKey("demo.source"), "java"
                        ))
                        .emit();

                switch (level.severity) {
                    case DEBUG:
                        consoleLogger.fine(level.message);
                        break;
                    case INFO:
                        consoleLogger.info(level.message);
                        break;
                    case WARN:
                        consoleLogger.warning(level.message);
                        break;
                    case ERROR:
                        consoleLogger.severe(level.message);
                        break;
                    default:
                        consoleLogger.info(level.message);
                }

                TimeUnit.MILLISECONDS.sleep(100);
            }
        } catch (InterruptedException e) {
            consoleLogger.info("Received keyboard interrupt, exiting...");
            interrupted = true;
        } finally {
            loggerProvider.close();
            if (interrupted) Thread.currentThread().interrupt();
        }
    }

    private static class LogLevel {
        final Severity severity;
        final String severityText;
        final String message;

        LogLevel(Severity severity, String severityText, String message) {
            this.severity = severity;
            this.severityText = severityText;
            this.message = message;
        }
    }
}
```

## 3. Learn More

Learn more about the following topics:

* Perform [Log Search](../data-visualization/query_log.md).

* Read the [Container Log Custom Reporting Guide](../integrations-k8s/container_custom_report.md).

* Learn about [Container Log Collector Installation](../integrations-k8s/container_collector_install.md).
