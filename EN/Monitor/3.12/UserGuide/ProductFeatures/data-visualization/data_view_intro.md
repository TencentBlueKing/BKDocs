# Data Visualization

Use **Explore** to investigate a specific question. Save a metric query to a dashboard if you need to revisit it. When you already know the host, service, or cluster, start with the corresponding resource view. Subscribe to a report for recurring delivery.

## Choose a view

| View | When to use it | Next step |
| --- | --- | --- |
| Explore | Verify a metric, log entry, event, or request | Narrow the scope, inspect the underlying data, or save a frequently used query. |
| Dashboards | Track the same set of metrics over time | Open a panel, inspect the query, or check related alerts. |
| Resource views | Investigate a host, cluster, application, or collection task | Drill down from the overview to a specific resource. |
| Reports | Share a panel or dashboard on a schedule | Choose the content, recipients, and delivery schedule. |

## Turn a query into a dashboard panel

1. Open **Explore → [Metrics](./explore_metrics.md)**. Select a metric, target, and time range. Check the aggregation method, interval, and filters before interpreting the chart.
2. For an unexpected change, expand the chart to inspect the data or check [related alerts](../alarm-analysis/alerts.md) for the same interval. To investigate individual records, switch to [Logs](./explore_logs.md), [Events](./explore_events.md), or [Traces](./explore_traces.md).
3. To keep the query, use the dashboard sync action and select the destination dashboard. If you need a new dashboard, follow the [dashboard setup instructions](./dashboard.md) first.
4. Open the destination dashboard and verify the metric, filters, and time range in the panel. If the panel offers a link to Explore, use it for further investigation.

![CPU Usage query with average aggregation and a 60-second interval](../../assets/monitor-312/metrics.png)

## Investigate a resource

Find the target in [host monitoring](../scene-host/host_monitor.md), [Kubernetes monitoring](../scene-k8s/k8s_monitor_overview.md), or [APM](../scene-apm/apm_monitor_overview.md). Drill down to the relevant metrics. For collection issues, open the [collection task inspection view](./data_quick_view.md). Use the available chart actions to expand the view, check related alerts, open the query, or save the chart to a dashboard.

## Subscribe to a report

Choose a single panel for a focused update or an entire dashboard for a broader review. Configure the recipients and delivery schedule in [Email subscriptions](./report_email.md). Check the filters and time range against what the recipients need to see.
