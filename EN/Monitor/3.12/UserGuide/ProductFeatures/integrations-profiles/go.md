# Send Go profiles with the Pyroscope SDK

This example sends continuous CPU profiles. Verify that you can find samples for the service before you correlate them with individual spans.

## Prerequisites

1. [Enable profiling in the APM application](./profiling_usage.md) and obtain the application token and profiling endpoint.
2. Supply `TOKEN`, `SERVICE_NAME`, and `PROFILING_ENDPOINT` through the environment. Use the full HTTP endpoint in the guide. If it already ends in `/pyroscope`, include that suffix only once. Use the same service name as the trace resource attribute `service.name`.
3. Install the [Pyroscope SDK](https://pkg.go.dev/github.com/grafana/pyroscope-go) in your Go module. The example uses the `AuthToken` field from the BlueKing integration guide. Select an SDK version that supports this field.

```bash
go get github.com/grafana/pyroscope-go
```

## Run the example

Save the following as `main.go`. A short periodic calculation makes `main.work` easy to find in the function list. In a real service, keep the startup and shutdown logic and let actual requests generate the workload.

```go
package main

import (
    "context"
    "log"
    "os"
    "os/signal"
    "time"

    "github.com/grafana/pyroscope-go"
)

func work() uint64 {
    var result uint64
    for i := uint64(1); i <= 2_000_000; i++ {
        result += i * i
    }
    return result
}

func main() {
    service := os.Getenv("SERVICE_NAME")
    endpoint := os.Getenv("PROFILING_ENDPOINT")
    token := os.Getenv("TOKEN")
    if service == "" || endpoint == "" || token == "" {
        log.Fatal("set SERVICE_NAME, PROFILING_ENDPOINT and TOKEN")
    }
    profiler, err := pyroscope.Start(pyroscope.Config{
        ApplicationName: service,
        ServerAddress:   endpoint,
        AuthToken:       token,
        Tags:            map[string]string{"serviceName": service},
        Logger:          pyroscope.StandardLogger,
        ProfileTypes:    []pyroscope.ProfileType{pyroscope.ProfileCPU},
    })
    if err != nil {
        log.Fatal(err)
    }
    defer profiler.Stop()
    ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt)
    defer stop()
    ticker := time.NewTicker(100 * time.Millisecond)
    defer ticker.Stop()
    var total uint64
    for {
        select {
        case <-ticker.C:
            total += work()
        case <-ctx.Done():
            log.Printf("checksum: %d", total)
            return
        }
    }
}
```

```bash
go mod tidy
go run .
```

Let the program run for several upload intervals, then press Ctrl+C. The interval depends on your SDK configuration.

## Check the samples

Open the application service view in [Profiling search](../data-visualization/explore_profiling.md). Choose the application and service, then select a time range that includes the run. Choose CPU profiles, search for `work` in the function list, and inspect the flame graph. If no samples appear, check the service name, endpoint, application token, profile type, and time range.

![Allocation count over time for an application service](../../assets/monitor-312/profileservice.png)

## Correlate profiles with traces

Use the [Go OpenTelemetry guide](../integrations-traces/otel_sdk_golang.md) to configure a tracer provider that exports spans to the platform. Verify that a request appears in trace search, then install [otel-profiling-go](https://pkg.go.dev/github.com/grafana/otel-profiling-go).

```bash
go get github.com/grafana/otel-profiling-go
```

Wrap your existing `tp` with the function below. Call `registerTracing(tp)` before obtaining tracers or installing HTTP middleware. Keep the original context propagation and `tp.Shutdown` calls.

```go
package main

import (
    otelpyroscope "github.com/grafana/otel-profiling-go"
    "go.opentelemetry.io/otel"
    sdktrace "go.opentelemetry.io/otel/sdk/trace"
)

func registerTracing(tp *sdktrace.TracerProvider) {
    otel.SetTracerProvider(otelpyroscope.NewTracerProvider(tp))
}
```

Restart the service and send a request. Open its span in trace search and look for matching samples on the Profile tab. The standalone CPU example only verifies service-level delivery. To correlate a call, run an instrumented operation during sampling and retain samples with a matching `span_id`.
