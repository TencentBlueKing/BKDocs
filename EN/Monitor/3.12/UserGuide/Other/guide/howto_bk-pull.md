# How to directly obtain Prometheus data

The monitoring platform supports the data reporting format of Prometheus and also provides some convenient tools, but it does not mean that the monitoring platform is fully compatible because the entire architecture is different from Prometheus and the storage is also different, so Prometheus is obtained directly. The data only gets the data exposed by the Exporter.

The server has already run Prometheus' Exporter or pushgateway or the metrics interface exposed by the service. At this time, there is no need to make any changes to the original collection plug-in. You only need to follow the following steps to access the monitoring platform.

## Preliminary steps

**How collection works**

The collector queries the metrics endpoint exposed by the service or exporter. Verify that the collection host can reach that endpoint before you create the task.

<!-- FIGURE-PENDING EN-0635 -->

**Steps**

* Step one: Make BK-Pull plug-in
* Step 2: Send and collect
* Step 3: View data
* Step 4: Configure alarms

## Step one: Make BK-Pull plug-in

<!-- FIGURE-PENDING EN-0636 -->

Create a plugin, select BK-Pull, and specify the endpoint that exposes the Prometheus metrics.

<!-- FIGURE-PENDING EN-0637 -->

Test the plugin on a collection host. Confirm that it returns the metric names and labels you expect.

<!-- FIGURE-PENDING EN-0638 -->

<!-- FIGURE-PENDING EN-0639 -->

## Step 2: Deploy the collection task

Create a collection task with the BK-Pull plugin. Check the endpoint parameters, select the collection targets, and verify the deployment status for each target. See [Set up metric collection](../../ProductFeatures/integrations-metrics/collect_tasks.md).

<!-- FIGURE-PENDING EN-0640 -->

## Step 3: View the collected data

View the data through the Inspection View of the acquisition task.

<!-- FIGURE-PENDING EN-0641 -->

## Step 4: Configure alarms

Configuring alarms reference [Policy Configuration Function Description](../functions/conf/rules.md)
