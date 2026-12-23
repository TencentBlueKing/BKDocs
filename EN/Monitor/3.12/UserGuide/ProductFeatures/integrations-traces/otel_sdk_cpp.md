# Instrument a C++ service with OpenTelemetry

First verify the endpoint and application settings with the sample. Then use the same settings in your service. The inventory lookup below distinguishes a slow operation, an empty result, and a failed request.

## Prepare the application and service

1. In the target business, [create or select an APM application](../scene-apm/apm_monitor_overview.md) and check that it accepts traces.
2. Get the application token (SecureKey) and OTLP endpoint from the integration guide. Choose the HTTP or gRPC endpoint that matches the exporter.
3. Give each service in the application a distinct, stable `service.name`. Supply the token as the `bk.data.token` resource attribute through your deployment environment. Keep the token out of source code, logs, and screenshots.

![Filter application services and compare call volume, errors and response time](../../assets/monitor-312/apm.png)

## Run the sample

If your integration guide provides the `bkmonitor-ecosystem` samples, clone the repository linked in the guide. Run these commands from the repository root using Docker or a compatible container runtime.

Set `TOKEN`, `SERVICE_NAME`, and `OTLP_ENDPOINT` to the application token, service name, and OTLP **HTTP** endpoint. For a trace-only test, enable `ENABLE_TRACES` and leave the other signals off.

```bash
cd examples/cpp-examples/helloworld
docker build -t helloworld-cpp:local .
docker run --rm -e TOKEN -e SERVICE_NAME -e OTLP_ENDPOINT \
  -e ENABLE_TRACES=true -e ENABLE_METRICS=false \
  -e ENABLE_LOGS=false helloworld-cpp:local
```

The sample sends requests periodically. Note the time and service name for verification. If the sample repository is unavailable, instrument your own service and send a test request instead.

## Instrument an existing C++ service

### Build and initialize

- Follow the [OpenTelemetry C++ instrumentation guide](https://opentelemetry.io/docs/languages/cpp/instrumentation/) to configure headers and dependencies. Build the OTLP exporter for your transport and link the service with the SDK and exporter.
- At startup, create a resource with `service.name` and `bk.data.token`. Configure the exporter with the application endpoint, pass it to a span processor, and initialize the tracer provider with the processor and resource.
- Register the tracer provider before processing requests. On shutdown, finish in-flight requests, flush the provider, and shut it down.

### Record an operation

The following function takes an initialized tracer and a lookup function. A return value of `0` means the item is out of stock. An exception means the lookup failed.

```cpp
#include <opentelemetry/trace/tracer.h>

namespace trace = opentelemetry::trace;

int check_stock(trace::Tracer &tracer, int (*lookup)()) {
    auto span = tracer.StartSpan("inventory.lookup");
    auto scope = trace::Tracer::WithActiveSpan(span);
    span->SetAttribute("inventory.operation", "read");
    try {
        const int count = lookup();
        span->SetAttribute("inventory.available", count > 0);
        if (count == 0) {
            span->AddEvent("out_of_stock");
        }
        span->End();
        return count;
    } catch (...) {
        span->AddEvent("lookup_failed");
        span->SetStatus(trace::StatusCode::kError, "lookup failed");
        span->End();
        throw;
    }
}
```

Call the function within the request context. Check the duration of `inventory.lookup` and look for the `out_of_stock` event to distinguish an empty result from a technical failure. The error path marks the span and rethrows the exception so the caller retains its normal error handling.

## Verify the data

1. Open [trace search](../data-visualization/explore_traces.md) in the same business and application. Select the request time range. In the Span view, filter by service name and check the operation name and duration.
2. Open a Trace ID and inspect the call hierarchy, attributes, events, and status. Service topology depends on aggregated data, so start with an individual trace.
3. If no trace appears, check that the request ran and the spans ended. Verify sampling, protocol, endpoint, and application token. Allow short-lived processes to flush pending data before exit.

![Span list, trends and filters for a request with six operations](../../assets/monitor-312/span.png)

For other signals, enable the corresponding integrations and configure each exporter. Turn on `ENABLE_METRICS` or `ENABLE_LOGS` in the sample. Check counters and histograms in [metric search](../data-visualization/explore_metrics.md), and check the time range and service in [log search](../data-visualization/explore_logs.md). Verify each signal separately.
