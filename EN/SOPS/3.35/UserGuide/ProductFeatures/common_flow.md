# Common Flows Management

Common flows are centrally maintained by platform teams to encapsulate standardized workflows shared across projects, avoiding duplicated effort.

- Users with common flow management permissions (create/edit/delete) can access **Common Flows Management**, or be granted the built-in **Common Flow Developer (`common_flow_developer`)** role in IAM V4.
- **Visibility Scope Enhancements**:
  - The common flows list supports a **Visibility Scope** column and provides a quick **Visibility Scope** action in each row's `...` menu (requires `common_flow_edit`).
  - Configuring visibility scopes supports **batch search** by project name/ID as well as one-click **copy and paste** of selected projects across flows.

![Common Flows](../assets/image-20220913200012160.png)

![Common Flow Visibility Scope Configuration](image/common_flow/common-flow-scope.png)

## View and Reference Common Flows in Projects

Common flows are orchestrated the same way as project flows. Once created and scoped to a project, they appear under the project's **Flows -> Common Flows** tab for direct execution.

![View Common Flows in Project](../assets/image-20220913204220130.png)

Project flows can also embed common flows as subflow nodes to combine platform-standard steps with business-specific logic.

![Reference Common Flow](../assets/image-20220913204857054.png)

## Common Flow Permissions (IAM V4)

Using a common flow inside a project requires both Standard OPS paired permissions and downstream system permissions:

- **Standard OPS Paired Permissions**:
  - Creating a task from a common flow requires **View Common Flow** (`common_flow_view`), **New Task Using Common Flow** (`common_flow_create_task`), and the project-level permission **Create Task with Common Flow in Project** (`project_common_create_task`).
  - Creating a periodic task from a common flow requires **New Cron Task Using Common Flow** (`common_flow_create_periodic_task`) paired with **Create Periodic Task with Common Flow in Project** (`project_common_create_periodic`).
- **Downstream System Permissions**: Plugins also enforce permissions in their underlying systems (e.g., JOB, CMDB).

For **JOB** plugins, common flow authors should note:

- JOB requires job plans, scripts, and target servers (IP / Host ID) to belong to the same business by default.
- Cross-business file distribution or script execution requires configuring the corresponding IP whitelist under **JOB -> Platform Management -> IP Whitelist**.

### Best Practices

- Because the target business is unknown when authoring a common flow, toggle the **Business** field to **Set as Variable** so it populates automatically with the current business at runtime.
- Target servers default to the current business; to target hosts in another business, specify `CloudArea:IP` and configure the JOB IP whitelist beforehand.

![1689057612859](image/common_flow/1689057612859.png)
