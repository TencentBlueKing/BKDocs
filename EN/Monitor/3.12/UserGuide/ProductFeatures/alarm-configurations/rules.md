# Creating and Managing Alert Rules

Open **Management → Alert Rules** to create and manage rules for the selected business.

- Configure rules for metrics, events, logs, alerts, and traces.
- Select data from the monitoring, computing, or log platform.
- Choose conventional or intelligent detection algorithms and set trigger and recovery conditions. The available options depend on your data and environment.
- Configure notifications, customize templates, and connect automated recovery actions.
- Detect missing data, monitor at intervals measured in seconds, and combine multiple metrics or use PromQL.

## Find and verify a rule

Filter the list to find rules that are firing, invalid, disabled, enabled, or muted. If an enabled rule is marked invalid, check whether its data source still exists and the configuration is valid.

![Filter alert rules by status or search by field](../../assets/monitor-312/rules.png)

Select the search box above the list. Choose a field based on the information you have.

| What you know | Search field |
|---|---|
| The rule identifier or name | **Rule ID** or **Rule Name** |
| The team receiving notifications | **Alarm Team** |
| The type of service | **Service Classification** |
| The affected synthetic check | **Check ID** |

![Search by rule ID, rule name, alarm team, service classification or check ID](../../assets/monitor-312/rulefilter.png)

1. Compare **Item** and **Scope** to distinguish rules with similar names.
2. Check **Tag** and the alarm teams to verify the classification and recipients. Select a rule name for details.
3. Check whether the rule is enabled. Before using **Bulk Operate**, verify the ID and target of each selected rule.

### Find alerts triggered by a rule

Open [Alarms](../alarm-analysis/alerts.md) and select the same business and a time range that includes the trigger time. Add conditions to narrow the list. In **Quick filter → Related to me**, select **Notify Me** to find alerts for which you received a notification.

If the list is empty, clear unnecessary filters and check the business, time range, rule targets, and rule status. See the associated [alarm team](./alarm_group.md) for notification channels.

## Create a rule

Select **New**. Specify the rule details, the data to monitor, the detection criteria, and what to do when an alert fires.

![New rule sections from Basic Information to Notification Settings](../../assets/monitor-312/figures/new-rule.png)

### Basic information

Choose a rule name that identifies what you monitor so that recipients can recognize the problem from the alert title. Select the type of object to narrow the available metrics, events, and logs. See the [glossary](../../Term/glossary.md) for the difference between object types and monitoring targets.

### Monitoring data

Choose the source and item that match your monitoring needs.

![Choose metrics, events, logs or composite alerts](../../assets/monitor-312/figures/monitoring-data.png)

| Data type | What to configure |
|---|---|
| Metrics | Choose a metric from default collection, a custom collection task, the computing platform, custom reporting, or the log platform. |
| Events | Select a system event or a custom event by name. |
| Log keywords | Choose between keyword events detected by the collector and keyword alerts based on searches in Elasticsearch. |
| Composite alerts | Combine existing alerts or third-party alerts. For example, call the on-call team only when two alerts are active at the same time. |

#### Set up a metric query and its targets

1. Choose a metric from the metric selector.

![Select a metric and narrow the list by data source](../../assets/monitor-312/figures/metric-selection.png)

2. Define the query and the calculations to apply. See [Multi-metric queries and functions](../data-visualization/mutil_metric.md) to combine queries.

![Average CPU usage over 60 seconds grouped by target and network area](../../assets/monitor-312/figures/metric-query.png)

3. If you use PromQL, check the filters and aggregation dimensions in the expression.

![Compare peak and average CPU usage with two PromQL queries](../../assets/monitor-312/figures/promql-queries.png)

*Query `a` returns the average and `b` returns the maximum. The expression `b - a` calculates their difference every 60 seconds.*

4. For data linked to the CMDB, select specific monitoring targets to restrict the rule’s scope. Other data defaults to the current business.

![Select IPv4 or IPv6 targets from the host list](../../assets/monitor-312/figures/host-targets.png)

#### Calculate an error rate with multiple PromQL queries

1. Switch to PromQL mode. Use query `a` for the rate of failed requests. Select **Add query** and use query `b` for the total request rate. Use the same service scope, time window, and grouping dimensions for both queries.
2. Enter `100 * a / b` in **Expression** and preview the error percentage for a period with a positive total request rate. Set label filters, range selectors, and `offset` in each PromQL query. Use the actual aliases shown in your editor.
3. Set **Step** to an appropriate interval, such as 60 seconds. Check the timestamps and groups in the preview. Compare the error percentage at one timestamp with the two query results at that time.
4. To keep only the rate of failed requests, change the expression to `a` before deleting `b`. You must keep at least one query. You cannot delete a query while the expression references it.

If the editor marks a legacy configuration with multiple PromQL queries as read-only, you can still save other rule settings. Use the API or As Code to change the queries themselves.

### Detection criteria

Conventional algorithms include static thresholds and comparisons with earlier periods. Intelligent algorithms include [single-metric anomaly detection](../aiops/aiops_metrics_intelligent_detect.md), [time series forecasting](../aiops/aiops_metrics_forecast.md), [outlier detection](../aiops/aiops_metrics_outline.md), and [new dimension value detection](./algorithms.md). If you combine algorithms, check whether their conditions must be met together or can trigger independently.

