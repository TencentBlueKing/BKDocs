# How to monitor data from the data platform

The data entering the data platform generally has the following situations:

1. A lot of data cannot be directly collected and obtained by monitoring.
2. Original data requires a lot of data calculations
3. One piece of data can be used for multiple purposes

In this case, if you want to increase the demand for monitoring, the monitoring platform can meet the alarm demand.

## Preliminary steps

**Configuration process**:

1. Data access
2. Data cleaning
3. Data storage
4. Data calculation
5. Alarm configuration
6. Monitoring dashboard

> Note: 1-4 are all functions of the data platform, and 5-6 are functions of the monitoring platform. This document explains some data relationships between the two platforms.

## Specific configuration method

The following specific configuration method is introduced using the `TcaplusAPI` statistical indicator as an example.

### Requirement background

Tcaplus is a platform service. We hope to add operational data statistics to the code called by the API. For example: the indicators are the number of requests and latency; the dimensions are clusters, business, game areas, tables, machines, processes, etc.

* Q: Why can't it be collected actively through logs or collection plug-ins?
     * The process instance startup on a machine changes dynamically, such as: opening a game room
* Q: Why must we enter the data platform first instead of reporting directly through monitoring?
     * Because there are 150 indicators in the data collected by a business, but only 30 are used for alarms. Other indicators are required for operational analysis.
     * The data is massive data, and reporting through TCP ensures access and storage of massive data.

The service defines the metrics in XML and separates them into three kinds of statistics.

<!-- FIGURE-PENDING EN-0618 -->

* There are three categories of statistical indicators:
* OverallRunStatus overall statistics
* AccessStatistic Statistics of each access point
* TableStatistic table statistics

In the api instance, the values of each indicator are counted every **cycle (1min)** and reported to iData via TCP. The following is an example of data reported by OverallRunStatus (AccessStatistic is similar to TableStatistic, here is a small part of the data as an example):

```html
dataId=17140&tm=1581397544622&dt=1581397544013&
cnt=1&NodeIP=10.0.0.1&rt=1581397544391&
m=5&messageId=10.0.0.1#1912#1581397544354&bid=b_ieg_tcaplusapi|__tablename=OverallRunStatus&
Timestamp=1581397544&Buzid=0&Logid=0&
AppID=70&ZoneID=2&iIP=10.0.0.1&
CalComplexReadAverageLatencyResCount=234&SimpleWriteRespSuccLatencyHighNumPerMin=0&SimpleWriteRespSuccLatencyCustomizedNumPerMin=0&
SimpleWriteTimeoutNumPerMin=0&ReqSucNumPerMin=247&ApiFieldNotExistErrNumPerMin=0&
ComplexReadRespSuccLatencyLowNumPerMin=234&TcapsvrSystemErrNumPerMin=0&WriteRespWarnNumPerMin=0&
ApiConnectTcaproxyCount=4&WriteReqErrNumPerMin=0&ReadRespWarnNumPerMin=0&
```

* Metrics: such as CalComplexReadAverageLatencyResCount ApiConnectTcaproxyCount
* Dimension information includes user-defined: SetID, AppID, ZoneID, ProcessInfo
* Dimension information includes default built-in: NodeIP, bid, iIP

### Data access

Select the source business on the data platform after verifying that the raw TCP reports have arrived.

<!-- FIGURE-PENDING EN-0619 -->

Connect the three sources and compare their names with the table names in the incoming reports.

<!-- FIGURE-PENDING EN-0620 -->

### Data cleaning

For each source, parse the incoming text into individual fields. For `OverallRunStatus`, retain the measurements you want to aggregate and the dimensions that identify each target.

<!-- FIGURE-PENDING EN-0621 -->

Inspect a cleaned record. Verify that the numeric values match the original report and that the target dimensions are present.

<!-- FIGURE-PENDING EN-0622 -->

### Data storage

Configure a destination table for the cleaned records from each source.

> Note: Current monitoring only supports the warehousing data of MySQL and Tspider. Druid is still being adapted.

<!-- FIGURE-PENDING EN-0623 -->

Open the storage details and check the destination table.

<!-- FIGURE-PENDING EN-0624 -->

Query that table for the reporting period. Confirm that the stored values match the cleaned records.

<!-- FIGURE-PENDING EN-0625 -->

