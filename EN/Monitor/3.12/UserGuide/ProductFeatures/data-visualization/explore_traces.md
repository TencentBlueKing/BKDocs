# Find a slow request with Tracing Search

Open **Explore → Traces** and select the business, application and time range. Use **Span List** to find an operation, then open the trace to see what happened before, during and after it. To start from an application or service, see [Getting started with APM](../scene-apm/apm_monitor_overview.md).

In the example below, one request spans two services and four levels. Four of its six spans each last about 150 ms. Yet the whole request takes just **151.24 ms**. The waterfall explains why.

## Choose a starting point

![Switch between Trace List and Span List](../../assets/monitor-312/search.png)

| Question | View | What to check |
| --- | --- | --- |
| Which request was slow? | Trace List | Each row represents a trace. Check the root operation, entry service, response code, duration, span count and number of services. |
| Which operation was slow? | Span List | Each row represents an operation. Check its interface, start and end times, duration, status, type and service. Several rows can share a trace ID. |

### Find an operation

1. Review **Request Number**, **Errors** and **Cost**. Use P95 and P99 to find a period of high latency. Open the individual records to see which requests were slow.
2. Use **Set Filter** to narrow the search by duration, service name or interface name. Check the units before entering a duration range. Look for additional fields under **Dimension analysis**.
3. Select **Trace Root Spans** to see where requests started, **Service Entry Spans** to see where services received requests or consumed messages, or **Error** to see spans marked as failed.
4. Select a span ID to examine one operation or a trace ID to see its upstream and downstream calls. After changing views, verify the application, time range and active filters.

![Span list, trends and filters for a request with six operations](../../assets/monitor-312/span.png)

The first six rows belong to one request. Compare the complete trace IDs in your own results. The images mask part of each identifier.

### Verify a trace by ID

If you already have an ID, enter it in the search bar. In **Trace List**, enter the trace ID from the preceding step and press Enter. The example returns one trace with six spans, two services and an entry service response code of 200. A successful entry response alone cannot establish whether every downstream operation succeeded.

![One matching trace ID and its start time](../../assets/monitor-312/trace.png)

The chart describes traffic during the selected period. Check the start time and duration of the individual result to verify that you opened the intended request.

## Locate the delay in the waterfall

Open the trace and choose **Waterfall**. The summary shows the start time, total duration, span duration range, service count, depth and span count. Here the shortest span took 177 μs and the longest took about 151.24 ms.

![Overlapping spans on a shared timeline](../../assets/monitor-312/waterfall.png)

Indentation shows parent and child spans. The bars share a time axis. The 151.24 ms root includes a 151.03 ms call. Inside that branch, an HTTP POST takes 150.92 ms and the receiving service spends 150.52 ms handling it. Adding the bars would count the same waiting time repeatedly.

Start by investigating the receiving service. The other two spans took only 183 μs and 177 μs. The waterfall alone cannot tell you whether the receiver was computing, waiting in a queue or blocked on another resource.

### Follow a request across applications

Check that trace context reached the next service, the relevant applications reported data and you have access to those applications. Collapse repeated calls to focus on the branch of interest. Check the source and attributes before drawing conclusions from inferred nodes.

### Inspect a span

Select the HTTP POST span and open **Basic Information**. Check the application, service, start time, type and parent trace. Inspect **Attributes**, **Resource** and any recorded events. In this example, `http.status_code` is 200 and `span.status_code` is 0 (UNSET). The first value describes the HTTP response. The second means the instrumentation did not explicitly set the span status.

![HTTP status 200 and span status UNSET](../../assets/monitor-312/detail.png)

### Break down a synchronous call

When the caller and receiver spans can be paired, open **Phase time (sync)**. Follow the four timestamps from the caller sending the request to the receiver accepting it, sending the response and the caller receiving it.

![Synchronous call timing from the caller to the receiver and back](../../assets/monitor-312/split.png)

The first interval is 186 μs. Processing takes 150.52 ms, and the last interval is 215 μs. Converting all three to milliseconds gives 0.186 + 150.52 + 0.215 ≈ **150.92 ms**. Most of the elapsed time falls between receipt of the request and dispatch of the response. Clock differences and instrumentation placement can affect the intervals measured across machines.

## Investigate a slow response with LLM Observation

