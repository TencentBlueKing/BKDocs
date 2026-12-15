# Release Notes

This page summarizes the main changes in BCS between version 1.29 and version 1.31 (covering versions 1.30 and 1.31), so that existing users can quickly learn what is new.

## Version 1.31

### New Features

| Module | Feature | Description |
| --- | --- | --- |
| Common | Multi-tenancy | Supports deployment in multi-tenant mode and provides multi-tenant capabilities |
| Common | Sub-path deployment | Supports deployment under a sub-path |
| Cluster Management | Custom images | Supports creating clusters and adding nodes with custom images |
| Cluster Management | Pre-run SOPS flows | Adding nodes to native clusters, and adding nodes through Cluster Autoscaler (CA), supports pre-run Standard Ops (SOPS) flows |
| Cluster Management | Shared cluster approval | Shared clusters support customizable approval configuration |
| Cluster Management | Cluster audit logs | Supports configuring cluster audit logs |
| Cluster Management | GPU nodes | Supports manually adding and removing GPU nodes; Cluster Autoscaler supports GPU node pools |
| Cluster Management | IPv6 | Tencent Cloud public cloud clusters support IPv6 |
| Cluster Management | Nodes and tasks | Supports node annotations and copying the cluster kubeconfig; cluster tasks can be skipped or retried |
| Deployment Management | Template files | Template files support sub-folders and deploying multiple selected template files at once |
| Deployment Management | Deployment preview | Template file deployment supports a diff preview; Helm deployment adds a native mode |
| Dashboard | CRD | The CRD list supports all APIResources; CRD details show the Pod list of specific resources |
| Dashboard | Namespace grouping | Namespaces are grouped into project namespaces and system namespaces |
| Dashboard | Resource details | The resource details page supports scaling and opening in a new page |
| Dashboard | Pod monitoring | Pod monitoring supports switching between CPU request/limit usage and CPU peak usage |
| Namespace | Quotas and LimitRange | Namespace quotas support adjusting requests and limits, managing multiple resource quotas, and managing Pod LimitRanges |
| Data sync | CMDB | Container data synchronized to CMDB supports CRD resources |

### Improvements

| Module | Description |
| --- | --- |
| Common | Upgraded Golang to 1.27 and Node.js to 24 |
| Cluster Management | Improved prompts for cluster creation, node addition, and related operations |
| Cluster Management | Updated the Kubernetes cluster versions that can be managed |
| Cluster Management | Improved node Pod eviction with an eviction preview that shows DaemonSet Pods and PDB-protected Pods separately |
| Cluster Management | Multiple feature and stability improvements for Amazon EKS, Google GKE, and Azure AKS node pools |
| Cluster Management | Partially failed node add/remove operations can be retried; improved task log display |
| Dashboard | Remembers column widths and the last selected namespace; Pod details embed event query from the monitoring platform |
| Quota Management | Redesigned the quota management page |
| WebConsole | Supports entering initContainers and Windows copy shortcuts |
| Security | Fixed multiple XSS risks and upgraded frontend dependencies |

## Version 1.30

### New Features

| Module | Feature | Description |
| --- | --- | --- |
| Dashboard | View management | Users can create and manage custom views |
| Cluster Management | Multi-cloud clusters | Added support for Amazon EKS, Google GKE, and Azure AKS clusters |
| Cluster Management | Import via cloud credentials | Supports importing Amazon EKS and Azure AKS clusters via cloud credentials and configuring Cluster Autoscaler |
| Cluster Management | Import via control plane servers | Supports importing Kubernetes clusters through their control plane servers |
| Deployment Management | Template files | Added the template file feature |

### Improvements

| Module | Description |
| --- | --- |
| Dashboard | Multiple usability improvements |
| Cluster Management | Various functional and interaction enhancements |
| Deployment Management | Improved stability |

## Upgrade Notes

- **Template sets will be removed soon**: The **TemplateSets** menu in Deployment Management is marked as "Deprecated Soon". Use [Template Files](./ProductFeatures/DeployManager/TemplateFile.md) instead.
- **Multi-tenant configuration**: The tenant switch is unified into a single setting, `tenant`, with the values `single` (single tenant), `multi` (multi-tenant), and `off` or empty (disabled). The old multi-tenant switches no longer take effect. Environments that already run in multi-tenant mode must change the configuration to `tenant: multi` before upgrading; otherwise the platform runs with tenancy disabled.
- **Feature flags**: Some menus and features are controlled by platform feature flags, for example native Kubernetes clusters, import via control plane servers, node templates, and shared management. If an entry is missing from the page, ask the platform administrator whether the feature is enabled.
