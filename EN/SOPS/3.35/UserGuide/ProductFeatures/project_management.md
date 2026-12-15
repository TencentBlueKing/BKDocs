# Project Management

The **Project Management** page lists all projects for which you hold **View Project** (`project_view`) permission, allowing you to view, edit, and enable/disable projects.

![Project Management](../assets/image-20220913195002671.png)

## Project Configuration

Open a project's **Project Configuration** page to manage project-wide settings:

- **Execution Proxy**: Configure the default execution proxy and exempt whitelist users, either in the UI or via the API Gateway endpoint `modify_project_executor_proxy`.
- **Staff Groups**: Define custom member groups for notifications and approvals.
- **Labels**: Organize flow templates with project labels.
- **Project Variables**: Maintain shared project-level variables referenced in flows as `${_env_key}`.
- **Task History Cleanup Scope**: Configure per-project cleanup `create_methods` in `ProjectConfig.task_clean_configs`; historical task cleanup also removes orphaned engine log entries automatically.

![Project Configuration](../assets/image-20220913195128070.png)