Suppose one turn in a conversation took much longer than the others. Expand the session in the [APM service's LLM sessions tab](../scene-apm/apm_monitor_overview.md). Compare duration, token usage, and status across turns. Open the trace ID for the slow turn. **LLM Observation** appears only when the business has access, the service is recognized, and the query returns LLM trace data.

1. In the **Agent execution line**, compare duration and total tokens. If the trace has a session ID, select **View complete timeline of the same session** to compare the steps with the previous turn.
2. Filter for errors, then examine agent, model, or tool calls separately. You can also search by name, model, or span ID. If a tool call took longer while model token usage stayed close to the previous turn, inspect that tool first.
3. Select a row to open the span. The span's **LLM Observation** tab appears when the platform recognizes the operation and returns LLM details. For agents and models, review the inputs and outputs that were reported. For model calls, check time to first token and input and output token counts. For tool calls, review the tool details.

The trace total counts tokens from model spans only. Adding the agent totals again would double-count usage. When usage details are missing, check the instrumentation and the fields it sends. Remove sensitive content from prompts, user messages, tool arguments, and results before sharing your findings.

## Check the finding in other views

### Component and Span List

Choose **Component** to see where calls branch and cross service boundaries. Several nodes can represent operations in one service. Follow the HTTP POST edge to the downstream node and return to the waterfall to compare durations.

![Component view of six related operations in two services](../../assets/monitor-312/topology.png)

Use **Span List** to check the operation, start time and duration for each of the six spans.

![Start times and durations for all six spans](../../assets/monitor-312/list.png)

### Table

Group by **Interface** and **Service**. Compare maximum, minimum and total time, CP95 and quantity. The time columns use microseconds. The HTTP POST row totals 150,920 μs, or 150.92 ms. One occurrence cannot establish the distribution for other requests. **Span search** opens the corresponding operations.

![Duration and count by interface and service, in microseconds](../../assets/monitor-312/statistic.png)

Clear **Interface** to group by **Service** alone. One service has five spans totaling 453,542 μs, or 453.542 ms. The other has one span. Group totals add the durations of all operations, including overlapping ones. Use the trace duration to estimate how long the caller waited.

![Total duration by service for five spans and one span](../../assets/monitor-312/aggregate.png)

### Sequence

Read the diagram from top to bottom. Follow the outgoing request and return arrows between services. The `par` region identifies parallel branches. Check their overlap on the waterfall timeline.

![Parallel calls and a cross-service request in the sequence diagram](../../assets/monitor-312/steps.png)

### Flame

Look for a wide branch spanning several levels. The POST and its child each occupy nearly the full width. Their percentages overlap. Use the phase breakdown to decide which side to investigate first.

![A long branch spanning multiple levels of the flame graph](../../assets/monitor-312/dist.png)

### Compare traces

Choose a complete trace as a reference. In the component or flame view, use the comparison control when available to identify missing operations or changes in latency after tuning. Compare requests for the same operation under similar conditions.

## Follow related data from a span

Check the object and time range on the selected span before switching tabs. Availability depends on the data reported, correlation settings and permissions.

| Tab | Use it to check | If no result appears |
| --- | --- | --- |
| Log | Errors, retries and request context | Check the associated log source, query and time range. An empty result does not rule out an error. |
| Host | Load, CPU, memory, disk and network activity | Verify the instance, host, time axis and aggregation method and interval. |
| Container | Pod resource usage during the call | Verify the cluster and container attributes and the service configuration. |
| Performance analysis | Function costs and hot call stacks | Check that [profiling](./explore_profiling.md) is enabled and data exists for the interval. |

![Related host selection and aggregation controls](../../assets/monitor-312/service.png)

![Five-minute load average on the associated host](../../assets/monitor-312/host-load.png)

The host chart aggregates data over minutes. This request lasted about 151 ms. A change in the same minute alone cannot establish that the host caused the delay.

## Troubleshooting

- **No matching records.** Check the business, application, time zone, time range and ID type. Remove unnecessary duration, service, interface and error filters one at a time.
- **Missing operations.** Verify that each service is instrumented, passes the same trace ID downstream, and exports the spans it records. Check the sampling type, ratio, and any mandatory retention rules in [Application Configuration](../scene-apm/apm_monitor_overview.md). Tail sampling requires support from both the computing platform and the application. See [Troubleshooting trace ingestion](../integrations-traces/otel_sdk_faq.md).
- **Missing related data.** Check access, source configuration and instance matching separately. Distinguish insufficient access from a query that returned no records.
