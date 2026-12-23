# Monitoring Hosts

Use host monitoring to check collection status, alerts, and resource usage across a business. Open an individual host to inspect its system metrics and processes.

## Prerequisites

Select the correct business. The host topology comes from the configuration management database (CMDB). If the business has no hosts in CMDB, the list is empty. To monitor processes, configure service instances and processes in CMDB first.

- [Create a business and import hosts](../../../../../CMDB/3.10/UserGuide/QuickStart/case1.md)
- [Manage processes and service instances in CMDB](../../../../../CMDB/3.10/UserGuide/UserCase/CMDB_management_process.md)
- [Install the monitoring collector](../collectors/install.md)

## Find a host in the topology

Open the host monitoring page and select a business, cluster, or module in the topology on the left. The host list on the right shows hosts in that scope. Check how many hosts have active alerts and how many exceed 80% utilization for CPU, application memory, or disk space. Use the list to identify individual hosts and review their collection status, unresolved alerts, and utilization.

![Host status cards, resource thresholds and host list columns](../../assets/monitor-312/host.png)

![Collection status and utilization for hosts with and without an Agent](../../assets/monitor-312/hostlist.png)

### Check collection status

| Status | What to check |
| --- | --- |
| Normal | Review resource usage and alerts to decide which hosts to investigate. |
| No Agent | Check that the host is managed in CMDB. Use Node Management to check or install the BlueKing Agent. |
| Unknown | Ask your administrator to investigate why the collection status is unavailable. |
| No data reported | If the Agent is installed, check whether the operating system metrics collector is installed, running, and reporting data. Redeploy the collection task if necessary. |

If utilization appears as `--`, check data collection first. A missing value cannot be treated as zero.

### Search by IP address, hostname, or node name

1. Enter an IP address, hostname, or node name above the topology. Hide empty nodes to narrow the list. If a node is missing, show empty nodes and search again.
2. Select the cluster or module. Verify the hostname and private IP address in the list. To copy addresses, select the hosts and use the copy IP action.
3. Click a hostname to open its details. To compare a metric across hosts, select at least two hosts and choose the metric comparison action.

### Example: Sort a cluster by disk space usage

Select a cluster and sort the host list by disk space usage in descending order. Investigate the highest values first. Check hosts with missing measurements separately.

![Disk Space Usage selected in Field Settings](../../assets/monitor-312/figures/host-columns.png)

![Hosts sorted by decreasing disk space usage](../../assets/monitor-312/figures/disk-ranking.png)

![Filter the host list by a field, condition and search value](../../assets/monitor-312/figures/host-filter.png)

## Inspect system metrics for one host

Click a hostname in the list or select a host in the topology. Open its system metrics and verify the host and time range at the top of the page. Browse the metric groups or search for a metric by name.

For example, when CPU utilization rises, compare the CPU utilization chart with the five-minute load average to see whether the changes occurred at the same time.

![System metrics, aggregation interval and comparison controls](../../assets/monitor-312/hostdetail.png)

### Adjust aggregation and comparison settings

| Control | How to use it |
| --- | --- |
| Aggregation interval | Set the time covered by each point. Long intervals can hide brief spikes. |
| Aggregation method | Choose how to summarize each interval. For example, MAX shows its highest value. |
| Comparison | Compare different hosts or compare the same host across time ranges. Turn comparison off to see only the current series. |
| Statistics | Show summary values for each chart. |
| Peaks and troughs | Highlight high and low points to locate changes in time. |

Before comparing charts, check their time ranges, aggregation intervals, and aggregation methods. For metric units and calculations, see the [Host Metrics Reference](./host_metrics.md).

## Inspect a process

Open the host details to review processes, ports, and resource usage. To check process definitions and interpret port status, see [Monitoring Processes Registered in CMDB](../scene-process/process_cmdb_monitor.md).

![Process names, instance counts and resource usage for a single host](../../assets/monitor-312/figures/process-list.png)

![Search for a process and check its instance count, CPU, memory and runtime](../../assets/monitor-312/process-search.png)
