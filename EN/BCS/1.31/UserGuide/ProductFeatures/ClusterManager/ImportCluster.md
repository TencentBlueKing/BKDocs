# Import an External Cluster

BCS can import existing Kubernetes clusters and manage them in one place. There are three ways: import a public cloud cluster with cloud credentials, import any cluster with a kubeconfig file, and import a cluster through its control plane servers.

## Prerequisites

- You have logged in to BlueKing.
- The current user has been granted the **project view** and **cluster create** permissions of BCS (bk_bcs_app) in BlueKing IAM.
- The user is a **business maintainer** of the CMDB business associated with the project.

## Comparison of Import Methods

| Method | Scope | Advantages | Limitations |
| --- | --- | --- | --- |
| Cloud credentials | Clusters on Tencent Cloud, AWS, Google Cloud, Azure, and Huawei Cloud | Extends management to cloud resources; supports adding nodes, node pools, and autoscaling | The cloud credential of the provider must be configured in advance |
| kubeconfig | Any Kubernetes cluster | Compatible with all kinds of Kubernetes clusters, not limited to cloud providers; in-cluster resources can be managed | Other resources on the cloud platform cannot be managed and node management is unavailable; the platform must be able to reach the cluster APIServer |
| Control plane servers | Any Kubernetes cluster whose control plane hosts can run kubectl | The cluster is managed through an agent installed in it, so the cluster APIServer does not need to be exposed to the platform | The control plane hosts must be registered in the CMDB business with the GSE Agent installed |

## Open the Import Page

Select **Clusters** in the top navigation bar, click **Add Cluster**, and select an import method in the **Import external cluster** category.

## Import with Cloud Credentials

Click **Cloud Provider**, select a cloud provider, and enter the following information:

- **Cluster name**: An easily recognizable name for the imported cluster.
- **Environment** (some providers): Test or production.
- **Cloud credential**: Select a [cloud credential](../ProjectManager/CloudToken.md) configured in Project Management, or click the create button to add one.
- **Resource group** (Azure only): Select the resource group of the cluster.
- **Region**: Select the region of the cluster.
- **Cloud cluster ID**: Select the cloud cluster obtained with the cloud credential.
- **Network** (Tencent Cloud only): Select intranet or extranet access.
- **Area**: Select the control area of BlueKing NodeMan (GSE Agent).
- **Description**: A description that helps understand and manage the cluster.

Then run the connectivity test (**Test**; for Tencent Cloud, **Usability testing**). After the test passes, click **Import**.

## Import with a kubeconfig File

Click **Imported Cluster (via kubeconfig)** and enter the following information:

- **Cluster name**
- **Environment**: Test or production.
- **Description**
- **Cluster KubeConfig**: Upload the file with **File Import**, or paste the content of the kubeconfig file into the text box. The kubeconfig must have the kube-admin role.

Click **Usability testing** to verify the kubeconfig. After the test passes, click **Import** to start importing the cluster.

## Import Through Control Plane Servers

Since version 1.30, a cluster can be imported through its control plane servers: the platform runs a SOPS flow on the control plane hosts to install an agent (bcs-kube-agent) in the cluster, and the agent connects to the platform, which brings the external cluster under management.

Click **Imported Cluster (via bk-sops)** and enter the following information:

- **Cluster name**
- **Environment**: Test or production.
- **Control plane**: Click **Add Server** and select the Master nodes of the cluster from the host topology of the CMDB business. The selected hosts must be able to run kubectl, and their agent status must be normal.
- **Advanced parameters** (optional): Extra parameters required by the import flow, entered as key-value pairs.
- **Description**

After clicking **Import**, click **Show log** in the cluster list to follow the import progress.

> Note: Import through control plane servers is controlled by a platform feature flag. When it is not enabled, the card is grayed out and cannot be selected.

## Managing Imported Clusters

- An imported cluster can be used in the Dashboard and in Deployment Management in the same way as a cluster created by the platform.
- Node management is unavailable for clusters imported with a kubeconfig file. Imported clusters do not support adding nodes from existing servers.
- Deleting an imported cluster does not perform any operation on the cluster itself and does not clean up any resource in it. After deletion the platform can no longer manage the cluster; clean it up manually as needed.
