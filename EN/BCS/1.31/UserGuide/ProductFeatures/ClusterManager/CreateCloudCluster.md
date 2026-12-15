# Create a Public Cloud Cluster

This page describes how to create public cloud Kubernetes clusters with BCS. Clusters can currently be created on Tencent Cloud (TKE), AWS (EKS), Google Cloud (GKE), and Azure (AKS).

## Prerequisites

- You have logged in to BlueKing.
- The current user has been granted the **project view** and **cluster create** permissions of BCS (bk_bcs_app) in BlueKing IAM.
- The user is a **business maintainer** of the CMDB business associated with the project.
- The [cloud credential](../ProjectManager/CloudToken.md) of the cloud provider has been configured in the project.

## Open the Add Cluster Page

Select **Clusters** in the top navigation bar and click **Add Cluster**. In the **New cluster** category, click **Cloud Provider**, and then select a cloud provider.

The creation flow of every provider is a step-by-step wizard: **Info → Network → Control plane → Nodes (or node pools)**.

## Create a Tencent Cloud TKE Cluster

### ① Basic Information

- Cluster info
    - **Cloud credential**: Select a configured Tencent Cloud credential. Click "Manage Cloud Credentials" to jump to the cloud credential page.
    - **Cloud project**: Select the Tencent Cloud project to associate. It is mainly used to calculate the cost of the CVMs, load balancers, and other resources used by TKE clusters in that project.
    - **Name**: No more than 64 characters.
    - **Version**: Select a Kubernetes version supported by Tencent Cloud TKE.
    - **Labels** (optional): Labels that make the cluster easier to manage and filter.
    - **Description** (optional): The description shown on the cluster information page.
- Cluster environment
    - **Environment**: Test or production.
    - **Region**: Select a Tencent Cloud region.
    - **Area**: Select the BlueKing GSE Agent control area.
- Cluster configuration
    - **System**: Select the operating system image used by nodes. Images are grouped by type:
        - **Public images**: Official Tencent Cloud images. Recommended.
        - **Marketplace images**: Images provided by third-party vendors for specific scenarios, such as qGPU sharing.
        - **Custom images**: Images built by yourself. The account must be added to the custom image allowlist on the Tencent Cloud side before use.
    - **Runtime**: Select the container runtime (docker or containerd). Runtimes not supported by the current cluster version cannot be selected.
    - **Runtime version**: Select the runtime version.

### ② Network Configuration

