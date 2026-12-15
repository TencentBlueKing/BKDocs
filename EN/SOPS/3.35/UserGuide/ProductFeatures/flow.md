# Flows

## Project Flows and Common Flows

Flows are the core capability of Standard OPS and are divided into **Project Flows** and **Common Flows**:

1. **Project Flows**: Lists all flow templates within the current project, supporting creation, editing, cloning, YAML/JSON import and export, and execution scheme management. When the AI flow generation feature flag (`enable_agent_generate`) is enabled for the project, the flow list also provides an **AI Generate** entry to draft flows from natural language prompts.

![1689062968100](image/flow/1689062968100.png)

2. **Common Flows**: Displays all common flows accessible to the current project. Maintained centrally by platform teams, common flows are read-only at the project level and can be executed directly or referenced as subflow nodes.

![1689063076776](image/flow/1689063076776.png)

## Visual Flow Editor and Canvas Capabilities

Users build flows visually on an interactive canvas with keyboard shortcuts, minimap navigation, drag-and-align, edge routing, and image export.

- **Canvas AI Auto-Layout**: When `enable_ai_layout` is enabled for the project, the canvas toolbar displays an **AI Layout** button to automatically arrange complex multi-branch topologies.
- **iframe Embedding Support**: Flow editor and task execution pages can be embedded inside external applications via iframe (`@blueking/sub-saas` synchronizes routes via `postMessage` and automatically hides the top navigation bar when embedded).

![1689063616746](image/flow/1689063616746.png)

## Flow Components

A flow consists of **Control Nodes**, **Plugin Nodes (Built-in / Third-Party)**, **Subflow Nodes**, and **Sequence Flows**:

### 1. Control Nodes

Control nodes form the skeleton of a workflow:

- **Start Node**: Marks the start of the flow.
- **End Node**: Marks the end of the flow.
- **Parallel Gateway**: Starts concurrent branches (must pair with a converge gateway).
- **Exclusive Gateway**: Starts conditional branching and routes to the single branch whose expression evaluates to `True`.
- **Conditional-Parallel Gateway**: Starts conditional concurrent branching (must pair with a converge gateway) and runs all matching branches in parallel.
- **Converge Gateway**: Ends parallel or branched paths.

### 2. Standard Plugin Nodes and Third-Party Plugins

- **Built-in and Third-Party Plugins**: The node configuration drawer provides both **Built-in Plugins** (BlueKing Services, CMDB, JOB, Monitor, Node Management, GSEKit, WeCom, etc.) and **Third-Party Plugins** directly inside flow orchestration.
- **Notable Built-in Plugin Capabilities**:
  - Added Node Management V3 (`nodemgr`) plugins, controlled by `BK_NODEMGR_ENABLE=1` (legacy Nodeman plugins can be hidden via `BK_NODEMAN_ENABLE=0`).
  - Approval plugin integrates with ITSM V4 approval workflows.
  - WeCom notification plugin supports `markdown_v2` message formatting.
  - Monitor **Disable Alarm Shield** plugin supports disabling multiple shield policies in a single call (comma-separated IDs).
  - Updated JOB plugins (Fast Execute Script, Fast Push File, Execute Job Plan) support `host_id` as target server identifiers.
  - HTTP Request plugin enables internal/private-IP SSRF domain checks by default (`ENABLE_HTTP_PLUGIN_DOMAINS_CHECK`).

![1689064850717](image/flow/1689064850717.png)

- **Node Configuration and Version Switching**:
  - Configure plugin version, input parameters, and failure policies (manual/auto skip, manual/auto retry, and configurable auto-retry max interval capped by `BKAPP_TASKFLOW_NODE_AUTO_RETRY_MAX_INTERVAL`).
  - Switching plugin versions automatically preserves compatible input parameter values.
  - Input fields with lengthy variable references remain readable without hiding trailing content.

![1689063985716](image/flow/1689063985716.png)

### 3. Subflow Nodes

Subflow nodes nest and reuse existing project or common flows. Single-node and batch subflow updates follow identical parameter-reuse logic, preserving parent variable bindings whenever types remain compatible.

![1689064675034](image/flow/1689064675034.png)

### 4. Global Variables

- Global variables store shared template parameters referenced via `${KEY}` in node inputs and branch expressions, resolved at runtime.
- Supported types include input box, textarea, datetime, integer, IP selector, dropdown, and **password**. Marking a variable as **Show (Input)** exposes it as a task creation input.
- **Global Password Variables**: Supported across all built-in and third-party plugins. Third-party plugins automatically decrypt password inputs while preventing plaintext secrets from appearing in execution logs.

![1689065577198](image/flow/1689065577198.png)

- **Convert Input to Variable**: Any plugin input field can be toggled to **Set as Variable** to create a global variable and defer its value to task execution time.

![1689066090795](image/flow/1689066090795.png)

- **Convert Output to Variable**: Exposing a node output as a global variable makes it available to downstream nodes and gateway expressions.

## Advanced Template Settings

In the right-hand **Basic Info** panel of the flow editor, alongside template metadata, execution proxies, and standard notifications, you can configure:

- **HTTP Callback (Webhook)**: Enable HTTP callbacks with method, URL, authentication (None / Bearer Token / Basic Auth), custom headers, and debug testing to push task results on completion or failure; also configurable in bulk via the open API.
- **AI Failure Analysis and Execution Summary Notifications**: When `ENABLE_AI_NOTIFICATION=1` is enabled, configure personal notification channels or group chat destinations to automatically deliver AI-generated failure analysis and task summary reports.

![Flow Basic Info HTTP Callback](image/flow/flow-http-callback.png)

![Flow Basic Info AI Notification](image/ai/ai-template-notify.png)
