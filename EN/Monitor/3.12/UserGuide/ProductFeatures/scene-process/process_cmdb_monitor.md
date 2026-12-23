# Monitoring Processes Registered in CMDB

Define the processes that should run on each host in the configuration management database (CMDB). Check the collector in Node Management, then verify process status, ports, and alerts in BlueKing Monitor. If service instances already exist, start by checking their process definitions.

## 1. Configure processes in CMDB

### Manage similar instances with templates

Use templates when processes share port settings, executable paths, and argument matching rules. For instances with different settings, maintain each process definition on the corresponding service instance.

1. **Create a service template.** Select the service category and add the processes to monitor. Use the field descriptions below.
2. **Create a cluster template.** Organize service templates by module and verify the mapping between modules and services.
3. **Create the cluster.** Use the cluster template and check the modules and hosts in the business topology.
4. **Inspect the service instance.** Select the target host. Verify that its service instance contains the expected process, port, and matching rules.

<!-- FIGURE-PENDING EN-0416 -->

### Verify the process definition

1. In CMDB, open **Business → Business Topology**. Select the business, expand the cluster (set) in the topology tree and choose the module that owns the process.
2. In **Host List**, identify the host by its ID or its private address and network area. Select **Service Instance** beside **Host List** and locate the instance on that host. A host can belong to more than one module, so check the module as well as the address.
3. Expand the instance and open the process settings. Check the name, alias and listening information. Add labels if needed. If a [service template](../../../../../CMDB/3.15/UserGuide/Feature/ServiceTemp.md) manages these fields, check the template and its synchronization status before changing a shared definition.

![Business Topology in CMDB with Service Instance beside Host List](../../assets/monitor-312/examples/cmdb-service-instance.png)

*The [CMDB example](../../../../../CMDB/3.15/UserGuide/QuickStart/case1.md) shows Host List selected. Switch to Service Instance to inspect the processes in the selected module.*

| Field | What to enter |
| --- | --- |
| Process alias | Required. Use a recognizable service name to distinguish processes in the host details. |
| Process name | Required. Enter the executable name. On Linux, run `readlink -f /proc/${pid}/exe` to find the executable path. |
| Startup argument matching rule | Optional. If several Java or Python processes share an executable, choose arguments that uniquely identify the target process in `cmdline`. |
| Bind IP, port, and protocol | Optional. When specified, these fields must match the address, port, and protocol the process listens on. |

#### Example: Distinguish two Java processes on one host

Suppose the `orders` module has an API and a background worker on the same Linux host. The following are example command lines. Both use the executable `java` and the file name `app.jar`.

```text
/usr/bin/java -jar /opt/orders-api/app.jar
/usr/bin/java -jar /opt/orders-worker/app.jar
```

On the host, compare the executable and startup arguments for each PID. The commands below print the executable name and the argument immediately after `-jar`. Replace `1234` with the PID you want to inspect. For the first command line, expect `java` and `/opt/orders-api/app.jar`.

```sh
pid=1234
exe=$(readlink -f "/proc/$pid/exe") && basename "$exe"
tr '\000' '\n' < "/proc/$pid/cmdline" | awk 'previous == "-jar" {print; exit} {previous = $0}'
```

Use the stable directory in the argument to distinguish the two processes. A rule that matches only `app.jar` would select both. A PID can change after a restart.

Assume that the API listens on TCP port 8080 on the host's first private address. The worker has no listening socket. Enter these values in the corresponding [CMDB process definitions](../../../../../CMDB/3.15/UserGuide/UserCase/CMDB_management_process.md).

| CMDB field | API process | Worker process |
| --- | --- | --- |
| Process alias | `orders-api` | `orders-worker` |
| Process name | `java` | `java` |
| Startup argument matching rule | `/opt/orders-api/` | `/opt/orders-worker/` |
| Port check | Enabled | Disabled |
| Bind IP | **First private IP** | Leave unset |
| Port | `8080` | Leave unset |
| Protocol | `TCP` | Leave unset |

