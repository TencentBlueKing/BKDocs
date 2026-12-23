# Instrument a Java service with OpenTelemetry

The Java agent automatically instruments supported frameworks. Use the OpenTelemetry API to add spans for business operations that need more detail.

## Prepare the application and service

1. In the target business, [create or select an APM application](../scene-apm/apm_monitor_overview.md) and check that it accepts traces.
2. Get the application token (SecureKey) and OTLP endpoint from the integration guide. Choose the HTTP or gRPC endpoint that matches the exporter.
3. Give each service in the application a distinct, stable `service.name`. Supply the token as the `bk.data.token` resource attribute through your deployment environment. Keep the token out of source code, logs, and screenshots.

![Filter application services and compare call volume, errors and response time](../../assets/monitor-312/apm.png)

## Run the sample

If your integration guide provides the `bkmonitor-ecosystem` samples, clone the repository linked in the guide. Run these commands from the repository root using Docker or a compatible container runtime.

Set `TOKEN`, `SERVICE_NAME`, and `OTLP_ENDPOINT` to the application token, service name, and OTLP **HTTP** endpoint. For a trace-only test, enable `ENABLE_TRACES` and leave the other signals off.

```bash
cd examples/java-examples/helloworld
docker build -t helloworld-java:local .
docker run --rm -e TOKEN -e SERVICE_NAME -e OTLP_ENDPOINT \
  -e ENABLE_TRACES=true -e ENABLE_METRICS=false \
  -e ENABLE_LOGS=false -e ENABLE_PROFILING=false helloworld-java:local
```

The sample sends requests periodically. Note the time and service name for verification. If the sample repository is unavailable, instrument your own service and send a test request instead.

## Start a service with the Java agent

Download a compatible `opentelemetry-javaagent.jar` from the [Java agent releases](https://github.com/open-telemetry/opentelemetry-java-instrumentation/releases). The original integration uses JDK 8 or later. The HTTP client example below requires JDK 11 or later.

Set `AGENT_PATH` and `APP_JAR` to the paths of the agent and application JARs. This example reuses the environment variables above to export traces over HTTP.

```bash
export OTEL_SERVICE_NAME="$SERVICE_NAME"
export OTEL_RESOURCE_ATTRIBUTES="bk.data.token=$TOKEN"
export OTEL_EXPORTER_OTLP_ENDPOINT="$OTLP_ENDPOINT"
export OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf
export OTEL_TRACES_EXPORTER=otlp
export OTEL_METRICS_EXPORTER=none
export OTEL_LOGS_EXPORTER=none
java -javaagent:"$AGENT_PATH" -jar "$APP_JAR"
```

For gRPC, set `OTEL_EXPORTER_OTLP_PROTOCOL` to `grpc` and switch to the application's gRPC URL. If `OTEL_RESOURCE_ATTRIBUTES` is already set, merge `bk.data.token` into the existing attributes. The [agent configuration guide](https://opentelemetry.io/docs/zero-code/java/agent/configuration/) also describes JVM system properties, configuration files, and SPI configuration. Avoid conflicting settings.

## Trace a Java HTTP Client request

Add a version of `io.opentelemetry:opentelemetry-api` compatible with your agent. This method wraps an HTTP request in an `inventory.check` business span. It uses the tracer provided by the agent and leaves HTTP client spans to automatic instrumentation.

```java
import io.opentelemetry.api.GlobalOpenTelemetry;
import io.opentelemetry.api.trace.Span;
import io.opentelemetry.api.trace.StatusCode;
import io.opentelemetry.context.Scope;
import java.io.IOException;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

class Inventory {
    static int check(HttpClient client, HttpRequest request)
            throws IOException, InterruptedException {
        Span span = GlobalOpenTelemetry.getTracer("inventory")
                .spanBuilder("inventory.check").startSpan();
        try (Scope scope = span.makeCurrent()) {
            span.setAttribute("inventory.operation", "check");
            int code = client.send(request, HttpResponse.BodyHandlers.discarding())
                    .statusCode();
            span.setAttribute("inventory.response_code", (long) code);
            span.addEvent("response.received");
            if (code >= 500) {
                span.setStatus(StatusCode.ERROR, "upstream error");
            }
            return code;
        } catch (IOException | InterruptedException e) {
            span.recordException(e);
            span.setStatus(StatusCode.ERROR, "request failed");
            throw e;
        } finally {
            span.end();
        }
    }
}
```

Call `Inventory.check` and look up `inventory.check`. A response records the status code and an event. Exceptions are recorded separately from the span status. This example treats a 5xx response as a failed operation. Adapt the condition to your API contract.

## Verify the data

1. Open [trace search](../data-visualization/explore_traces.md) in the same business and application. Select the request time range. In the Span view, filter by service name and check the operation name and duration.
2. Open a Trace ID and inspect the call hierarchy, attributes, events, and status. Service topology depends on aggregated data, so start with an individual trace.
3. If no trace appears, check that the request ran and the spans ended. Verify sampling, protocol, endpoint, and application token. Allow short-lived processes to flush pending data before exit.

![Span list, trends and filters for a request with six operations](../../assets/monitor-312/span.png)

For other signals, enable the corresponding integrations and configure each exporter. Turn on `ENABLE_METRICS` or `ENABLE_LOGS` in the sample. Check counters and histograms in [metric search](../data-visualization/explore_metrics.md), and check the time range and service in [log search](../data-visualization/explore_logs.md). Verify each signal separately.

Check service relationships in the APM topology and service list. The original example allowed about ten minutes for aggregation. Timing varies by deployment.

## Tune instrumentation and troubleshoot

- Check framework versions and default settings in the [supported libraries list](https://github.com/open-telemetry/opentelemetry-java-instrumentation/blob/main/docs/supported-libraries.md). Use `-Dotel.instrumentation.<name>.enabled=false` to disable specific instrumentation.
- With a compatible annotations library, use `@WithSpan` to trace a method. Load an extension JAR with `-Dotel.javaagent.extensions=extension.jar`.
- Temporarily enable `-Dotel.javaagent.debug=true` to inspect startup and instrumentation. Remove sensitive data before sharing logs. In logging frameworks that support MDC, add `trace_id=%mdc{trace_id} span_id=%mdc{span_id} trace_flags=%mdc{trace_flags}` to the log pattern to correlate logs with traces.

### Historical benchmark

In the [agent 1.14.0 benchmark](https://github.com/open-telemetry/opentelemetry-java-instrumentation/tree/main/benchmark-overhead), startup time increased by about 9%, memory usage by 17%, garbage collection time by 8%, and loop time by 1.6%. Mean and P95 HTTP latency increased by about 0.5% and 1.5%, respectively. These figures apply to that version and workload. Measure the impact in your environment.