### Data calculation

How can indicators and dimensions be discovered through monitoring? There are two ways:

First: Clean the table, simple indicator and dimension identification principles: data type is the indicator, string type is the dimension

> Note: If the dimensions set in the cleaning table can meet the needs, the data calculation step can be skipped.
> Clean the table. If the data is delayed and needs to be aggregated, create a calculation using the data.
> Data index: Whether the data platform has an index affects query efficiency


Second: Convert the data into a result table through data calculation. The default group by fields are dimensions.

Data Computing For some complex computing requirements, data computing can also be used to meet some requirements for data aggregation.

Configure one calculation job for each source table. Select the input table, group by the dimensions required for alerts, and write the aggregates to the result table.

<!-- FIGURE-PENDING EN-0626 -->

<!-- FIGURE-PENDING EN-0627 -->

> Note: There is a **Statistical Frequency** at the bottom of the window example. The default is 60 seconds, which is the aggregation period of data calculation. This **Statistical Frequency** corresponds to the **Monitoring Period** in the monitoring.

```SQL
select SetID, AppID, ZoneID, iIP, Pid,
   SUM(ApiMaxOnUpdateIntervalPerMin) as ApiMaxOnUpdateIntervalPerMin,
   SUM(AvailableTcapdirNum) as AvailableTcapdirNum,
   SUM(ApiConnectTcaproxyCount) as ApiConnectTcaproxyCount,
   SUM(ApiConnectTcaproxyErrNumPerMin) as ApiConnectTcaproxyErrNumPerMin,
   SUM(ReqSucNumPerMin) as ReqSucNumPerMin,
   SUM(RespSucNumPerMin) as RespSucNumPerMin,
   SUM(RespWarnNumPerMin) as RespWarnNumPerMin,
   SUM(RespErrNumPerMin) as RespErrNumPerMin,
  from 399_OverallRunStatus_Data
GROUP BY SetID, AppID, ZoneID, iIP, Pid
```

After data calculation: the fields grouped by become dimensions by default. For example: `SetID, AppID, ZoneID, iIP, Pid` will become dimensions, and other `ApiMaxOnUpdateIntervalPerMin,AvailableTcapdirNum`, etc. are indicators

> Note: Pay attention to the syntax format, which is consistent with the SQL of MYSQL.

Check whether the result table of data calculation has data:

<!-- FIGURE-PENDING EN-0628 -->

**Precautions**:

1. The data processing mode of dataflow is selected from **tail**, which can quickly get the latest data. Once there is too much historical data, it will be difficult to generate the latest data. At this time, the currently configured alarm policy may not have alarms, and the view may not have any alarms. chart.
2. Pay attention to the SQL syntax format.
3. Consider the choice of `group by` dimensions, such as Time or random hash values, meaningless auto-incrementing IDs, are not suitable for dimensions. Dimensions will be displayed in the alarm notification, so choosing meaningful dimensions will help you quickly locate and view dimensions, such as area and system dimensions.
4. There is no need to consider the time field in the original data, such as the `TimeST` field added in the report. During data calculation, `dtEventTime` is used for periodic aggregation and calculation.

<!-- FIGURE-PENDING EN-0629 -->

### Alarm configuration

Open monitoring application

Configure alarms in the following path: Navigation → Monitoring Configuration → Policy → New. First configure the indicator items to be alarmed:

* Monitoring objects: select other
* Add monitoring indicators and select the corresponding result table data and indicator items in the data platform

<!-- FIGURE-PENDING EN-0630 -->

> Note: There are two ways to monitor and identify indicator dimensions:
> First: Clean the table and set dimensions. The long type will appear in the indicator list, and the others will appear in the dimension list.
> Second: convert the data into a result table through data calculation. The default group by fields are dimensions.

For more operations, see [Introduction to Policy Configuration Functions](../functions/conf/rules.md)

Configure the alarm policy. After the alarm calculation complies with the policy, an alarm event will be generated. For more information, see [Event Center Function Introduction] (../functions/analyze/event.md)

Use the dimensions in the notification to identify which target triggered the rule.

<!-- FIGURE-PENDING EN-0631 -->

### Monitoring dashboard view

The calculated result table data can also be displayed in charts on the monitoring dashboard.

View more Introduction to Dashboard Functions
