# Viewing and Investigating Alerts

When you receive a notification, open **Alarms** and select the business and time range that cover the alert. Find the alert first, then check how it was handled and who received a notification.

## Choose a tab

| Question | Tab | What to look for |
|---|---|---|
| Which alerts are still active? | Alarm | Alerts, severity, status, and the overall trend |
| Was there an incident during the same period? | Incident | Incident records for the selected space or setup instructions if incident analysis is disabled |
| Which problems still need attention after an alert recovers? | Issues | Priority, status, owner, and trend |
| Did a notification or an automated action succeed? | Handling Records | Execution status and details |

![Alarm, Incident, Issues and Handling Records tabs](../../assets/monitor-312/alerts.png)

## Investigate alerts related to an incident

1. On **Incident**, select the business and time range. If incident analysis is disabled, follow the setup instructions or return to **Alarm** to inspect the original alerts. If analysis is enabled but the list is empty, check the business, time range, and filters.
2. Select the incident name to open its details. The available sections depend on the analysis results. If **Incident Topology** is available, locate the affected nodes and related services.
3. In the incident's alert section, open **View** to see related alerts. Switch to **Details** to check targets, the time of the first anomaly, and any root cause markers. If the evidence confirms a root cause, use **Feedback root cause** on an eligible alert and verify the marker.

## Track problems in Issues

Alert recovery indicates that the detected condition has cleared. Track the underlying problem separately in **Issues**.

1. Use the time range at the top to select issues. Switch the trend column between **24h** and **7d**. Open an issue, compare the latest and earliest alerts, and review the alert list for recurrences.
2. Select one or more issues to assign owners, adjust priorities, or add follow-up information. After verifying the fix, select **Mark as Resolved**.
3. If several issues describe the same problem, select at least two in the same space and choose **Merge**. The first selection becomes the main issue by default. To keep another one, choose **Set as Main Issue**. You can merge up to 100 other issues into the main issue at a time. Confirm the merge and check the event count and impact scope on the main issue.
4. To correct a merge, click the count next to the main issue to see its members. Split a single member, or select up to 50 and choose **Batch Split**. Review each result and verify that the split issues appear separately.

### Review AI analysis for an issue

AI analysis for issues is off by default. Administrators can enable it for selected businesses or for all businesses. If the tab is missing, ask your administrator to check access for the current business.

![Select AI Analysis next to the list of alerts in the issue details](../../assets/monitor-312/figures/issue-analysis-tab.png)

Open **AI Analysis** in the issue details. Check the linked project and source repository. If no rule matches, check whether the rule is enabled and its conditions match the latest alert. When ready, select **Analyze Now** and track the run.

| Status | Next step |
| --- | --- |
| In progress | Wait for the run to finish before reviewing the results. |
| Failed | Check the reason for the failure. After correcting the problem, choose **Reanalyze** to retry the latest failed run. |
| Succeeded | Compare the findings with the related alert. Choose **Reanalyze** to update the analysis when new alerts arrive. |

Both a retry and a new analysis use the issue's latest alert and the rules in effect when the run starts. If another alert arrived in the meantime, verify which alert the run used.

### Configure source code analysis

1. As an authorized administrator, open **Management → AI Settings → Source Code AI Analysis**. Choose a BK-DevOps project and source repository.
2. Check that the account has the required project and repository permissions. **Saving a repository change updates all source code analysis rules in the business. Subsequent runs use the identity of the person who saved the change.**
3. The default rule starts disabled. Review matching conditions and priorities, then enable the rules you need. The platform selects the first eligible match in descending priority order. Return to the issue to check the match.

## Find active alerts that concern you

1. On the **Alarm** tab, check the business and time range. In UI mode, add conditions to narrow the results.
2. In **Quick filter → Related to me**, choose **Assigned to Me** for alerts that need your attention. Choose **Notify Me** for alerts for which you received a notification.
3. Under **Status**, include both **Not recovered** options to check all active alerts, including muted ones.
4. If the list is empty, clear unnecessary filters, especially the assignment filter, and check the business and time range again.

![Quick filters for assignee, notification, status and severity](../../assets/monitor-312/filters.png)

## How alerts and notifications are related

<!-- FIGURE-PENDING EN-0093 -->

- A detection algorithm flags anomalous data points. Several points of the same kind can form one ongoing alert.
- Notification grouping and storm suppression can combine several alerts in a single notification. Check the alert history to see what happened.
- Handling records show the outcome of each notification or automated action.

See the [glossary](../../Term/glossary.md) for related terms.

## Read the alert list and details

Compare the alert names, creation times, and targets in the list. Open the record you want to investigate.

### Distinguish notification status from alert status

Notification status describes delivery. Alert status indicates whether a problem persists. An alert may have recovered since you received the notification. A muted alert may still be active.

**Notification status**

- **Success** means that all deliveries succeeded.
- **Partial failure** means that some deliveries failed.
- **Failure** means that all deliveries failed.
- **No recipients** means that a team is configured but there is nobody to notify.

**Alert status**

- An active alert indicates that a problem is ongoing.
- An acknowledged alert is still active. Reminders for that alert have stopped.
- A muted alert is still active. A silence is preventing notifications.
- A suppressed alert is subject to the platform’s suppression rules.
- A recovered alert indicates that the problem has ended.
- An alert can close when its rule is deleted.

### Handle repeated notifications

Acknowledge an alert to stop repeat notifications for that alert ID. To mute future alerts matching the same conditions for a limited time, check the scope and duration of the quick mute first. See [Comparing Alert Acknowledgment and Muting Options](../alarm-handling/block_case1.md).

![Mute and Alarm Confirm actions in the alert details](../../assets/monitor-312/figures/alert-actions.png)

### Save a search

Save frequently used filters as a favorite. Check the business and time range when you reuse the search.

![The Favorite control beside the search button](../../assets/monitor-312/figures/save-search.png)

### Analyze alerts

Use **Total trend** to find a peak. Narrow the time range to that period and compare the targets in the matching records. Use **Severity** to check the most urgent alerts first.

![Alert trend with recovery and closure states](../../assets/monitor-312/alertlist.png)

![Alert counts and percentages grouped by target IP](../../assets/monitor-312/figures/targets-analysis.png)

![Choose fields for alert analysis and check their display order](../../assets/monitor-312/figures/analysis-fields.png)

### Inspect an alert

![Delivery details, handling stage and routing actions for an alert](../../assets/monitor-312/figures/handling-status.png)

| Question | Where to look |
|---|---|
| Which rule triggered this alert? | The rule snapshot. The rule may have changed or been deleted since then. |
| How can I stop repeat notifications? | Choose acknowledgment or quick muting based on which alerts you want to affect. |
| Was each notification delivered? | Notification status details. |
| When did the problem start? | The view from the first anomaly to the end of the alert. Log and event views differ. |
| How can I address similar problems? | The recommended actions associated with the metric. |
| What happened to this alert? | The alert history, including status changes and actions. |

### Inspect related data

Follow the available links to the host, logs, trace, or monitoring view. Check the target and time range before comparing this data with the alert.

![Tabs for related views, logs, host metrics and events](../../assets/monitor-312/figures/related-data.png)


### Troubleshoot missing notifications

If a notification did not arrive, inspect its delivery status and recipients.

![Delivery results for two recipients by notification channel](../../assets/monitor-312/figures/delivery-status.png)

Check the alert history to see whether the notification was grouped with others.

![An Alarm Convergence entry in the alert history](../../assets/monitor-312/figures/convergence.png)
