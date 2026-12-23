# Navigating the Web Console

Choose a section in the top navigation and check the current business. Most pages show a business selector at the upper left. On the alarms page, check the business in the filter bar and verify the time range.

![Home, Dashboards, Explore, Alarms, Observations, Management and Integrations](../assets/monitor-312/nav.png)

## Home

Use [Home](../ProductFeatures/data-visualization/home.md) to search by host IP address, trace ID, container cluster, alert ID, or rule name. Recent items, shortcuts, and recent alerts help you resume an investigation.

## Dashboards

Find a [dashboard](../ProductFeatures/data-visualization/dashboard.md) by name or folder. Open a panel and adjust the time range. To receive regular reports, configure an [email subscription](../ProductFeatures/data-visualization/report_email.md).

## Explore

| Starting point | Open | First step |
| --- | --- | --- |
| Metric name, host IP address, or PromQL | [Metrics](../ProductFeatures/data-visualization/explore_metrics.md) | Select a metric or switch to PromQL, then set the time range, targets, and filters. |
| Log keyword or error message | [Logs](../ProductFeatures/data-visualization/explore_logs.md) | Select the index set and time range, then search the original text. |
| Event name, data ID, or log keyword event | [Events](../ProductFeatures/data-visualization/explore_events.md) | Select the source and data ID, then filter by dimension. |
| Trace ID, span ID, service, or endpoint | [Traces](../ProductFeatures/data-visualization/explore_traces.md) | Select the application. Use the trace view for a request or the span view for an operation. |
| Application performance data or an existing profile file | [Profiling](../ProductFeatures/data-visualization/explore_profiling.md) | Choose a service or file analysis and verify the data scope. |

## Alarms

Open the [Alarm](../ProductFeatures/alarm-analysis/alerts.md) tab to find active alerts, inspect their details, and acknowledge or silence them as appropriate. On the **Incident** tab, check whether incident analysis is enabled in the current space. Use **Issues** to follow up on outstanding problems. Open [Handling Records](../ProductFeatures/alarm-analysis/alert_recording.md) to check notification delivery and action results.

## Observations

- [Synthetics](../ProductFeatures/scene-synthetic/synthetic_monitor.md) sends requests from selected nodes to check service availability.
- [APM](../ProductFeatures/scene-apm/apm_monitor_overview.md) shows service dependencies, request volume, errors, and latency within an application.
- [Kubernetes monitoring](../ProductFeatures/scene-k8s/k8s_monitor_overview.md) shows the status of clusters, workloads, and pods.
- [Host monitoring](../ProductFeatures/scene-host/host_monitor.md) shows host resources, processes, and ports. For a CPU spike, locate the interval in system metrics, then check **Alarms** for the same host and time range.

## Management

| Task | Menu |
| --- | --- |
| Select a metric or event, detection algorithm, targets, and trigger conditions | [Alert Rules](../ProductFeatures/alarm-configurations/rules.md) |
| Route and escalate alerts by dimension | [Alarm Routing](../ProductFeatures/alarm-configurations/alarm_routing.md) |
| Manage recipients, notification channels, and on-call schedules | [Alarm Team and Rotation](../ProductFeatures/alarm-configurations/alarm_group.md) |
| Pause notifications by scope, rule, or event | [Silences](../ProductFeatures/alarm-handling/block.md) |
| Invoke jobs, workflows, IT service requests, or HTTP callbacks | [Alarm Solutions](../ProductFeatures/alarm-handling/what_fta.md) |

## Integrations

- Choose a built-in or custom [metric plugin](../ProductFeatures/integrations-metric-plugins/plugins.md). Check the supported operating systems, plugin scope, and local or remote collection options.
- Create [collection tasks](../ProductFeatures/integrations-metrics/collect_tasks.md) for dynamic or static targets and review data collection.
- Report [custom metrics](../ProductFeatures/integrations-metrics/custom_sdk_push.md) or [custom events](../ProductFeatures/integrations-events/custom_events_http.md). To receive alerts from another system, configure an [alert source](../ProductFeatures/integrations-alerts/custom_alerts_source.md).
- Reuse common queries with query templates or [import and export](../Appendix/import_export.md) configurations in bulk.

## Platform settings

In the system tenant (`system`), authorized administrators can manage retention, watermarks, and message queues in [Global settings](../Appendix/admin_config.md) and check platform health in [Self-monitoring](../Appendix/self_monitor.md). The settings menu hides both entries in other tenants. To schedule when a rule applies, see [Calendar service](../ProductFeatures/alarm-configurations/calendar_rules.md).
