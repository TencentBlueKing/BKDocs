# Alert handling records

Each handling record describes an action triggered by an alert. Examples include sending a notification, executing a JOB task, and running a Standard Operations workflow.

## Find a handling record

In [Alert events](./alerts.md), open the handling records tab. Select the business and time range, then filter by execution status or action type. Check the start time, action name, and number of associated alerts to identify the correct run.

<!-- FIGURE-PENDING EN-0090 -->

## Inspect an individual run

Select the record ID to open its details. Check the execution result, the associated alerts, and the steps each action went through. A notification delivery failure and the underlying alert are separate issues.
<!-- FIGURE-PENDING EN-0091 -->

## Analyze handling records

Use the execution trend to compare successful and failed runs over the selected period. Switch to record analysis for the overall distribution. Return to the list and filter by failed runs to investigate individual cases.
<!-- FIGURE-PENDING EN-0092 -->