- Basic configuration
    - **Private network**: Select the VPC used by the cluster.
    - **Network plugin**: Select the [TKE network plugin type](https://cloud.tencent.com/document/product/457/50353):
        - [Global Router](https://cloud.tencent.com/document/product/457/50354): A container network plugin based on VPC routing. A container CIDR independent of and parallel to the VPC can be set.
        - [VPC-CNI](https://cloud.tencent.com/document/product/457/50355): A container network plugin based on elastic network interfaces. The container network and the CVM network are in the same VPC.
    - **Cluster IP type**: IPv4 by default. In version 1.31 the platform supports IPv4/IPv6 dual stack for Tencent Cloud public cloud clusters (when a dual-stack cluster is created, an IPv6 CIDR is assigned to the subnet automatically, and an image that supports IPv6 is required). If the option is grayed out with the tip "Not supported temporarily", it has not been opened in the current environment.
- Container network allocation
    - **Global Router**
        - **Container CIDR**: The CIDR range of the container network. The number of IPs cannot be adjusted once allocated.
        - **Service IPs**: The number of Service IPs available to the cluster. Number of Pod IPs = number of IPs in the container CIDR - number of Service IPs.
        - **Max Pods per node**: Cannot be adjusted once allocated.
    - **VPC-CNI**
        - **Service CIDR**: The CIDR range of Services.
        - **Pod IP**: Pod IPs are allocated automatically from the primary/secondary CIDRs of the VPC. Select a subnet for each availability zone; if no subnet is available, create one in the Tencent Cloud console first.
        - **Static Pod IP**: Whether to enable support for static Pod IPs. This option can only be enabled when the cluster is created and cannot be changed afterwards.

### ③ Control Plane Configuration

- **Cluster mode**: Managed cluster or self-deployed cluster. For details, see [Cluster hosting modes](https://cloud.tencent.com/document/product/457/31013) in the Tencent Cloud documentation.
- **Managed cluster**: The Master and etcd of the Kubernetes cluster are managed and maintained centrally by the TKE team. Cluster administrators do not need to care about managing and maintaining the Master.
    - **Cluster specification**: Select the cluster specification. **Auto cluster upgrade** can be enabled so that the cluster is upgraded to the next level automatically when its resources exceed the threshold of the current specification.
    - **Cluster APIServer CLB**: Used by BCS to connect to the cluster APIServer. Choose Internet or intranet access according to your network (Internet access requires a security group). Prefer intranet access when the BlueKing network and the cluster network are reachable over the intranet.
- **Self-deployed cluster**: Uses requested or existing CVMs as Master nodes. Only 3 or 5 Master nodes are supported.
    - **Resource**: **Apply for node resources** (billing mode, node configuration, security group, and so on) or **Use existing server** (selected from the host topology of the CMDB business).
    - **Control plane transfer module**: Transfer the control plane nodes from the idle machine module of CMDB to a specified business module.
    - **Login type**: Password or SSH key. To keep the environment consistent, the system is reinstalled with this password or key during cluster creation.

### ④ Add Nodes

- **Node initialization template** (optional): Select a [node template](./NodeTemplate.md) to set labels, taints, kubelet parameters, and the initialization flow for the nodes.
- **Resource**: Apply for node resources or use existing servers. Due to a Tencent Cloud TKE limitation, the way resources are provided must be the same as in the control plane step.
- **Node transfer module**: Transfer the nodes from the idle machine module of CMDB to a specified business module.
- **Login type**: Password or SSH key.

> Note: A managed cluster must be created with at least one node to run the necessary services.

### ⑤ Confirm and Create

After checking that all settings are correct, submit and confirm in the **Confirm the creation cluster** dialog. The system starts creating the TKE cluster. Click **Show log** in the cluster list to follow the progress and status.

## Create an Amazon EKS Cluster

- **Info**: Select the cloud credential and the **service role** (the IAM role used by the EKS cluster), enter the cluster name, and select the version, environment, region, and area.
    - **Upgrade strategy**:
        - **STANDARD**: Kubernetes versions are supported for 14 months from the release date at no additional cost. After standard support ends, the cluster is upgraded to the next version automatically.
        - **EXTENDED**: Kubernetes versions are supported for 26 months from the release date. The extended support period is charged hourly after standard support ends. After extended support ends, the cluster is upgraded to the next version automatically.
- **Network**: Select the VPC and subnets. The default network plugin is Amazon VPC CNI, and Pod IPs are allocated automatically from the primary/secondary CIDRs of the VPC. Select the **security group** applied to the elastic network interfaces of the control plane.
- **Control plane**: The cluster mode is managed cluster; the Master and etcd are managed centrally by AWS. Configure how the **cluster APIServer** is accessed (Internet or intranet).
- **Node pools**: Nodes of an EKS cluster are managed through node pools. Add the default node pool when creating the cluster, and configure the node pool name, IAM role, operating system, billing mode, instance type, system disk and data disks, subnets (select subnets in at least two different availability zones), and number of nodes.

## Create a Google GKE Cluster

- **Info**: Select the cloud credential, enter the cluster name, and select the version and environment.
    - **Cluster mode**:
        - **Autopilot**: The Master and etcd are managed and maintained centrally by the GKE team, and nodes are also managed by GKE.
        - **Standard**: You are responsible for managing the underlying infrastructure, including configuring each node.
    - **Location type**: Select a **regional** or **zonal** cluster, and then select the region or zone.
- **Network**: Select the VPC and subnet, and enter the **container CIDR** (every Pod in the cluster is assigned an IP address in this range; enter it in CIDR notation; it cannot be changed after creation) and the **max Pods per node**.
- **Control plane**: Configure how the cluster APIServer is accessed (Internet or intranet). A CIDR allowlist can be set (`0.0.0.0/0` is not allowed).
- **Nodes**: A Standard cluster requires node pools (instance type, disks, number of nodes, and so on).

## Create an Azure AKS Cluster

- **Info**: Select the cloud credential and the **resource group**, enter the cluster name, and select the version, environment, region, and area.
- **Network**: Select the virtual network, and select the default network plugin:
    - **Azure CNI Overlay**: Cluster nodes are deployed into an Azure virtual network (VNet) subnet, and Pods use a separate container CIDR.
    - **Azure CNI Node Subnet**: Each Pod receives an IP address from the node subnet and can communicate directly with other Pods and services.
- **Control plane**: The cluster mode is managed cluster; the Master and etcd are managed centrally by the AKS team. Configure how the cluster APIServer is accessed (Internet or intranet).
- **Nodes**: Configure the node pool (operating system, billing mode, availability zone, instance type, system disk and data disks, subnet, number of nodes, and so on). Only a single availability zone is supported for now.

## Next Steps

- **Node management**: After the cluster is created, operate its nodes on the **Nodes** tab of the cluster details. See [Node Management](./Nodes.md).
- **Autoscaling**: Clusters created with cloud credentials can be configured with node pools and Cluster Autoscaler. See [Cluster Autoscaling](./CA.md).
