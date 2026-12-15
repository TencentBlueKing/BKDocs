# Cluster Autoscaling

Automatic node scaling uses the Cluster Autoscaler (CA) component to adjust the number of cluster nodes dynamically, with the node pool as the unit. Scaling is triggered in the following cases:

- Pods in the cluster cannot be scheduled because of insufficient resources.
- The resource utilization of some nodes is too low, and the Pods on them can be scheduled to other nodes.

Entry: the **Autoscaler** tab of the cluster details.

## Prerequisites

- The cluster must be created or imported with cloud credentials. See [Create a Public Cloud Cluster](./CreateCloudCluster.md) and [Import an External Cluster](./ImportCluster.md). Node pools and autoscaling can currently be configured for Tencent Cloud, AWS, Google Cloud, Azure, and Huawei Cloud clusters.
- The cloud credential needs permissions to manage clusters, cloud servers, VPCs, and auto scaling groups. Taking Tencent Cloud as an example, the cloud credential must have the following permissions:

  ```json
  {
    "version": "2.0",
    "statement": [
      {
        "effect": "allow",
        "action": [
          "tke:*"
        ],
        "resource": [
          "*"
        ]
      },
      {
        "effect": "allow",
        "action": [
          "cvm:DescribeSecurityGroups",
          "cvm:DescribeImages",
          "cvm:DescribeInstances"
        ],
        "resource": [
          "*"
        ]
      },
      {
        "effect": "allow",
        "action": [
          "vpc:Describe*"
        ],
        "resource": [
          "*"
        ]
      },
      {
        "effect": "allow",
        "action": [
          "as:*"
        ],
        "resource": [
          "*"
        ]
      }
    ]
  }
  ```

## Node Pool Management

### Create a Node Pool

Click **Create** in the node pool area and complete the configuration in two steps:

1. **Node configuration**
    - **Node pool name**
    - **Node pool type**: Regular node pool or **GPU node pool** (new in 1.31). A GPU node pool uses the GPU image provided by the platform by default.
    - **Image provider and operating system**: Public images and custom images are supported. For some cloud providers these inherit the cluster settings and cannot be modified.
    - **Instance configuration**: Select the instance type and specification, and configure the system disk and data disks.
    - **Subnets / availability zones**: Select the subnets used by the node pool. When subnets in several availability zones are configured, you can choose the "preferred availability zone (subnet) first" policy or the "spread across availability zones (subnets)" policy.
    - **Runtime, runtime version, and container directory**: These use the cluster configuration and cannot be modified for now.
2. **Node pool information / initialization settings**
    - **Node quota**: The maximum number of nodes allowed in the node pool.
    - **Labels, taints, and kubelet parameters**: Set automatically on scaled-out nodes.
    - **Initialization of scaled-out nodes**: The post-initialization that runs after a node joins the cluster. **Simple script execution** (bash scripts) and **SOPS flow execution** are supported. You can set what happens on failure:
        - **Terminate the scale-out task**: Recommended for critical steps. If CA is enabled, the nodes of this scale-out are reclaimed after termination and the next round of scale-out starts.
        - **Continue the scale-out task**: Recommended for non-critical steps. The scale-out flow is not affected, and the problem can be handled afterwards.
    - **Cleanup before node recycling**: The cleanup flow that runs before a node is scaled in and reclaimed. You can likewise choose to **terminate** or **continue** the scale-in task on failure.

> Note: Since version 1.31, a pre-run SOPS flow is supported when CA adds nodes to a native Kubernetes cluster, so that the environment can be prepared for your business before node initialization.

### Manage Node Pools

The node pool list shows the node pool name (ID), node quota, number of nodes, instance type, operating system, node pool status, and more. The following operations are supported:

| Operation | Description |
| --- | --- |
| Add nodes / manage node quantity | Manually adjust the number of nodes in the node pool. If autoscaling is enabled for the node pool, the number also changes automatically with the cluster load |
| Enable / close node pool | Controls whether the node pool takes part in autoscaling |
| Edit node pool | Modify the node pool information. Due to cloud provider API limitations, some of the "node configuration" cannot be modified directly; to change it, create a new node pool and close the old one |
| Clone node pool | Create a new node pool based on the configuration of the current one |
| Delete node pool | If the node pool still has nodes, delete the nodes first |
| Scaling records | View the tasks of the node pool, such as create, update, enable/close, scale-out, and scale-in, and their steps. Failed tasks can be retried |

