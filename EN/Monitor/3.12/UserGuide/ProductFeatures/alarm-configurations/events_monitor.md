# Event alert rules

Use event rules to evaluate occurrences such as failed logins, system events, or Kubernetes events.

Review the [event data model](../../ProductArchitecture/datamodule.md) before configuring a rule.

## Distinguish events from metrics, logs, and alerts

- For structured events, the event count is the measure. Use dimensions to narrow the results. The content field can contain a sample of the event details.
- A structured event may contain only a subset of the original log data.
- An alert is generated when a rule matches or when a monitoring tool sends an alert to the platform.

## Choose an event source

1. [Custom event reporting](../integrations-events/custom_events_http.md).
2. Log keyword and SNMP Trap plugins configured through [data collection](../integrations-metrics/collect_tasks.md).
3. System events collected by `bkmonitorbeat`.
4. Kubernetes events collected by the monitoring operator.

<!-- FIGURE-PENDING EN-0144 -->

## Configure the rule

### Structured events

Select the event source and the relevant data ID. Choose the event name and any dimensions that identify the target. Set the evaluation period and the count condition for the rule.

<!-- FIGURE-PENDING EN-0145 -->

Structured events use `COUNT` for aggregation.

### System events

Select the system event and targets to monitor. The rule in this example evaluates incoming events in real time.
<!-- FIGURE-PENDING EN-0146 -->

Check [event search](../data-visualization/explore_events.md) separately for historical records. Available history depends on the source and time range.
