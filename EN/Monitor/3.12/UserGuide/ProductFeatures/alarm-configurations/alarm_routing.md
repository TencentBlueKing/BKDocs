# Routing Alerts

One alert rule may monitor several clusters. To send each alert to the team responsible for the affected cluster, match the alert’s dimensions or tags against routing rules.

## How routing rules match alerts

- **Across routing groups**, larger priority values take precedence. Once a group matches, the platform skips lower-priority groups.
- **Within a group**, rules have equal priority. If several rules match, the recipient teams and escalation settings from all matching rules can apply.
- **Severity changes** take precedence over keeping the original severity. If matching rules specify different severities, the highest specified severity wins. If no rule specifies a change, the original severity stays in effect.

## Find or create a routing group

Open **Management → Alarm Routing** to inspect the groups, priorities, and rules. If you know the receiving team, search by its name.

![Create and debug a routing rule](../../assets/monitor-312/routing.png)

Select **New** and enter a routing group name that is unique within the space. The first group defaults to priority 100. For example, if the highest existing priority is 100, the next group defaults to 105. You can adjust the value up to 10,000.

## Configure a routing rule

1. **Choose an alarm team.** When the rule matches, the platform notifies members through the channels set for the [alarm team](./alarm_group.md).
2. **Define the matching conditions.** Select an existing alert attribute or enter the key and value manually, pressing Enter after each. Use the field name for a dimension and the `tags.` prefix for a tag. For example, use `tags.env` for a tag named `env`.
3. **Set up notification escalation.** Specify how long to wait and which other team to notify. For example, an alert that remains active for 60 minutes without acknowledgment or muting can escalate to another team. Each escalation team receives the escalation notification once.
4. **Choose a workflow.** For a ticketing workflow, check the available workflows in **Management → Alarm Solutions**. Choose the appropriate workflow in the rule and verify that it applies to this type of alert.
5. **Adjust severity and append tags.** Specify a new severity or keep the original one. Check the keys and values of any tags to add. The tags used for matching must already be present on the alert. The new tags are added after a match.

## Test and verify the routing outcome

Suppose one rule monitors two CMDB clusters. A day shift covers one cluster, while a team with around-the-clock coverage handles the other. First verify that the alert data distinguishes the two clusters. Then configure the matching conditions and receiving team for each cluster.

1. Select **Debug** and choose a time range with relevant alerts in the selected business. Check a sample from each cluster and verify the matching group, rule, and recipients.
2. If the recipients differ from what you expect, check higher-priority groups and then other matching rules in the same group. If there are no samples, choose a period when the alerts actually occurred.
3. Apply the configuration after checking the results. To control how routing interacts with the original notifications, review the notification settings in the [alert rule](./rules.md).
4. Open the corresponding record in [Alarms](../alarm-analysis/alerts.md). Check the alert history and assignees. A matching rule adds the assigned people to the alert, and subsequent reminders follow the notification settings.
