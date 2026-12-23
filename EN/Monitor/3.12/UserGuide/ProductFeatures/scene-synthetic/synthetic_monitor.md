# Setting Up Synthetic Monitoring

Synthetic monitoring sends requests from selected probe nodes to check the availability and response time of a website or service. Start by choosing the network from which to test the target and the protocol that represents the traffic you want to verify.

## How probes work

A probe node is a host running the BlueKing Agent and `bkmonitorbeat`. Requests originate from this host, so its network location affects the results. Supported protocols include HTTP, HTTPS, TCP, UDP, and ICMP. See [Install the monitoring collector](../collectors/install.md).

<!-- FIGURE-PENDING EN-0427 -->

## Configure a probe node

Open synthetic monitoring. If a suitable node already exists, proceed to task creation.

1. Add a node and select a host from CMDB by country, region, or network provider.
2. For a private network, use the host's private IP address. This option skips public network provider filters. Selecting a specific provider uses the public IP address to test an external service.
3. Verify the region and provider. A custom node uses the attributes of the selected host in CMDB. By default, only the current business can use the node. An administrator can make it public so that other businesses can use it.

![Public probe type and redacted probe addresses](../../assets/monitor-312/figures/probe-list.png)

![New probe form with IP target, region, carrier and node type](../../assets/monitor-312/figures/add-probe.png)

## Create a task or import several tasks

**For one task**, select the probe nodes and protocol, enter the target address, and review the protocol settings. Configure an alert rule if you need notifications.

| Protocol | What to verify |
| --- | --- |
| HTTP or HTTPS | The URL and the expected response from the website or endpoint. |
| TCP | The target address and port, and whether the node can establish a connection. |
| UDP | The target address and port, and the request and response expected by the application. |
| ICMP | The target address and network reachability. A successful ICMP check does not establish that an application port is available. |

![HTTP GET check with request parameters, probes and timeout](../../assets/monitor-312/figures/http-check.png)

![TCP check with target selection, port, probes and timeout](../../assets/monitor-312/figures/tcp-check.png)

**For several tasks**, use the bulk import template to define the tasks together. Check each task's nodes, protocol, and target address before importing. Then verify the number of tasks and their settings in the task list.

### Choose a target scope

| Selection method | How targets are determined |
| --- | --- |
| Dynamic topology | Targets follow changes to nodes and host addresses in the CMDB topology. |
| Static topology | Targets remain as selected when the CMDB topology changes. |
| Service template | Targets come from the corresponding service instances in CMDB. |
| Cluster template | Targets come from the corresponding cluster template in CMDB. |
| Custom input | Enter a public IP address. The system checks its format without looking it up in CMDB. |

## Review task results

1. Find the task in the list and verify its protocol, probe nodes, and targets.
2. Open its details, select the interval when the issue occurred, and review availability and response time. See [Synthetic monitoring metrics](./synthetic_metrics.md).
3. For a target monitored from several nodes, compare their results over the same interval. If the issue affects only some nodes, investigate the network paths from those nodes. If the checks fail together across multiple nodes, also inspect the target service.

![Checks, probes and the batch import action](../../assets/monitor-312/uptime.png)

![Availability and average response time for one check](../../assets/monitor-312/figures/check-card.png)

![Check name, protocol, response time and availability in list view](../../assets/monitor-312/figures/check-list.png)

![Minimum and maximum availability and response times for the selected check](../../assets/monitor-312/figures/check-statistics.png)

*For this interval, compare the minimum and maximum availability and the fastest and slowest responses.*
