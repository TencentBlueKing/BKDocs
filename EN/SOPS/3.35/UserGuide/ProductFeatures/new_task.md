# New Task

A flow is a reusable template; clicking **New Task** instantiates the flow into an executable task instance.

## Workflow: Select Nodes - Fill Parameters - Execute Task

### 1. Select Nodes

All nodes are selected by default, or you can tailor the execution scope by:

- Manually checking or unchecking nodes marked as **Optional**
- Selecting a saved **Execution Scheme**
- Using a one-time node selection

> Note: Only nodes configured as **Optional** in the flow template can be excluded during task creation.

![1689067327091](image/new_task/1689067327091.png)

### 2. Fill Parameters

Enter the task name, choose the task type (Regular or Helper Team), and populate all visible input variables:

- **Reuse Last Execution Parameters**: If the template has prior executions, click **Use Last Parameters** to prefill global variable values from the previous run.
- **Duplicate Submission Protection**: Clicking submit locks the button immediately to prevent accidental duplicate task creation.

![Reuse Last Execution Parameters](image/new_task/new-task-reuse-params.png)

![1689067503572](image/new_task/1689067503572.png)

### 3. Execute and Monitor Tasks

Once created, you can monitor execution progress and control both the task and individual nodes:

- **Task Status and Controls**:
  - Start, pause, resume, revoke, or click **Re-run** from the task detail top navigation bar.
  - Tasks display a **Waiting for Action** state when paused on approvals, manual confirmations, or paused subflows (pausing the overall task is disabled while in **Waiting for Action**).
  - Detailed status summaries appear at the top when a task is **Waiting for Action** or **Failed**, helping you jump straight to the relevant node; paused tasks highlight the exact pause position on the canvas.
  - Independent subflows can be paused and revoked individually.

![1689067727868](image/new_task/1689067727868.png)

- **View and Edit Task Parameters**: Inspect or update global input parameters in the right-hand **Task Parameters** drawer.

![1689067866659](image/new_task/1689067866659.png)

- **Inspect Node Details and Execution Previews**:
  - Click any canvas node to view execution records, configuration snapshots, operation history, and invocation logs (execution records load on demand for better performance on large tasks).
  - Both the canvas and node details show retry counts and distinguish **manual skip** from **auto skip**.
  - **Third-Party Plugin Execution Preview**: When `BKAPP_ENABLE_NODE_EXECUTION_PREVIEW=1` is enabled, the node output panel renders streaming reasoning steps and Markdown/raw previews for third-party plugins, with one-click copy and fullscreen support.

![1689068004608](image/new_task/1689068004608.png)

![Third-Party Plugin Node Execution Preview](image/new_task/node-execution-preview.png)

- **Retry or Skip Failed Nodes**:
  - Retry or skip failed nodes; nodes configured with auto-skip can also be skipped manually at runtime.
  - By default, parameter adjustments during retry are performed via the global **Task Parameters** panel. To edit node-level plugin form fields directly on retry, an administrator can enable node-retry parameter editing in `TaskConfig` for the task instance.

![1689068075343](image/new_task/1689068075343.png)

![1689068204366](image/new_task/1689068204366.png)

- **AI BlueKing Assistance and Webhook Callback Logs**:
  - When AI BlueKing is enabled, the task header offers an AI failure-analysis icon (when failed) and a **Task Summary** button, and failed node error banners include a quick AI analysis icon that injects current project and task context automatically.
  - If HTTP Callbacks (Webhooks) are configured on the flow template, open the **Callback Records** drawer from the top-right `...` menu to inspect trigger events, delivery statuses, HTTP status codes, and responses.

![Task Detail AI BlueKing Assistance](image/ai/ai-task-header.png)

![Task Webhook Callback Records](image/new_task/task-webhook-callback.png)
