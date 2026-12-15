# Add-ons

Add-ons provide extended capabilities for clusters, such as component installation, metric collection, log collection, and monitoring. The following menus are included:

| Menu | Description |
| --- | --- |
| Cluster Tools | Enable, configure, update, and uninstall the cluster components provided by the platform |
| Metrics | Configure collection rules for custom business metrics |
| Log Collection | Configure collection rules for container logs, integrated with the BlueKing log platform |
| Monitor | Jump to the BlueKing monitoring platform to view container monitoring |

> Note: Whether each menu is displayed depends on the platform feature flags.

## Cluster Tools

Cluster Tools shows the cluster components provided by the platform as cards, for example the BlueKing monitoring collector, the log collector, GameWorkload (GameDeployment / GameStatefulSet), and bcs-ingress-controller.

1. Select a cluster at the top of the page.
2. Find the component, enable it, enter the values as needed, and confirm. After it is enabled, the card shows **Deployed**.
3. The following operations are available for a deployed component:
    - **Config**: Some components provide a dedicated configuration page.
    - **Upgrade**: Modify the values or upgrade the version. The changes in the values are shown before submission. Since version 1.31, the rendered manifests can also be compared when a component version is upgraded, so you can confirm before updating.
    - **Uninstall**: Uninstall the component from the cluster after confirmation.
4. If enabling or updating a component fails, check the failure information and enable it again.

Container monitoring and Pod monitoring charts rely on the BlueKing monitoring collector, and log search relies on the log collector. Enable the corresponding components for the cluster in Cluster Tools first.

## Metrics

Metrics management collects the Prometheus-format metrics that your business exposes over HTTP and reports them to the BlueKing monitoring platform.

Click **Create Metric** and enter the following information:

- **Name**, cluster, and namespace
- **Service**: The Service that exposes the metrics (the Service must have labels)
- **Label**: Associate at least one label
- **PortName**: The name of the metrics port
- **Metric path** and **metric params**
- **Collect period (s)**
- **Maximum samples allowed**: The maximum number of samples allowed in a single collection

After creation, collection rules can be edited and deleted. Batch deletion is supported.

## Log Collection

Log collection sends the standard output of containers or log files in containers to the BlueKing log platform. The log collection component must be enabled in Cluster Tools first.

Click **Create** and enter the following information:

- **Collection item name** and **data name**: The data name is associated with the index and data source name in the log platform.
- **Container range**: Select the containers to collect from by namespace, workload, container name, labels, and other conditions. All selected ranges can be combined; if all namespaces are selected, add at least one range.
- **Collection object**:
    - **Standard output**
    - **File in container**: Enter the **log path** (only the `*` and `?` wildcards are supported) and the **log character set**.
- **Log type**: Single-line log file, or multi-line log file (enter the beginning-of-line regular expression, and set the maximum number of matched lines and the maximum duration).
- **Filter content** (optional): To reduce transmission and storage costs, part of the content can be filtered out with a string filter or a delimiter filter. Filtering is disabled by default.
- **Additional log labels** (optional): Labels attached to the collected logs.

After a rule is created, it can be **enabled**, **disabled**, **retried**, edited, and deleted, and you can jump to the log platform to search the logs.

## Monitor

Clicking **Monitor** jumps to the container monitoring page of the BlueKing monitoring platform, where you can view the monitoring data of clusters, nodes, workloads, and Pods, and configure alert policies.
