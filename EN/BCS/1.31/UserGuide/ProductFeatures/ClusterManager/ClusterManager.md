# Cluster Management Overview

Cluster Management provides a single entry for creating or importing all kinds of Kubernetes clusters, and for managing their nodes, autoscaling, namespaces, and sharing. It helps you use resources efficiently and provides stable resources for deploying and running applications.

## Supported Cluster Types

Click **Add Cluster** on the **Clusters** page to see the following types:

| Category | Type | Description |
| --- | --- | --- |
| New cluster | Public cloud cluster | Create clusters on Tencent Cloud (TKE), AWS (EKS), Google Cloud (GKE), and Azure (AKS) with cloud credentials for unified multi-cloud management |
| New cluster | Native Kubernetes cluster | Build a native Kubernetes cluster in a private environment with the servers of your business |
| New cluster | vCluster | A virtual cluster built on top of shared cluster resources; no hosts are required |
| Import external cluster | Public cloud cluster | Import existing clusters on Tencent Cloud, AWS, Google Cloud, Azure, and Huawei Cloud with cloud credentials |
| Import external cluster | Import via kubeconfig | Import any external cluster with a kubeconfig that has the kube-admin role |
| Import external cluster | Import via control plane servers | Run a SOPS flow on the control plane hosts to install an agent in the cluster and bring the external cluster under management |

> Note: Some types are controlled by platform feature flags. When a type is not enabled, its card is grayed out and cannot be selected.

## Main Features

- Create and import clusters:
    - Create native Kubernetes clusters, with a choice of operating system image, container runtime, and network configuration.
    - Create clusters on Tencent Cloud, AWS, Google Cloud, and Azure, and import clusters from these providers and Huawei Cloud.
    - Import any other Kubernetes cluster with a kubeconfig file or through its control plane servers.
- Cluster information and tasks:
    - View basic information, network configuration, and control plane configuration, and copy the cluster kubeconfig.
    - View cluster operation records and task step logs, and retry or skip failed steps.
- Node management:
    - Add and remove nodes, including regular nodes and GPU nodes.
    - Set node labels, taints, and annotations, cordon and uncordon nodes, and evict Pods (with an eviction preview).
    - Reuse node initialization settings with node templates.
- Cluster autoscaling:
    - Adjust the number of nodes automatically according to workload with node pools and Cluster Autoscaler.
    - Supports GPU node pools, initialization settings for scaled-out nodes, and cleanup settings before scale-in.
- Namespace management:
    - Create and delete namespaces, and manage resource quotas and Pod LimitRanges.
- Shared clusters:
    - Share a cluster with specified projects, and assign and reclaim resources by namespace.
- Cluster monitoring:
    - View key metrics such as CPU, memory, and disk, and an overview of nodes and Pods, in the cluster overview.

## Cluster List

The cluster list shows the clusters of the current project and the shared clusters visible to it, including the cluster name/ID, provider, status, environment, cluster type, number of nodes, and cluster resources (CPU/memory/disk). Use the **Hide shared cluster** switch to filter out shared clusters.

Click a cluster name to open the cluster details, which contain the following tabs (the tabs vary by cluster type):

- **Overview**: Resource usage and monitoring charts of the cluster
- **Namespaces**: The namespaces in the cluster and their quotas
- **Info**: Cluster information, cluster configuration, KubeConfig, operation records, and more
- **Network**: The network plugin and container CIDRs of the cluster
- **Control plane**: Control plane node information
- **Nodes**: Node management
- **Autoscaler**: Cluster Autoscaler configuration and node pool management
- **Shared management**: Sharing settings, namespace assignment, and usage overview (requires the feature flag, and is shown only when the current project owns the cluster)
