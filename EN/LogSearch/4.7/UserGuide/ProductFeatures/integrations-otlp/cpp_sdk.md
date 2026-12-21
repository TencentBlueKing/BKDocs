# Logs - C++ (OpenTelemetry SDK)

## 1. Prerequisites

### 1.1 Terminology

* [Custom Log Reporting via OpenTelemetry SDK](README.md)

* [Logs (OTel Logs)](https://opentelemetry.io/docs/concepts/signals/logs/): The signal type in OpenTelemetry used to describe discrete log events.

* [Logs Data Model (OTel Logs Data Model)](https://opentelemetry.io/docs/specs/otel/logs/data-model/): Defines the semantics of fields such as `resourceLogs`, `scopeLogs`, `logRecords`, `body`, `attributes`, and `severityNumber`.

* [OTLP/HTTP (OpenTelemetry HTTP Protocol)](https://opentelemetry.io/docs/specs/otlp/#otlphttp): Defines how OTel data is reported over HTTP. The C++ SDK reports logs via `/v1/logs`.

### 1.2 Getting the Example

```shell
git clone https://github.com/TencentBlueKing/bkmonitor-ecosystem.git
cd bkmonitor-ecosystem/examples/logs/sdks/cpp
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

When reporting logs using the OpenTelemetry C++ SDK (v1.18.0), properly configure the reporting endpoint, authentication header, and log export pipeline:

```cpp
#include <cstdlib>
#include <memory>
#include <string>

#include "opentelemetry/logs/provider.h"
#include "opentelemetry/sdk/logs/logger_provider.h"
#include "opentelemetry/sdk/logs/batch_log_record_processor.h"
#include "opentelemetry/sdk/resource/resource.h"
#include "opentelemetry/exporters/otlp/otlp_http_log_record_exporter.h"
#include "opentelemetry/exporters/otlp/otlp_http_log_record_exporter_options.h"

namespace logs_api      = opentelemetry::logs;
namespace logs_sdk      = opentelemetry::sdk::logs;
namespace otlp_exporter = opentelemetry::exporter::otlp;
namespace nostd         = opentelemetry::nostd;

std::string GetEnv(const char* key, const std::string& fallback) {
    const char* val = std::getenv(key);
    return val ? std::string(val) : fallback;
}

// ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
std::string token = GetEnv("TOKEN", "fixme");
// IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide (e.g., http://<ENDPOINT>/v1/logs), 
// Follow the on-page ingestion guide for your environment.
std::string api_url = GetEnv("API_URL", "http://<ENDPOINT>/v1/logs");

otlp_exporter::OtlpHttpLogRecordExporterOptions opts;
opts.url          = api_url;
opts.content_type = otlp_exporter::HttpRequestContentType::kBinary;
// ❗❗【非常重要】必须通过 x-bk-token Header 传递 Token
opts.http_headers.insert({"x-bk-token", token});

auto exporter = std::unique_ptr<logs_sdk::LogRecordExporter>(
    new otlp_exporter::OtlpHttpLogRecordExporter(opts));
auto processor = std::unique_ptr<logs_sdk::LogRecordProcessor>(
    new logs_sdk::BatchLogRecordProcessor(std::move(exporter)));

// 声明资源属性，用于在平台侧区分日志来源
auto resource = opentelemetry::sdk::resource::Resource::Create({
    {"service.name", "custom-log-sdk-demo"},
    {"deployment.environment.name", "local"},
});

auto provider = nostd::shared_ptr<logs_sdk::LoggerProvider>(
    new logs_sdk::LoggerProvider(std::move(processor), resource));
logs_api::Provider::SetLoggerProvider(std::move(provider));
```

* [OpenTelemetry C++ OTLP Exporter](https://github.com/open-telemetry/opentelemetry-cpp/tree/v1.18.0/exporters/otlp)

### 2.3 Run the Example

The example code is also available in the repository [bkmonitor-ecosystem/examples/logs/sdks/cpp](https://github.com/TencentBlueKing/bkmonitor-ecosystem/tree/master/examples/logs/sdks/cpp).

Build an image named `logs-sdk-cpp` using `docker build` and run the container with `docker run`, passing `TOKEN` and `API_URL` via environment variables to periodically report logs:

```bash
docker build -t logs-sdk-cpp .

docker run -e TOKEN="fixme" \
 -e API_URL="http://<ENDPOINT>/v1/logs" \
 logs-sdk-cpp
```

> The initial build fetches `opentelemetry-cpp` v1.18.0 source code from GitHub and compiles it locally, which takes some time. Please be patient.

> Before running the container, verify that the container network can reach the endpoint specified by `API_URL`, and that `TOKEN` matches the value generated when creating the data source on the console.

Expected output:

```bash
2026-11-23 10:41:52,588 - INFO - Starting log reporter (press Ctrl+C/SIGTERM to stop)...
2026-11-23 10:41:52,614 - INFO - log from cpp sdk
2026-11-23 10:41:53,614 - WARN - log from cpp sdk
2026-11-23 10:41:54,614 - ERROR - log from cpp sdk
2026-11-23 10:41:55,614 - DEBUG - log from cpp sdk
...
```

> Logs are reported to the platform via OTLP/HTTP, while stdout simultaneously prints startup messages, each log entry, and exit notices. Reported logs can be viewed on the Explore (Log Search) page.

### 2.4 Example Code

This example uses the OpenTelemetry C++ SDK (`opentelemetry-cpp` v1.18.0) to report logs over the OTLP/HTTP (Protobuf) protocol. It creates a log exporter via `OtlpHttpLogRecordExporter` with the Token injected into the `x-bk-token` header, declares the service name and environment via `Resource`, batches logs with `BatchLogRecordProcessor`, creates a Logger via `LoggerProvider`, manually constructs each `LogRecord` with timestamp, severity, and body, and calls `EmitLogRecord` to report it. On exit, it invokes `Shutdown` to flush and release resources.

```cpp
#include <atomic>
#include <iostream>
#include <string>
#include <csignal>
#include <cstdlib>
#include <memory>
#include <chrono>
#include <thread>
#include <ctime>

#include "opentelemetry/logs/provider.h"
#include "opentelemetry/logs/severity.h"
#include "opentelemetry/sdk/logs/logger_provider.h"
#include "opentelemetry/sdk/logs/batch_log_record_processor.h"
#include "opentelemetry/sdk/resource/resource.h"
#include "opentelemetry/exporters/otlp/otlp_http_log_record_exporter.h"
#include "opentelemetry/exporters/otlp/otlp_http_log_record_exporter_options.h"

namespace logs_api      = opentelemetry::logs;
namespace logs_sdk      = opentelemetry::sdk::logs;
namespace otlp_exporter = opentelemetry::exporter::otlp;
namespace nostd         = opentelemetry::nostd;

std::atomic<bool> running{true};

void SignalHandler(int) { running = false; }

struct LogLevel { logs_api::Severity severity; const char* text; };
const LogLevel kLevels[] = {
    {logs_api::Severity::kInfo, "INFO"},  {logs_api::Severity::kWarn, "WARN"},
    {logs_api::Severity::kError, "ERROR"}, {logs_api::Severity::kDebug, "DEBUG"},
};

std::string CurrentTimeStr() {
    auto now = std::chrono::system_clock::now();
    auto tt = std::chrono::system_clock::to_time_t(now);
    auto ms = std::chrono::duration_cast<std::chrono::milliseconds>(now.time_since_epoch()) % 1000;
    char buf[64];
    std::strftime(buf, sizeof(buf), "%Y-%m-%d %H:%M:%S", std::localtime(&tt));
    return std::string(buf) + "," + std::to_string(ms.count());
}

std::string GetEnv(const char* key, const std::string& fallback) {
    const char* val = std::getenv(key);
    return val ? std::string(val) : fallback;
}

int main() {
    std::signal(SIGTERM, SignalHandler);
    std::signal(SIGINT,  SignalHandler);

    // ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
    std::string token   = GetEnv("TOKEN", "fixme");
    // IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide (e.g., http://<ENDPOINT>/v1/logs), 
    // Follow the on-page ingestion guide for your environment.
    std::string api_url = GetEnv("API_URL", "http://<ENDPOINT>/v1/logs");

    // 配置 OTLP HTTP 日志导出器
    otlp_exporter::OtlpHttpLogRecordExporterOptions opts;
    opts.url            = api_url;
    opts.content_type   = otlp_exporter::HttpRequestContentType::kBinary;
    opts.http_headers.insert({"x-bk-token", token});

    auto exporter = std::unique_ptr<logs_sdk::LogRecordExporter>(
        new otlp_exporter::OtlpHttpLogRecordExporter(opts));

    // 创建批量处理器
    auto processor = std::unique_ptr<logs_sdk::LogRecordProcessor>(
        new logs_sdk::BatchLogRecordProcessor(std::move(exporter)));

    // 声明资源属性，用于在平台侧区分日志来源
    auto resource = opentelemetry::sdk::resource::Resource::Create({
        {"service.name", "custom-log-sdk-demo"},
        {"deployment.environment.name", "local"},
    });

    // 创建 LoggerProvider
    auto provider = nostd::shared_ptr<logs_sdk::LoggerProvider>(
        new logs_sdk::LoggerProvider(std::move(processor), resource));

    nostd::shared_ptr<logs_sdk::LoggerProvider> g_provider = provider;

    // 设置为全局 LoggerProvider（必须使用 std::move 转为右值）
    logs_api::Provider::SetLoggerProvider(std::move(provider));

    // logger_name, library_name, library_version
    auto logger = g_provider->GetLogger("otel", "otel", "1.0.0");

    std::cout << CurrentTimeStr() << " - INFO - Starting log reporter (press Ctrl+C/SIGTERM to stop)..." << std::endl;

    int count = 0;
    while (running) {
        auto record = logger->CreateLogRecord();
        const auto& level = kLevels[count % 4];

        // 显式设置事件发生时间，避免上报的时间戳为 0
        auto now = std::chrono::system_clock::now();
        record->SetTimestamp(now);
        record->SetSeverity(level.severity);
        record->SetBody("log from cpp sdk");
        logger->EmitLogRecord(std::move(record));

        std::cout << CurrentTimeStr() << " - " << level.text << " - log from cpp sdk" << std::endl;

        count++;
        std::this_thread::sleep_for(std::chrono::seconds(1));
    }

    std::cout << CurrentTimeStr() << " - INFO - shutting down..." << std::endl;
    g_provider->Shutdown();
    return 0;
}
```

* [OpenTelemetry C++ SDK](https://github.com/open-telemetry/opentelemetry-cpp/tree/v1.18.0)

* [OpenTelemetry Logs API Specification](https://opentelemetry.io/docs/specs/otel/logs/api/)

## 3. Learn More

Learn more about the following topics:

* Perform [Log Search](../data-visualization/query_log.md).

* Read the [Container Log Custom Reporting Guide](../integrations-k8s/container_custom_report.md).

* Learn about [Container Log Collector Installation](../integrations-k8s/container_collector_install.md).
