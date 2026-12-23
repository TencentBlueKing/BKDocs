# Quick Start Examples

This example uses a Typecho blog to show how to monitor hosts, processes, and application components. Logs, custom metrics, and synthetic checks help verify whether the website serves requests successfully. The host names below identify roles in the example. Select the corresponding business and hosts in your environment.

## Identify what to monitor

| Example host | Processes | Role |
| --- | --- | --- |
| web1 | `nginx`, `php-fpm` | Handles website requests |
| web2 | `nginx`, `php-fpm` | Shares website traffic with web1 |
| mysql-primary | `mysql`, `mysqld_safe` | Primary database |
| mysql-replica | `mysql`, `mysqld_safe` | Database replica |

Collect operating system and process metrics from all four hosts. Check Nginx, PHP-FPM, and MySQL separately. Collect access logs for search and alerting. Set up [synthetic monitoring](../ProductFeatures/scene-synthetic/synthetic_monitor.md) for key pages to check availability and response time from outside the website.

## Prepare resources in CMDB

1. Check the [business](../../../../CMDB/3.10/UserGuide/Feature/BusinessManagement.md), [cluster](../../../../CMDB/3.10/UserGuide/Feature/SetTemp.md), and [modules](../../../../CMDB/3.10/UserGuide/Feature/Model.md). Assign the web hosts and database hosts to separate modules.
2. Register `nginx` and `php-fpm` on the web service instances and the MySQL processes on the database instances. Match the names and ports to the running processes.
3. Use service and cluster templates for hosts with identical configurations. If the configurations differ, see [Multi-instance collection](../ProductFeatures/integrations-metrics/multi_instance_monitor.md) and [Process configuration examples](../ProductFeatures/scene-process/process_cases.md).
4. Follow [Preparation](./prepare.md) to verify permissions and check the Agent and collector on each host.

## Example 1. Check hosts and processes

1. Under **Observations**, open host monitoring and select the website's cluster in the topology. Check the collection status of all four hosts, then review CPU, memory, and disk utilization.
2. If a host has no Agent or utilization appears as `--`, check data collection first. Open the host and select an interval when the service was running.
3. In the process details, compare names, instance counts, and listening ports with the CMDB definitions. If several processes match the same name on one host, check the startup argument matching rule.

![Host status cards, resource thresholds and host list columns](../assets/monitor-312/host.png)

The summary cards cover the current selection. Host counts and utilization vary by business, node, and time range. See [Monitoring Hosts](../ProductFeatures/scene-host/host_monitor.md) and [Process monitoring](../ProductFeatures/scene-process/process_monitor_overview.md).

### Configure and verify alerts

Check whether the [default rules](../ProductFeatures/scene-host/builtin_host_rules.md) cover the target. To monitor a process port, open **Management → [Alert Rules](../ProductFeatures/alarm-configurations/rules.md)**. Select the metric or event, targets, and recipients.

Choose an interval with a known issue. In [Alarms](../ProductFeatures/alarm-analysis/alerts.md), filter by business, rule, and target. Compare the first occurrence, host, and port with the collected data and check the action history. If no alert matches, verify the time range, target, and trigger conditions.

![Alarm, Incident, Issues and Handling Records tabs](../assets/monitor-312/alerts.png)

## Example 2. Check application health

### Collect and search website logs

Create a collection configuration in the log platform. Select the web module and access log path. Extract fields such as timestamp, request path, and status code according to the log format. Select the relevant index set and time range in [Logs](../ProductFeatures/data-visualization/explore_logs.md). Verify the extracted fields against the raw records before [configuring log alerts](../ProductFeatures/alarm-configurations/log_monitor.md).

### Report custom business metrics

1. Under **Integrations**, create a custom metric data source. Verify the reporting endpoint, data ID, and authentication details. Keep credentials private.
2. Use an SDK, command-line tool, or HTTP client. Choose the HTTP JSON or Prometheus metric format supported by the integration. A website request count is a useful starting metric. See [Custom HTTP reporting](../ProductFeatures/integrations-metrics/custom_metrics_http.md) and the [Prometheus SDK](../ProductFeatures/integrations-metrics/custom_sdk_push.md).
3. Select the reporting interval in the inspection view or [Metrics](../ProductFeatures/data-visualization/explore_metrics.md). Verify the metric name, target, and latest sample. Compare the same interval with access logs and synthetic checks to determine which requests or hosts were affected.
