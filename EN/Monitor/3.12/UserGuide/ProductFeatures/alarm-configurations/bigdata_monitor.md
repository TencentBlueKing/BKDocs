# Monitoring Metrics from the Computing Platform

This example requires the BlueKing computing platform. Use it to prepare data for monitoring when direct collection is difficult, the raw data requires substantial processing, or the same data feeds both alerts and operational analysis.

## Before you start

Ingest, clean, store, and aggregate the data on the computing platform. Configure alert rules and dashboards on the monitoring platform. Decide which fields to measure and which dimensions identify the affected targets.

## Configuration steps

This example uses metrics from a sample service named `ExampleAPI`. Replace the example addresses, business identifiers, and table names with values from your environment.

### Scenario and data format

The service measures request counts and latency by cluster, business, game zone, table, host, and process. Process instances change frequently, making it difficult for a fixed collection task to track every instance. Suppose the service records 150 metrics, of which 30 drive alerts and the rest support operational analysis. Send all records over TCP to the ingestion service, then select the metrics needed for monitoring.

The service defines three types of statistics in XML. Follow one of them, `OverallRunStatus`, from the incoming record to a notification.

| Source | Scope |
|---|---|
| `OverallRunStatus` | The service as a whole |
| `AccessStatistic` | Each access point |
| `TableStatistic` | Each table |

Each API instance normally reports once a minute. This illustrative XML fragment defines the fields on the producer side. Use it to check the keys and types in the records that BKBase will receive.

```xml
<statistics name="OverallRunStatus">
  <entry name="Timestamp" type="long" desc="Event time in Unix seconds" />
  <entry name="SetID" type="int" desc="Cluster ID" />
  <entry name="AppID" type="int" desc="Business ID" />
  <entry name="ZoneID" type="int" desc="Game zone ID" />
  <entry name="iIP" type="string" desc="Instance address" />
  <entry name="Pid" type="int" desc="Process ID" />
  <entry name="ReqSucNumPerMin" type="long" desc="Successful requests in the minute" />
  <entry name="ApiConnectTcaproxyCount" type="long" desc="Proxy connections in the minute" />
</statistics>
```

The two URL-encoded **test records** below deliberately straddle a minute boundary. They are 16 seconds apart so you can test which window contains the second record. Each line is one complete record. For a live test, use current timestamps on either side of a minute boundary and adjust the query range to match.

```text
Timestamp=1581397544&SetID=3&AppID=1&ZoneID=2&iIP=192.0.2.2&Pid=1912&ReqSucNumPerMin=247&ApiConnectTcaproxyCount=4
Timestamp=1581397560&SetID=3&AppID=1&ZoneID=2&iIP=192.0.2.2&Pid=1912&ReqSucNumPerMin=260&ApiConnectTcaproxyCount=5
```

A full report can include transport metadata such as `dataId`, `NodeIP`, `bid` and `messageId`. Keep these separate from fields such as `AppID`, which identifies the business in the producer’s data. The two counts above are per-interval values. If your service reports a cumulative counter, calculate the change over the interval before summing it.

### Ingest the data

1. In BKBase, select the business that owns the source. Check your [permissions](../../../../../BK-Base/3.10/UserGuide/user-guide/auth-management/system.md) to access sources, configure cleaning and query data. Editing or starting a flow also requires the appropriate **Data Development** permissions.
2. For a new custom source, open **Access Integration → New Access Data Source** and choose **Customized** as the access type. Enter a unique source name for the business. Use the assigned data ID in the reporting client. For an existing source, verify the data ID in its details. See [Custom reporting](../../../../../BK-Base/3.10/UserGuide/user-guide/datahub/data-access/custom/gsecmdline.md).
3. In the source preview, confirm that one record contains the expected keys and that `Timestamp` is in seconds. If the record includes a transport envelope, identify the field carrying the URL-encoded payload.

