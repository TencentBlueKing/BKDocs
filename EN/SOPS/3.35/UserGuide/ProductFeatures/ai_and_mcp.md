# AI Assistant and MCP

Standard OPS integrates BlueKing AI capabilities through the embedded **AI BlueKing** assistant, template-level AI failure analysis and summary notifications, AI-assisted flow authoring, and official **MCP (Model Context Protocol)** servers for external AI agents.

## 1. AI BlueKing Assistant

When `AI_SOPS_AGENT_URL` is configured, Standard OPS enables the floating AI BlueKing assistant (`@blueking/ai-blueking`), automatically injecting current page context (project/business ID, task ID, and route parameters):

- **Product Q&A**: Answer usage questions, expression syntax queries, and troubleshooting tips directly inside the UI, with `/`, `@`, and `\` shortcuts for Skills, Tools, MCP, and Prompts.

![AI BlueKing Assistant](image/ai/ai-blueking-panel.png)

- **Task Failure Troubleshooting & Execution Summary**: Failed tasks display an AI failure-analysis icon and a **Task Summary** button in the task header bar, alongside an AI shortcut inside the failed node error banner, automatically injecting task and node context to output root-cause analysis and resolution steps.

![Task Detail AI Entry](image/ai/ai-task-header.png)

![Failed Node Detail AI Icon](image/ai/ai-task-failed-node.png)

![AI BlueKing Failure Analysis](image/ai/ai-task-assistant.png)

- **Script Authoring and Audit**: Built-in code editors include a top-right AI menu (**Write Script** / **Script Audit**) powered by the scripting subagent to inspect operational scripts for syntax and safety issues.

![Code Editor AI Script Audit](image/ai/ai-script-audit.png)

## 2. Template AI Failure Analysis and Summary Notifications

When `ENABLE_AI_NOTIFICATION=1` is enabled, flow templates expose AI notification settings in the right-hand **Basic Info** panel:

- Configure personal notification channels and group chat destinations independently for **AI Failure Analysis Reports** and **AI Execution Summary Reports**.
- When a task fails or finishes, the dedicated `ai-notify` Celery worker invokes the SOPS AI agent to generate and deliver the report (periodic tasks are excluded by default to prevent notification storms).

![Template AI Notification Settings](image/ai/ai-template-notify.png)

## 3. AI-Assisted Flow Orchestration

Controlled per project via `ProjectConfig.custom_display_configs`:

- **Canvas AI Auto-Layout (`enable_ai_layout`)**: Adds an **AI Layout** button to the flow editor toolbar to automatically optimize node alignment and edge routing.
- **AI Flow Generation (`enable_agent_generate`)**: Adds an **AI Generate** entry to the project flow list to generate editable workflow drafts from natural language prompts.

## 4. Official MCP Servers

Standard OPS exposes 4 official MCP servers over `streamable_http` (with OAuth2 public client support) through BlueKing API Gateway, synchronized automatically by `sync_saas_apigw`:

| MCP Server ID | Display Name | Tools | Core Coverage |
| --- | --- | --- | --- |
| `task` | Standard OPS - Task Management | 16 | Create/start/operate tasks, query task lists/details/statuses/operation records, inspect node details/data/logs/callbacks, query projects |
| `template` | Standard OPS - Flow Templates | 9 | Query project and common flow lists/details, query execution schemes, preview task trees, list plugins, query projects |
| `periodic` | Standard OPS - Periodic Tasks | 8 | Create, query, enable/disable periodic tasks, update Crontab schedules and global constants, query projects |
| `analytics` | Standard OPS - Analytics | 5 | Query projects, task lists, Mini-App lists, and effective task execution durations |

**MCP Invocation Optimizations**:

- Requests detected as MCP traffic (app code prefixed with `v_mcp` or carrying the `X-Bkapi-Mcp-Server-Id` header) automatically strip or trim bulky response fields such as `pipeline_tree` and `auth_actions` to reduce token overhead.
- Tasks created via MCP are tagged with `create_method = "mcp"` for filtering and auditing.
