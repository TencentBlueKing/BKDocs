# Basic usage of collection tasks

The purpose of collection configuration and collection tasks is to collect data from the source of monitored objects. The collection uses either built-in collection capabilities or user-created plug-ins.

## Preliminary steps

**How collection works**

A task combines a plugin, its runtime parameters, a collection interval, and a set of targets. Once the configuration is deployed, select **Visualize** to verify that the task is collecting measurements.

<!-- FIGURE-PENDING EN-0354 -->

**Navigation path**: Navigation → Integration → Data Collection → New

## List of main functions

* Collection parameters support variables
* Dynamic collection based on business topology
* Visualize
* Plug-in upgrade
* Collection status

## Function Description

### Collection configuration list

Select the business and open data collection under **Integrations**. Check the task name, plugin, and status. Select a summary count to narrow the list to affected tasks.

<!-- FIGURE-PENDING EN-0355 -->

**Statistics Description**:

1. Enabled configuration: Displays collection tasks that are still in effect
2. Deactivated configuration: The collection configuration can be deactivated. The number of configurations after deactivation
3. **Affected targets** counts IP addresses or instances with collection errors. Select the count to filter the list, then open a task to identify the affected targets.
4. Target to be upgraded: After the plug-in is changed, major version changes will prompt that an upgrade is required, otherwise editing and other operations cannot be performed. The target data here is IP/number of instances.

> Note:
> 1. Statistical data can be clicked to filter, and then clicked again to cancel filtering.
> 2. Log collection is a capability of the log platform used, and interface interaction is temporarily not available in "New"

### Create new collection

**Step 1. Set up the task**

Enter a descriptive task name, select the collection object and plugin, and supply the plugin parameters. Choose an interval that matches the frequency at which the metric changes.

<!-- FIGURE-PENDING EN-0356 -->

* Collection cycle: The default is 1 minute. Data can be collected for 2 minutes and 5 minutes, or data can be collected for 10 seconds and 30 seconds. The chart class will be compatible with the collection cycle display. Note that the monitoring period set by the policy should be consistent with the collection period.
* Exporter needs to set the port where Exporter starts
* You can use CMDB variables to fill in parameters. The applicable scenario is that the parameter content is different and the processing logic is different. For example, the monitored process ports are different, the roles are different (master slave), etc. See [How to implement multi-instance collection](./multi_instance_monitor.md) for details

**Step 2: Select target**


<!-- FIGURE-PENDING EN-0357 -->

Select a fixed set of hosts or service instances for a static task. For a dynamic task, select a node in the CMDB topology so the target list follows membership changes. Review the selected targets before deployment.

> Note: The minimum granularity corresponding to the host is IP, and the minimum granularity corresponding to the service is service instance instance.

**Step Three: Collection and Distribution**

Start deployment and review the result for each target. Expand a failed target to identify the step that failed and read its error message.

If it fails, you can view the specific details and retry in batches. You can also quickly roll back while editing.

<!-- FIGURE-PENDING EN-0358 -->

**Step 4: Complete**

After deployment, select **Visualize** to check the collected data or **Rules** to configure alert conditions.

<!-- FIGURE-PENDING EN-0359 -->

### View collected data

Check both the metric samples and the task status.

* 1) Visualize
* 2) Check running status

![Enabled and disabled Visualize actions in the task list](../../assets/monitor-312/figures/collection-visualize.png)

**1) Verify metric samples**

In the task list, select **Visualize** to [view the collected data](../data-visualization/data_quick_view.md). If the button is disabled, check whether the task has stopped. Select a target and metric. Set a time range that covers at least one full collection interval after deployment. Check the timestamp and value of the latest sample to verify that the target is reporting.

<!-- FIGURE-PENDING EN-0361 -->

**2) Running status check**

Open the running status for the affected task and select a host or service instance with a reported issue. Check the deployment result and plugin status, then compare the latest sample time with the expected collection interval.

<!-- FIGURE-PENDING EN-0362 -->