Connect each of the three sources. Compare their names in the source list with the table names in the incoming records to make sure all three are present.

<!-- FIGURE-PENDING EN-0121 -->

### Clean the data

Configure a rule for each source. For `OverallRunStatus`, use the first test record to check the mapping before processing the stream.

1. Open **Data Details → Data Cleaning → Add Cleaning**. Select **URL deserialization** for the `key=value` payload. If a reporting agent wraps it in a larger record, extract the payload first.
2. For each key, use **Access** to select its value and **Assign** to set the output name and type. Keep identifiers as strings so the cleaned table can distinguish dimensions from numeric measurements.
3. Run **Global debugging**. Check the preview against the table below. Set the time field to `event_ts` and choose Unix timestamps in **seconds**. BKBase derives `dtEventTime` from the time field. Avoid using a [reserved field name](../../../../../BK-Base/3.10/UserGuide/user-guide/datahub/data-clean/FAQ.md) for a custom output.

| Input key | Cleaned field | Type | Expected value from the first record | Use |
| --- | --- | --- | --- | --- |
| `Timestamp` | `event_ts` | Long | `1581397544` | Event time |
| `SetID` | `SetID` | String | `3` | Cluster |
| `AppID` | `AppID` | String | `1` | Business |
| `ZoneID` | `ZoneID` | String | `2` | Game zone |
| `iIP` | `iIP` | String | `192.0.2.2` | Instance address |
| `Pid` | `Pid` | String | `1912` | Process |
| `ReqSucNumPerMin` | `ReqSucNumPerMin` | Long | `247` | Successful requests |
| `ApiConnectTcaproxyCount` | `ApiConnectTcaproxyCount` | Long | `4` | Proxy connections |

**How to read the cleaner.** The two screenshots from the [BKBase cleaning guide](../../../../../BK-Base/3.10/UserGuide/user-guide/datahub/data-clean/detail.md) show a separate JSON example. Follow the `date` field through **Access**, **Replace** and **Assign**. The rule changes slashes to hyphens and writes `col_date`. For the URL-encoded records above, use the key mapping in the table and keep `event_ts` numeric.

![BKBase cleaning logic with the extraction, replacement and assignment steps for a date](../../assets/monitor-312/examples/bkbase-cleaning-logic.png)

In the JSON example, a successful preview shows `col_date` as `2020-01-01 01:01:01` and `col_no` as `1`. In your own preview, verify the values as well as the success indicator. A string containing `247` can look identical to a numeric value but behave differently in a query.

![Global debugging preview with the normalized date and record number](../../assets/monitor-312/examples/bkbase-cleaning-preview.png)

Once the preview matches your source, name the cleaning rule and review the time field before choosing **Save and Execute**. In **Details**, compare input and output counts. Inspect discarded records for missing keys or type conversion errors before troubleshooting the alert rule.

### Store the data

Open **Data Details → Data Storage → Add Storage**, select the cleaned table and choose storage that your deployment can query from Monitor. This example uses MySQL. TSpider is another option where supported. Verify the table is accessible to the project, the storage task is running and the stored schema matches the cleaning rule. After a schema change, check the destination columns again. See [Data storage](../../../../../BK-Base/3.10/UserGuide/user-guide/datahub/data-shipper.md).

Open the storage details and verify the destination table and storage settings.

<!-- FIGURE-PENDING EN-0125 -->

In **Data Query**, select the authorized project and replace `example_OverallRunStatus_Data` with the actual cleaned table ID. The [BKSQL query](../../../../../BK-Base/3.10/UserGuide/user-guide/datalab/bksql/dql.md) below assumes that the stored event times are displayed in UTC+8. Use the time zone of your data when adjusting the bounds.

