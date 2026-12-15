# Product Overview

BlueKing Container Service (BCS) is a **highly scalable, flexible, and easy-to-use container management platform** that supports the community-native **Kubernetes** orchestration engine.

You do not need to install, operate, or maintain the underlying infrastructure. By calling simple APIs or configuring a few settings on the web console, you can start and stop containers, check the status of clusters, containers, and services, and use a range of component services.

## Core Capabilities

- **Unified multi-cloud cluster management**: Create native Kubernetes clusters; create or import public cloud clusters such as Tencent Cloud TKE, Amazon EKS, Google GKE, and Azure AKS; or import any Kubernetes cluster with a kubeconfig file or through its control plane servers.
- **Cluster operations**: Add and remove nodes, reuse node templates, evict Pods, scale nodes automatically with Cluster Autoscaler, and share clusters across projects.
- **Application deployment**: Manage Helm chart repositories and Helm releases, and use versioned template files that can be edited in either form mode or YAML mode.
- **Dashboard**: View and manage Kubernetes objects such as workloads, network, configuration, storage, RBAC, HPA, and custom resources across clusters, with support for custom views.
- **BlueKing integration**: Works with BlueKing IAM, CMDB, Monitor, Log, SOPS, NodeMan, the artifact repository, and other BlueKing products.

## How to Use BCS

You can run a service in three steps:

1. Add a cluster (create or import one).
2. Upload a Helm chart to the chart repository in the BlueKing artifact repository, or create a template file in Deployment Management.
3. Create a Helm release from the chart, or deploy the template file.

For detailed steps, see [Quick Start](./QuickStart.md). For changes in versions 1.30 and 1.31, see [Release Notes](./ReleaseNote.md).
