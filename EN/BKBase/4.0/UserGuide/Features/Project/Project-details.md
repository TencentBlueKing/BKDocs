## Project Details

**Project Details** shows the project ID, roles, service region, associations, and history. Use this page to maintain project information or archive the project.

In the top navigation bar, select **`Project`**, then select **`Project Details`** in the sidebar.

### View project information

![Project details](../media/Project-detail-01-overview.png)

The page includes **Basic Information** and **History**.

| Field | Description |
| --- | --- |
| Project ID | Unique project identifier. It is read-only after creation. Use it for API requests, permission scopes, and troubleshooting. |
| Project name | Project display name |
| Project description | Purpose, intended users, or data scope |
| Project administrators | Members assigned the project administrator role and its management permissions |
| Project observers | Members assigned the project observer role and its viewing permissions |
| Service region | Region used by the project |
| Associated business | Business that owns the project or that the project serves |
| Associated organization | Organization associated with the project |

Adding someone to **Project administrators** or **Project observers** grants the permissions of that role. Removing someone affects the corresponding role permissions. These fields control project-level access.

For other responsibilities, such as data administrator, data developer, data analyst, or resource administrator, assign the role in **Permission Management** and specify its object scope.

**History** shows who created and last modified the project and when.

### Edit project information

Select **`Edit`** in the lower-right corner and update the settings in the side panel.

![Edit project information](../media/Project-detail-02-edit-form.png)

| Setting | Required | Instructions |
| --- | --- | --- |
| Project ID | Yes | Read-only. It starts with a letter or underscore and contains only letters, digits, and underscores. |
| Project name | Yes | Choose a stable, recognizable name of up to 50 characters. |
| Project description | No | Use up to 100 characters to describe the goal, data scope, and owner. |
| Project administrators | Yes | Select members responsible for the project. Saving grants them the administrator role permissions. Use **`Me`** to select yourself. |
| Project observers | No | Select members who need viewing access. Saving grants them the observer role permissions. |
| Service region | Yes | Choose from the regions available under your deployment and organization policies. |
| Associated business | Yes | Select the business that owns the project or that it serves. |
| Associated organization | Yes | Select the organization responsible for the project. |

Select **`Save`** to submit changes or **`Cancel`** to discard them. Verify the administrators, business, and organization so ownership aligns with the intended permission scope.

### Maintain project membership

- Keep at least one administrator available for day-to-day maintenance.
- When an administrator changes roles, assign their replacement before removing them.
- Add only people who need viewing access to **Project observers**. This field grants role permissions directly.
- Review administrators and observers regularly. Remove people who have left, changed teams, or no longer need access.
- Use **Permission Management** to grant other roles or limit access to specific datasets, data sources, tasks, or resources.

### Archive a project

Select **`Archive Project`** in the lower-right corner to end active use. Archiving can affect member access, task maintenance, and future resource use.

Before archiving:

1. Verify that ingestion, cleaning tasks, loading tasks, and Dataflows no longer need to run.

2. Back up or hand over important datasets, query results, function definitions, and configuration according to organizational requirements.

3. Check whether other projects or tasks depend on the project's compute, storage, or authorized resources.

4. Inform project members, data owners, and business owners of the impact.

5. Review the confirmation details and any required approvals for access, recovery, and data retention.

For a temporary pause, use the controls on the relevant data source, cleaning task, loading task, or Dataflow.
