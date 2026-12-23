# Dashboards

BlueKing Monitor integrates Grafana panels with monitoring data sources. Open **Dashboards**, select a folder and dashboard, and set the time range before editing a panel.

<!-- FIGURE-PENDING EN-0237 -->

Use the dashboard to group related panels, compare periods, and open the underlying data for a selected resource.

## Basic usage

### Create new views and groups


1. Add a panel. Start with a data source or choose the visualization first, then configure the query.
2. To group related panels, convert a panel to a row with **Convert to row**. Give the row a descriptive title and place the related panels under it.

<!-- FIGURE-PENDING EN-0238 -->

### View plugin

Administrators can add corresponding charts based on the version of Grafana.

### Data source plug-in

The monitoring platform provides three data source plug-ins

1. Indicator data
2. Event data
3. Log data

### Configure a metric panel

Select the metric data source and choose a metric. Set the time range and target, preview the query, and confirm the series labels before adding expressions.

<!-- FIGURE-PENDING EN-0239 -->

* Indicator selection: choose the right indicator
* Aggregation method: When there are multiple data points in one aggregation period, attention should be paid to selecting the aggregation method at this time. When the data collected is 1 minute, the aggregation period is also 1 minute, and there is only one data point, then the aggregation method is actually the same whether it is SUM MAX MIN.

     Aggregation operation methods: support SUM, AVG, MAX, MIN, COUNT, SUM(PromQL), AVG(PromQL), MAX(PromQL), MIN(PromQL), COUNT(PromQL)
* Aggregation period: The units of the aggregation period are seconds (s) and minutes (m). It also supports auto and will automatically select an adapted aggregation period based on the time range, and the query efficiency will be optimized.
* Dimension: similar to Group by
* Condition: similar to Where used to filter data
* Function: supports various function calculations
*Multiple indicators/expressions: Multiple indicators can be calculated
* Goal: is a quick IP/instance selection method
* Alias: Give each series a short name. Include a distinguishing dimension, such as the host or device name, if the query returns multiple series.

<!-- FIGURE-PENDING EN-0240 -->


### Log data source query

<!-- FIGURE-PENDING EN-0241 -->

* Index set: Select the index set of the log
* Query String: Supports native ES query syntax
* Aggregation: Select a calculation such as MAX or COUNT for a numerical result. To read individual log entries in a text panel, select RAW DATA and verify the returned timestamps and messages.

### Event data source query

<!-- FIGURE-PENDING EN-0242 -->

* Type: Custom reporting events, log keyword events
* Data name: It is the name of the data item of the corresponding type
* Query String: Supports ES’s native query syntax
* Method: Only count is provided

## Common Functions

### Alias function

Alias syntax: starting with `$`, `$header_field name`

For example: indicator id. The header is `metric` and the field name is `id`. So the whole variable is: `$metric_id` If you want to display the indicator name, it is. `$metric_name`


For example: dimension name. The header is `tag` and the field name is `device_name`, so the entire variable is: `$tag_device_name`.

<!-- FIGURE-PENDING EN-0243 -->

* Header: You can click on the help information of each box to display the name of the header.
* Field name: The name will be displayed when the mouse floats up


Chinese name | header name | alias combination method
---|---|---
Metric | metric | `$metric_id` represents the metric name
Method | formula | `$formula` represents the aggregation method
Period | interval | `$interval` represents the convergence period
Dimension | tag | `$tag_field name` such as $tag_bk_target_ip

### Common chart settings

Edit the panel and choose a visualization suited to the query. Set a meaningful title and display unit. Check the axis range and legend in the preview, then apply the panel changes and save the dashboard.

<!-- FIGURE-PENDING EN-0244 -->

### Save the dashboard time range

Set the time range in the dashboard toolbar. When saving the dashboard, select the option to save the current time range if you want it to reopen with that selection. Reopen the dashboard and check the time picker.

<!-- FIGURE-PENDING EN-0245 -->


## Advanced Features

### Extreme value

In the metric query, choose **TOP** to keep the highest values or **Bottom** to keep the lowest. Set the number of series and the aggregation method used for the ranking.

<!-- FIGURE-PENDING EN-0246 -->



These functions rank each series using its aggregate over the entire dashboard interval. For example, MAX ranks the peak value of each series, while SUM ranks the sum of its samples.

In contrast, `topk` and `bottomk` rank the series at each evaluation time. The selected series can change from one point to the next.

<!-- FIGURE-PENDING EN-0247 -->


### Sort

#### Descending order

Sort the result by the selected value in descending order to put the largest values first. Check the first series or row against its displayed value.

<!-- FIGURE-PENDING EN-0248 -->

#### Ascending order

Select ascending order to put the smallest values first. Use the same value field and time range when comparing the two orders.

<!-- FIGURE-PENDING EN-0249 -->


### Time comparison

To compare data with a certain day in the past, you can use the time offset function.

<!-- FIGURE-PENDING EN-0250 -->

Time format:

| key | shorthand |
|---|---|
| years | y |
| quarters | Q|
| months | M |
| weeks | w |
| days | d |
| hours | h |
| minutes | m |
| seconds | s |

For example: `1d 1day 1days`

To compare yesterday with one week ago, start with the same query twice and apply `time_shift` with offsets of `1d` and `7d`. Assign a distinct alias to each result and keep the aggregation interval and filters the same.


<!-- FIGURE-PENDING EN-0251 -->

[View more functions](../data-visualization/mutil_metric.md)

### Dashboard variables

Open the dashboard settings and select **Variables**. Add a variable for each choice that should be available at the top of the dashboard.

<!-- FIGURE-PENDING EN-0252 -->


For a host selector that follows the selected cluster and module, define the variables in dependency order. Preview the available values at each step.

<!-- FIGURE-PENDING EN-0253 -->


#### Configure the linkage variables of the cluster and module

First, create the `cluster` variable and use the cluster list for the current business as its source.

Enable **Multi-value** to allow several selections. Enable **Include All** if the dashboard should offer every value in the selected scope.
<!-- FIGURE-PENDING EN-0254 -->


Next, create the `module` variable. In its query, use the selected cluster ID to restrict the module list. Switch clusters and verify that the module choices change.
<!-- FIGURE-PENDING EN-0255 -->


#### Configure host

Create the `host` variable and filter its query by the selected cluster and module. The resulting list should contain only hosts in that scope.


Preview the returned host IP addresses before saving.

<!-- FIGURE-PENDING EN-0256 -->


Enable multiple selection or the option to select all hosts if needed.

Return to the dashboard. Select a cluster and module, then confirm that the host selector updates.

<!-- FIGURE-PENDING EN-0257 -->

#### Configure query condition association

Edit a panel query and use the `host` variable as the value of the host filter. Apply the change, then select a different host on the dashboard and check that the returned series change.
<!-- FIGURE-PENDING EN-0258 -->

#### Repeat a panel for selected values

In the panel settings, enable **Repeat** and select the variable that drives repetition. For example, repeat by `host`, select two hosts, and check that each panel displays a different host.

<!-- FIGURE-PENDING EN-0259 -->


### Data drill-down

<!-- FIGURE-PENDING EN-0260 -->

To open host details from a series, edit the panel and choose **Add link**. Give the link a name such as **Host Details** and enter the host monitoring URL for your deployment.

Insert the host variable into the URL where the destination expects a host identifier. Save the panel and test the link on two different series. Check that each link opens the intended host.

<!-- FIGURE-PENDING EN-0261 -->