![Select a detection algorithm, including New Dimension Value Detection](../../assets/monitor-312/figures/detection-options.png)

For calculation details, see [Detection algorithms](./algorithms.md).

### Trigger and recovery conditions

![Separate trigger and recovery conditions](../../assets/monitor-312/figures/trigger-recovery.png)

- **Trigger conditions** determine when an alert fires. High sensitivity can generate repeated alerts for brief fluctuations. Low sensitivity can delay detection.
- **Recovery conditions** determine when the problem has cleared.
- **Missing data** can be checked for a metric as a whole or for an aggregation dimension. Verify that the dimensions match the query.
- **Active hours** cover the entire day by default. Use a calendar for schedules such as working days.

### Automated actions

If a rule should run an action when it fires, check the [available actions](../alarm-handling/solutions_express.md) in **Management → Alarm Solutions**. Return to the rule and associate the required action. Verify its targets and parameters and decide whether to notify recipients of the result.

![Select an alarm solution and review its defense rule for the Triggered stage](../../assets/monitor-312/figures/triggered-action.png)

### Notifications

![Notification stages, routing, default team and escalation controls](../../assets/monitor-312/figures/notifications.png)

1. Choose when to send notifications. You can notify recipients when an alert fires, recovers, or closes. If the rule runs an action, you can also send notifications about that action.
2. Use [alert routing](./alarm_routing.md) to select recipients by condition, or specify one or more [alarm teams](./alarm_group.md) as the default recipients. If the alert remains active, you can escalate to other teams in sequence.
3. Choose a fixed or increasing notification interval to control reminders for active alerts that nobody has acknowledged.

During an alert storm, the platform can group notifications across rules when the configured limit is reached. Check the notification grouping settings in the global configuration under system management. You can also limit notifications by dimension and count. See [Notification grouping and suppression](./coverge.md).

Templates can vary by severity and cover individual alerts, multiple targets of one rule, alerts across multiple rules, and the corresponding recovery messages. Some channels truncate long messages, so put essential information first. See [Customizing notification templates](./notify_case.md).

#### How triggers, recovery, and reminders work together

Detection algorithms identify anomalous data points. Trigger conditions determine when an alert starts. Recovery conditions determine when it ends. Between those points, the notification interval limits repeated reminders during fluctuations or persistent problems.

<!-- FIGURE-PENDING EN-0176 -->

#### Missing data example

Enable missing data detection in the advanced settings. Suppose the rule checks once a minute, data is still arriving in minute 5, and the threshold is five consecutive intervals without data.

![Missing data detection set to five consecutive periods](../../assets/monitor-312/figures/missing-data.png)

*The threshold is set to five consecutive periods. The table below shows when that threshold is reached.*

| Check time | Consecutive intervals without data | Missing data threshold |
|---|---|---|
| Minutes 1–5 | 0 | Not reached |
| Minute 6 | 1 | Not reached |
| Minute 7 | 2 | Not reached |
| Minute 8 | 3 | Not reached |
| Minute 9 | 4 | Not reached |
| Minute 10 | 5 | Reached |

The example reaches its missing data threshold in minute 10. The rule’s trigger conditions, recovery conditions, and notification interval still govern alerts and notifications.

## Advanced alert behavior

If several rules cover the same host or notifications differ from what the thresholds suggest, check the host’s operational status, overlapping target scopes, and severity levels.

### Host operational status

When a host enters maintenance or a release window, check its CMDB status before changing an alert rule.

1. In CMDB, open **Resource → Host** and select **All**. Find the host by ID, or match its private IP address and network area. Open the host attributes and record its operational status. If the status changed during the incident, check which status applied at the time of the event.
2. In Monitor, open the settings menu in the upper-right corner and select [Global Settings](../../Appendix/admin_config.md). Compare the CMDB status with the two lists below. Ask a platform administrator to check the values if you do not have access.

| Field in Global Settings | Effect on a matching host | What to check |
| --- | --- | --- |
| **The host does not monitor the field list** | Monitor excludes matching host records from alert evaluation. This setting does not stop the collector. | Check this list first if an expected host alert never appeared. |
| **No alarm host field list** | Notifications are muted. An alert can still appear in [Alarms](../alarm-analysis/alerts.md). | If the alert exists but no message arrived, check the alert history and notification status. |

These are platform-wide settings. A missing notification alone does not show that the host stopped reporting data.

### Overlapping target scopes

For data collected through the CMDB, you can define a more specific rule for a subset of targets. Suppose 90% of hosts in a cluster have 500 GB disks and a few have 2 TB disks.

1. Rule A covers the entire cluster and triggers when disk usage exceeds 80%.
2. Rule B covers only the hosts or module with larger disks and triggers when usage exceeds 90%.

In this example, when the other detection settings match, rule B takes precedence for the targets it covers. Rule A still applies to the remaining hosts.

### Severity precedence

The three default levels, from lowest to highest, are **Warning**, **Critical**, and **Emergency**. The highest severity is checked first. Once its criteria are met, lower levels are skipped to avoid duplicate alerts.

### Related examples

- [Configure process monitoring](../scene-process/process_cases.md)
- [Monitor log platform data](./log_monitor.md)
- [Monitor computing platform data](./bigdata_monitor.md)
