# Getting Started with APM

## What APM shows

Application performance monitoring (APM) shows which services a request crosses and how long each operation takes. Use it to investigate slow requests, track errors, and check the impact of a release.

![Search for an application or create one from the application list](../../assets/monitor-312/figures/application-search.png)

### Investigate a known issue

| Starting point | What to do |
| --- | --- |
| Time range and service | Select the affected interval in the service. Filter for errors or slow requests and follow the trace upstream and downstream. |
| Trace ID | Search for the full ID. For missing or incomplete traces, check reporting and sampling. Before reproducing the issue, check whether you can mark selected requests or users for sampling or analyze an unsampled interval. |
| Instance | Compare it with other instances of the same service to determine whether the issue affects only one instance. |
| Service | Find the affected interval in the service overview. Inspect the relevant endpoints, instances, and dependencies. |

### Review service health and configure alerts

- Check the call topology, golden metrics, and top-ranked services for slow calls. Where relevant, inspect SQL queries, hot keys, and the response sizes of large keys.
- Compare request volume, errors, and latency before and after a release. Use custom reports, error log counts, log clustering, and log analysis to verify the scope of a change.
- Configure alerts for applications, services, endpoints, instances, error logs, or custom dimensions. See [APM alert rules](./apm_default_rules.md).

## Key concepts

| Term | Meaning |
| --- | --- |
| Business | The basic unit of resource management in CMDB. A business can contain multiple applications. |
| Application | A group of services that deliver a complete function. Each application has its own trace data. Select an application before reviewing statistics or searching traces. |
| Service | A module that performs a specific function. Multiple processes running the same program typically represent instances of the same service. |
| Resource | An operation that handles one request, such as an HTTP request, database query, or middleware operation. |
| Error | Set `span.status_code` consistently to support error reporting. Log output depends on instrumentation settings. The presence or absence of logs alone cannot establish the span status. |
| Trace | A record of a request across a distributed system. Spans sharing a trace ID form a directed acyclic graph. |
| Span | A named operation with a start and end time. The root span represents end-to-end latency. Child spans represent individual steps. |

OpenTelemetry combines OpenTracing and OpenCensus and provides common APIs and libraries for collecting and exporting telemetry. BlueKing APM accepts data from OpenTelemetry SDKs.

## Create an application and connect a service

1. Open **Observations → User Experience → APM** and check the business. Select **New Application** on the welcome page or click **+** beside the existing application list.
2. Enter **App Name** and **App Alias**. Both fields are required and accept 1–50 characters without emoji. The name must be unique in the space and can contain only lowercase letters, digits, underscores, and hyphens, for example `order-api`. You can change the display alias later. The platform assigns an application ID when it creates the application.
3. Check **Report type**. Metrics, logs, and traces are enabled by default and can share the application's reporting token. Performance analysis is off by default. To send continuous profiles, enable it and [configure profiling](../integrations-profiles/profiling_usage.md).

![Review the app name, alias, and four reporting options, then select Save](../../assets/monitor-312/figures/application-report-types.png)

4. Select **Save**. The **New Service** panel opens automatically and shows the reporting token and endpoint. Select **Quick Start**, verify the application, enter a service name, and select the language and reporting endpoint.
5. Run the sample in the panel or configure your SDK with the application's reporting endpoint and token. See the [Go SDK example](../integrations-traces/otel_sdk_golang.md). Send a request and [verify the trace](../integrations-traces/otel_sdk_faq.md) in the target application using the service name and request time.

## Open a service from the application list

1. Verify the business and time range. Search the application list by name or ID and select the application.
2. Filter by service category or search for a service name. Compare call count, error rate, and average response time to identify the service to inspect.
3. Click the service name, check the application and service at the top of the page, and open the overview.

![Filter application services and compare call volume, errors and response time](../../assets/monitor-312/apm.png)

Expand the time range from the last hour to the last 24 hours. Look for changes in request and error counts, then compare average latency, P95, and P99 over the same interval. A sharp rise in P99 with a stable average is a reason to inspect the slowest requests in that interval.

On the **Summary** tab, compare **Request Number**, **Errors** and **Cost** over the same interval.

![Request volume, errors and latency for one service](../../assets/monitor-312/apmservice.png)

Charts can take several minutes to populate after a service first reports data. If a chart is empty, verify that the service sent the metric during the selected interval and check the application, service, and time range.

### Inspect topology and traces

- **Application scope.** Open the application's call topology to review dependencies across services. Use the application settings to check the integration.
- **Service scope.** Open the topology in the service details to focus on the selected service and its upstream and downstream dependencies.
- **One request.** Open the traces view for the application or service. If you already know the service, start from its details and check the filters. Open the trace ID and inspect the spans in the waterfall. See [Trace search](../data-visualization/explore_traces.md).

![Waterfall of one trace showing nested spans on a shared timeline](../../assets/monitor-312/waterfall.png)

![Service topology with call direction and request count](../../assets/monitor-312/figures/service-topology.png)

## Inspect model calls and sessions

In your APM application, open the service that reports large language model (LLM) activity. The LLM overview and sessions tabs appear only when your business has access to LLM observation and the platform recognizes the service as a supported LLM service.

1. In the LLM overview, select the affected interval. Compare the number of questions and model calls with input, output, cached, and total tokens. One question can trigger several model calls. If token usage rises, check whether there were more questions or more calls per question.
2. In the LLM sessions tab, search by session ID, trace ID, user ID, or message keyword. Expand a session in the session view to compare duration, token usage, and status across turns. Switch to the trace view to list individual requests.
3. Select a trace ID to open [trace details](../data-visualization/explore_traces.md). Under **LLM Observation**, follow the agent's execution to inspect model and tool calls.

**If the tabs are missing**, check that you have opened an individual service. Ask an administrator to verify business access and service recognition. The `LLM_BIZ_LIST` setting is empty by default. An entry for your business ID enables the feature for your business. An entry of `0` enables it for all businesses. If the tabs are visible but the list is empty, check the application, service, time range, and filters. Confirm that the service reported model calls during that interval.

## Check trace sampling

If a trace is incomplete, first check that each service's SDK recorded and exported spans for the request and passed the trace context downstream. Then open **Application Configuration → Basic Configuration → Sampling Configuration** and check which settings applied at the time. The platform can process only the spans it receives.

| Sampling type | What to check |
| --- | --- |
| Random | Check the sampling ratio. The platform uses the trace ID and the ratio to sample traces outside the set it must retain. |
| No sampling | This stage retains all incoming traces. Verify that the SDK exported the spans successfully. |
| Tail Sampling | Check the duration and attributes of the trace against the rules for mandatory retention, then check the sampling ratio for the remaining traces. This option requires a connected computing platform, a configured tail sampling project, and an application that offers the option. |

Record the settings and request time before changing anything. The current settings may differ from those in effect during the request. A rule change cannot bring back spans that were never retained.