When Cluster Autoscaler is enabled, at least one enabled node pool must be kept: when only one node pool is left, it cannot be closed or deleted until Cluster Autoscaler is disabled.

## Cluster Autoscaler Configuration

Cluster Autoscaler can be enabled only when at least one node pool is in the normal state. Click **Edit** to adjust the following parameters.

### Basic Configuration

- **Scaling detection interval**: The period at which CA checks the cluster status.
- **CMDB module after scale-out**: After nodes are scaled out, they are transferred to this CMDB module of the associated business. It must be configured before autoscaling is enabled.

### Scale-out Configuration

- **Expander**: The policy for choosing a node pool when there are several, for example `random` (choose at random) or `least-waste` (choose by the least-waste principle).
- **Scale-out resource thresholds (CPU / memory / Pods)**: Scale-out is triggered when the overall resource (request) usage of the cluster exceeds a threshold. The three thresholds take effect independently.
- **Maximum time to wait for node provisioning**: If the node pool does not provide available resources within the configured time, this scale-out fails.

### Scale-in Configuration

- **Scale-in resource threshold (CPU / memory)**: The value ranges from 0% to 80%. The Pods on a node are evicted and the scale-in flow runs only when both the CPU and memory (request) usage of the node are below the threshold.
- **How long a node must be continuously idle before scale-in**: Prevents frequent scaling caused by short-term fluctuations in node resource usage.
- **Maximum time to wait for Pods to exit**: The maximum time to wait for Pods to stop when a node is scaled in. Pods are killed on timeout.
- **Interval before scale-in is evaluated after scale-out**: How long after a scale-out before scale-in is evaluated again. Increase this value if your custom initialization tasks take a long time.
- **Interval between two consecutive scale-ins**: Defaults to 0, which means the same as the scaling detection interval.
- **Scale-in wait time for NotReady nodes** and **maximum number of nodes per scale-in**
- **Allow scaling in nodes that use local storage**: When enabled, nodes that have used emptyDir or HostPath can also be scaled in.

### Other Configuration

- **Scaling pause configuration**: A protection mechanism for autoscaling. If the number or proportion of NotReady nodes is too large, newly scaled-out nodes may also be NotReady, which increases costs. Scaling is paused when the pause condition is met and resumes automatically afterwards.
- **Low-priority Pod configuration**: Sets a Pod priority threshold. Pending Pods with a priority below the threshold do not trigger scale-out, and during scale-in they are terminated directly without waiting for the graceful termination period.

## Quickly Verify Node Autoscaling

Node autoscaling is usually used together with the Horizontal Pod Autoscaler (HPA) of Kubernetes. See [Horizontal Pod Autoscaling](https://kubernetes.io/docs/concepts/workloads/autoscaling/horizontal-pod-autoscale/). To verify autoscaling quickly, you can trigger scale-out and scale-in manually.

### How Resources Are Calculated

Cluster resource usage is calculated from the request values of workload instances, not from the actual resource usage of nodes. See [Resource Management for Pods and Containers](https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/).

### Trigger Scale-out

- **Conditions**:
    - The default scale-out threshold is 100%. Scale-out is triggered when Pods in the cluster cannot be scheduled because of insufficient resources and the native scheduling algorithm determines that they cannot be scheduled to existing nodes.
    - If a threshold other than 100% is set, scale-out is triggered when the cluster resource usage reaches or exceeds the threshold.
- **Simulate a scale-out**: Create a workload according to the node resources of the cluster. For example, if the cluster has one node with 4 cores and 8 GB of memory, create 5 replicas with a CPU request of 1 core each to trigger scale-out.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: deployment-test
  namespace: default
  labels:
    app: nginx
spec:
  replicas: 5
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
        - name: nginx
          image: 'nginx:latest'
          ports:
            - containerPort: 80
          resources:
            requests:
              cpu: "1"
```

### Trigger Scale-in

- **Conditions**:
    - The node is idle.
    - The request ratio of the node is below the threshold (for example, CPU and memory below 50%), and the Pods on the node can be scheduled to other nodes.
    - The node is scaled in after the conditions above have been met for a period of time.
    - A period after scale-out is a cooldown for scale-in (determined by the interval before scale-in is evaluated after scale-out), during which no scale-in is performed.
- **Simulate a scale-in**: Delete the workload used to trigger the scale-out, wait for the cooldown to end, and check whether scale-in is triggered.

## Billing Tip

The annual/monthly subscription billing mode suits nodes that are used for a long time and is not suitable for elastic node scaling. To enable autoscaling, choose pay-as-you-go billing for the node pool.
