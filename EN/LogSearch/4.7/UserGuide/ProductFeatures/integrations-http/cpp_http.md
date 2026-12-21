# Logs - C++ (HTTP)

## 1. Prerequisites

### 1.1 Terminology

* [Custom Log HTTP Reporting](README.md)

* [Logs (OTel Logs)](https://opentelemetry.io/docs/concepts/signals/logs/): The signal type in OpenTelemetry used to describe discrete log events.

* [Logs Data Model (OTel Logs Data Model)](https://opentelemetry.io/docs/specs/otel/logs/data-model/): Defines the semantics of fields such as `resourceLogs`, `scopeLogs`, `logRecords`, `body`, `attributes`, and `severityNumber`.

* [OTLP/HTTP (OpenTelemetry HTTP Protocol)](https://opentelemetry.io/docs/specs/otlp/#otlphttp): Defines how OTel data is reported over HTTP. This example reports logs via `/v1/logs`.

### 1.2 Getting the Example

```shell
git clone https://github.com/TencentBlueKing/bkmonitor-ecosystem.git
cd bkmonitor-ecosystem/examples/logs/http/cpp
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

The example code is also available in the repository [bkmonitor-ecosystem/examples/logs/http/cpp](https://github.com/TencentBlueKing/bkmonitor-ecosystem/tree/master/examples/logs/http/cpp).

Build an image named `logs-http-cpp` using `docker build` and run the container with `docker run`, passing `TOKEN` and `API_URL` via environment variables to periodically report logs:

```bash
docker build -t logs-http-cpp .

docker run -e TOKEN="fixme" \
 -e API_URL="http://<ENDPOINT>/v1/logs" \
 logs-http-cpp
```

Expected output:

```bash
2026-08-11 09:04:46 - INFO - Starting log reporter (press Ctrl+C to stop)...
2026-08-11 09:04:46 - INFO - Sending log level: WARN (13)
2026-08-11 09:04:46 - INFO - response.status_code=200, body={}
2026-08-11 09:04:46 - INFO - Sending log level: DEBUG (5)
2026-08-11 09:04:46 - INFO - response.status_code=200, body={}
2026-08-11 09:04:46 - INFO - Sending log level: ERROR (17)
2026-08-11 09:04:46 - INFO - response.status_code=200, body={}
2026-08-11 09:04:46 - INFO - Sending log level: INFO (9)
2026-08-11 09:04:46 - INFO - response.status_code=200, body={}
...
```

### 2.4 Example Code

Reporting example code:

```cpp
// C 系统文件
#include <csignal>
#include <cstdlib>
#include <ctime>

// C++ 系统文件
#include <atomic>
#include <chrono>
#include <iostream>
#include <random>
#include <string>
#include <thread>
#include <vector>

// 其他库文件
#include <curl/curl.h>
#include <nlohmann/json.hpp>

using json = nlohmann::json;

static std::atomic<bool> g_running{true};

// ==================== 工具函数 ====================
std::string get_env(const char* key, const std::string& fallback = "") {
    const char* val = std::getenv(key);
    return val ? val : fallback;
}

std::string current_timestamp() {
    auto now = std::chrono::system_clock::now();
    std::time_t t = std::chrono::system_clock::to_time_t(now);
    char buf[32];
    std::strftime(buf, sizeof(buf), "%Y-%m-%d %H:%M:%S", std::localtime(&t));
    return buf;
}

// ==================== 日志工具 ====================
void log_info(const std::string& msg) {
    std::cout << current_timestamp() << " - INFO - " << msg << std::endl;
}

void log_error(const std::string& msg) {
    std::cerr << current_timestamp() << " - ERROR - " << msg << std::endl;
}

// ==================== 时间戳 ====================
std::string get_current_nano_timestamp() {
    auto now = std::chrono::system_clock::now();
    auto ns = std::chrono::duration_cast<std::chrono::nanoseconds>(
        now.time_since_epoch()).count();
    return std::to_string(ns);
}

// ==================== 随机日志级别 ====================
struct LogLevel {
    int severity_number;
    std::string severity_text;
    std::string message;
};

LogLevel get_random_level() {
    static const std::vector<LogLevel> levels = {
        {5,  "DEBUG", "debug log from cpp http"},
        {9,  "INFO",  "info log from cpp http"},
        {13, "WARN",  "warn log from cpp http"},
        {17, "ERROR", "error log from cpp http"},
    };
    static std::random_device rd;
    static std::mt19937 gen(rd());
    static std::uniform_int_distribution<size_t> dist(0, levels.size() - 1);
    return levels[dist(gen)];
}

// ==================== 构建 OTLP payload ====================
json build_payload() {
    std::string now_ns = get_current_nano_timestamp();
    LogLevel level = get_random_level();

    return {
        {"resourceLogs", {
            {
                {"resource", {
                    {"attributes", {
                        {{"key", "service.name"},
                         {"value", {{"stringValue", "custom-log-demo"}}}},
                        {{"key", "deployment.environment.name"},
                         {"value", {{"stringValue", "local"}}}}
                    }}
                }},
                {"scopeLogs", {
                    {
                        {"scope", {{"name", "cpp-http-demo"}}},
                        {"logRecords", {
                            {
                                {"timeUnixNano", now_ns},
                                {"observedTimeUnixNano", now_ns},
                                {"severityNumber", level.severity_number},
                                {"severityText", level.severity_text},
                                {"body", {{"stringValue", level.message}}},
                                {"attributes", {
                                    {{"key", "demo.source"},
                                     {"value", {{"stringValue", "cpp"}}}}
                                }}
                            }
                        }}
                    }
                }}
            }
        }}
    };
}

// ==================== HTTP POST ====================
static size_t write_cb(void* data, size_t size, size_t nmemb, std::string* out) {
    out->append(static_cast<char*>(data), size * nmemb);
    return size * nmemb;
}

void do_post(const json& payload) {
    // ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
    std::string token = get_env("TOKEN", "fixme");
    // IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide (e.g., http://<ENDPOINT>/v1/logs), 
    // Follow the on-page ingestion guide for your environment
    std::string api_url = get_env("API_URL",
                                  "http://<ENDPOINT>/v1/logs");

    auto rec = payload["resourceLogs"][0]["scopeLogs"][0]["logRecords"][0];
    std::string msg = "Sending log level: " + rec["severityText"].get<std::string>() +
                      " (" + std::to_string(rec["severityNumber"].get<int>()) + ")";
    log_info(msg);

    std::string body = payload.dump();

    CURL* curl = curl_easy_init();
    if (!curl) {
        log_error("curl init failed");
        return;
    }

    struct curl_slist* hdr = nullptr;
    hdr = curl_slist_append(hdr, "Content-Type: application/json");
    std::string auth = "x-bk-token: " + token;
    hdr = curl_slist_append(hdr, auth.c_str());

    std::string resp;
    curl_easy_setopt(curl, CURLOPT_URL, api_url.c_str());
    curl_easy_setopt(curl, CURLOPT_POSTFIELDS, body.c_str());
    curl_easy_setopt(curl, CURLOPT_HTTPHEADER, hdr);
    curl_easy_setopt(curl, CURLOPT_TIMEOUT, 10L);
    curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, write_cb);
    curl_easy_setopt(curl, CURLOPT_WRITEDATA, &resp);

    CURLcode rc = curl_easy_perform(curl);
    if (rc != CURLE_OK) {
        log_error(std::string("failed to post request: ") + curl_easy_strerror(rc));
    } else {
        // curl API 要求 CURLINFO_RESPONSE_CODE 必须传 long*，故此处保留 long 而非改用 int64_t
        long code;
        curl_easy_getinfo(curl, CURLINFO_RESPONSE_CODE, &code);
        log_info("response.status_code=" + std::to_string(code) + ", body=" + resp);
    }

    curl_slist_free_all(hdr);
    curl_easy_cleanup(curl);
}

// ==================== 信号处理 ====================
void signal_handler(int) {
    log_info("Received keyboard interrupt, exiting...");
    g_running = false;
}

// ==================== main ====================
int main() {
    curl_global_init(CURL_GLOBAL_ALL);

    std::signal(SIGINT, signal_handler);
    std::signal(SIGTERM, signal_handler);

    log_info("Starting log reporter (press Ctrl+C to stop)...");

    while (g_running) {
        json payload = build_payload();
        do_post(payload);
        std::this_thread::sleep_for(std::chrono::milliseconds(100));
    }

    curl_global_cleanup();
    return 0;
}

```

## 3. Learn More

Learn more about the following topics:

* Perform [Log Search](../data-visualization/query_log.md).

* Read the [Container Log Custom Reporting Guide](../integrations-k8s/container_custom_report.md).

* Learn about [Container Log Collector Installation](../integrations-k8s/container_collector_install.md).
