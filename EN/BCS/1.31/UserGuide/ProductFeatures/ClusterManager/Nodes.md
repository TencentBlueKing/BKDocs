# Node Management

On the **Nodes** tab of the cluster details, you can add and remove nodes and perform day-to-day operations on them.

> Note: Node management is unavailable for clusters imported with a kubeconfig file. Imported clusters do not support adding nodes from existing servers.

## Add Nodes

### Prerequisites

- You have logged in to BlueKing.
- The current user has been granted, in BlueKing IAM, the **project view** permission of the project and the **cluster view** and **cluster manage** permissions of the cluster in BCS (bk_bcs_app).
- To add nodes from existing servers, the user must be a **business maintainer** of the CMDB business associated with the project, or the primary or backup owner of the hosts.

### Node Source

Click the add node button and select the node source:

- **Existing server**:
    - **Node type**: Regular node or GPU node (new in 1.31). The node type must match the server: only GPU servers can be selected for GPU nodes, and GPU servers cannot be selected for regular nodes.
    - **Choose nodes**: Select existing servers from the host topology of the CMDB business. The agent status must be normal.
    - **Node initialization template** (optional): Select a [node template](./NodeTemplate.md) to set labels, taints, annotations, kubelet parameters, and the initialization flow in one place.
    - **System** (public cloud clusters): Select the operating system image used by the nodes. Public images and custom images are supported.
    - **Login type** (public cloud clusters):
        - **Password**: Set the root password.
        - **SSH key**: Select the public key and configure the private key. The public key is saved in `~/.ssh/authorized_keys`, and the private key is used to install gse_agent.
- **From node pool**:
    - **Node pool**: Select an existing node pool (to create one, see [Cluster Autoscaling](./CA.md)).
    - **Desired size**: The upper limit is determined by the node pool quota. If the quota is insufficient, adjust it on the node pool management page. If autoscaling is enabled for the node pool, the number of nodes also changes automatically with the cluster load.

After completing the settings, confirm them, check in the confirmation dialog the IPs on which the operating system will be initialized and components installed, and start adding the nodes. The node status is shown in the node list in real time, and you can click **Show log** to follow the progress.

### Pre-run SOPS Flows

Since version 1.31, when nodes are added manually to a native Kubernetes cluster or scaled out by Cluster Autoscaler (CA), a Standard Ops (SOPS) flow can be run before node initialization (a pre-run flow) to prepare the environment for your business, for example mounting disks or tuning system parameters.

### Retry on Failure

When adding or removing a node fails, the node status shows the failure:

- Click **Show log** in the node list to locate the failed step and its cause.
- After fixing the problem, click **Retry**, or select several failed nodes and retry them in a batch. When only some of the nodes fail, you can retry just the failed ones.
- A node that failed to be added and is no longer needed can be deleted directly.

## Node Operations

The node list can be searched by IP, label, taint, annotation, status, availability zone, node source, and node pool. It supports selecting all nodes on the current page or across pages, and copying the IPs of the selected or all nodes with one click.

| Operation | Description |
| --- | --- |
| Cordon / UnCordon | Controls whether new Pods can be scheduled to the node. Batch operations are supported |
| Set label | Adds custom labels to nodes. Batch setting is supported (only labels with the same key are shown) |
| Set taint | Configures node taints to affect Pod scheduling. Batch setting is supported. Note that a NoExecute taint may evict all Pods on the node |
| Set annotations | Adds or modifies node annotations (new in 1.31). Batch setting is supported |
| Pod-Drain | Evicts the Pods on the node to other nodes. The node must be cordoned first |
| Delete | Removes the node from the cluster. The node must be cordoned first. At most 100 nodes can be deleted at a time |
| Node transfer module | Transfers all worker node servers to a specified CMDB module |

When labels, taints, or annotations are set in a batch, a **change preview** is shown before submission so that you can confirm what is added and removed. If saving fails for some nodes, the failed nodes are listed.

### Pod Eviction

Version 1.31 improves Pod eviction with a preview of the result before eviction:

1. Select cordoned nodes (at most 10 nodes per batch) and click **Pod-Drain**.
2. Set the **drain scope**:
    - All Pods of the selected nodes; or
    - Pods of the selected nodes filtered by Pod label.
3. Set the **Pod termination grace period**. By default, the `terminationGracePeriodSeconds` value defined in the Pod is used.
4. Select **Disable Eviction (DisableEviction)** if needed. When it is selected, Pods are deleted directly instead of being evicted through the Eviction API, and PodDisruptionBudget (PDB) policies are ignored. It is not selected by default, and the eviction path is used.
5. Check the **preview**: the page shows the total number of Pods, the number of Pods that can be evicted, and the two kinds of Pods that will not be evicted — Pods managed by DaemonSets and Pods protected by PDB policies. You can show only the Pods that will be evicted.
6. After confirming, click the drain button to start the eviction.

> Note: Filtering in the preview list only affects what is shown on the page; it does not change the actual drain scope.

### Delete Nodes

To keep the cluster stable and the data safe, confirm the following before deleting a node:

1. All business containers running on the node have been migrated to other available nodes, to avoid service interruption.
2. Deleting a node cleans up the data directories of kubelet, Pods, and containers. Make sure these directories contain no important data.
3. After the node is deleted, reclaim the servers and associated cloud resources that are no longer used, to avoid unnecessary costs.

## Node Details

Click a node name to open the node details, where you can view basic information such as the kernel and runtime, monitoring metrics such as CPU, memory, and disk IO, and the list of Pods on the node.