Verify that each rule selects exactly one intended instance. Check the API's listening address and port against the running service. If the service binds to another address, use that address in CMDB. Keep the worker's process check enabled even though its port check is disabled.

<!-- FIGURE-PENDING EN-0419 -->

For more examples, see [Process configuration scenarios](./process_cases.md).

## 2. Install and check the collector

In Node Management, verify that the Agent is online and `bkmonitorbeat` is installed and running on the target host. See [Install the monitoring collector](../collectors/install.md).

CMDB pushes process changes to the Agent. The collector updates its targets when it detects a change to the local `hostid` file. Allow about two minutes for delivery and about five minutes for the port information to refresh in the console. Check the actual configuration on the host and the latest reporting time.

## 3. Verify processes and ports

Open [host monitoring](../scene-host/host_monitor.md), select the host, and open its process details. Check the process names and instance count, then select a process to inspect its ports and resource usage.

![Process runtime, instance count and port fields in Process Details](../../assets/monitor-312/figures/process-details.png)

*The sample has one instance. A dash in the port field means that no value is shown. Check the port separately.*

| Item | What to check |
| --- | --- |
| Process | Green indicates a healthy process. If you expect one instance but see several, narrow the startup argument matching rule. |
| Port | Green indicates a healthy status, red indicates an abnormal status, and gray means no recognized status is available. Color alone cannot tell you whether a port is unbound, in use by another process, or affected by another issue. |
| Resource usage and performance | Check for gaps in the charts over the selected time range. If measurements are missing, check the collector and data delivery. |

On a host, all ports in a group of processes with the same name share one process-level health status. If several ports appear red, check each port’s listening address, protocol, owning process, and collection details to identify the affected port.

![CPU, memory and file descriptor trends for a process](../../assets/monitor-312/figures/process-metrics.png)


![Search for a process and check its instance count, CPU, memory and runtime](../../assets/monitor-312/process-search.png)

## 4. Configure and verify an alert

1. Select the process metric or port event to monitor. Specify the alert condition, targets, and recipients. See [Process metrics](../../Other/functions/addenda/process-metrics.md) and [Create an alert rule](../alarm-configurations/rules.md).
2. Verify that the rule covers the host running the instance. Select a time range with a known issue and search for the rule and target in [alert events](../alarm-analysis/alerts.md).
3. Compare the alert time, host, process, and port with the collected data. If there is no alert, check the condition and measurements before concluding that the rule works.

## Frequently asked questions

### Why is a registered process reported as missing?

Confirm that the process is running on the target host. Check its executable name and startup arguments. Disabling the port check leaves the process check in place. The collector still expects to find the process registered in CMDB.

### Why is a correctly configured port reported as missing?

Check the actual listening address, protocol, and port. For IPv6, verify that the deployed CMDB and collector versions support the address. Compare the host's `hostid` file with the CMDB settings to check for a delivery delay. The collector cannot obtain port information for a missing process.

### Where are the local configuration files?

The following paths are common examples. Check the Agent and collector startup arguments for the paths used by your installation.

| File | Linux | Windows |
| --- | --- | --- |
| Host and process configuration | `/var/lib/gse/host/hostid` or `/etc/gse/host/hostid` | `c:/gse/data/host/hostid` |
| Collector configuration | `/usr/local/gse/plugins/etc/bkmonitorbeat.conf`. Older installations may also use `/usr/local/gse/plugins/etc/processbeat.conf`. | `c:/gse/plugins/etc/bkmonitorbeat.conf` |

On Linux, run `ps -ef | grep bkmonitorbeat` and check the `-c` argument. For example, `./bkmonitorbeat -c ../etc/bkmonitorbeat.conf` specifies a relative configuration path.

For more collection scenarios, see [Collect data from multiple instances](../integrations-metrics/multi_instance_monitor.md).
