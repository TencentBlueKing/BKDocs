# Logs - Go (OpenTelemetry SDK)

## 1. Prerequisites

### 1.1 Terminology

* [Custom Log Reporting via OpenTelemetry SDK](README.md)

* [Logs (OTel Logs)](https://opentelemetry.io/docs/concepts/signals/logs/): The signal type in OpenTelemetry used to describe discrete log events.

* [Logs Data Model (OTel Logs Data Model)](https://opentelemetry.io/docs/specs/otel/logs/data-model/): Defines the semantics of fields such as `resourceLogs`, `scopeLogs`, `logRecords`, `body`, `attributes`, and `severityNumber`.

* [OTLP/HTTP (OpenTelemetry HTTP Protocol)](https://opentelemetry.io/docs/specs/otlp/#otlphttp): Defines how OTel data is reported over HTTP. The Go SDK reports logs via `/v1/logs` by default.

### 1.2 Getting the Example

```shell
git clone https://github.com/TencentBlueKing/bkmonitor-ecosystem.git
cd bkmonitor-ecosystem/examples/logs/sdks/go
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

When reporting logs using the OpenTelemetry Go SDK, configure the following core parameters properly:

```go
import (
	"context"
	"os"

	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/exporters/otlp/otlplog/otlploghttp"
	"go.opentelemetry.io/otel/log/global"
	sdklog "go.opentelemetry.io/otel/sdk/log"
	"go.opentelemetry.io/otel/sdk/resource"
)

// getEnv 读取环境变量，若未设置则返回默认值。
func getEnv(key, defaultValue string) string {
	if value, exists := os.LookupEnv(key); exists {
		return value
	}
	return defaultValue
}

// newHttpExporter 创建 OTLP HTTP 日志导出器。
// endpointURL 为完整上报地址（例如 http://127.0.0.1:4318/v1/logs），
// SDK 通过 WithEndpointURL 自动解析协议和路径。
func newHttpExporter(endpointURL, token string) (*otlploghttp.Exporter, error) {
	return otlploghttp.New(
		context.Background(),
		otlploghttp.WithEndpointURL(endpointURL),
		otlploghttp.WithHeaders(map[string]string{"X-BK-TOKEN": token}),
	)
}

// ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
token := getEnv("TOKEN", "fixme")
// IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide (e.g., http://<ENDPOINT>/v1/logs), 
// Follow the on-page ingestion guide for your environment.
apiURL := getEnv("API_URL", "http://<ENDPOINT>/v1/logs")

// 创建 OTLP HTTP Log Exporter，注入认证 Header
exporter, err := newHttpExporter(apiURL, token)
if err != nil {
	// 处理错误
}

// 创建资源属性（服务名、环境等）
res := resource.NewSchemaless(
	attribute.String("service.name", "custom-log-sdk-demo"),
	attribute.String("deployment.environment.name", "local"),
)

// 创建 LoggerProvider，关联资源属性
provider := sdklog.NewLoggerProvider(
	sdklog.WithProcessor(sdklog.NewBatchProcessor(exporter)),
	sdklog.WithResource(res),
)
global.SetLoggerProvider(provider)

// 获取 OpenTelemetry Logger
otelLogger := provider.Logger("otel")
```

### 2.3 Run the Example

The example code is also available in the repository [bkmonitor-ecosystem/examples/logs/sdks/go](https://github.com/TencentBlueKing/bkmonitor-ecosystem/tree/master/examples/logs/sdks/go).

Build an image named `logs-sdk-go` using `docker build` and run the container with `docker run`, passing `TOKEN` and `API_URL` via environment variables to periodically report logs:

```bash
docker build -t logs-sdk-go .

docker run -e TOKEN="fixme" \
 -e API_URL="http://<ENDPOINT>/v1/logs" \
 logs-sdk-go
```

Expected output:

```bash
2026/11/06 12:00:00 Starting log reporter (exporter=http) ...
2026/11/06 12:00:01 Sent: 12:00:01.000000 INFO - log from opentelemetry sdk (count=1)
2026/11/06 12:00:02 Sent: 12:00:02.000000 DEBUG - log from opentelemetry sdk (count=2)
2026/11/06 12:00:03 Sent: 12:00:03.000000 WARN - log from opentelemetry sdk (count=3)
2026/11/06 12:00:04 Sent: 12:00:04.000000 ERROR - log from opentelemetry sdk (count=4)
...
```

### 2.4 Example Code

This example uses the OpenTelemetry Go SDK to report logs over the OTLP/HTTP protocol. It integrates `go.opentelemetry.io/otel` and `go.opentelemetry.io/otel/sdk/log`, using `SdkLoggerProvider` to construct and batch-report OTel `LogRecord` entries.

```go
package main

import (
	"context"
	"flag"
	"fmt"
	"log"
	"math/rand"
	"os"
	"os/signal"
	"syscall"
	"time"

	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/exporters/otlp/otlplog/otlploggrpc"
	"go.opentelemetry.io/otel/exporters/otlp/otlplog/otlploghttp"
	otelLog "go.opentelemetry.io/otel/log"
	"go.opentelemetry.io/otel/log/global"
	sdklog "go.opentelemetry.io/otel/sdk/log"
	"go.opentelemetry.io/otel/sdk/resource"
)

// getEnv 读取环境变量，若未设置则返回默认值。
func getEnv(key, defaultValue string) string {
	if value, exists := os.LookupEnv(key); exists {
		return value
	}
	return defaultValue
}

// newHttpExporter 创建 OTLP HTTP 日志导出器。
func newHttpExporter(endpointURL, token string) (*otlploghttp.Exporter, error) {
	return otlploghttp.New(
		context.Background(),
		otlploghttp.WithEndpointURL(endpointURL),
		otlploghttp.WithHeaders(map[string]string{"X-BK-TOKEN": token}),
	)
}

// newGrpcExporter 创建 OTLP gRPC 日志导出器。
func newGrpcExporter(endpoint, token string) (*otlploggrpc.Exporter, error) {
	return otlploggrpc.New(
		context.Background(),
		otlploggrpc.WithEndpoint(endpoint),
		otlploggrpc.WithInsecure(),
		otlploggrpc.WithHeaders(map[string]string{"X-BK-TOKEN": token}),
	)
}

// consoleExporter 实现 sdklog.Exporter 接口，将日志记录输出到控制台。
type consoleExporter struct{}

func (e *consoleExporter) Export(ctx context.Context, records []sdklog.Record) error {
	for _, r := range records {
		timestamp := r.Timestamp().Format("2006/01/02 15:04:05.000000")
		severityText := r.SeverityText()
		body := r.Body().AsString()
		fmt.Printf("%s %s - %s\n", timestamp, severityText, body)
	}
	return nil
}

func (e *consoleExporter) Shutdown(ctx context.Context) error   { return nil }
func (e *consoleExporter) ForceFlush(ctx context.Context) error { return nil }

// newConsoleExporter 创建仅输出到控制台的导出器。
func newConsoleExporter() sdklog.Exporter {
	return &consoleExporter{}
}

// logLevel 定义日志级别，包含 OTLP Severity 和文本描述。
type logLevel struct {
	severity otelLog.Severity
	text     string
}

// logLevels 预定义 DEBUG/INFO/WARN/ERROR 四种日志级别。
var logLevels = []logLevel{
	{severity: 5, text: "DEBUG"},
	{severity: 9, text: "INFO"},
	{severity: 13, text: "WARN"},
	{severity: 17, text: "ERROR"},
}

// reportLogs 每秒生成并上报一条随机级别的日志，收到 ctx 取消信号后退出。
func reportLogs(ctx context.Context, logger otelLog.Logger, output string) {
	ticker := time.NewTicker(time.Second)
	defer ticker.Stop()

	rng := rand.New(rand.NewSource(time.Now().UnixNano()))
	var count int
	for {
		select {
		case <-ticker.C:
			count++
			lvl := logLevels[rng.Intn(len(logLevels))]
			now := time.Now()

			// 构建日志记录
			record := otelLog.Record{}
			record.SetTimestamp(now)
			record.SetObservedTimestamp(now)
			record.SetSeverity(lvl.severity)
			record.SetSeverityText(lvl.text)
			record.SetBody(otelLog.StringValue(fmt.Sprintf("log from opentelemetry sdk (count=%d)", count)))
			record.AddAttributes(
				otelLog.Int("count", count),
				otelLog.String("level", lvl.text),
			)

			// 通过 OpenTelemetry 发送日志
			logger.Emit(ctx, record)

			// 在终端同步打印发送的日志内容
			if output != "stdout" {
				log.Printf("Sent: %s %s - %s\n", now.Format("2006/01/02 15:04:05.000000"), lvl.text, record.Body().AsString())
			}

		case <-ctx.Done():
			return
		}
	}
}

func main() {
	// 命令行参数
	output := flag.String("exporter", "http", "output exporter type: stdout/http/grpc")
	flag.Parse()

	// ❗❗【非常重要】认证令牌，用于接口鉴权，请替换为页面提供的日志数据源 Token。
	token := getEnv("TOKEN", "fixme")
	// IMPORTANT: Reporting endpoint — Set to the actual endpoint from BKLog Custom Reporting guide (e.g., http://<ENDPOINT>/v1/logs), 
	// Follow the on-page ingestion guide for your environment.
	apiURL := getEnv("API_URL", "http://<ENDPOINT>/v1/logs")

	// 创建导出器
	var exporter sdklog.Exporter
	var err error
	switch *output {
	case "grpc":
		exporter, err = newGrpcExporter(apiURL, token)
	case "http":
		exporter, err = newHttpExporter(apiURL, token)
	default:
		exporter = newConsoleExporter()
	}
	if err != nil {
		log.Fatalf("failed to initialize log exporter: %v", err)
	}

	// 创建资源
	res := resource.NewSchemaless(
		attribute.String("service.name", "custom-log-sdk-demo"),
		attribute.String("deployment.environment.name", "local"),
	)

	// 创建 LoggerProvider
	provider := sdklog.NewLoggerProvider(
		sdklog.WithProcessor(sdklog.NewBatchProcessor(exporter)),
		sdklog.WithResource(res),
	)
	global.SetLoggerProvider(provider)

	// 信号处理（支持 SIGINT 和 SIGTERM）
	ctx, cancel := newOSSignalContext()
	defer cancel()

	// 获取 OTel Logger
	logger := provider.Logger("otel")

	// 输出启动信息
	log.Printf("Starting log reporter (exporter=%s) ...\n", *output)

	// 主循环：每秒上报一条随机级别的日志
	go reportLogs(ctx, logger, *output)

	<-ctx.Done()
	log.Println("Received shutdown signal, exiting...")

	// 优雅关闭 LoggerProvider
	shutdownCtx, shutdownCancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer shutdownCancel()
	if err := provider.Shutdown(shutdownCtx); err != nil {
		log.Fatalf("failed to stop the log provider: %v", err)
	}
}

// newOSSignalContext 创建监听 SIGINT 和 SIGTERM 的上下文，支持优雅退出。
func newOSSignalContext() (context.Context, func()) {
	ctx, cancel := context.WithCancel(context.Background())
	c := make(chan os.Signal, 1)
	signal.Notify(c, os.Interrupt, syscall.SIGTERM)
	go func() {
		select {
		case <-c:
			cancel()
		case <-ctx.Done():
		}
	}()
	return ctx, func() {
		signal.Stop(c)
		cancel()
	}
}
```

## 3. Learn More

Learn more about the following topics:

* Perform [Log Search](../data-visualization/query_log.md).

* Read the [Container Log Custom Reporting Guide](../integrations-k8s/container_custom_report.md).

* Learn about [Container Log Collector Installation](../integrations-k8s/container_collector_install.md).
