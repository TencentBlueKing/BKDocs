# Collect Prometheus Metrics with BK-Pull

BK-Pull reads metrics exposed by an Exporter, Pushgateway, or application endpoint. It reads the samples available at that endpoint and does not import a Prometheus server’s stored history.

If the service already exposes metrics, reuse the endpoint. Check its address, port, and metrics path from the host that will run the collector.

## Preliminary steps

**How collection works**

The plugin defines which endpoint to query. A collection task supplies the targets and collection interval. Each successful scrape returns metrics and labels for the inspection view.

<!-- FIGURE-PENDING EN-0282 -->

**Steps**

* Step one: Make BK-Pull plug-in
* Step 2: Send and collect
* Step 3: View data
* Step 4: Configure alarms

## Step 1. Create a BK-Pull plugin

Open the metric plugins in **Integrations**. Create a plugin, enter an ID and display name, and select the appropriate category.

<!-- FIGURE-PENDING EN-0283 -->

Select **BK-Pull** and configure the endpoint parameters. Match the host, port, and path to the endpoint exposed by your service.

<!-- FIGURE-PENDING EN-0284 -->

Choose a test host, supply the endpoint values, and run the plugin test. Check the returned metric names, dimensions, and units. Save the plugin when the output matches the endpoint.

<!-- FIGURE-PENDING EN-0285 -->

<!-- FIGURE-PENDING EN-0286 -->

## Step 2. Deploy a collection task

Open data collection in **Integrations**, create a task, and select the saved plugin. Enter the endpoint parameters and collection interval. Select the targets, review the resolved addresses, and start deployment.

<!-- FIGURE-PENDING EN-0287 -->

## Step 3: View the collected data

Open the collection task’s inspection view. Select a target and a time range that includes a successful scrape. Check the most recent sample and the labels on the series.


## Step 4: Configure alarms

Create an [alert rule](../alarm-configurations/rules.md) using the verified metric, targets, and dimensions. Set the condition and recipients.


## Verify a BK-Pull integration

If measurements are missing or unexpected, check the endpoint, plugin, and deployment in that order.

Keep the same target and metric throughout the checks so that the results are comparable.

### Check the data source

Identify the endpoint used by the collection task. Confirm that it exposes the metric you expect and that the collector can reach it.

<!-- FIGURE-PENDING EN-0288 -->

**Verification sequence**

- Check the saved plugin and its parameters.
- Confirm deployment to the intended targets.
- Inspect the returned samples.
- Compare the rule filters with the reported dimensions.

### Check the plugin definition

Find the plugin selected by the collection task. Confirm that its collection method is BK-Pull.

<!-- FIGURE-PENDING EN-0289 -->

Compare the configured endpoint values with the service’s metrics endpoint. Check for a mismatched port or path.

<!-- FIGURE-PENDING EN-0290 -->

Test with the same parameters and collector host used by the task. Check whether the response contains the expected series and label values.

<!-- FIGURE-PENDING EN-0291 -->

<!-- FIGURE-PENDING EN-0292 -->

### Check deployment

Review the task status for each target. If a target failed, inspect the failed step and correct its configuration before retrying.

<!-- FIGURE-PENDING EN-0293 -->

### Check the collected series

In the inspection view, clear any extra filters. Select the metric and group by target to identify hosts with missing samples.


### Check alert conditions

Open the [alert rule](../alarm-configurations/rules.md) and compare its target scope, dimensions, and evaluation window with the samples you verified.
