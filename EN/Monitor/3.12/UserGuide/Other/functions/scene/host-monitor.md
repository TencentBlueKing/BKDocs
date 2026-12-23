# Host monitoring

Host monitoring is a scenario specially customized for viewing host and process-related information. In this scenario, host-related information can be quickly obtained.

## Preliminary steps

When the CMDB under this business does not have a host, the data monitored by the host is empty. Therefore, you must first learn how to add a host and add process information, service instance information, etc. in the CMDB.

* Create a business and import hosts
* How CMDB manages processes and service instances
**working principle**:

For operating system metrics, check that the host has an Agent and that its default collector reports CPU, memory, and disk measurements.

<!-- FIGURE-PENDING EN-0602 -->

For process data, verify the process definition in the CMDB, then check the matching host in the process view.

<!-- FIGURE-PENDING EN-0603 -->

For system events, select the host and the reporting interval when inspecting the collected events.

<!-- FIGURE-PENDING EN-0604 -->

> Information: System events refer to operating system events collected by monitoring by default.

**Main configuration process**:

* (1) Configure the platform to add machines and configure business topology and process information
* (2) Deliver collection configuration (automatic)
* (3) Check the host monitoring page to see if there is data reported

## List of main functions

* Host information overview
* Host perspective (operating system indicators)
* Process perspective (process indicators)
* Generate system events

## Function Description

### Host list page

<!-- FIGURE-PENDING EN-0605 -->

* **Basic summary information**: Number of hosts with unrecovered alarms, number of hosts with CPU usage exceeding 80%, number of hosts with application memory usage exceeding 80%, number of hosts with disk IO exceeding 80%
* **Host list actions**
     * **Collection and Delivery**: If the Agent is not installed, you need to install the Agent first from the node management or CMDB. If there is "no data reporting", you can use the collection and delivery button to trigger the delivery and installation of the collector.
     * **Indicator Comparison**: Select different hosts to quickly compare the same indicators.
     * **Copy IP**: IPs can be copied in batches, and the copied IPs can also be used in search conditions in a consistent format.
* Search conditions and field selection: There are a variety of search conditions available.

> Note: Do you want to check the host through the business topology? Selecting the cluster module in the search can achieve the effect of querying by business topology.

* **Pinning function**: You can pin the host you follow to the top, and the subsequent sorting is also the sorting within the top.
* **Collection status**: There are several statuses as follows:
     * Normal: Data collection is normal
     * Agent is not installed: If there is no Agent, there will be no data. The collection function of Agent monitoring must be installed on the CMDB and node management before it can be used.
     * Unknown: If the status cannot be determined, please contact the administrator. less seen
     * No data reporting: It means that the Agent is installed. Basereport may not be installed or is abnormal. You can try "Collect and Deliver" to reinstall the default collector installation of the host-operating system.
* **Unrecovered Alarms**: Unrecovered alarms are alarm events of related hosts that have not been recovered in the current event center.
* **Application memory usage**: In addition to memory usage, there are other fields that can be selected

<!-- FIGURE-PENDING EN-0606 -->

* **Process Information**: The name of the process configured in the CMDB and a simple status. Red represents an exception. Click to enter to view.

#### Scenario 1: Sort hosts in a cluster by disk usage

Filter the host list by the target cluster. Display disk usage and sort the column in descending order to find the busiest disks.

<!-- FIGURE-PENDING EN-0607 -->

#### Scenario 2: Compare host metrics

Select the hosts in the list, open the metric comparison, and choose one metric and a common time range. Compare the same series across the selected hosts.

<!-- FIGURE-PENDING EN-0608 -->

### Host details page

<!-- FIGURE-PENDING EN-0609 -->

* **Host Perspective**: Mainly looking at the indicators at the host-operating system level. Such as CPU MEM DISK, etc. View details [Host-Operating System-Metrics](../addenda/host-metrics.md)
* **Process Perspective**: Mainly looking at process-level indicators. For details, view [Host-Process-Metrics](../addenda/process-metrics.md)
* **View Control**: The views of the host scene are relatively simple, mainly to meet the needs of out-of-box use. If you want to make complex charts, you can directly add them to the dashboard.
* **Associated information**: Host-related information, associated alarm events and policy information.
* **Process Monitoring Configuration Indicators**: Because process monitoring relies on the process configuration information of CMDB, you need to be familiar with How CMDB manages processes

### Advanced

In addition to collecting operating system indicators and process indicators, the basereport collector also reports system events. There are currently 7 built-in system events [Host-Operating System-System Events](../addenda/host-events.md)

<!-- FIGURE-PENDING EN-0610 -->
