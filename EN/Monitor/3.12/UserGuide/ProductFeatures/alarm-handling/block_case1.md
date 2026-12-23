# Comparing Alert Acknowledgment and Muting Options

Decide whether you need to stop reminders for one alert or mute future alerts as well. If you already know the maintenance window and targets, you can schedule a silence in advance.

| Situation | Option | Scope |
|---|---|---|
| You have taken ownership of an alert and want to stop reminders. | Acknowledge | Only the current alert ID |
| You expect similar alerts to recur for a limited time. | Quick mute | Alerts matching the selected conditions during the specified period |
| You have a planned maintenance window or a recurring task. | Scheduled silence | Alerts matching the target scope, rule, or dimensions during the scheduled period |

## 1. Acknowledge an alert

Open the alert in [Alarms](../alarm-analysis/alerts.md). Check its ID before acknowledging it. Acknowledgment stops reminders for that alert. After it recovers, a new alert from the same rule has a different ID and can generate notifications again.

## 2. Mute similar alerts temporarily

Open the quick mute options from the alert list or details. Inspect the severity, dimensions, and values to determine which future alerts would match. Then choose the duration. For example, if a single target keeps triggering the same alert, limit the conditions to that target.

## 3. Schedule a silence

Open **Management → Silences** and create a silence. Select the **Mute type** that matches your maintenance window.

### 3.1. Range-based blocking

For maintenance on an entire host or cluster, select the host or node. Check which instances it contains and confirm that all related notifications should be muted during the maintenance window.


![Select the scope and period for a range-based silence](../../assets/monitor-312/shields.png)

### 3.2. Policy-based blocking

If maintenance will trigger only one rule, locate it by ID or name. Check the monitored item and targets. The rule can still generate alerts while matching notifications are muted.


![Select an alert rule, severity and schedule](../../assets/monitor-312/blockpolicy.png)

### 3.3. Dimension-based blocking

If maintenance affects only certain dimension values, verify the dimension names and values in an alert before setting the conditions. For example, when servicing one mount point, check both the host and the mount point to avoid muting other disks.

Check the **Mute Period**. After saving, follow [Muting Alerts](./block.md) to check the status, time remaining in the current occurrence, and notification settings.


![Select a dimension and a mute period](../../assets/monitor-312/blockdimension.png)

## 4. On a mobile device

Open the alert details from the notification on your phone. Verify the target and time. Acknowledge the alert to stop reminders for just that alert. To mute similar alerts temporarily, check the available conditions and duration. See [Using the Mobile Interface](../../QuickStart/h5_app.md).
