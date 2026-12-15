# Cluster Information and Tasks

This page describes the features in the cluster details that are related to day-to-day operations: viewing and modifying cluster information, obtaining the kubeconfig, viewing operation records and handling failed tasks, and cluster audit logs.

## Basic Cluster Information

Click a cluster name in the cluster list and switch to the **Info** tab:

- **Cluster info**: Kubernetes provider, cloud credential, cluster ID, cluster name, cluster type, cluster version, cluster labels, cluster description, visible range, operating system, and more. The cluster name, labels, and description can be modified online.
- **Cluster config**: Runtime, runtime version, KubeConfig, as well as the environment, region, and area.
- **Operation record**: Import category, creator, creation time, and update time.

The **Network** and **Control plane** tabs show the network plugin and container CIDRs of the cluster and its control plane nodes.

## Copy the Cluster kubeconfig

Version 1.31 supports obtaining and copying a ready-to-use cluster kubeconfig directly on the page, including for shared clusters.

1. Find **KubeConfig** under **Info > Cluster Config** and click **Show Detail**.
2. If the current user has no API token yet, the API token page opens. [Create an API token](../Others/APIKeys.md) first.
3. If an API token exists, a side panel slides out with the KubeConfig content, in which the cluster address, user, and token are already filled in for the current user and cluster. Click the copy icon in the upper right corner to copy it.
4. Save the content locally (for example, to `~/.kube/config`) and use kubectl to access the cluster.

> Note:
> - The token in the kubeconfig is your personal API token. Keep it safe. When the API token expires, the page shows a prompt, and the token must be renewed before it can be used again.
> - The kubeconfig only provides an access channel. Whether you can operate resources in the cluster still depends on the permissions the current user has in BlueKing IAM.
> - The access address format of shared clusters differs from that of regular clusters. Use the content generated on the page.

## Operation Records and Task Handling

Operations such as creating and deleting a cluster, adding and removing nodes, and changing node pools all generate tasks. You can view them from the following entries:

- **Show log** in the cluster list and node list: view the steps and logs of the latest task of the object.
- The **operation records** of the cluster: the historical tasks of the cluster, which can be queried by date and searched by resource name, resource ID, status, and operator.

Task statuses include success, failed, half success, running, waiting, and terminated. Click **Detail** to view each step of a task and its execution log.

### Retry and Skip

Version 1.31 supports retrying and skipping cluster tasks:

| Operation | When to use | Description |
| --- | --- | --- |
| Retry | The cause of the failed step has been fixed, for example the network has recovered or resources have been supplemented | Execution restarts from the failed step. Steps that already succeeded are not affected |
| Skip | The failed step does not affect the final result and can safely be ignored | The failed step is marked as skipped and the following steps continue |

How to operate: find the failed step in the task details, click **Retry** or **Skip**, and confirm in the dialog.

> Note: Not every step can be retried or skipped. If it is not allowed, the page shows a message that the current step cannot be retried or skipped. Skipping a critical step may leave the cluster or node unusable, so proceed with caution.

## Cluster Audit Logs

Version 1.31 supports configuring cluster audit logs: the platform is integrated with the BlueKing log platform and can collect the audit logs of the cluster kube-apiserver for operation tracing and security auditing.

- Collecting and storing audit logs relies on the BlueKing log platform. Whether auditing is enabled and which storage cluster is used are determined by the platform deployment configuration.
- Audit logs support JSON parsing and can be searched by field in the BlueKing log platform.

## Delete a Cluster

Click **Delete** in the more-operations menu of the cluster list:

- **Clusters created by the platform**: A cluster that still has nodes cannot be deleted; remove the nodes first. Deleting the cluster cleans up all resources in it, such as workloads, services, and routes, and the operation is irreversible. After deletion, reclaim the servers that are no longer used to avoid unnecessary costs.
- **Imported clusters**: Deleting an imported cluster does not perform any operation on the cluster and does not clean up any resource in it. After deletion the platform can no longer manage the cluster.
