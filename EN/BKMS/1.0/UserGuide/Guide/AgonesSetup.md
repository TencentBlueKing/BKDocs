# Agones Component Setup

## Overview

Before an Agones application can be deployed, the Agones cluster components must be installed on the target environment. An Agones application depends on these two required components:

| Component | Type | Description |
| --- | --- | --- |
| agones | Required | Game-server manager on Kubernetes. Deploys, scales, and schedules game-server instances |
| bcs-ingress-controller | Required | Extends Ingress for the container service, and provides flexible traffic entry for GameServers in a multi-cloud environment |

## Installation Steps

### 1. Open Environment Management

In the top navigation, click **Environment Management**, select the environment where you want to install components, and find **Cluster Components** on the **Basic Information** tab.

![Cluster components entry](../assets/45600671.png)

### 2. Install the agones Component

Expand **Agones Applications** to see the component list, click **Install** on the agones component, and open the component configuration page.

![Install the agones component](../assets/45600682.png)

#### Component Configuration

| Parameter | Required | Description |
| --- | --- | --- |
| Namespace | Yes | Kubernetes namespace where the component is installed. Default `bcs-system` |
| Chart version | Yes | Agones Chart version to install |
| Controller replicas | Yes | Replica count of the Agones Controller. At least 2 is recommended in production |
| Allocator replicas | Yes | Replica count of the Agones Allocator. Adjust it to the volume of game-server allocation requests |
| Image registry | Yes | Image registry for the Agones components, for example `registry.example.com/bkms` |

#### Agones Performance Tuning

After tuning is enabled, these parameters improve performance at large scale:

| Parameter | Required | Description |
| --- | --- | --- |
| Enable tuning | No | Whether to enable performance tuning. Off by default |
| Worker count | Yes (after tuning is enabled) | Controller worker concurrency. Affects how fast GameServer status is synced |
| API concurrency | Yes (after tuning is enabled) | Concurrent request limit against the API server. Affects throughput when many GameServers are operated at once |

> **Recommendation:** Enable performance tuning in production. Raise the worker count and API concurrency according to the number of GameServers in the cluster and how often they are allocated.

After configuration, click **Confirm Update** to finish the installation.

### 3. Install bcs-ingress-controller

`bcs-ingress-controller` configures network entry for GameServers. It can forward external traffic to game-server ports through a load balancer (CLB).

The flow is the same as for the agones component. Click **Install** and fill in the parameters as prompted.

### 4. Configure a Port Pool

After `bcs-ingress-controller` is installed, configure a port pool to manage external port allocation for GameServers. Click **Configure Port Pool** next to the `bcs-ingress-controller` component.

![Configure a port pool](../assets/45600689.png)

#### Port Pool

| Parameter | Required | Description |
| --- | --- | --- |
| Port pool name | Yes | Lowercase letters, digits, and `-`. Must start with a letter and end with a letter or digit. At most 63 characters |
| Protocol | Yes | TCP or UDP, matching the game-server protocol |
| Start port | Yes | Start of the port range (1–65535) |
| End port | Yes | End of the port range (1–65535) |
| Port segment length | Yes | Number of consecutive ports allocated to each GameServer |

#### Load Balancer

| Parameter | Required | Description |
| --- | --- | --- |
| Load balancer ID | Yes | ID of the associated load-balancer instance, used to forward external traffic to GameServers |
| Extra information (external) | No | Extra attributes of the load-balancer instance |

Click **Add** to configure more than one load-balancer instance. Click **OK** to save the port pool.

## Next Steps

After the components are installed, create an Agones application and deploy it. See [Onboard an Agones Application](../QuickStart/AgonesOnboarding.md).
