# 使用 OpenTelemetry 接入 Go 服务

本例通过 Gorilla Mux 接收请求，使用标准 HTTP 客户端访问下游，并通过 OTLP 导出链路。可以先运行接入样例检查连通性，再将埋点代码接入自己的服务。

## 准备应用和服务信息

1. 在目标业务下[创建或选择 APM 应用](../scene-apm/apm_monitor_overview.md)，确认调用链上报已开启。
2. 从应用接入指引获取应用 Token（SecureKey）和 OTLP 上报地址。选择与导出器一致的 HTTP 或 gRPC 地址。
3. 为服务指定稳定的 `service.name`。同一应用的不同服务用不同名称。将 Token 作为 `bk.data.token` 传入 Resource，通过部署环境注入，避免写入源码、日志和截图。

![选择 APM 应用](media/16613340572128.jpg)

![填写应用名称](media/16613340699551.jpg)

![接入服务中的上报地址和接入指引](../../assets/monitor-312/figures/service-guide.png)

## 运行接入样例

如果接入指引提供了 `bkmonitor-ecosystem` 样例，先用 Git 取得指引中的仓库，在仓库根目录运行以下命令。需要 Docker 或兼容的容器工具。

样例从环境变量 `TOKEN`、`SERVICE_NAME` 和 `OTLP_ENDPOINT` 读取应用 Token、服务名和 OTLP **HTTP** 上报地址。先设置这三个变量。只验证链路时开启 `ENABLE_TRACES`，其余信号按需启用。

```bash
cd examples/go-examples/helloworld
docker build -t helloworld-go:local .
docker run --rm -e TOKEN -e SERVICE_NAME -e OTLP_ENDPOINT \
  -e ENABLE_TRACES=true -e ENABLE_METRICS=false \
  -e ENABLE_LOGS=false -e ENABLE_PROFILING=false helloworld-go:local
```

样例会定时发起请求。记录运行时段和服务名，稍后用它们查找链路。如果指引没有提供样例仓库，可直接给自己的服务埋点并触发一次测试请求。

## 安装依赖

在包含 `go.mod` 的目录执行下列命令。示例支持 OTLP/HTTP、OTLP/gRPC 和本地标准输出。已有项目应选择与当前 Go 及 OpenTelemetry 版本兼容的依赖。

```bash
go get go.opentelemetry.io/otel go.opentelemetry.io/otel/sdk go.opentelemetry.io/otel/trace
go get go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracehttp
go get go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracegrpc
go get go.opentelemetry.io/otel/exporters/stdout/stdouttrace
go get github.com/gorilla/mux
go get go.opentelemetry.io/contrib/instrumentation/github.com/gorilla/mux/otelmux
go get go.opentelemetry.io/contrib/instrumentation/net/http/otelhttp
```

## 在服务中创建和导出 Span

将下面的代码保存为 `main.go`。`otelmux.Middleware` 从入站请求读取上下文，`otelhttp.NewTransport` 为出站请求传递上下文。将 `r.Context()` 传入业务函数，子操作就能与当前请求关联。

