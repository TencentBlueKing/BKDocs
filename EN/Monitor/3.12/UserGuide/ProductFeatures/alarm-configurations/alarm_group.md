# Alert Groups and On-Call Rotations

An alarm team defines who receives notifications and which channels to use. You can group people by role, such as operations or development, or create separate teams for different services. For a service with rotating coverage, a rotation rule determines who is on call at a given time.

## Find an alarm team

Open **Management → Alarm Team** and select the business. Use the search box above the list to look up a team by ID, name, rotation rule, or notification recipient. For teams with similar names, compare **Dispatch Rules**, **Related Rules**, and **Rotation Rules**. Open the team to check the recipients. Before using **Bulk Operate**, verify that the same change applies to every selected team.

![Alarm Team and its routing, rule and rotation columns](../../assets/monitor-312/groups.png)

## Configure an alarm team

Identify the recipients for each severity level before selecting notification channels. If you also want to mention people in a group chat, review the mention settings separately.

### Choose recipients

The default groups include primary and backup owners, operations, development, testing, and product roles. Membership comes from the business configuration in the configuration management database (CMDB). Select **New** and choose existing role groups or individual members.

For host alerts, the primary and backup owners come from the host record in the CMDB. If notifications are missing, check both assignments and whether the host’s operational status allows notifications.

### Choose notification channels

Set channels by alert severity. For example, identify who must respond to a high-severity alert and then check which channels are configured for that severity. If a team covers several rules, search [Alert Rules](./rules.md) by **Alarm Team** to find the rules that reference it.

### Manage mentions in WeCom group chats

When you use a WeCom group bot, choose which people the bot should mention in the chat. If the selection includes all alert recipients, check the team’s recipient list as well.

To stop mentions, edit the team and remove the relevant people or roles from the group mention list. To stop all mentions, make sure that the option to mention all alert recipients is also cleared. Keep the bot notification channel selected if the group should still receive messages. Save and reopen the team to verify the changes.

## Check a shift handover

Different groups can cover different time periods. Members of a single team can also take turns. For example, if a day shift and a night shift cover the same service, check the following before handover.

1. Open **Management → Rotation**. Check the rotation type, whether the rule is enabled, and the period it covers.
2. Identify the associated alarm team. Return to **Alarm Team**, search by rotation rule, and verify the recipients.
3. Compare the schedules and recipients on both sides of the handover. Check for gaps and overlaps. If a shift missed a notification, verify the alert severity and channels in effect at the time.
