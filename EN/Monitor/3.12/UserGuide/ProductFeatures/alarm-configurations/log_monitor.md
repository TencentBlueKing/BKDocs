# Monitor data from the log platform

Use a log query to count matching entries, or extract numeric fields to monitor them as time series. Check that the logs are searchable for the intended business and time range before creating the alert.

## Preliminary steps

**working principle**:

<!-- FIGURE-PENDING EN-0154 -->

Log collection is to monitor changes in log file content and collect real-time log streams. During the collection process, "log extraction" can be performed to format the log content.

Log collection and processing are based on log platform services. Collection and configuration can be done directly on the "log platform" or directly on the monitoring platform.

**Collection navigation path**: Log platform → Management → Log collection

**Policy configuration navigation path**: Navigation → Monitoring configuration → Policy → New → Log keywords/monitoring items (source log platform)

**Problem location navigation path**: Navigation → Log retrieval

**View configuration navigation path**: Navigation → Dashboard → New → Indicator selection (source log platform)

## Log collection & field extraction

Specifically view the log platform [Acquisition Access](../../../../../LogSearch/4.6/UserGuide/ProductFeatures/integrations-logs/logs_overview.md)

## Log monitoring strategy

There are two types of log monitoring:

1. Log keyword monitoring, the most common and commonly used monitoring method
2. Log-to-indicator time-series data monitoring is to convert logs into time-series data for monitoring.

### Monitor log keywords

Choose either of the following starting points.

1. Run a search in the log platform. When the results match the events you need, select **Add as Monitor** above the results.

<!-- FIGURE-PENDING EN-0155 -->

2. In BlueKing Monitor, create a rule and choose the log keyword source. Select the corresponding index set and enter the search query.

<!-- FIGURE-PENDING EN-0156 -->
<!-- FIGURE-PENDING EN-0157 -->

Both paths use the same query syntax. Verify the count of matching records, set the alert condition, and review the notification recipients.

> Note: The current log retrieval statement is based on the ES word segmentation syntax. See [query string](../../../../../LogSearch/4.6/UserGuide/ProductFeatures/data-visualization/query_string.md) for details.

### Monitor extracted fields as time series

Extract fields from the log and check whether they are available in the metric selector.

- Numeric fields that support aggregation, such as integers and long integers, can be used as metrics.
- String fields that support aggregation can be used as dimensions.

> Note: Word segmentation can be used when there is no need for monitoring or overall query. It can save storage space and improve efficiency.

<!-- FIGURE-PENDING EN-0158 -->

In this example, `code` and `sendbytes` appear as metrics in the selector.

Choose the relevant string fields as dimensions to group or filter the results.

<!-- FIGURE-PENDING EN-0159 -->

## Visualize the data

Use the same metrics in dashboards and metric search to compare changes over time.
