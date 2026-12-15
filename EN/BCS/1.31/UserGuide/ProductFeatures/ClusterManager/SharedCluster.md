# Shared Clusters

A shared cluster is a cluster that its owner project opens up to other projects. Consumer projects do not provide hosts; they request and use resources in the shared cluster at the namespace level. Shared clusters suit businesses with small resource requirements or businesses that want to reduce operations costs.

## Use a Shared Cluster

For a consumer project:

1. The shared clusters visible to the current project appear in the cluster list under **Clusters** (marked as "Shared cluster"). When a project has no cluster, the page also recommends using a shared cluster.
2. Enter the shared cluster and click **Create Namespace** on the **Namespaces** tab:
    - The namespace name must follow the prefix rule defined by the platform (the page shows the naming rule).
    - CPU and memory quotas are required and must be at least 1. To avoid resource fragmentation, the CPU-to-memory ratio should not be greater than 1/4.
3. After submission, if the platform has configured approval, creating the namespace enters the approval flow and its status is **Pending**. Contact the approver if it is urgent. The namespace can be used after approval. The applicant can **undo** the application during approval.
4. Once the namespace is available, deploy and manage applications in it from the Dashboard and Deployment Management in the same way as in a regular cluster.

Notes on using a shared cluster:

- Consumers can only see and operate the namespaces that belong to their own project and cannot operate cluster-level resources. Some cluster-scoped resources cannot be created in a shared cluster.
- Cluster-level tabs such as the overview are not shown to consumers. Nodes are managed by the owner project.
- Adjusting quotas and deleting a namespace may also require approval.
- When accessing a shared cluster with kubectl, the cluster address format in the kubeconfig differs from that of a regular cluster. Obtain it with **Show Detail** of KubeConfig on the **Info** tab of the cluster.

## Approval Configuration

Version 1.31 supports customizing the approval flow of shared clusters: the platform administrator can configure whether operations such as creating a namespace in a shared cluster require approval, for example skipping approval for specified projects. No approval is required when the owner project creates or assigns namespaces for other projects directly through [shared management](#shared-management).

## Shared Management

The owner project can manage sharing on the **Shared management** tab of the cluster details.

> Note: The tab requires the corresponding platform feature flag and is shown only when the current project owns the cluster.

### Sharing Settings

- **Enable sharing**: Once enabled, projects in the visible range can see this cluster in the cluster list and request or use namespaces in it.
- **Visible range**: Only specified projects are supported. Click **Add project** to add a project to the visible range. Only the listed projects can see this cluster.
- **Legacy shared clusters**: For a cluster shared with all projects or with specified businesses under the legacy rule, the visible range is read-only. To modify it, you must **convert to specified projects**. After saving, the new range takes effect, and projects that are not listed can no longer see this cluster.
- **Remove a project**: After a project that still holds namespaces is removed from the visible range, it can no longer see this cluster or access those namespaces. The namespace assignment is kept, and access is restored when the project is added to the range again.
- **Disable sharing**: After sharing is disabled, other projects can no longer see this cluster or access their namespaces. Namespaces and their assignment are kept and are restored when sharing is enabled again.

### Namespace Assignment

You can create namespaces directly for projects in the visible range, or assign existing namespaces in the cluster to them. Assignment only changes ownership; it does not delete or migrate the resources in the namespace.

| Operation | Description |
| --- | --- |
| Create namespace | Creates a namespace for the target project. The name is automatically prefixed with `bcs-<project code>-`, and a quota is set (requests and limits use the same value; CPU and memory are at least 1). No approval is required |
| Assign to project | Assigns unassigned existing namespaces to a project in the visible range (existing namespaces do not need the prefix). A quota can be set at the same time; an existing ResourceQuota in the namespace is overwritten. Batch operations are supported |
| Change assignment | Changes the owner of an assigned namespace to another project. After submission the original project loses access |
| Recycle | After recycling, the namespace no longer belongs to any project, and the original project cannot see or operate the resources in it. The namespace and its workloads are not deleted. You can choose to delete the ResourceQuota in the namespace at the same time |

Notes:

- The list can be filtered by **All / Unassigned / Assigned / Pending review**, and searched by assigned project and namespace name.
- Assigning and changing assignment require no approval and take effect immediately after submission. Consumers can see the change within 1 minute at most (the Dashboard has a 1-minute cache).
- Assignment does not grant namespace permissions automatically. Members of the consumer project apply for permissions in BlueKing IAM as usual.
- System namespaces and namespaces used by vCluster cannot be assigned. Namespaces that are pending creation review cannot be operated for the time being.

### Usage Overview

The usage overview shows how the shared cluster is used from the perspective of the owner project:

- Summary: the number of using projects, the number of assigned namespaces, the assigned CPU quota and memory quota, and their proportion of the cluster total.
- Per-project statistics: the number of namespaces, CPU usage/quota, memory usage/quota, and CPU quota usage of each using project. Click **View namespaces** to see the details.
- Risk alert: assigned namespaces without a quota may use more than expected, and the page shows an alert for them.

> Note: Usage is taken from the used amount of the ResourceQuota. Namespaces without a quota are not counted.
