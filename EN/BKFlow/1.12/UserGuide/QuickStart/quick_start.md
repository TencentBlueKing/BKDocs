# Quick Start

> This guide walks new users through creating a space in BKFlow and experiencing core capabilities as a space administrator. For full platform integration, see [System Access](../SystemAccess/system_access.md).

## Create a Space

Click **Experience Now** on the homepage.

![Experience Now](assets/homepage.png)

Fill in the space name, bound application, and related fields, then submit. BKFlow automatically adds you as an administrator of the new space.

![Create a New Space](assets/space_create.png)

## Space Configuration

Open **Space Config** in the space console to manage space-level settings in the grouped Config Center. Saved settings apply across the entire space:

| Group | Settings |
| --- | --- |
| Permissions & Security | Space Administrators (`superusers`), Token Expiration (`token_expiration`), Token Auto-Renewal (`token_auto_renewal`), API Gateway Credential (`api_gateway_credential_name`) |
| Workflow & Canvas Behavior | Workflow Versioning (`flow_versioning`), Allow Multiple Triggers (`allow_multiple_triggers`), Gateway Expression (`gateway_expression`), Canvas Mode (`canvas_mode`) |
| API & Plugin Integration | API Plugins (`uniform_api`), Space Plugin Config (`space_plugin_config`) |

The Config Center supports searching by display name or key, switching between Form and JSON views (for gateway credentials, API plugins, and plugin visibility), and resetting individual items to defaults (except Space Administrators).

![Space Configuration](assets/space_config.png)

## Workflow Management

Under **Workflows**, space administrators can filter templates by ID, name, labels, creator, and updater, and create, edit, clone, batch-delete, or tag templates.

![Workflow List](assets/template_list.png)

In the workflow editor, orchestrate nodes using horizontal, vertical, or Stage canvases. You can reference subprocesses (with loop support), nest looping subcanvases, configure global and space variables (including password variables), manage scheduled triggers, and use drafts, publishing, and rollback when versioning is enabled.

![Workflow Editor](assets/template_edit.png)

Click **Debug** to enter debugging mode, supporting global debugging, single-step debugging, conditional gateway branch evaluation, mocked node outputs, and failure injection.

![Workflow Debug Mock](assets/debug_mock.png)

![Mock Parameters](assets/mock_params.png)

Click **Execute** to launch a debug run and inspect real-time node states, configured inputs, and executed inputs. Mocked nodes output their configured mock data directly.

![Debug Task Execution](assets/mock_task.png)

## Task Management

Under **Tasks**, space administrators can inspect production tasks and debug tasks (debug tasks are separated from the regular task list by default and excluded from operational statistics), filter by status, task IDs, labels, and source, and expand subprocess runs, looping subcanvas outputs, and HTTP callback delivery records in task details.

![Task List](assets/task_list.png)

## Decision Table Management

Under **Decision Tables**, space administrators can create decision tables, bind them to workflow templates, define input/output fields and rule rows, and import or export decision tables.

![Decision Table Fields](assets/dmn_field.png)

Review the configured rules in the decision table detail view.

![Decision Table Details](assets/dmn_detail.png)

Test rule matching directly in the Admin console.

![Decision Table Debug](assets/dmn_debug.png)

Add a Decision Table node in a workflow template and bind the verified table for task execution.

![Decision Table in Workflow](assets/dmn_in_template.png)

## Credentials, Plugins, and Labels

- **Credentials**: Under **Credentials**, create and store encrypted credentials of four types — BlueKing App (`BK_APP`), Login Session (`BK_ACCESS_TOKEN`), Basic Auth (`BASIC_AUTH`), and Custom (`CUSTOM`) — and control access via visibility scopes (all workflows, specific scopes, or disabled) for gateway credentials, API plugins, and task execution.
- **Space Plugin Management**: Under **Plugins**, browse the space's synced plugin directory tree, manage categories in batches, and enable or disable individual plugins.
- **Labels**: Under **Labels**, manage multi-level label trees and view reference counts to organize and filter templates and tasks across the space.

## Operational Statistics

When integrated with BlueKing BK-Vision and configured with a space dashboard UID, space administrators can view workflow, task, and plugin statistics directly under **Statistics**.

## System Administration

System administrators have access to platform-wide controls in the Admin console:

- **Spaces**: View and manage all spaces across the platform.
- **Modules**: Map spaces to dedicated Engine modules for compute or compute + storage isolation.
- **Plugins**: Perform secondary authorization for BlueKing plugins, configure allowed spaces, and manage catalog sync and enablement.
- **Engine Control Panel**: Inspect engine runtime status and run diagnostic or operational actions.

![System Administration](assets/system_admin.png)
