# Why is my OpenTelemetry trace missing?

Record the business, application, service name, request time, and time zone. Use the trace ID, if available, to follow the same request. Keep the application reporting token private throughout the investigation.

## Did the request produce spans?

Check that the SDK was initialized, the target code ran, and the spans ended. If the sample uses `stdout`, printed spans confirm local instrumentation only. To find the trace in APM, switch to an OTLP exporter, configure the endpoint and application token, and send another request. The [Go example](./otel_sdk_golang.md) shows both runs.

## Test delivery with the application sample

Check that trace reporting is enabled in the [target APM application](../scene-apm/apm_monitor_overview.md). Open **New Service → Quick Start**, enter the service name, select Python, and choose an endpoint reachable from the service environment.

To verify a specific trace ID, run the [single-request Python example](./otel_sdk_python.md). It prints the ID for that request. To generate requests continuously, use the container sample from the setup guide.

1. Get the `bkmonitor-ecosystem` repository from the location shown in **Quick Start**. Start in the repository root. The following commands require Docker.
2. Set `TOKEN`, `SERVICE_NAME`, and `OTLP_ENDPOINT` in a controlled local environment. Use the application's reporting token, the service name you entered, and the OTLP **HTTP** endpoint from the guide. Keep commands containing tokens out of shared terminals and support tickets.
3. Run the following commands to enable only trace reporting. The container generates requests periodically. Press Ctrl+C to stop it after verification.

```bash
cd examples/python-examples/helloworld
docker build -t helloworld-python:local .
docker run --rm -e TOKEN -e SERVICE_NAME -e OTLP_ENDPOINT \
  -e ENABLE_TRACES=true -e ENABLE_METRICS=false \
  -e ENABLE_LOGS=false -e ENABLE_PROFILING=false \
  helloworld-python:local
```

## Locate the gap in delivery

| Checkpoint | What to verify | Next step |
| --- | --- | --- |
| SDK export | Look for timeouts, authentication errors, or protocol errors. | Verify `service.name`, `bk.data.token`, the HTTP or gRPC endpoint, and the port. Flush spans before a short-lived process exits. |
| Collector receipt | Check receipt records using the request time, service name, and trace ID if available. Ask an administrator if you lack access. | If receipt is unconfirmed, check connectivity, the endpoint, and token configuration. If the collector received the spans but the trace is missing, check sampling and storage. |
| Search in the target application | Open [Explore → Traces](../data-visualization/explore_traces.md). Select the business, application, and request interval, then search by trace ID. | If you have no ID, filter **Span List** by service and time. Open a result and check the operations and parent-child relationships. |

**If only some spans are missing**, verify that trace context passed between services. Check SDK sampling and export for each service. Then open **Application Configuration → Basic Configuration → Sampling Configuration** to check the random sampling ratio or the rules for mandatory retention under tail sampling. **No sampling** retains all incoming traces at this stage. Tail sampling requires a connected computing platform and a configured tail sampling project. See [APM sampling](../scene-apm/apm_monitor_overview.md).

## Verify the search results

Find the request in the trace view and open its trace ID. In the waterfall, expand the root span and check that the expected operations appear under it. Service names, call depth, and span counts vary by sample.

![Select the matching trace ID in the trace view](../../assets/monitor-312/trace.png)

<!-- FIGURE-PENDING EN-0390 -->

Switch to the span view to check the list of operations. Use your own trace ID and request time to verify the results.

![Span list, trends and filters for a request with six operations](../../assets/monitor-312/span.png)
