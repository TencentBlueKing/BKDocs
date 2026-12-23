# Monitoring Processes with Name Matching Rules

Use the built-in dynamic process collector when a process changes ports or cannot be described by a fixed name and port in CMDB. After you deploy a collection task, `bkmonitorbeat` matches processes on each target host, collects resource usage, and optionally checks for listening ports.

## How matching works

For command-line matching, include processes that contain the required text and exclude unwanted matches. This Linux command illustrates the filtering logic. The collector performs its own matching.

```sh
ps -ef | grep "include keyword" | grep -v "exclude keyword"
```

> The listening port check for custom process monitoring supports TCP only. It cannot determine whether a UDP port is available.

## Check the plugin version

In Node Management, check the version and status of `bkmonitorbeat` on each target host. Verify that the plugin is installed and running. For installation instructions, see [Install the monitoring collector](../collectors/install.md).

## Configure collection

1. Create a data collection task under Integrations. Verify the business and enter a descriptive task name.
2. Select processes as the collection target and `Process` as the collection method. This selects the process collector automatically. The default interval is one minute. Adjust it if needed.

![New task action and the data collection list columns](../../assets/monitor-312/figures/collection-tasks.png)

![Process collector settings with PID file matching and port detection](../../assets/monitor-312/figures/process-collector.png)

3. Choose command-line matching or a PID file. For command-line matching, use the fields below. For a PID file, verify that the file on the host contains the PID of the running process.
4. Select the target hosts and deploy the task.

| Field | How to configure it |
| --- | --- |
| Include | Enter text that identifies the process. On Linux, the collector matches `cmdline`. On Windows, it matches the process name. |
| Exclude | Enter a pattern to exclude unwanted processes. For example, the regular expression `(\d+)` matches text containing digits. |
| Process name | Enter a fixed name or a regular expression. A capture group in parentheses specifies the name to report. |

### Extract a process name from the command line

For example, suppose several Java processes run on one host and use different instance directories. One of the processes has the following command line.

```text
/bin/java -Des.path.home=/data1/containers/12345/es -cp /data1/containers/12345/es/lib/* org.elasticsearch.bootstrap.Elasticsearch -d
```

With `(/containers/\d+)` as the process name pattern, the collector reports `/containers/12345`. If several processes produce the same name, adjust the capture group to include the part that distinguishes each instance.

## Verify collection

Open [host monitoring](../scene-host/host_monitor.md), select the target host, and check the names, number of matching processes, and resource metrics. If you enabled TCP port checks, verify that the listening port belongs to the expected process. For unexpected matches, review the include and exclude patterns and the process name capture group.

![CPU utilization reported by the process collector](../../assets/monitor-312/figures/process-cpu.png)

*This example shows CPU usage over time. Check the process identity and interval before comparing it with the host metrics.*

See the [process metrics reference](./process_metrics.md) for metric definitions.

![Search for a process and check its instance count, CPU, memory and runtime](../../assets/monitor-312/process-search.png)
