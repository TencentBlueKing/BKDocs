# Node Templates

A node template stores the initialization settings of worker nodes. Selecting a node template when adding nodes or creating a cluster sets the labels, taints, annotations, kubelet parameters, and initialization flow of the nodes in one place, so you do not have to configure them repeatedly.

Entry: **Clusters > Node Template**.

> Note: The Node Template menu is controlled by a platform feature flag.

## Create a Node Template

Click the create button and enter the following content.

### Basic Information

- **Template name**: The name of the node template.
- **Description**: What the template is used for.

### Labels & Taints

- **Labels**: Labels set automatically after a node is added.
- **Taints**: Taints set automatically after a node is added.
- **Annotations**: Annotations set automatically after a node is added.

### Kubelet Parameters

The adjustable kubelet parameters are listed in a table with the parameter name, description, default value, and current value. After making changes, you can preview the modified values to compare them with the previous ones, or reset the parameters to their defaults.

### Initialization Settings

- **Pre-initialization**: Runs before the node joins the cluster. Only bash scripts are supported for now.
- **Post-initialization**: Runs after the node joins the cluster. Two methods are supported:
    - **Simple script execution**: Only bash scripts are supported.
    - **SOPS flow execution**: Select a SOPS flow of the business and enter the task parameters (only input-box parameters are supported for now; leaving a value empty uses the default value of the flow parameter). This suits complex initialization scenarios. Click the debug button to verify that the flow runs correctly; do not use built-in variables when debugging.

> Tip: If a SOPS task fails, check whether the current user has permission to execute the SOPS flow.

## Use a Node Template

- **Adding nodes**: Select the template in **Node initialization template** on the add node page.
- **Creating a cluster**: Select the node initialization template in the add node step of cluster creation.
- **Node pools**: The initialization settings for scaled-out nodes in a node pool have the same meaning as the initialization settings in a node template. See [Cluster Autoscaling](./CA.md).

## Manage Node Templates

In the node template list, you can view template details, and edit and delete templates.
