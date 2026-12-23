# Instrument a Go service with OpenTelemetry

This guide uses Gorilla Mux to handle incoming requests, the standard HTTP client to call a downstream service, and OTLP to export traces. Run the integration sample to verify connectivity, then instrument your service.

## Prepare the application and service

1. In the target business, [create or select an APM application](../scene-apm/apm_monitor_overview.md) and check that it accepts traces.
2. Get the application token (SecureKey) and OTLP endpoint from the integration guide. Choose the HTTP or gRPC endpoint that matches the exporter.
3. Give each service in the application a distinct, stable `service.name`. Supply the token as the `bk.data.token` resource attribute through your deployment environment. Keep the token out of source code, logs, and screenshots.

![Filter application services and compare call volume, errors and response time](../../assets/monitor-312/apm.png)

## Run the sample

If your integration guide provides the `bkmonitor-ecosystem` samples, clone the repository linked in the guide. Run these commands from the repository root using Docker or a compatible container runtime.

Set `TOKEN`, `SERVICE_NAME`, and `OTLP_ENDPOINT` to the application token, service name, and OTLP **HTTP** endpoint. For a trace-only test, enable `ENABLE_TRACES` and leave the other signals off.

```bash
cd examples/go-examples/helloworld
docker build -t helloworld-go:local .
docker run --rm -e TOKEN -e SERVICE_NAME -e OTLP_ENDPOINT \
  -e ENABLE_TRACES=true -e ENABLE_METRICS=false \
  -e ENABLE_LOGS=false -e ENABLE_PROFILING=false helloworld-go:local
```

The sample sends requests periodically. Note the time and service name for verification. If the sample repository is unavailable, instrument your own service and send a test request instead.

## Install dependencies

Run these commands in the directory containing `go.mod`. The example supports OTLP over HTTP or gRPC and local output to stdout. In an existing project, select dependency versions compatible with your Go and OpenTelemetry versions.

```bash
go get go.opentelemetry.io/otel go.opentelemetry.io/otel/sdk go.opentelemetry.io/otel/trace
go get go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracehttp
go get go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracegrpc
go get go.opentelemetry.io/otel/exporters/stdout/stdouttrace
go get github.com/gorilla/mux
go get go.opentelemetry.io/contrib/instrumentation/github.com/gorilla/mux/otelmux
go get go.opentelemetry.io/contrib/instrumentation/net/http/otelhttp
```

## Create and export spans in a service

Save the following code as `main.go`. The [Gorilla Mux middleware](https://pkg.go.dev/go.opentelemetry.io/contrib/instrumentation/github.com/gorilla/mux/otelmux) reads the incoming trace context. The instrumented HTTP transport propagates it downstream. Pass `r.Context()` into your application code to keep child operations on the same trace.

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

### Run the example and send a request

Start with stdout to inspect the spans locally. This mode omits the application token and does not send data to the platform.

```bash
go mod tidy
SERVICE_NAME=inventory-demo EXPORTER=stdout go run .
```

Send a request from a second terminal. The `/age` handler calls `/age_cache` in the same process, so you can check whether both HTTP operations share a trace.

```bash
curl http://localhost:8080/age
```

Press Ctrl+C to stop the local test. Reuse the three variables set earlier, pass the OTLP HTTP endpoint to the SDK, restart the service, and send another request. To use gRPC, set `EXPORTER` to `grpc` and supply the matching gRPC URL in `OTEL_EXPORTER_OTLP_ENDPOINT`.

```bash
export OTEL_EXPORTER_OTLP_ENDPOINT="$OTLP_ENDPOINT"
EXPORTER=http go run .
```

### Custom attributes and span links

Use `trace.SpanFromContext(ctx)` to access the current span. For a batch of independent messages, use `trace.WithLinks` to reference the source spans. The following snippet assumes that `source` is a valid `trace.SpanContext` from an incoming message.

```go
trace.SpanFromContext(ctx).SetAttributes(attribute.String("batch.type", "inventory"))
_, batch := otel.Tracer("demo").Start(ctx, "inventory.batch",
    trace.WithLinks(trace.Link{SpanContext: source}))
defer batch.End()
```

## Verify the data

1. Open [trace search](../data-visualization/explore_traces.md) in the same business and application. Select the request time range. In the Span view, filter by service name and check the operation name and duration.
2. Open a Trace ID and inspect the call hierarchy, attributes, events, and status. Service topology depends on aggregated data, so start with an individual trace.
3. If no trace appears, check that the request ran and the spans ended. Verify sampling, protocol, endpoint, and application token. Allow short-lived processes to flush pending data before exit.

![Span list, trends and filters for a request with six operations](../../assets/monitor-312/span.png)

For other signals, enable the corresponding integrations and configure each exporter. Turn on `ENABLE_METRICS` or `ENABLE_LOGS` in the sample. Check counters and histograms in [metric search](../data-visualization/explore_metrics.md), and check the time range and service in [log search](../data-visualization/explore_logs.md). Verify each signal separately.
