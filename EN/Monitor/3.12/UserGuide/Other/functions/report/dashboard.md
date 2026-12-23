# New dashboard

The new dashboard is very flexible, which means it also has many practical functions. These functions will be introduced one by one below.

<!-- FIGURE-PENDING EN-0575 -->

### Create new views and groups

<!-- FIGURE-PENDING EN-0576 -->

1. Create a new view. You can select data or graph first.
2. If you want to implement grouping, you can use Convert to row to achieve similar grouping functions.

<!-- FIGURE-PENDING EN-0577 -->

### View type



##### Query data panel description

* Monitoring objects: classification of data. When your data cannot be found, the monitoring object may be wrong.
* Indicator selection: choose the right indicator
* Aggregation method: When there are multiple data points in one aggregation period, attention should be paid to selecting the aggregation method at this time. When the data collected is 1 minute, the aggregation period is also 1 minute, and there is only one data point, then the aggregation method is actually the same whether it is SUM MAX MIN
* Dimension: similar to Group by
* Condition: similar to Where used to filter data
* Target selection: is a quick IP/instance selection method
* Function: It includes sorting (top bottom) and time offset for time comparison data
* Alias: Generally, the default example names are very long, so you can make good use of the alias function to make the chart look better.

### Alias function

Alias syntax: starting with `$`, `$header_field name`

For example: indicator id. The header is `metric` and the field name is `id`. So the whole variable is: `$metric_id` If you want to display the indicator name, it is. `$metric_name`

<!-- FIGURE-PENDING EN-0578 -->

For example: dimension name. The header is `tag` and the field name is `device_name`, so the entire variable is: `$tag_device_name`.

<!-- FIGURE-PENDING EN-0579 -->

### TOP or Bottom function

<!-- FIGURE-PENDING EN-0580 -->

Choose Top or Bottom and enter the number of series to retain. Verify that the results are ordered by the metric you want to compare.

### Time comparison

To compare data with a certain day in the past, you can use the time offset function.

<!-- FIGURE-PENDING EN-0581 -->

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

### Variable function

<!-- FIGURE-PENDING EN-0582 -->

There is a variable function in the settings of the dashboard. After setting the variables and matching the query conditions, the linkage effect of the variables can be instantiated. Next, configure the host query corresponding to a cluster module as an example.

#### Configure the linkage variables of the cluster and module

First configure the cluster `cluster`.

<!-- FIGURE-PENDING EN-0583 -->

Then configure the module `module`, and the query conditions in the module use the cluster ID as the condition.

<!-- FIGURE-PENDING EN-0584 -->

#### Configure host

Set the variable `host`.

<!-- FIGURE-PENDING EN-0585 -->

Multiple host selection and all conditions can be enabled

Select a cluster and module, then check whether the host selector lists the corresponding hosts. If you enabled multiple selections, test the query with more than one host.

<!-- FIGURE-PENDING EN-0586 -->

#### Configure query condition association

Using the host variable in the condition can achieve the effect of linked query

<!-- FIGURE-PENDING EN-0587 -->

### Data drill-down

<!-- FIGURE-PENDING EN-0588 -->

For a drill-down from an IP address, configure a link to the host details page. Select the IP and verify that the destination shows the same host.

Configuration method: In the view configuration, use the `Add link` function and use relevant variables in the URL

<!-- FIGURE-PENDING EN-0589 -->
