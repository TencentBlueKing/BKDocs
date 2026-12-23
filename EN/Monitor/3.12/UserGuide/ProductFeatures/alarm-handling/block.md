# Muting Alerts

During maintenance, batch jobs, or deployments, you can mute notifications for expected alerts over a specified period. An enabled rule continues to generate alerts that you can inspect in [Alarms](../alarm-analysis/alerts.md). Disabling a rule stops it from generating new alerts.

## Choose what to mute

Open **Management → Silences**, verify the business, and create a silence. Choose a **Mute type** that covers only the affected targets. Set the scope and schedule before saving.

![Select the scope and period for a range-based silence](../../assets/monitor-312/shields.png)

### Mute a target or group of targets

Select **Range-based blocking**. Under **Mute Range**, choose **Service Instances**, **Static Host**, **CMDB TOPO**, **Dynamic** for a dynamic group, or **This Space** for the entire space. Muting a host IP address affects notifications for its processes, operating system, and service instances. Before muting a cluster, check which hosts and instances it contains.

### Mute an alert rule

If maintenance affects a single check, select **Policy-based blocking**. Find the corresponding alert rule and verify its ID and targets. Narrow the rule’s scope by dimension where appropriate. Other rules on the same target can continue to notify their recipients.

### Mute by dimension

Select **Dimension-based blocking** and use the dimension names and values from an actual alert. Confirm that the conditions identify the affected targets, and check whether other alerts share the same values.

## Start a quick mute from an alert

Open an alert in **Alarms** and check its severity, dimensions, and values. Review the scope of the quick mute. New alerts that meet the same conditions during the selected period may also be muted. If you only need to stop reminders for the current alert, acknowledge it.

## Schedule a silence and notify the team

Under **Mute Period**, choose **Single** and specify the start and end times for one maintenance window. For recurring tasks, choose **Daily**, **Weekly**, or **Monthly**. For example, mute notifications only while a nightly batch job runs so that notifications continue during the day.

To remind the maintenance team, enable **Notification Settings** and choose the recipients, channels, and lead time. For example, if you set a 10-minute lead time, the platform sends a reminder 10 minutes before the start and another 10 minutes before the end of each window.

### Decide what happens to alerts when the silence ends

Under **Alert notifications during shielding**, choose whether alerts need follow-up after maintenance. During the window, matching alerts still appear, but the platform suspends their notifications and automated actions.

![Select whether to notify once or close matching alerts when shielding ends](../../assets/monitor-312/figures/silence-end-policy.png)

| Option | When to use it | What happens at expiry or early cancellation |
| --- | --- | --- |
| Send one notification after shielding ends (default) | The team needs to investigate any remaining problems. | The platform sends one notification per alert that is still active. Several notifications may arrive at once. |
| Do not notify when shielding ends | Alerts triggered by planned work need no follow-up. | The platform closes matching alerts that started during the window. It sends no delayed notifications and runs no missed actions. Alerts that predate the window are exempt from this closure. |

Quick mutes do not support closing alerts when the mute ends. Review your choice before saving. To change it later, create a new silence. Alerts triggered after the window follow the original notification and action rules.

### Verify that a silence is active

Return to **Silences**. Select a time range that covers the maintenance window and search by silence ID or rule ID. Check whether the silence is active or expired and how much time remains in the current occurrence. For recurring silences, also verify the dates and the start and end times.

## Related settings

- **Acknowledgment** applies to one alert ID. After the alert recovers, a new alert from the same rule can still trigger notifications.
- **Quick muting** is available from the rule list or the alert details. The former starts with the selected rule. The latter uses conditions from the alert. See [Comparing Alert Acknowledgment and Muting Options](./block_case1.md).
- **Host operational status** can affect alerts and notifications. Check the host’s status in the CMDB and the corresponding global settings in the monitoring platform.

### Mute alerts from a Standard Operations workflow

When using the alert muting plugin in a [Standard Operations workflow](./solutions_sops.md), verify the configured targets and duration. After the workflow finishes, check the actual status in **Silences**, especially if the task finished early or ran longer than expected.

### Mute container alerts

Open an affected container alert and check its rule and available dimensions. For example, if you are maintaining a namespace and the alert includes both cluster and namespace dimensions, use both values to restrict the silence. This keeps identically named namespaces in other clusters out of scope. If the dimensions cannot distinguish the targets, review the scope of the alert rule first.
