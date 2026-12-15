# Tasks

On the **Tasks** page, you can inspect all historical task executions in the current project across tabs (All, Manual, API, Periodic, Scheduled) and filter by ID, task name, **Flow ID**, creator, executor, status, creation method (including Manual, API, Periodic, Scheduled, Mini-App, and MCP), and execution proxy.

The table header and top toolbar stay pinned while scrolling. For tasks in the **Waiting for Action** or **Failed** state, you can inspect status details and jump directly to the affected node.

![Tasks](../assets/image-20220915155558408.png)

## Re-run

- Trigger **Re-run** from either the task list or the task detail header bar.
- Standard OPS reuses the previous global variable values whenever compatible and creates a new task using the latest version of the flow template.

![1689066543195](image/task/1689066543195.png)
