# Inspect Collected Metrics

Use the inspection view to confirm that samples arrived for the intended targets. In **Integrations**, open the collection tasks or custom metrics list, select the task or data source, and open its inspection view.

## Find a metric and a target

1. Check the business, data source, and time range. Choose an interval that includes a recent collection cycle.
2. In the metric index, expand a group and select a metric. Use the target list to inspect one host or instance, or choose the overview to compare all targets.
3. Filter by a dimension such as a job name. Group by target to keep the series for individual hosts separate.

<!-- FIGURE-PENDING EN-0262 -->

## Compare results

Use the aggregation controls to choose the interval and method. To compare two time ranges, select a time offset and check that the same metric and target are in scope. To compare hosts, keep the time range fixed and select the targets to compare.

Open a chart's menu to enlarge it, drill down by dimension, or review related alerts. You can also select several charts and use the selection toolbar to compare them or save them to a [dashboard](./dashboard.md). For a custom query, open [Metrics](./explore_metrics.md).

If a chart has no data, remove filters one at a time. Check the time range and the target's [collection status](../integrations-metrics/collect_tasks.md) before interpreting a gap.

<!-- FIGURE-PENDING EN-0263 -->
