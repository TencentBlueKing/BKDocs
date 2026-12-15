# Namespace Management

In a Kubernetes cluster, namespaces can be used to create multiple "virtual clusters". They are a way to divide cluster resources between users or services, and they provide isolation.

Entry: Click a cluster name in the cluster list and switch to the **Namespaces** tab.

## Create a Namespace

1. Click **Create Namespace**.
2. Enter the namespace name. It can contain only lowercase letters, digits, and hyphens (-). In a shared cluster, the name must follow the prefix rule defined by the platform.
3. Configure **quota settings** as needed: enter the request and limit of CPU and memory. The limit must be greater than or equal to the request. In a shared cluster, quotas are required and CPU and memory must be at least 1.
4. Submit.

> Note:
> - A namespace cannot be renamed after it is created. It can only be deleted and created again.
> - In a shared cluster, creating a namespace, adjusting quotas, and deleting a namespace may require approval (whether approval is required depends on the platform configuration). During approval the namespace status is **Pending**, and the applicant can **undo** the application.

## Quota Management

Open the quota management of a namespace to view and adjust its resource quotas. Version 1.31 enhances the quota capabilities.

### Adjust Requests and Limits

Namespace quotas support setting **CPU Request**, **CPU Limit**, **Memory Request**, and **Memory Limit** separately, which correspond to a Kubernetes ResourceQuota. The list shows "used / total" so that you can assess the remaining quota.

### Other Quotas

In addition to the quota managed by the platform by default, you can manage other ResourceQuotas of the namespace under **Other Quotas**:

- Click **Add Quota** and enter the quota name and the CPU and memory requests and limits.
- The quota name must differ from the namespace name, contain only lowercase letters, digits, and hyphens (-), start and end with a letter or digit, and be no longer than 63 characters.
- Quotas can be edited and deleted. Deleting a quota removes its limits immediately and cannot be undone.

### Pod LimitRange

**Pod Limit Ranges** restrict the range of resources that a single Pod in the namespace can request, and correspond to a Kubernetes LimitRange:

- Click **Add Pod LimitRange**, enter the LimitRange name, and set **Min CPU**, **Max CPU**, **Min Memory**, and **Max Memory**.
- Set at least one CPU or memory limit. When both the minimum and maximum are set, the minimum cannot exceed the maximum.
- LimitRanges can be edited and deleted. Deleting a Pod resource limit takes effect immediately and cannot be undone.

## Set Variables

Namespace variables are referenced by Helm or template files at deployment time. After creating namespace-scoped variables in **Deploy > Variables**, use **Set variables** on a namespace to give each namespace a different value.

## Delete a Namespace

Deleting a namespace is a high-risk operation: all resources in the namespace are destroyed, and all data is cleared and cannot be restored. Back up your data in advance.

## Namespace Grouping

When you select a namespace in the Dashboard and other pages, namespaces are grouped into **project namespaces** and **system namespaces** (namespaces used by cluster and platform components, such as `kube-system`), which makes it easier to find business namespaces.
