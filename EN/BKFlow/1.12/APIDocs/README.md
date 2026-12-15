# API Documentation

BKFlow open APIs are exposed through BlueKing API Gateway (APIGW). Apply for gateway permissions in the BlueKing Developer Center, then invoke APIs with application credentials, user authentication, or a BKFLOW-TOKEN.

For detailed field definitions and per-endpoint examples, see the [BKFlow APIGW Docs directory](https://github.com/TencentBlueKing/BKFlow/tree/master/bkflow/apigw/docs/en).

## General

### Authentication

| Method | Applicable APIs | Description |
| --- | --- | --- |
| Application auth | Space, template, task, label, variable, credential, Webhook, and `*_by_app` APIs | Pass `bk_app_code` and `bk_app_secret` via APIGW; BKFlow verifies binding between the app and target space |
| Application + User auth | `apply_token` and user-scoped SDK endpoints | Requires both app credentials and a valid user login session (`bk_token` / `access_token`) |
| BKFLOW-TOKEN | Embedded canvas and SDK debugging endpoints | Issued via `apply_token` or `apply_token_by_app` and attached by the frontend when accessing authorized resources |

### Common Response Format

```json
{
  "result": true,
  "data": {},
  "message": ""
}
```

## Core Endpoint Reference

### Spaces and Space Config

| Operation | Method | Path | Description |
| --- | --- | --- | --- |
| `create_space` | POST | `/create_space` | Create a space bound to an application |
| `get_space_configs` | GET | `/space/{space_id}/get_space_configs/` | Retrieve space configurations |
| `renew_space_config` | POST | `/space/{space_id}/renew_space_config/` | Update or refresh space configurations |
| `grant_apigw_permission_to_app` | POST | `/space/{space_id}/grant_apigw_permissions_to_app/` | Grant APIGW permissions to an app |

### Credentials and Space Variables

| Operation | Method | Path | Description |
| --- | --- | --- | --- |
| `create_credential` | POST | `/space/{space_id}/create_credential/` | Create a space credential |
| `update_credential` | PUT | `/space/{space_id}/credential/{credential_id}/update_credential/` | Update a space credential |
| `create_variable` | POST | `/space/{space_id}/create_variable/` | Create a space variable |
| `update_variable` | PUT | `/space/{space_id}/variable/{variable_id}/update_variable/` | Update a space variable |
| `delete_variable` | POST | `/space/{space_id}/variable/{variable_id}/delete_variable/` | Delete a space variable |
| `get_variable_list` | GET | `/space/{space_id}/get_variable_list/` | List space variables |

### Templates and Versioning

| Operation | Method | Path | Description |
| --- | --- | --- | --- |
| `create_template` | POST | `/space/{space_id}/create_template/` | Create a template (horizontal, vertical, or Stage canvas) |
| `update_template` | PUT | `/space/{space_id}/template/{template_id}/update_template/` | Update a template |
| `delete_template` | DELETE | `/space/{space_id}/template/{template_id}/delete_template/` | Delete a template |
| `batch_delete_template` | POST | `/space/{space_id}/batch_delete_template/` | Batch delete templates |
| `get_template_list` | GET | `/space/{space_id}/get_template_list/` | List templates (filterable by IDs, labels, creator, updater) |
| `get_template_detail` | GET | `/space/{space_id}/template/{template_id}/get_template_detail/` | Get template details |
| `release_template` | POST | `/space/{space_id}/template/{template_id}/release_template/` | Publish a template version |
| `rollback_template` | POST | `/space/{space_id}/template/{template_id}/rollback_template/` | Roll back a template to a prior version |
| `validate_pipeline_tree` | POST | `/space/{space_id}/validate_pipeline_tree/` | Validate a `pipeline_tree` structure |

### A2Flow Protocol and Plugin Schemas

| Operation | Method | Path | Description |
| --- | --- | --- | --- |
| `list_plugins` | GET | `/space/{space_id}/list_plugins/` | List plugins available in a space |
| `get_plugin_schema` | GET | `/space/{space_id}/get_plugin_schema/` | Fetch input/output schema for a plugin |
| `validate_a2flow` | POST | `/space/{space_id}/validate_a2flow/` | Dry-run validate an A2Flow v2 definition |
| `create_template_with_a2flow` | POST | `/space/{space_id}/create_template_with_a2flow/` | Import simplified A2Flow JSON (v1/v2) as a template |

### Task Creation, Control, and Queries

| Operation | Method | Path | Description |
| --- | --- | --- | --- |
| `create_task` | POST | `/space/{space_id}/create_task/` | Create a task from a template |
| `create_task_without_template` | POST | `/space/{space_id}/create_task_without_template/` | Create a template-free task |
| `create_mock_task` | POST | `/space/{space_id}/create_mock_task/` | Create a Mock debug task |
| `operate_task` | POST | `/space/{space_id}/task/{task_id}/operate_task/{operation}/` | Control a task (`start`, `pause`, `resume`, `revoke`) |
| `operate_task_node` | POST | `/space/{space_id}/task/{task_id}/node/{node_id}/operate_node/{operation}/` | Operate a task node (retry, skip, callback, etc.) |
| `get_task_list` | GET | `/space/{space_id}/get_task_list/` | List tasks (filterable by status, IDs, labels, source) |
| `get_task_detail` | GET | `/space/{space_id}/task/{task_id}/get_task_detail/` | Get task details |
| `get_task_states` | GET | `/space/{space_id}/task/{task_id}/get_task_states/` | Get task execution states |
| `get_tasks_states` | POST | `/space/{space_id}/get_tasks_states/` | Batch fetch states for multiple tasks |
| `get_task_node_detail` | GET | `/space/{space_id}/task/{task_id}/node/{node_id}/get_task_node_detail/` | Get node execution details and snapshot config |
| `get_task_operation_record` | GET | `/space/{space_id}/task/{task_id}/get_task_operation_record/` | Get task operation audit records |
| `delete_task` | DELETE | `/space/{space_id}/task/{task_id}/delete_task/` | Delete a task |

### Labels, Tokens, and Webhooks

| Operation | Method | Path | Description |
| --- | --- | --- | --- |
| `create_label` / `update_label` / `delete_label` | POST / PATCH | `/space/{space_id}/create_label/`, etc. | Manage space labels |
| `get_label_list` / `get_label_tree` / `get_label_ref_count` | GET | `/space/{space_id}/get_label_tree/`, etc. | Query flat labels, label trees, and reference counts |
| `update_template_labels` / `update_task_labels` | POST | `/space/{space_id}/template/{template_id}/update_labels/`, etc. | Update template or task labels |
| `apply_token` | POST | `/space/{space_id}/apply_token/` | Issue single or composite Token (user-authenticated) |
| `apply_token_by_app` | POST | `/space/{space_id}/apply_token_by_app/` | Issue Token for a designated user (app-authenticated) |
| `revoke_token` | POST | `/space/{space_id}/revoke_token/` | Revoke a Token |
| `apply_webhook_configs` | POST | `/space/{space_id}/apply_webhook_configs/` | Configure space Webhook subscriptions |

### App-Direct APIs and SDK Endpoints

- **App-Direct APIs (no `space_id` required)**: When a template is bound to a BlueKing application, call `get_template_detail_by_app`, `create_task_by_app`, `operate_task_by_app`, and `get_task_states_by_app` using app credentials.
- **Canvas and Debugging SDK APIs (`/sdk/...`)**: Expose draft/auto-save snapshots, version publishing and rollback, global and single-step debugging (`/sdk/template/debug/*`), trigger controls, auto-layout, and node logs for custom frontend integrations.

## Examples

### Issue a Composite Token (`apply_token` / `apply_token_by_app`)

`POST /space/{space_id}/apply_token/` (or `POST /space/{space_id}/apply_token_by_app/` with `user` included):

```json
{
  "user": "alice",
  "grants": [
    {
      "resource_type": "TEMPLATE",
      "resource_id": "100",
      "permission_type": "EDIT"
    },
    {
      "resource_type": "TASK",
      "resource_id": "200",
      "permission_type": "OPERATE"
    }
  ]
}
```

- `resource_type`: `TEMPLATE`, `TASK`, or `SCOPE` (e.g., `biz_100`).
- `permission_type`: `VIEW`, `EDIT`, `OPERATE`, or `MOCK`.
- For legacy single-resource requests, omit `grants` and pass top-level `resource_type`, `resource_id`, and `permission_type`.

### Create a Template with A2Flow v2 (`create_template_with_a2flow`)

`POST /space/{space_id}/create_template_with_a2flow/`:

```json
{
  "a2flow": {
    "version": "2.0",
    "name": "Scheduled Display Workflow",
    "nodes": [
      {
        "id": "n1",
        "name": "Wait 5s",
        "code": "sleep_timer",
        "data": {
          "bk_timing": "5"
        }
      },
      {
        "id": "n2",
        "name": "Display Message",
        "code": "bk_display",
        "data": {
          "bk_display_message": "Task finished"
        }
      }
    ]
  },
  "creator": "admin"
}
```

### Create and Start a Task (`create_task` & `operate_task`)

1. `POST /space/{space_id}/create_task/`:

```json
{
  "template_id": 100,
  "name": "Daily Inspection Task",
  "creator": "admin",
  "constants": {
    "${target_env}": "prod"
  }
}
```

2. Using the returned task ID, call `POST /space/{space_id}/task/{task_id}/operate_task/start/` to start execution.
