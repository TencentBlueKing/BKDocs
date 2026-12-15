# Create a Native Kubernetes Cluster

If your environment cannot use any cloud provider product, you can use this feature to build a native Kubernetes cluster in a private environment with the servers of your business.

## Prerequisites

- You have logged in to BlueKing.
- The current user has been granted the **project view** and **cluster create** permissions of BCS (bk_bcs_app) in BlueKing IAM.
- The user is a **business maintainer** of the CMDB business associated with the project.
- The servers used to create the cluster are registered in the CMDB business associated with the project, and the GSE Agent is installed and running normally on them.

## Steps

### 1. Open the Add Cluster Page

Select **Clusters** in the top navigation bar and click **Add Cluster**. In the **New cluster** category, select **Kubernetes Cluster (with kubeadm)**.

### 2. Create the Native Kubernetes Cluster

#### ① Basic Information

- Cluster info
    - **Kubernetes provider**: Kubernetes community.
    - **Name**: No more than 64 characters.
    - **Version**: Select a native Kubernetes version supported by the platform. The available versions are determined by the cluster installation tool (bcs-ops) deployed with the platform. The bcs-ops shipped with version 1.31 supports `1.20.15`, `1.23.17`, `1.24.15`, `1.27.15`, `1.28.11`, and `1.30.11`.
    - **Labels** (optional): Labels that make the cluster easier to manage.
    - **Description** (optional): The description shown on the cluster information page.
- Cluster environment
    - **Environment**: Test or production.
    - **Region**: Select a region supported by the platform.
    - **Area**: Select the BlueKing GSE Agent control area.
- Cluster configuration
    - **System**: Select an operating system supported by the platform.
    - **Runtime**: Select the container runtime (docker or containerd).
    - **Runtime version**: Select the runtime version.

#### ② Network Configuration

- Basic configuration
    - **Private network**: Custom network.
    - **Network plugin**: Only [Flannel](https://github.com/flannel-io/flannel) (overlay) is supported for now.
    - **Cluster IP type**: IPv4 is supported. Kubernetes 1.23 and later support IPv4/IPv6 dual stack.
- Container network allocation
    - **Service IP**: The CIDR range of Services.
    - **Pod IP**: The CIDR range of Pods.
    - **Max Pods per node**: The maximum number of Pods on each node.

#### ③ Control Plane Configuration

- **Resource**: Select 1, 3, or 5 servers from the host topology of the CMDB business.
- **High availability**: High availability is not supported with fewer than 3 control plane nodes.
    - **bcs-apiserver-proxy**: bcs-apiserver-proxy is deployed in the Kubernetes cluster as a DaemonSet. It uses IPVS and a virtual IP (VIP) to reverse-proxy in-cluster components to the APIServer, and automatically discovers control plane node IPs to maintain the IPVS rules, so that the cluster keeps working when some control plane nodes fail.

#### ④ Add Nodes

> Note: You can choose to skip this step and add nodes after the cluster is created. At most 50 nodes can be added while creating a cluster.

- **Resource**: Select existing servers from the host topology of the CMDB business.
- **Node transfer module**: Transfer the nodes from the idle machine module of CMDB to a specified business module.

#### ⑤ Confirm and Create

After confirming that all settings are correct, click **Create Cluster** and confirm in the confirmation dialog. The system starts creating the cluster. Click **Show log** in the cluster list to follow the progress.

> Note: To keep the cluster environment standardized, creating a cluster initializes the operating system of the selected servers and installs the container service components. Make sure the selected servers can be used for cluster deployment.

## Handling Creation Failures

A cluster creation task consists of several steps. When a step fails, check the failure reason in the task log, fix the problem, and **retry** the task. For a step that you have confirmed can be ignored, **skip** it and continue. See [Cluster Information and Tasks](./ClusterOps.md).

## Next Steps

- **Node management**: After the cluster is created, manage its nodes on the **Nodes** tab. See [Node Management](./Nodes.md).
- **Autoscaling**: For clusters that support autoscaling, configure node pools and Cluster Autoscaler on the **Autoscaler** tab of the cluster details. See [Cluster Autoscaling](./CA.md).
