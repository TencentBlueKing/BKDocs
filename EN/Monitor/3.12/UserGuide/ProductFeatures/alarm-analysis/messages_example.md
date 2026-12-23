# Alert notification examples

The information in a notification depends on the delivery channel, how alerts are grouped, and the notification type.

## Notification formats

- Channels include SMS, voice calls, email, and instant messaging (WeChat or WeCom).
- A message can cover one alert, several alerts from one rule, or alerts from multiple rules.
- Notifications can report an anomaly, recovery, or a lack of data.

## Read an alert notification

### Email for multiple alerts from one rule

- Email messages include a comparison chart and a link to alert details.
- When the same rule triggers for several targets, check the target list for affected hosts or service instances.
<!-- FIGURE-PENDING EN-0102 -->

### SMS for a single alert

SMS delivers a short text summary without links or images.
<!-- FIGURE-PENDING EN-0103 -->

### Grouped WeChat or WeCom notification

When alerts from multiple rules reach the grouping threshold, the summary shows the number of grouped alerts and a representative message. Open the details to inspect the other alerts.

<!-- FIGURE-PENDING EN-0104 -->

### No-data notification

A no-data notification uses warning severity. Check the reporting status for the target and the affected time range.
<!-- FIGURE-PENDING EN-0105 -->

### Recovery notification

Match the rule and target in the recovery message to the original alert. Check the recovery time before closing your investigation.

<!-- FIGURE-PENDING EN-0106 -->

### Voice call

A voice call gives a short reminder. Use the business and rule name in the message to find the alert in the platform.

```text
A {{level}} alarm occurred in the current {{business}} {{policy name}}
```
