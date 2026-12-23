# Custom indicator-SDK PUSH reporting

Custom indicator reporting, PUSH through Prometheus SDK, similar to Pushgateway, only requires two steps to complete

## Access steps

* Step one: Create a Token to ensure security. On the monitoring platform, go to Integrate → Custom Indicators → Select Prometheus. After submission, the token will be created and accompanied by corresponding documentation.

* Step 2: Load the SDK application token. Just put the Token in the header or URL parameter to complete the authentication.

It is strongly recommended that the loading of configurations such as token or dataid should be configured as much as possible rather than hard-coded.

<!-- FIGURE-PENDING EN-0368 -->


## View data

After the SDK push succeeds, open **Manage** for the source and verify that the metric and labels have been discovered. Select **Visualize** in the custom reporting list or **View Data** on the metric management page. Select the target, labels, and a time range that includes the push. Check the latest sample time and value.

![Visualize and Manage actions for custom metrics](../../assets/monitor-312/figures/custom-metric-visualize.png)


Open **Explore → Metrics**, choose the same series, and check how the results are grouped. Use the dashboard sync action to save the query to a [dashboard](../data-visualization/dashboard.md).

<!-- FIGURE-PENDING EN-0370 -->


## Configure alerts for a custom metric

Open **Management → Alert Rules**. Select the reported metric and use its dimensions to limit the target scope. Preview the query, set the condition and recipients, and save the rule. When a matching alert occurs, check its target and value under **Alarms**.

<!-- FIGURE-PENDING EN-0371 -->

## Various SDK access

[SDK access instructions](../../QuickStart/sdk_list.md)
