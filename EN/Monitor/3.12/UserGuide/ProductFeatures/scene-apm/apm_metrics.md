# APM Metrics Reference

## Apdex

The Application Performance Index (Apdex) converts response times into a satisfaction score from 0 to 1. Choose a target response time T, then classify each request by its response time.

| Category | Response time | Example with T = 1 second |
| --- | --- | --- |
| Satisfied | Up to and including T | 1 second or less |
| Tolerating | Greater than T and at most 4T | More than 1 second and at most 4 seconds |
| Frustrated | Greater than 4T | More than 4 seconds |

<!-- FIGURE-PENDING EN-0394 -->

## Requests, errors, and latency

- **Call count** measures calls in the selected interval. The caller initiates a request and the callee receives it. Check the direction before comparing services.
- **Error count** measures errors in the selected scope and time range. Errors may originate in a service, host, HTTP request, or network. EPM means errors per minute.
- **Error rate** is the number of failed requests divided by the total number of requests. Use the same time range and filters for both counts.
- **Response time** measures the elapsed time from sending a request to receiving the response. To inspect one operation, check its span start and end times.

## Service metrics derived from traces

After selecting an application and service, decide whether you need measurements for each minute or cumulative totals. Durations below are in nanoseconds (ns). Check the chart axis in case it displays a different unit.

| Metric | Type or interval | Measurement |
| --- | --- | --- |
| `bk_apm_count` | Gauge, per minute | Requests in that minute. |
| `bk_apm_total` | Counter, cumulative | Requests received since the receiver started. Resets when the receiver restarts. |
| `bk_apm_duration_max` | Per minute | Longest individual span duration in that minute. |
| `bk_apm_duration_min` | Per minute | Shortest individual span duration in that minute. |
| `bk_apm_duration_sum` | Counter, cumulative | Total request duration since the receiver started. Resets when the receiver restarts. |
| `bk_apm_duration_delta` | Per minute | Increase in cumulative request duration during that minute. |
| `bk_apm_duration_bucket` | Histogram | Distribution of requests by duration bucket. Check the metric selector for bucket data in your application. |
| `bk_apm_duration` | Deprecated | Raw duration of one span. Use [trace search](../data-visualization/explore_traces.md) to inspect individual operations. |

To see how total duration changes with traffic, compare `bk_apm_count` and `bk_apm_duration_delta` with the same filters. To find the slowest operation in a minute, start with `bk_apm_duration_max` and search for spans in that interval. Parent and child spans can overlap, so adding their durations can overstate the end-to-end latency of a trace.

### Common dimensions

| Group or filter by | Dimensions |
| --- | --- |
| Service instance, name, and version | `resource.bk.instance.id`, `resource.service.name`, `resource.service.version` |
| Operation, span kind, and status | `span_name`, `kind`, `status.code` |
| SDK name, version, and language | `resource.telemetry.sdk.name`, `resource.telemetry.sdk.version`, `resource.telemetry.sdk.language` |
| Peer service and Apdex category | `attributes.peer.service`, `attributes.apdex_type` |

Before grouping results, check that the service reports the fields you need and that they are available in the metric selector.

## Review existing golden metric queries

Existing dashboards and alert rules may use the following metrics. Check the metric name, dimensions, and aggregation method in the application before editing a query. Similarly named metrics can differ in their reporting interval or how they accumulate values.

| Metric in an existing query | Aggregation or condition |
| --- | --- |
| `bk_apm_max_duration`, `bk_apm_sum_duration` | Maximum duration and sum of durations, respectively. |
| `bk_apm_error_count` | Count records where `kind == 2` and `status.code == 2`. |
| `bk_apm_satisfied_count`, `bk_apm_tolerating_count`, `bk_apm_frustrated_count` | Count records with `apdex_type` set to `satisfied`, `tolerating`, or `frustrated`, respectively. |
| `bk_apm_call_count` | Count inbound calls with `kind` equal to 2 or 4. |
| `bk_apm_request_count` | Count outbound calls with `kind` equal to 3 or 5. |

Existing filters may use `span_name`, `service_name`, `kind`, `resource.bk.instance.id`, `attributes.peer.service`, `bk_app_name`, and `bk_biz_id`. Verify each field to preserve the scope of the original query.
