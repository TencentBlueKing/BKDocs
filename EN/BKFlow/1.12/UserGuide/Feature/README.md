# Features

This guide summarizes the core capabilities of BKFlow for integrated system developers and space administrators.

## Workflow Orchestration and Version Management

- **Multiple Canvas Modes**: Supports horizontal (`horizontal`), vertical (`vertical`), and Stage-based canvases. The Stage canvas supports dragging stages, jobs, and nodes for structured pipeline orchestration.
- **Subprocesses and Looping**:
  - **Subprocess References**: Reference templates within the same space, choose target versions, expand nodes inline, and execute subprocesses by iteration count or loop parameters.
  - **Looping Subcanvases**: Nest inline subcanvas nodes with loop rules, variable references, and output aggregation. Task details show per-iteration status and outputs.
- **Workflow Versioning**: When `flow_versioning` is enabled for a space, workflows support drafts, auto-saved snapshots, version history, publishing, rollback, and automated cleanup of expired auto-saved snapshots.
- **A2Flow Simplified Protocol**: Create and pre-validate workflows using simplified JSON (v1 array format and recommended v2 object format), paired with plugin listing and parameter schema APIs for external systems and AI Agents.

## Workflow Debugging

- **Global and Single-Step Debugging**: Debug an entire workflow or run individual/selected nodes step by step, with inline context variable editing, reset, termination, and debugging history.
- **Mocking and Failure Injection**: Configure mocked outputs or inject node failures to verify branching and error handling before downstream services are ready.
- **Conditional Gateway Debugging**: Single-step debugging validates branch expressions and highlights matched branches; global debugging displays gateway execution states.
- **Isolated Debug Snapshots**: Debug results store workflow names, node names, configured inputs, and executed inputs separately, and flag stale results after configuration changes. Debug tasks are excluded from regular task lists and operational statistics by default.

## Plugins and Variables

- **Built-in Plugins**: Includes Pause, Timer, Message Display, Approval, Decision Table, HTTP Request (with JSON escaping and domain allowlist checks), Value Assignment, Notification, Subprocess, and Looping Subcanvas. System administrators can restrict specific built-in plugins to selected spaces.
- **API Plugins (Uniform API and V4 Open Protocol)**:
  - Configure multiple API sources (`uniform_api`), custom HTTP headers, standard HTTP-status response mode, and default or scope-overridden gateway credentials.
  - Supports the V4 open plugin protocol with multi-version catalogs, search, native forms, execution snapshots, synchronous execution, polling, callbacks, and cancellation.
- **BlueKing Plugin Governance**: Supports scheduled catalog synchronization, secondary authorization confirmation by system administrators, per-space usage scopes, and enable/disable controls.
- **Space Plugin Visibility**: Configure `space_plugin_config` with `allow_all`, `allow_list`, or `deny_list` to control which plugins appear in the canvas picker.
- **Variables**: Supports workflow global variables and space-level shared variables, including password variables with encrypted input, variable references, and masked display. Text fields provide variable autocomplete, dropdowns support remote data sources, and URLs support variable rendering.

## Triggers, Callbacks, and Notifications

- **Scheduled Triggers and Periodic Tasks**: Configure Cron schedules, timezones, and execution count limits. Use `allow_multiple_triggers` in Space Config to allow or restrict multiple triggers per workflow.
- **Webhook Subscriptions**: Subscribe to 9 workflow and task lifecycle events (`template_create`, `template_update`, `template_release`, `task_create`, `task_finished`, `task_failed`, `task_paused`, `task_resumed`, `task_revoked`) with configurable retries and timeouts.
- **Workflow HTTP Callbacks**: Notify external systems automatically upon task completion or failure, with delivery timestamps, status codes, and responses recorded in task details.

## Decision Table Management

- Create decision tables backed by the DMN/FEEL engine, configure input/output columns and rule matrices, debug rules online, and bind tables to workflow nodes.
- Import and export decision tables for migration, backup, and reuse.

## Space Governance, Security, and Statistics

- **Grouped Space Config Center**: Organizes space settings into Permissions & Security, Workflow & Canvas Behavior, and API & Plugin Integration, with keyword search, Form/JSON switching, and one-click reset to defaults.
- **Credential Management**: Centrally manages `BK_APP`, `BK_ACCESS_TOKEN`, `BASIC_AUTH`, and `CUSTOM` credentials with scope visibility (`all`, `part`, `none`), optional SM4-GCM ciphertext writes, and BlueKing PaaS KMS startup decryption.
- **Label Management**: Maintains multi-level label trees for categorizing and filtering templates and tasks, with reference count tracking.
- **Composite Token Authorization**: Grants multiple resource permissions in one call via `grants`, supports application-side Token issuance (`apply_token_by_app`), and respects space-level expiration and auto-renewal settings.
- **Operational Statistics**: Collects and aggregates workflow, task, and plugin metrics, supports a dedicated statistics database, and integrates with BK-Vision for system and space dashboards.
