# Cloud Credentials

BCS can create and import container clusters from several cloud providers. You first configure the cloud credential of the provider in the project; BCS then uses it to call the cloud APIs when creating clusters, importing clusters, and managing cloud nodes.

The supported cloud providers and credential contents are as follows:

| Cloud provider | Menu | Credential content |
| --- | --- | --- |
| Tencent Cloud | Tencent Cloud | SecretID, SecretKey |
| Amazon Web Services | Aws Cloud | SecretID (Access Key ID), SecretKey (Secret Access Key) |
| Google Cloud | Google Cloud | Service account key file (JSON) |
| Microsoft Azure | Azure Cloud | SubscriptionID, TenantID, ClientID, ClientSecret |
| Huawei Cloud | Huawei Cloud | SecretID (Access Key ID), SecretKey (Secret Access Key) |

> Note: Whether the Cloud Token menu and each provider submenu are displayed depends on the platform feature flags.

## Create a Credential

### Prerequisites

Before creating a cloud credential, make sure that:

- You have logged in to BlueKing.
- The current user has been granted the **cloud account create** permission of the project in BCS (bk_bcs_app) in BlueKing IAM.
- A service key or service account is ready on the cloud platform. The way to apply for a credential, its format, and its configuration differ slightly between providers. See [Service Account Guide](#appendix-service-account-guide) below.

### Steps

1. Go to **Project > Cloud Token** and select the cloud provider.
2. Click **Create** and enter the following information:
    - **Name**: An easily recognizable name. Only letters, digits, and hyphens (-) are allowed.
    - **Description**: A description that helps manage and distinguish the credential later.
    - **Credential content**: The key information of the provider, as listed in the table above.
3. Click **Validate**. The platform calls the cloud API with the keys you entered to verify that they work.
4. Save the credential after the validation passes.

## Manage Cloud Credentials

### Prerequisites

- You have logged in to BlueKing.
- The current user has been granted the **cloud account manage** permission of the project in BCS (bk_bcs_app) in BlueKing IAM.

### Management Operations

- The key content of an added credential cannot be viewed or edited. A credential can only be deleted.
- Before deleting a credential that is associated with clusters, confirm that those clusters no longer use it.

The credential list shows the following information:

- **Tencent Cloud, AWS, Huawei Cloud**: ID, name, description, SecretID, associated clusters, creation time
- **Google Cloud**: Google project ID, credential name, description, key ID, OAuth2 client ID, associated clusters, creation time, creator
- **Azure**: ID, name, description, SubscriptionID, TenantID, ClientID, ClientSecret (masked), associated clusters, creation time

## Appendix: Service Account Guide

### Tencent Cloud

1. Log in to the Tencent Cloud console, go to the [API key management page](https://console.cloud.tencent.com/cam/capi), and click "Create Key" to generate a SecretID and SecretKey.
2. Go to [Cloud Access Management (CAM)](https://console.cloud.tencent.com/cam), find the user or role, click "Attach Policy", and select the `QcloudKubernetesAdmin` policy so that the API key can manage container clusters. To use autoscaling, the key also needs permissions for CVM, VPC, and Auto Scaling. See [Cluster Autoscaling](../ClusterManager/CA.md).
3. Enter the generated SecretID and SecretKey in BCS.

### Amazon Web Services

1. Log in to the [AWS Management Console](https://console.aws.amazon.com/) and open the IAM service.
2. Create an IAM user and grant the permissions required to manage EKS clusters and node groups (for example, permissions for the EKS, EC2, VPC, and Auto Scaling services).
3. Create an access key for the user. Enter the Access Key ID as the SecretID and the Secret Access Key as the SecretKey.

### Google Cloud

1. Log in to the [Google Cloud Console](https://console.cloud.google.com/) with your Google account.
2. Go to [IAM & Admin](https://console.cloud.google.com/iam-admin), create a service account, and assign it the `Kubernetes Engine Admin` role.
3. Create a key for the service account and download the generated JSON key file.
4. Upload the JSON key file in BCS.

### Microsoft Azure

1. Log in to the [Azure portal](https://portal.azure.com/) and register an application in Microsoft Entra ID. Record the **Application (client) ID** and the **Directory (tenant) ID**, which correspond to ClientID and TenantID.
2. Create a client secret for the application to obtain the ClientSecret.
3. In Access control (IAM) of the target subscription, assign the application the roles required to manage AKS clusters and the related network and compute resources. Record the subscription ID as the SubscriptionID.

### Huawei Cloud

1. Log in to the Huawei Cloud console and go to "My Credentials > Access Keys".
2. Create an access key. Enter the Access Key ID as the SecretID and the Secret Access Key as the SecretKey.
3. Confirm that the account has permission to manage Cloud Container Engine (CCE).

> For more information, see the official documentation of each cloud provider:
> - [Tencent Cloud API key management](https://cloud.tencent.com/document/product/598/37140)
> - [Google Cloud service accounts](https://cloud.google.com/iam/docs/creating-managing-service-accounts)
