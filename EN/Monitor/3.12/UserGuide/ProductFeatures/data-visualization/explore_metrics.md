# Querying Metrics

Open **Explore → Metrics**. Select the business and time range, then choose a metric and target. Available sources depend on your integrations and permissions. They can include monitoring collectors, TSpider or Elasticsearch data from the computing platform, and log platform data exposed as metrics.

## Use the metric selector

To investigate high CPU utilization on a host, follow these steps.

1. Select the host under **IP Target** and choose a time range that covers the spike.
2. In the query item, select **OS/system/CPU/CPU Usage**. Use the metric categories or index to locate the metric. Check the source and unit.
3. Set **Agg Method** to **AVG** and **Agg Interval** to **60 s**. Each point now represents the average for a 60-second interval. Compare it with **MAX** for the same interval to check for brief spikes.
4. Set **Dimension**, **Condition**, and **Function** as needed. Conditions filter the input. Dimensions group the results. If you select several hosts, check that the grouping distinguishes them.
5. Run the query. When using **Auto Query**, check that the results reflect your latest settings.

![CPU Usage query with average aggregation and a 60-second interval](../../assets/monitor-312/metrics.png)

If the chart is empty, check the business, target, and time range. Remove filters one at a time and verify that the collection task reported data during the interval. A missing sample cannot be treated as a zero.

## Use PromQL or combine metrics

- **PromQL.** Switch to **PromQL**, enter a query, and run it over the selected time range. Check metric names and labels to avoid combining unrelated targets.
- **Multiple metrics.** Add a **Query Item** for each metric and check the results separately. Align the intervals and grouping dimensions. Use **Expression** to add, subtract, multiply, or divide query results. For a ratio, check for missing or zero denominators.

For syntax and function examples, see [Metric calculations and PromQL](./mutil_metric.md).

## Compare data and adjust the layout

| Question | How to investigate |
| --- | --- |
| Has CPU usage on this host increased? | Compare time ranges while keeping the host, aggregation method, and interval fixed. |
| Which host has higher utilization? | Compare targets using the same metric and time range. |
| Did CPU usage and load change together? | Compare metrics. Keep in mind that load and CPU percentage use different units. |
| What happened during a spike? | Expand the chart, inspect the raw values and timestamps, and check related alerts for the same interval. |
| How can I review several queries together? | Adjust the number of charts per row in the multi-chart layout or combine series in one chart. |

Chart settings include an area view and an option to start the Y axis at zero. Check axis ranges and units before comparing charts.

## Save or reuse a query

- **Save a favorite.** Select **Favorite** to keep a query. Check the targets and time range when you reopen it.
- **Sync to a dashboard.** Select the query and use the dashboard sync action to choose a [dashboard](./dashboard.md). Open the destination panel and verify the metric, dimensions, and filters.
- **Create an alert rule.** Open [Alert Rules](../alarm-configurations/rules.md) from the query. Check the monitored item and targets, then set the detection conditions and recipients. To review existing alerts, open [Alarms](../alarm-analysis/alerts.md).
