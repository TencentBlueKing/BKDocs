# View Management

The Dashboard is used to view and manage the Kubernetes resources in clusters. Version 1.30 added **view management**: save frequently used query conditions as a view, and see resources aggregated across clusters and namespaces without switching clusters repeatedly.

Entry: **Dashboard** in the top navigation bar. Switch views with the view selector in the upper left corner.

## View Types

| Type | Description |
| --- | --- |
| Cluster view | A built-in view that shows the resources of a single cluster. After a cluster and namespace are selected, the resources in that scope are shown |
| Custom view | A view saved by a user. It can contain several clusters and namespaces, together with query conditions such as creator, resource name, and labels |

## Create a Custom View

1. Click the button for adding a custom view in the view selector.
2. Enter the **view name**.
3. Set the **view data range**: click **Add cluster** and select clusters and their namespaces. You can select all namespaces, and you can select several clusters in bulk.
4. Click **Add query field** and add conditions as needed:
    - **Creator**: Show only the resources created by specified users.
    - **Resource name**: Filter by a keyword of the name.
    - **Labels**: Filter by label key and value.
    - **Source**: Filter by deployment source, with fuzzy search by template file name or Helm name.
5. A preview of the view result is shown while you edit. After confirming, click **Confirm and switch**.

You can also select a cluster and namespace and set query conditions in a cluster view first, and then click **Save as view**.

## Use Views

- **Switch views**: Search for and select a view in the view selector. The resource list is shown according to the data range and query conditions of the view.
- **Resource categories**: The menu on the left groups resources into workloads, network, configuration, storage, RBAC, HPA, CRD, and so on. Turn on **Available Categories** to hide categories without data, and click **More** to find other resource types.
- **Adjust conditions temporarily**: In a view you can temporarily modify the query conditions and click **Search**. Click **Reset** to restore the conditions saved in the view.
- **Search**: Resource lists can be searched by resource name and creator. The Pod list can also be searched by IP.

## Manage Views

In the view selector, the following operations are available for custom views:

- **Edit**: Modify the view name, data range, and query conditions.
- **Clone**: Create a new view based on an existing one.
- **Delete**: Delete views that are no longer used.

> Note:
> - After a cluster or namespace in a view is deleted, the corresponding condition becomes invalid, and the page prompts you to select again.
> - A view only stores query conditions. Which resources you can see still depends on the permissions the current user has in BlueKing IAM. For resources without permission, the page prompts you to apply.

## Usability Improvements

Version 1.31 improves the experience of the Dashboard:

- Resource lists remember the column widths you have adjusted.
- When you enter the Dashboard again, the last selected namespace is remembered.
- The namespace selector groups namespaces into project namespaces and system namespaces.
