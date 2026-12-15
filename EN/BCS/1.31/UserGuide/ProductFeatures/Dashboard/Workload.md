# Workloads

The **Workload** category of the Dashboard is used to view and manage the Deployments, StatefulSets, DaemonSets, Jobs, CronJobs, and Pods in clusters. Resources can be managed here in one place regardless of whether they were deployed with Helm, template files, kubectl, or other methods.

## Resource List

After a view (cluster and namespace) is selected, the list shows the workloads of the selected type with their name, namespace, images, status, and more.

- For resources deployed from template files or Helm, the creation source shows the template name or chart name and the version.
- Column widths can be adjusted, and the platform remembers the widths you set.

## Create and Update Resources

- **Create**: Click **Create**. **FORM Mode** and **YAML Mode** are supported.
    - Form mode configures the resource in a form and suits common scenarios.
    - YAML mode lets you edit or **upload** YAML directly and provides an **example** for reference.
    - Form mode can be switched to YAML mode. After you switch to YAML mode and submit the changes, the resource can no longer be edited in form mode.
- **Update**: Click update in the list or details. After making changes, click **Diff** to compare them, and then submit. An update performs a Replace operation, so conflicts may occur if several people edit at the same time.
- **Delete**: Delete the resource after confirmation.

## Resource Details

Click a resource name to open its details, where you can view the basic information, Pod list, events, labels, annotations, and YAML. Version 1.31 adds the following capabilities to the details page:

- **Scale**: Adjust the number of **instances** directly on the details page.
- **Open in a new page**: Open the resource details in a new browser page, which makes it easier to compare several resources.

Other common operations:

| Operation | Description |
| --- | --- |
| Restart | Rebuilds all Pods of the resource step by step according to the update strategy. The in-place update strategy does not support restart |
| Update record | View the images, updater, and creation time of historical revisions, with **version comparison** and **rollback to this version** |
| Reschedule | Deletes the selected Pods so that the controller recreates them. Batch operations are supported |
| View YAML | View the complete YAML of the resource |

## Pod Details

Click a Pod name in the Pod list to open the Pod details:

- **Containers**: Container name, status, image, restart count, start time, last state (exit code and reason), command, environment variables, resource limits, and more.
- **Events**: Version 1.31 embeds the event query of the monitoring platform in the Pod details, which helps troubleshoot problems together with monitoring data. Some clusters (for example, shared clusters) do not support monitoring events; what is shown on the page prevails.
- **Logs**: View real-time container logs, with options to show timestamps, view the logs of the last restart, and download logs. After the log collection component is installed in the cluster, you can jump to the log platform for standard output search and file log search.
- **WebConsole**: Enter a container to run commands. initContainers can be selected. See [WebConsole](../Others/Webconsole.md).

### Pod Monitoring

The Pod details provide monitoring charts for CPU, memory, network, disk IO, and more. In version 1.31, CPU monitoring supports switching between the following metrics:

| Metric | Description |
| --- | --- |
| CPU usage | CPU usage percentage per core. 100% means one core is fully used, and 200% means two cores are fully used |
| CPU request usage | The percentage of CPU cores actually consumed relative to the requested cores. This metric may exceed 100%, which means the actual CPU usage exceeds the requested CPU resources |
| CPU limit usage | The percentage of CPU cores actually consumed relative to the limit, generally within 100% |
| CPU peak usage | Peak CPU usage percentage per core, which reveals momentary high load that averages hide |

> Note: Monitoring data relies on the BlueKing monitoring collector. If the collector is not installed in the current cluster, the page prompts you to install it in **Add-ons > Cluster Tools**.

## Permissions

Viewing and operating resources requires the resource permissions of the cluster or namespace in BlueKing IAM. When the current user has no permission to view some resources, the page provides an entry to apply.
