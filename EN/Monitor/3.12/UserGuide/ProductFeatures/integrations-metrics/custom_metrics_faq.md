# Custom indicator reporting-FAQ

### The difference between custom events and custom indicators

Custom events are similar to string alerts and support multiple dimensions. Custom indicators are equivalent to the time series data collected by prometheus.

### How to apply for permission before experiencing the function

It mainly applies for data reporting and data viewing, as well as policy addition and other functions.

### The report was just successful, why don’t I see the data?

After the request succeeds, the platform still needs to discover new metrics and dimensions. Initial discovery may take about five minutes. Check **Manage** to see whether the metric and dimensions appear, then query the sample you sent. If the metric is listed but the query returns no data, check the target, dimension filters, and sample timestamp.

### Where can I view custom reported indicator data?

Select **Visualize** in the custom reporting list or **View Data** on the metric management page. Choose a time range covering the report and verify the target, metric, dimensions, and latest sample value.

It can be obtained through metric selection in both data retrieval and dashboard.

### What are the differences between different customized reporting methods?

There is a frequency limit for HTTP reporting, mainly to solve the problem of not wanting to install an agent.

Both the command line tool and the SDK rely on the agent and bkmonitorbeat plug-ins, so the performance will be good.

### Does the SDK accumulate values across requests?

For the shared-memory SDK in this example, choose the operation that matches the metric. `Metric_Set_API` replaces the existing value for a metric and its dimensions. `Metric_Add_API` adds to that value. For a request count, add one for each request. For a current reading, set the latest value. Both calls return zero on success and a nonzero value on failure.

<!-- FIGURE-PENDING EN-0363 -->


### What is the resource usage of custom reports?


There will be certain restrictions on the number of indicators and dimensions reported.

for example:

- Up to 1,000 reports within 1 minute
- The number of indicators & dimensions reported at a time is limited to less than 10, and the name and value are limited to 128 characters, so a single piece of data is about 5k, (128+128+128+128)*10
- It is expected to apply for about 5M shared memory space

### Do I need to apply for a feature ID when adding new indicators?

You only need to apply for a data ID for the first time. You can no longer apply for a feature ID when the indicators increase later. It is recommended that indicators under the same type of management apply for a data ID. It is not good to have a data ID for all indicator data because it is similar. If they are all crammed into one table, too much data and different dimensions will have an impact on data query and management.
