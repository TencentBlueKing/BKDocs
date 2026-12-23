# Getting Started

## Choose a starting point

Select the business you want to monitor. If it is missing, check your account's access scope and [request permissions](./perm.md).

- **For existing data**, open **Explore**, [choose the relevant search](./menu.md), and check the target and time range.
- **For a new integration**, check the Agent and collector for host monitoring, or [connect your application to APM](../ProductFeatures/scene-apm/apm_monitor_overview.md) for service monitoring. For custom reporting, confirm the data source under **Integrations**.

For example, open **Explore → Metrics**, select **CPU Usage**, and choose a host and time range. Verify that the chart contains data from that host before setting up a dashboard or alert.

![CPU Usage query with average aggregation and a 60-second interval](../assets/monitor-312/metrics.png)

## Connect a data source

<!-- FIGURE-PENDING EN-0435 -->

1. **Prepare the targets.** Check hosts, service instances, and processes in CMDB. For Agent-based collection, verify that the Agent is deployed. See [Preparation](./prepare.md).
2. **Collect data.** Choose a [monitoring plugin](../ProductFeatures/integrations-metric-plugins/plugins.md) and [configure collection](../ProductFeatures/integrations-metrics/collect_tasks.md), or [report metrics from your application](../ProductFeatures/integrations-metrics/custom_sdk_push.md). You can also use [result tables from the computing platform](../ProductFeatures/alarm-configurations/bigdata_monitor.md).
3. **Verify the data.** Check the host or instance in the collection task's inspection view. Alternatively, [query the metric](../ProductFeatures/data-visualization/explore_metrics.md) to confirm that samples arrived during the expected interval.
4. **Configure dashboards and alerts.** Save recurring queries to a [dashboard](../ProductFeatures/data-visualization/dashboard.md). Choose an [alarm team](../ProductFeatures/alarm-configurations/alarm_group.md) and [create rules](../ProductFeatures/alarm-configurations/rules.md) for conditions that require attention.
5. **Respond to alerts.** Open [Alarms](../ProductFeatures/alarm-analysis/alerts.md), verify the target and status, and acknowledge or [silence](../ProductFeatures/alarm-handling/block.md) the alert as appropriate. Check the [action history](../ProductFeatures/alarm-analysis/alert_recording.md) for notification and response results.
6. **Reuse and manage settings.** [Import and export](../Appendix/import_export.md) configurations. Administrators can review [global settings](../Appendix/admin_config.md).

## Four stages of monitoring

### 1. Use built-in monitoring

- **Hosts and processes.** On hosts managed in CMDB with a running collector, review [system metrics](../ProductFeatures/scene-host/host_metrics.md), [system events](../ProductFeatures/scene-host/host_events.md), and [host comparisons](../ProductFeatures/scene-host/host_monitor.md). Register processes in CMDB and use [process monitoring](../ProductFeatures/scene-process/process_monitor_overview.md) to check processes and ports.
- **Plugins and alerts.** Start with [built-in plugins](../ProductFeatures/integrations-metric-plugins/builtin_plugins.md) and [default rules](../ProductFeatures/scene-host/builtin_host_rules.md). For custom conditions, select targets by IP address, service instance, cluster, or module and choose a [detection algorithm](../ProductFeatures/alarm-configurations/algorithms.md).
- **Charts and synthetic checks.** [Visualize](../ProductFeatures/data-visualization/data_view_intro.md) monitoring, log, and computing platform data. Use [Synthetics](../ProductFeatures/scene-synthetic/synthetic_monitor.md) to check website availability.
- **Logs.** Collect logs, extract fields, search for errors, and [configure alerts](../ProductFeatures/alarm-configurations/log_monitor.md) for keywords or log-derived metrics.

### 2. Extend collection and automate responses

Create a script, Exporter, JMX, or BK-Pull plugin. Where installing an Agent is impractical, check whether the plugin supports remote collection or [report application metrics over HTTP](../ProductFeatures/integrations-metrics/custom_metrics_http.md). Configure HTTP callbacks or [automated remediation](../ProductFeatures/alarm-handling/what_fta.md) for recurring issues.

### 3. Refine rules and share configurations

Define missing-data and recovery conditions, group notifications, and customize message templates. Review suppression rules for overlapping scopes, use host operations fields to control monitoring during releases or incidents, and exclude irrelevant process ports. Share plugins, collection tasks, and rules through bulk import and export.

### 4. Administer the platform and develop plugins

Develop plugins in Python or Go when existing plugins do not meet your needs. Administrators can manage disk exclusions, alert storm thresholds, and notification channels. Use [self-monitoring](../Appendix/self_monitor.md) to check platform health.

For a website walkthrough, see [Quick Start Examples](./best_practices.md).