```sql
SELECT dtEventTime, SetID, AppID, ZoneID, iIP, Pid,
       ReqSucNumPerMin, ApiConnectTcaproxyCount
FROM example_OverallRunStatus_Data
WHERE dtEventTime >= '2020-02-11 13:05:00'
  AND dtEventTime <  '2020-02-11 13:06:00'
  AND SetID = '3' AND AppID = '1' AND ZoneID = '2'
  AND iIP = '192.0.2.2' AND Pid = '1912'
ORDER BY dtEventTime
```

With just the two test inputs, expect exactly one row. The second record occurs at the exclusive upper bound of the query.

| dtEventTime (UTC+8) | SetID | AppID | ZoneID | iIP | Pid | ReqSucNumPerMin | ApiConnectTcaproxyCount |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2020-02-11 13:05:44 | 3 | 1 | 2 | 192.0.2.2 | 1912 | 247 | 4 |

If the row is missing, compare the raw timestamp, its unit and the query time zone. Check the cleaning output and storage status before changing the query filters.

### Aggregate the data

If the cleaned table already contains one value per target and monitoring interval, use it directly. For a fixed window or a different grouping, create a real-time calculation. Use a separate flow for each of the three input tables when their schemas differ.

#### Connect the nodes

In **Data Development**, select the project and create a flow. Check that the project can use the cleaned input table. If the table is missing, select **Apply for Business Data** on the source node and check [project data access](../../../../../BK-Base/3.10/UserGuide/user-guide/auth-management/data.md). Connect the nodes in the order below and substitute your actual table IDs.

| Node | Select or configure | Check before continuing |
| --- | --- | --- |
| Source → Stream Source | `example_OverallRunStatus_Data` | The preview has the five dimension fields, two counts and the correct event time. |
| Processing → Stream Processing | The SQL below and a one-minute window | Set the output table to `example_OverallRunStatus_1m`. |
| Sink → MySQL | The processing node's result table and an available cluster | The sink stores the aggregated rows and the project can query them. |

![BKBase canvas linking a stream source, processing node and storage sink](../../assets/monitor-312/examples/bkbase-stream-processing.png)

*The [BKBase canvas example](../../../../../BK-Base/3.10/UserGuide/user-guide/dataflow/stream-processing/concepts.md) shows an HDFS sink. For this walkthrough, connect the processing node to the [MySQL sink](../../../../../BK-Base/3.10/UserGuide/user-guide/dataflow/components/storage/mysql.md).*

#### Set the window and grouping

Configure the window on the **Stream Processing** node as shown in the [BKBase quick start](../../../../../BK-Base/3.10/UserGuide/quick-start/dataflow.md). The SQL groups rows **within** each window. Running the SQL alone over the entire table would combine different minutes.

| Setting | Value for this example | Effect |
| --- | --- | --- |
| Time basis | `dtEventTime` from the cleaning rule | Assign each row by the time the event occurred. |
| Window Type | **Scroll** | Each record belongs to a single, non-overlapping window. |
| Frequency | **60Second** | Start a new window every minute. |
| Waiting Time | **None** | The example assumes in-order delivery with no extra wait. |
| Whether to calculate delayed data | Unchecked | The example expects one output per group and window. |

![Stream Processing settings with Scroll selected, a 60-second frequency and no waiting time](../../assets/monitor-312/examples/bkbase-minute-window.png)

Use the following query in the processing node. Keep `dtEventTime` out of `GROUP BY` so that timestamps within one minute do not split a single target into multiple groups.

```sql
SELECT SetID, AppID, ZoneID, iIP, Pid,
       SUM(ReqSucNumPerMin) AS ReqSucNumPerMin,
       SUM(ApiConnectTcaproxyCount) AS ApiConnectTcaproxyCount
FROM example_OverallRunStatus_Data
GROUP BY SetID, AppID, ZoneID, iIP, Pid
```

The grouping fields identify the process. The two sums are metrics. To monitor a whole host instead, remove `Pid` from both the projection and grouping and confirm the counts are additive across processes. Avoid timestamps, random hashes and auto-incrementing IDs as grouping keys.

