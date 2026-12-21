# Logs - Go (HTTP)

## 1. Prerequisites

### 1.1 Terminology

* [Custom Log HTTP Reporting](README.md)

* [Logs (OTel Logs)](https://opentelemetry.io/docs/concepts/signals/logs/): The signal type in OpenTelemetry used to describe discrete log events.

* [Logs Data Model (OTel Logs Data Model)](https://opentelemetry.io/docs/specs/otel/logs/data-model/): Defines the semantics of fields such as `resourceLogs`, `scopeLogs`, `logRecords`, `body`, `attributes`, and `severityNumber`.

* [OTLP/HTTP (OpenTelemetry HTTP Protocol)](https://opentelemetry.io/docs/specs/otlp/#otlphttp): Defines how OTel data is reported over HTTP. This example reports logs via `/v1/logs`.

### 1.2 Getting the Example

```shell
git clone https://github.com/TencentBlueKing/bkmonitor-ecosystem.git
cd bkmonitor-ecosystem/examples/logs/http/go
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

The example code is also available in the repository [bkmonitor-ecosystem/examples/logs/http/go](https://github.com/TencentBlueKing/bkmonitor-ecosystem/tree/master/examples/logs/http/go).

Build an image named `logs-http-go` using `docker build` and run the container with `docker run`, passing `TOKEN` and `API_URL` via environment variables to periodically report logs:

```bash
docker build -t logs-http-go .

docker run -e TOKEN="fixme" \
 -e API_URL="http://<ENDPOINT>/v1/logs" \
 logs-http-go
```

Expected output:

```bash
2026/07/29 02:53:11 Starting log reporter (press Ctrl+C to stop)
2026/07/29 02:53:11 Sending log level: WARN (13)
2026/07/29 02:53:11 response.status_code=200, body={}
2026/07/29 02:53:11 Sending log level: DEBUG (5)
2026/07/29 02:53:11 response.status_code=200, body={}
2026/07/29 02:53:11 Sending log level: INFO (9)
2026/07/29 02:53:11 response.status_code=200, body={}
2026/07/29 02:53:12 Sending log level: ERROR (17)
2026/07/29 02:53:12 response.status_code=200, body={}
...
```

### 2.4 Example Code

Reporting example code:

```go
package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"log"
	"math/rand"
	"net/http"
	"os"
	"os/signal"
	"strings"
	"syscall"
	"time"
)

// ==================== 环境变量辅助函数 ====================

// getEnv 从环境变量读取值，若为空则返回默认值
func getEnv(key, fallback string) string {
	if v := strings.TrimSpace(os.Getenv(key)); v != "" {
		return v
	}
	return fallback
}

// ==================== 默认配置 ====================
var (
	// ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
	token = getEnv("TOKEN", "fixme")
	// IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide (e.g., http://<ENDPOINT>/v1/logs), 
	// Follow the on-page ingestion guide for your environment
	apiURL = getEnv("API_URL", "http://<ENDPOINT>/v1/logs")
	// 上报间隔（秒）
	interval = 5
)

// ==================== 数据类型定义 ====================

// LogLevel 定义日志级别结构，包含 OTLP 协议中的严重程度编号和文本描述
type LogLevel struct {
	SeverityNumber int    `json:"severityNumber"`
	SeverityText   string `json:"severityText"`
	Message        string `json:"message"`
}

// logLevels 预定义的日志级别列表，覆盖 DEBUG/INFO/WARN/ERROR 四种级别
var logLevels = []LogLevel{
	{SeverityNumber: 5, SeverityText: "DEBUG", Message: "debug log from go http"},
	{SeverityNumber: 9, SeverityText: "INFO", Message: "info log from go http"},
	{SeverityNumber: 13, SeverityText: "WARN", Message: "warn log from go http"},
	{SeverityNumber: 17, SeverityText: "ERROR", Message: "error log from go http"},
}

var rng = rand.New(rand.NewSource(time.Now().UnixNano()))

// ==================== 辅助函数 ====================

// getCurrentNanoTimestamp 返回当前 UTC 时间的纳秒级 Unix 时间戳字符串
func getCurrentNanoTimestamp() string {
	return fmt.Sprintf("%d", time.Now().UnixNano())
}

// getRandomLevel 随机返回一个日志级别
func getRandomLevel() LogLevel {
	return logLevels[rng.Intn(len(logLevels))]
}

// ==================== OTLP 日志上报逻辑 ====================

// buildPayload 构建 OTLP 格式的日志上报负载，包含随机选择的日志级别
func buildPayload() map[string]interface{} {
	currentNano := getCurrentNanoTimestamp()
	level := getRandomLevel()
	return map[string]interface{}{
		"resourceLogs": []interface{}{
			map[string]interface{}{
				"resource": map[string]interface{}{
					"attributes": []interface{}{
						map[string]interface{}{
							"key": "service.name",
							"value": map[string]interface{}{
								"stringValue": "custom-log-demo",
							},
						},
						map[string]interface{}{
							"key": "deployment.environment.name",
							"value": map[string]interface{}{
								"stringValue": "local",
							},
						},
					},
				},
				"scopeLogs": []interface{}{
					map[string]interface{}{
						"scope": map[string]interface{}{
							"name": "go-http-demo",
						},
						"logRecords": []interface{}{
							map[string]interface{}{
								"timeUnixNano":         currentNano,
								"observedTimeUnixNano": currentNano,
								"severityNumber":       level.SeverityNumber,
								"severityText":         level.SeverityText,
								"body": map[string]interface{}{
									"stringValue": level.Message,
								},
								"attributes": []interface{}{
									map[string]interface{}{
										"key": "demo.source",
										"value": map[string]interface{}{
											"stringValue": "golang",
										},
									},
								},
							},
						},
					},
				},
			},
		},
	}
}

// doPost 发送 HTTP POST 请求上报日志
func doPost(client *http.Client, payload map[string]interface{}) {
	// 提取日志记录信息
	resourceLogs := payload["resourceLogs"].([]interface{})
	firstResourceLog := resourceLogs[0].(map[string]interface{})
	scopeLogs := firstResourceLog["scopeLogs"].([]interface{})
	firstScopeLog := scopeLogs[0].(map[string]interface{})
	logRecords := firstScopeLog["logRecords"].([]interface{})
	logRecord := logRecords[0].(map[string]interface{})

	log.Printf("Sending log level: %s (%v)",
		logRecord["severityText"], logRecord["severityNumber"])

	jsonData, _ := json.Marshal(payload)
	req, err := http.NewRequest("POST", apiURL,
		bytes.NewBuffer(jsonData))
	if err != nil {
		log.Printf("Failed to create request: %v", err)
		return
	}
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("x-bk-token", token)
	resp, err := client.Do(req)
	if err != nil {
		log.Printf("Failed to post request: %v", err)
		return
	}
	defer resp.Body.Close()
	buf := new(bytes.Buffer)
	_, _ = buf.ReadFrom(resp.Body)
	log.Printf("response.status_code=%d, body=%s",
		resp.StatusCode, buf.String())
}

// ==================== 主函数 ====================
func main() {
	client := &http.Client{Timeout: 10 * time.Second}
	log.Println("Starting log reporter (press Ctrl+C to stop)...")

	// 捕获 SIGINT（Ctrl+C）和 SIGTERM 实现优雅退出
	sigCh := make(chan os.Signal, 1)
	signal.Notify(sigCh, syscall.SIGINT, syscall.SIGTERM)

	done := make(chan struct{}, 1)
	go func() {
		<-sigCh
		log.Println("Received signal, exiting...")
		close(done)
	}()

	for {
		select {
		case <-done:
			return
		default:
			payload := buildPayload()
			doPost(client, payload)
			time.Sleep(time.Duration(interval) * time.Second)
		}
	}
}
```

## 3. Learn More

Learn more about the following topics:

* Perform [Log Search](../data-visualization/query_log.md).

* Read the [Container Log Custom Reporting Guide](../integrations-k8s/container_custom_report.md).

* Learn about [Container Log Collector Installation](../integrations-k8s/container_collector_install.md).
