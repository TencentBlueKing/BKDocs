# Logs - Java (HTTP)

## 1. Prerequisites

### 1.1 Terminology

* [Custom Log HTTP Reporting](README.md)

* [Logs (OTel Logs)](https://opentelemetry.io/docs/concepts/signals/logs/): The signal type in OpenTelemetry used to describe discrete log events.

* [Logs Data Model (OTel Logs Data Model)](https://opentelemetry.io/docs/specs/otel/logs/data-model/): Defines the semantics of fields such as `resourceLogs`, `scopeLogs`, `logRecords`, `body`, `attributes`, and `severityNumber`.

* [OTLP/HTTP (OpenTelemetry HTTP Protocol)](https://opentelemetry.io/docs/specs/otlp/#otlphttp): Defines how OTel data is reported over HTTP. This example reports logs via `/v1/logs`.

### 1.2 Getting the Example

```shell
git clone https://github.com/TencentBlueKing/bkmonitor-ecosystem.git
cd bkmonitor-ecosystem/examples/logs/http/java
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

The example code is also available in the repository [bkmonitor-ecosystem/examples/logs/http/java](https://github.com/TencentBlueKing/bkmonitor-ecosystem/tree/master/examples/logs/http/java).

Build an image named `logs-http-java` using `docker build` and run the container with `docker run`, passing `TOKEN` and `API_URL` via environment variables to periodically report logs:

```bash
docker build -t logs-http-java .

docker run -e TOKEN="fixme" \
 -e API_URL="http://<ENDPOINT>/v1/logs" \
 logs-http-java
```

Expected output:

```bash
> Task :run
Picked up JAVA_TOOL_OPTIONS: -Dfile.encoding=UTF-8 -Dsun.stdout.encoding=UTF-8 -Dsun.stderr.encoding=UTF-8
2026-06-30 19:54:56,712 - INFO - Starting log reporter (press Ctrl+C to stop)...
2026-06-30 19:54:56,917 - INFO - Sending log level: ERROR (17)
2026-06-30 19:54:57,034 - INFO - response.status_code=200, body={}
2026-06-30 19:54:57,135 - INFO - Sending log level: WARN (13)
2026-06-30 19:54:57,309 - INFO - response.status_code=200, body={}
2026-06-30 19:54:57,410 - INFO - Sending log level: DEBUG (5)
2026-06-30 19:54:57,440 - INFO - response.status_code=200, body={}
...
```

### 2.4 Example Code

Reporting example code:

```java
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.logging.Level;
import java.util.logging.Logger;

public class Main {

    private static final Logger LOGGER = Logger.getLogger(Main.class.getName());
    private static final Random RANDOM = new Random();
    private static final Gson GSON = new GsonBuilder().create();

    // ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
    private static final String DEFAULT_TOKEN = "fixme";
    /** IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide (e.g., http://<ENDPOINT>/v1/logs), 
        * Follow the on-page ingestion guide for your environment
        */
    private static final String DEFAULT_API_URL = "http://<ENDPOINT>/v1/logs";
    private static final int HTTP_TIMEOUT_SECONDS = 10;

    // 日志级别映射
    private static final List<Map<String, Object>> LOG_LEVELS = List.of(
        Map.of("severityNumber", 5, "severityText", "DEBUG", "message", "debug log from java http"),
        Map.of("severityNumber", 9, "severityText", "INFO", "message", "info log from java http"),
        Map.of("severityNumber", 13, "severityText", "WARN", "message", "warn log from java http"),
        Map.of("severityNumber", 17, "severityText", "ERROR", "message", "error log from java http")
    );

    public static void main(String[] args) {
        initLogger();

        LOGGER.info("Starting log reporter (press Ctrl+C to stop)...");

        // 从环境变量获取配置，支持自定义
        String token = System.getenv().getOrDefault("TOKEN", DEFAULT_TOKEN);
        String apiUrl = System.getenv().getOrDefault("API_URL", DEFAULT_API_URL);

        HttpClient client = createHttpClient();

        runLogReporter(client, apiUrl, token);
    }

    /**
     * 初始化日志记录器
     */
    private static void initLogger() {
        LOGGER.setLevel(Level.INFO);
        System.setProperty("java.util.logging.SimpleFormatter.format",
                "%1$tF %1$tT,%1$tL - %4$s - %5$s%n");
    }

    /**
     * 创建 HTTP 客户端
     */
    private static HttpClient createHttpClient() {
        return HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(HTTP_TIMEOUT_SECONDS))
                .build();
    }

    /**
     * 运行日志上报循环
     */
    private static void runLogReporter(HttpClient client, String apiUrl, String token) {
        while (true) {
            try {
                Map<String, Object> level = getRandomLevel();
                Map<String, Object> payload = buildPayload(level);
                String logLevelMsg = "Sending log level: " + level.get("severityText")
                        + " (" + level.get("severityNumber") + ")";
                LOGGER.info(logLevelMsg);
                doPost(client, apiUrl, token, payload);
                Thread.sleep(100);
            } catch (IOException e) {
                LOGGER.severe("failed to post request: " + e.getMessage());
            } catch (InterruptedException e) {
                LOGGER.info("Received keyboard interrupt, exiting...");
                Thread.currentThread().interrupt();
                break;
            }
        }
    }

    /**
     * 获取当前时间的纳秒时间戳
     */
    private static String getCurrentNanoTimestamp() {
        return String.valueOf(System.currentTimeMillis() * 1_000_000L
                + (System.nanoTime() % 1_000_000L));
    }

    /**
     * 随机获取一个日志级别
     */
    @SuppressWarnings("unchecked")
    private static Map<String, Object> getRandomLevel() {
        return LOG_LEVELS.get(RANDOM.nextInt(LOG_LEVELS.size()));
    }

    /**
     * 构建 OTLP 日志上报数据体
     * 结构参考：https://opentelemetry.io/docs/specs/otel/protocol/logs-data-model/
     *
     * @return Map 格式的 OTLP 日志数据，结构形如最终的 JSON 上报体
     */
    private static Map<String, Object> buildPayload(Map<String, Object> level) {
        String currentNano = getCurrentNanoTimestamp();

        return Map.of("resourceLogs", List.of(Map.of(
            "resource", Map.of("attributes", List.of(
                Map.of("key", "service.name", "value", Map.of("stringValue", "custom-log-demo")),
                Map.of("key", "deployment.environment.name", "value", Map.of("stringValue", "local"))
            )),
            "scopeLogs", List.of(Map.of(
                "scope", Map.of("name", "java-http-demo"),
                "logRecords", List.of(Map.of(
                    "timeUnixNano", currentNano,
                    "observedTimeUnixNano", currentNano,
                    "severityNumber", level.get("severityNumber"),
                    "severityText", level.get("severityText"),
                    "body", Map.of("stringValue", level.get("message")),
                    "attributes", List.of(
                        Map.of("key", "demo.source", "value", Map.of("stringValue", "java"))
                    )
                ))
            ))
        )));
    }

    /**
     * 发送 HTTP POST 请求上报日志
     *
     * @param client HTTP 客户端
     * @param apiUrl 上报地址
     * @param token 认证令牌
     * @param payload 日志数据体
     */
    private static void doPost(HttpClient client, String apiUrl, String token, Map<String, Object> payload)
            throws IOException, InterruptedException {
        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(apiUrl))
                .header("Content-Type", "application/json")
                .header("x-bk-token", token)
                .POST(HttpRequest.BodyPublishers.ofString(GSON.toJson(payload)))
                .timeout(Duration.ofSeconds(HTTP_TIMEOUT_SECONDS))
                .build();

        HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
        LOGGER.info("response.status_code=" + response.statusCode() + ", body=" + response.body());
    }
}
```

## 3. Learn More

Learn more about the following topics:

* Perform [Log Search](../data-visualization/query_log.md).

* Read the [Container Log Custom Reporting Guide](../integrations-k8s/container_custom_report.md).

* Learn about [Container Log Collector Installation](../integrations-k8s/container_collector_install.md).