```go
package main

import (
    "context"
    "fmt"
    "io"
    "log"
    "net/http"
    "os"
    "os/signal"
    "time"

    "github.com/gorilla/mux"
    "go.opentelemetry.io/contrib/instrumentation/github.com/gorilla/mux/otelmux"
    "go.opentelemetry.io/contrib/instrumentation/net/http/otelhttp"
    "go.opentelemetry.io/otel"
    "go.opentelemetry.io/otel/attribute"
    "go.opentelemetry.io/otel/codes"
    "go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracegrpc"
    "go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracehttp"
    "go.opentelemetry.io/otel/exporters/stdout/stdouttrace"
    "go.opentelemetry.io/otel/propagation"
    "go.opentelemetry.io/otel/sdk/resource"
    sdktrace "go.opentelemetry.io/otel/sdk/trace"
    "go.opentelemetry.io/otel/trace"
)

func exporter(ctx context.Context, mode string) (sdktrace.SpanExporter, error) {
    switch mode {
    case "http":
        return otlptracehttp.New(ctx)
    case "grpc":
        return otlptracegrpc.New(ctx)
    case "stdout":
        return stdouttrace.New(stdouttrace.WithPrettyPrint())
    default:
        return nil, fmt.Errorf("choose http, grpc or stdout")
    }
}

func main() {
    mode, service := os.Getenv("EXPORTER"), os.Getenv("SERVICE_NAME")
    if service == "" {
        log.Fatal("set SERVICE_NAME")
    }
    attrs := []attribute.KeyValue{attribute.String("service.name", service)}
    if mode != "stdout" {
        token := os.Getenv("TOKEN")
        if token == "" || os.Getenv("OTEL_EXPORTER_OTLP_ENDPOINT") == "" {
            log.Fatal("set TOKEN and OTEL_EXPORTER_OTLP_ENDPOINT")
        }
        attrs = append(attrs, attribute.String("bk.data.token", token))
    }
    ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt)
    defer stop()
    exp, err := exporter(ctx, mode)
    if err != nil {
        log.Fatal(err)
    }
    tp := sdktrace.NewTracerProvider(
        sdktrace.WithResource(resource.NewSchemaless(attrs...)),
        sdktrace.WithBatcher(exp),
    )
    defer func() {
        if err := tp.Shutdown(context.Background()); err != nil {
            log.Print(err)
        }
    }()
    otel.SetTracerProvider(tp)
    otel.SetTextMapPropagator(propagation.NewCompositeTextMapPropagator(
        propagation.TraceContext{}, propagation.Baggage{},
    ))
    client := &http.Client{
        Transport: otelhttp.NewTransport(http.DefaultTransport),
        Timeout:   5 * time.Second,
    }
    router := mux.NewRouter()
    router.Use(otelmux.Middleware(service))
    router.HandleFunc("/age_cache", func(w http.ResponseWriter, r *http.Request) {
        fmt.Fprintln(w, "42")
    })
    router.HandleFunc("/age", func(w http.ResponseWriter, r *http.Request) {
        ctx, span := otel.Tracer("demo").Start(r.Context(), "cache.lookup")
        defer span.End()
        span.SetAttributes(attribute.String("cache.type", "local"))
        req, err := http.NewRequestWithContext(ctx, http.MethodGet,
            "http://localhost:8080/age_cache", nil)
        if err != nil {
            fail(w, span, err)
            return
        }
        resp, err := client.Do(req)
        if err != nil {
            fail(w, span, err)
            return
        }
        defer resp.Body.Close()
        if resp.StatusCode != http.StatusOK {
            fail(w, span, fmt.Errorf("cache status %d", resp.StatusCode))
            return
        }
        span.AddEvent("cache.hit")
        if _, err := io.Copy(w, resp.Body); err != nil {
            span.RecordError(err)
            span.SetStatus(codes.Error, "copy failed")
        }
    })
    server := &http.Server{
        Addr: "localhost:8080", Handler: router, ReadHeaderTimeout: 5 * time.Second,
    }
    go func() {
        if err := server.ListenAndServe(); err != nil && err != http.ErrServerClosed {
            log.Print(err)
            stop()
        }
    }()
    <-ctx.Done()
    if err := server.Shutdown(context.Background()); err != nil {
        log.Print(err)
    }
}

func fail(w http.ResponseWriter, span trace.Span, err error) {
    span.RecordError(err)
    span.SetStatus(codes.Error, "cache lookup failed")
    http.Error(w, "cache lookup failed", http.StatusBadGateway)
}
```

### 运行并发起请求

先用标准输出检查埋点。此模式不携带应用 Token，也不会把数据发送给平台。

```bash
go mod tidy
SERVICE_NAME=inventory-demo EXPORTER=stdout go run .
```

在另一终端发起请求。`/age` 调用同一进程的 `/age_cache`，便于在本地核对两个 HTTP 操作是否属于同一条链路。

```bash
curl http://localhost:8080/age
```

按 Ctrl+C 停止本地测试。使用前面设置的三个变量，将应用的 OTLP HTTP 地址传给 SDK 并重新启动，再发一次请求。若选择 gRPC，将 `EXPORTER` 设为 `grpc`，并将 `OTEL_EXPORTER_OTLP_ENDPOINT` 改为匹配的 gRPC URL。

```bash
export OTEL_EXPORTER_OTLP_ENDPOINT="$OTLP_ENDPOINT"
EXPORTER=http go run .
```

### 自定义属性与 Span Links

在已有请求的上下文中，使用 `trace.SpanFromContext(ctx)` 获取当前 Span。批处理涉及多条独立消息时，可以通过 `trace.WithLinks` 记录来源关系。以下片段假设 `source` 是一条来源消息的有效 `trace.SpanContext`。

```go
trace.SpanFromContext(ctx).SetAttributes(attribute.String("batch.type", "inventory"))
_, batch := otel.Tracer("demo").Start(ctx, "inventory.batch",
    trace.WithLinks(trace.Link{SpanContext: source}))
defer batch.End()
```

## 验证上报结果

1. 进入[调用链检索](../data-visualization/explore_traces.md)，选择刚才的业务、应用和请求时段。在 Span 视角按服务名过滤，检查操作名和耗时。
2. 打开一条结果的 Trace ID，核对上下游关系、属性、事件和状态。服务拓扑需要汇总数据，可以先从单条链路验证。
3. 查不到结果时，先确认请求实际执行、Span 已结束，再检查采样设置、上报协议、地址和应用 Token 是否匹配。短时进程退出前应完成导出。

![Span 视角的筛选条件与操作列表](../../assets/monitor-312/span.png)

如需验证其他信号，在应用中启用对应接入并配置各自的导出器，再开启样例的 `ENABLE_METRICS` 或 `ENABLE_LOGS`。在[指标检索](../data-visualization/explore_metrics.md)查看计数器、直方图等指标，在[日志检索](../data-visualization/explore_logs.md)按时段和服务标识核对日志。每种信号都需要单独确认。
