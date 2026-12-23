# Product Overview

BlueKing Monitor helps developers and operators identify affected applications, services, and hosts. Start with an alert, a time range, or a single request. Built on BlueKing PaaS, the platform supports data collection, search, visualization, alerting, and response across integration, delivery, and production operations.

## Choose a data source

Check the business, target, and time range first. Choose a starting point from the table, then use the same scope when comparing data from different sources.

| Data | Question | Where to start |
| --- | --- | --- |
| Metrics | When did latency rise, and by how much? | Explore → [Metrics](../ProductFeatures/data-visualization/explore_metrics.md) |
| Logs | Which errors did the application record during that interval? | Explore → [Logs](../ProductFeatures/data-visualization/explore_logs.md) |
| Traces | Which service or operation took the most time in a request? | Explore → [Traces](../ProductFeatures/data-visualization/explore_traces.md) |
| Events | What happened, and which target was affected? | Explore → [Events](../ProductFeatures/data-visualization/explore_events.md) |
| Profiles | Which functions or call stacks consumed the most resources? | Explore → [Profiling](../ProductFeatures/data-visualization/explore_profiling.md) |
| Alerts | Which conditions triggered, and which alerts remain active? | [Alarms](../ProductFeatures/alarm-analysis/alerts.md) |

For example, search the logs for the original error message. If log keyword events are configured, check **Events** for matching records. Open **Alarms** to see whether the records triggered an alert rule and whether the alert has recovered. The number of events and alerts can differ.

<!-- FIGURE-PENDING EN-0051 -->

![Home, Dashboards, Explore, Alarms, Observations, Management and Integrations](../assets/monitor-312/nav.png)

## Investigate and respond

1. Search [Home](../ProductFeatures/data-visualization/home.md) for a host IP address, trace ID, or alert ID. Alternatively, use a [dashboard](../ProductFeatures/data-visualization/dashboard.md) to locate the affected interval.
2. Review resources and dependencies in [host monitoring](../ProductFeatures/scene-host/host_monitor.md), [Kubernetes monitoring](../ProductFeatures/scene-k8s/k8s_monitor_overview.md), or [APM](../ProductFeatures/scene-apm/apm_monitor_overview.md).
3. For conditions that require ongoing attention, [create an alert rule](../ProductFeatures/alarm-configurations/rules.md) and configure notifications and on-call rotations. After a rule triggers, check the [action history](../ProductFeatures/alarm-analysis/alert_recording.md) for notification and response results.

<!-- FIGURE-PENDING EN-0052 -->

## How BlueKing products work together

- **Resources and collection.** CMDB manages businesses, hosts, processes, and service instances. Node Management manages Agents and collection plugins. BlueKing Container Service (BCS) manages clusters and components.
- **Data and analysis.** The log platform collects and searches logs. The computing platform provides result tables for monitoring and supports integration with the intelligent monitoring platform.
- **Alert handling.** Automated remediation can invoke the Job Platform (JOB), Standard Operations, and IT Service Management (ITSM) through configured actions.

For your first integration, see [Getting Started](../QuickStart/README.md).