A full source can also expose `ApiMaxOnUpdateIntervalPerMin`, `AvailableTcapdirNum`, `ApiConnectTcaproxyErrNumPerMin`, `RespSucNumPerMin`, `RespWarnNumPerMin` and `RespErrNumPerMin`. Map each field before using it. Choose the aggregation according to its meaning, for example `MAX` for the longest interval and `SUM` for per-interval error counts.

#### Check the result and choose a starting point

Debug the flow with a source that contains the test records. Each [Scroll window](../../../../../BK-Base/3.10/UserGuide/user-guide/dataflow/stream-processing/stream-guide/tumbling-window.md) labels its output with the start time of the window. The record at exactly 13:06:00 belongs to the second minute.

Once both windows have closed, check the output for the same target from 13:05:00 up to, but excluding, 13:07:00. On a live stream, later records advance event time. If the second result has not appeared, check that data for the next window has arrived.

| Window start (UTC+8) | SetID | AppID | ZoneID | iIP | Pid | ReqSucNumPerMin | ApiConnectTcaproxyCount |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2020-02-11 13:05:00 | 3 | 1 | 2 | 192.0.2.2 | 1912 | 247 | 4 |
| 2020-02-11 13:06:00 | 3 | 1 | 2 | 192.0.2.2 | 1912 | 260 | 5 |

A single successful request count of `507` combines both minutes. Check the window settings and the query range. If late records are expected, choose a waiting time appropriate to the source. Enabling delayed calculation can produce additional rows for an earlier window. Account for those rows when querying the result.

Before starting the flow, check the storage connection and select a [processing mode](../../../../../BK-Base/3.10/UserGuide/user-guide/dataflow/ide/concepts.md).

| Mode | Where consumption starts |
| --- | --- |
| **Continue** | Resume from the last stopping point. On the first start, this behaves like **Head**. |
| **Tail** | Process new arrivals and skip the backlog. Use this only if the gap is acceptable. |
| **Head** | Start at the oldest cached record. Reprocessing can duplicate counts. |

After startup, verify that new records reach the output table. In Monitor, use a 60-second monitoring interval for this example.

### Configure alerts

In **Management → Alert Rules**, create a rule. Select the category for other monitored objects and add a metric. Filter the data sources by **BKBase**, select the result table you verified and choose the metric.

![BKBase selected in the data source filter with two matching metrics](../../assets/monitor-312/figures/bkbase-source.png)

For a cleaned table, `long` fields appear in the metric list and other fields in the dimension list. For a computed result table, the `GROUP BY` fields are dimensions by default.

Follow [Creating and Managing Alert Rules](./rules.md) to set the trigger conditions. Once the rule fires, open [Alarms](../alarm-analysis/alerts.md) and select the business and time range that cover the alert. Check the rule name, metric, and dimension values. If you cannot find the alert, first check for data in the result table during that period. Then check the rule’s targets and whether the rule is enabled.

For example, configure a rule on `example_OverallRunStatus_1m` that triggers when `ReqSucNumPerMin` is below 250 for one interval. Retain the five grouping fields as alert dimensions. The first example window meets the condition and the next one does not.

The sample notification below illustrates how to locate the affected process. Your notification template determines which fields appear.

```text
Rule       Low successful request count
Window     2020-02-11 13:05:00 to 13:06:00 (UTC+8)
Metric     ReqSucNumPerMin = 247 (threshold < 250)
Target     SetID=3  AppID=1  ZoneID=2  iIP=192.0.2.2  Pid=1912
```

Match the time and all five target fields against the result table before investigating the process. An interval with no row requires a separate missing-data check.

### Display the results on a dashboard

You can also plot data from the result table on a [dashboard](../data-visualization/dashboard.md).

![Alarm, Incident, Issues and Handling Records tabs](../../assets/monitor-312/alerts.png)
