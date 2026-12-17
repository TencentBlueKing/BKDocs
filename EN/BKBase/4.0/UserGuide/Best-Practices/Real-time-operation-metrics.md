## Build Real-Time Game Operations Metrics

Game operations teams need to monitor login volume, success rates, failure reasons, channel distribution, and activity by game server. Querying raw logs repeatedly can increase costs and lead to inconsistent definitions. Use cleaned events with Dataflow windowing to produce operational metrics continuously.

### Goals

- Calculate login attempts, successes, and failures at fixed intervals.
- View metrics by game, game server, or channel.
- Standardize windows and filters.
- Store and authorize raw events separately from metrics.
- Use logs and runtime status to monitor the pipeline.

### Recommended pipeline

> Login event result table → Real-time computation → Windowed aggregation → Metric result table → Doris or VictoriaMetrics → Queries, monitoring, or visualization

Read the Dataflow node help to select the appropriate computation and storage types.

![Dataflow node help](../Features/media/Task-dataflow-04-node-help.png)

### Define the metrics

| Metric | Example definition |
| --- | --- |
| Login count | All login events in the window |
| Successful logins | Events with `login_result = 'success'` |
| Failed logins | Events with `login_result = 'failed'` |
| Login success rate | Successful logins divided by total login events |
| Active players | Distinct players in the window, subject to function support and SQL validation |

Document metric names, filters, dimensions, and windows to keep definitions consistent across teams.

### Choose a window

| Window | Use case | Considerations |
| --- | --- | --- |
| No window | Per-record transformation, filtering, or normalization | Does not perform fixed-period aggregation |
| Tumbling window | Nonoverlapping intervals, such as every five minutes or every hour | Common for fixed-period reports |
| Sliding window | Overlapping intervals, such as the last five minutes recalculated every minute | An event can belong to multiple windows |
| Cumulative window | A range that grows within a period | Useful for period-to-date totals |
| Session window | Sessions separated by a gap between events | Requires reliable event time and a suitable gap |

Use the node's window settings for time aggregation. Keep business dimensions, such as game, zone, and channel, in SQL `GROUP BY` unless the metric definition requires a specific time field there.

### Write the computation

The following example illustrates the dimensions and metrics. Verify fields and functions against the input schema and SQL validation.

```sql
SELECT
  game_id,
  zone_id,
  channel,
  COUNT(*) AS login_count,
  SUM(CASE WHEN login_result = 'success' THEN 1 ELSE 0 END) AS success_count,
  SUM(CASE WHEN login_result = 'failed' THEN 1 ELSE 0 END) AS failed_count
FROM <login_event_result_table_id>
GROUP BY game_id, zone_id, channel
```

Set window length and calculation frequency in the node settings. Avoid bucketing or truncating platform time fields in SQL. Check function availability, signatures, and validation before use.

![SQL and window configuration](../Features/media/Task-dataflow-05-realtime-sql-config.png)

### Select target storage

- Evaluate Doris for multidimensional analytics, reporting, and high-concurrency queries.
- Evaluate VictoriaMetrics for time-series queries and monitoring.
- Use HDFS for long-term retention of raw records or batch recomputation.
- Use a separate table for raw log searches.

For Doris, configure the storage model, keys, fields, and retention period.

![Doris storage configuration](../Features/media/Task-dataflow-06-doris-storage-config.png)

### Run and monitor

After publishing, check that inputs keep arriving, the task is running, and the storage node keeps writing. Watch for backlogs, SQL or function errors, unexpected window output times, and metrics that spike, fall to zero, or stop changing.

Use the run view to check the graph and each node's status.

![Dataflow run view](../Features/media/Task-dataflow-02-running-overview.png)

![Dataflow task log panel](../Features/media/Task-dataflow-07-task-logs.png)

### Validate the metrics

Compare results against a small, known set of raw records:

1. Verify the raw record count against the login count.
2. Check whether success and failure counts align with the valid login statuses.
3. Reconcile totals by zone and channel with the overall total.
4. Check that events near window boundaries are counted in the intended period.
5. Confirm that late events follow the configured window rules.

Use **Explore** to query a sample of the metric output and reconcile it with the source records.

![Query result view in Explore](../Features/media/Explore-walkthrough-03-bksql-result.png)

### Manage changes

Changes to windows, dimensions, filters, or algorithms change the metric definition. Document differences, assess downstream impact, and decide whether to update the existing result table or create a new one.

See [Dataflow](../Features/Flow/Dataflow.md) and [Data Query](../Features/Explore/Data-query.md).
