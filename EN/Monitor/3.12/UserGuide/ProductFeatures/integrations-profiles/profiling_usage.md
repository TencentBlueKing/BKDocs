# Send and explore profiling data

To investigate resource usage over time, send profiles continuously from an SDK and query the application service. If you already have a local profile, open file analysis directly.

## Enable profiling for an APM application

- For a new application, enable profiling when you [create the APM application](../scene-apm/apm_monitor_overview.md).
- For an existing application, enable profiling in the application settings. Obtain the profiling endpoint and token from the integration guide and check that the service can reach the endpoint.

## Send continuous profiles with an SDK

Initialize the Pyroscope SDK using the [Go](./go.md) or [Java](./java.md) guide. Send requests to the service before you look for profile data.

1. Open the application service view in [Profiling search](../data-visualization/explore_profiling.md). Select the business, application, service, and time range that cover the requests.
2. Choose an available profile type and filter by labels. Inspect the function list and follow the call stacks in the flame graph. If comparison mode is available, compare two time ranges for the same service.
3. If there are no results, clear extra filters and verify the time range and service name. If the application or service is missing, check the integration settings and delivery status, then refresh the list.

![Allocation count over time for an application service](../../assets/monitor-312/profileservice.png)

## Analyze local files

Open file analysis in Profiling search and select `pprof` or `perf_script` files. The upload form supports multiple files and shows a 50 MB limit per file. For Linux perf, follow the [perf guide](./perf.md) to convert the binary recording to text with `perf script`.

![Upload multiple pprof or perf_script files up to 50 MB each](../../assets/monitor-312/profilefile.png)

The platform parses uploaded files asynchronously. Select a parsed file and inspect the function list or flame graph for an available profile type. If the upload or analysis fails, check the format, file size, and message on the page.

## Correlate profiles with services and spans

### Match the service

Set the Pyroscope `ApplicationName` to the OpenTelemetry `service.name` resource attribute. Both configurations below identify the same service.

```go
cfg := pyroscope.Config{ApplicationName: "inventory"}
res := resource.NewSchemaless(attribute.String("service.name", "inventory"))
```

To keep a separate application name, specify the service in `Tags`. The explicit service label takes precedence over `ApplicationName`. Choose one of `serviceName`, `service_name`, `SERVICE_NAME`, `service`, or `SERVICE`.

```go
cfg := pyroscope.Config{
    ApplicationName: "store",
    Tags: map[string]string{"serviceName": "inventory"},
}
```

### Inspect one call

To investigate one request, configure the SDK to include the corresponding `span_id` in profile samples. Select a span from the available trace data in the profiling results. You can also open span details in [trace search](../data-visualization/explore_traces.md) and view the Profile tab when matching data is available.

If you can only find service-level data, check the service names, sampling interval, and `span_id`. Matching service names let you compare a service across views. Correlating an individual call also requires a matching sample.
