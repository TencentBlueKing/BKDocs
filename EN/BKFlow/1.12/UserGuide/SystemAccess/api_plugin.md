# API Plugin Development

API plugins let integrated system developers quickly expose custom business logic as workflow nodes in BKFlow.

Implement endpoints following BKFlow's Uniform API protocol, publish them via BlueKing APIGW, and register them in the space's `uniform_api` setting (together with a gateway credential). BKFlow dynamically renders parameter forms from metadata so end users can configure and execute these plugins inside workflows.

## Uniform API Protocol Versions

BKFlow supports two families of API plugin protocols:

- **`uniform_api v2.0.0 / v3.0.0`**: Single-version API metadata protocol.
  - `v2.0.0` (default) covers standard single-version API integrations.
  - `v3.0.0` adds `enable_standard_response` (HTTP status-based response handling) and custom `headers`.
- **`uniform_api v4.0.0`**: Multi-version open plugin protocol adding business version catalogs, native form descriptors, execution snapshot freezing, unified runtime states, callbacks, and cancellation (see the V4 overview below).

The Uniform API plugin fetches interface metadata and renders input forms automatically:

![API Plugin Selection](assets/uniform_api_selection.png)

![API Plugin Form Demo](assets/uniform_api_demo.png)

Provide three metadata endpoints and register them under `uniform_api` (multiple `api_key` sources, custom headers, and shared `source_key` values are supported per space):

1. **category api**: Returns available plugin categories.
2. **list meta api**: Returns a paginated list of APIs.
3. **detail meta api**: Returns parameter schemas and execution/polling/callback definitions for a single API.

![Uniform API Overview](assets/uniform_apis.png)

Interaction sequence when a user configures an API plugin node:

![Uniform API Interaction](assets/uniform_api_inter.png)

### category api

Returns the full category list:

1. **Request**: `GET category_api/?scope_value=xx&scope_type=xx`, where `scope_type` and `scope_value` identify the workflow's scope (such as a business or project).
2. **Response**: Standard envelope; categories are displayed when `result` is `true`.

```json
{
  "result": true,
  "message": "",
  "data": [
    {"name": "c1", "id": "c1"},
    {"name": "c2", "id": "c2"}
  ]
}
```

### list meta api

Returns a paginated API list with each API's ID and `detail meta api` URL:

1. **Request**: `GET list_meta_api/?limit=50&offset=0&scope_type=xx&scope_value=xxx&category=xxx` (`limit` + `offset` pagination, filterable by scope, category, and keyword).
2. **Response**: Standard envelope.

Supported fields per item in `apis`:

- `id` (required): Unique API identifier.
- `name` (required): Display name.
- `meta_url` (required): URL of the `detail meta api`.
- `version` (optional): Protocol version (`"v2.0.0"` by default; set `"v3.0.0"` to use `enable_standard_response` or custom `headers`).

```json
{
  "result": true,
  "message": "",
  "data": {
    "total": 1,
    "apis": [
      {
        "id": "api1",
        "meta_url": "https://bkapi.example.com/api/meta/api1",
        "name": "api1",
        "version": "v3.0.0"
      }
    ]
  }
}
```

### detail meta api

Returns full metadata for the selected API:

1. **Request**: `GET`.
2. **Response**: Standard envelope declaring the execution URL, HTTP methods, input/output fields, optional `credential_key`, and optional polling/callback blocks.

```json
{
  "result": true,
  "message": "",
  "data": {
    "id": "api1",
    "name": "api1",
    "url": "https://bkapi.example.com/api/execute/api1",
    "methods": [
      "POST"
    ],
    "credential_key": "default_app",
    "inputs": [
      {
        "key": "string_field",
        "name": "String Field",
        "desc": "Parameter description",
        "required": true,
        "type": "string",
        "form_type": "input",
        "default": "abc"
      },
      {
        "key": "textarea_field",
        "name": "Textarea Field",
        "required": true,
        "type": "string",
        "form_type": "textarea",
        "default": "default_value"
      },
      {
        "key": "int_field",
        "name": "Integer Field",
        "required": true,
        "type": "int"
      },
      {
        "key": "bool_field",
        "name": "Boolean Field",
        "required": true,
        "type": "bool"
      },
      {
        "key": "select_field",
        "name": "Select Field",
        "required": true,
        "type": "string",
        "options": [
          {"text": "Option 1", "value": "opt1"},
          {"text": "Option 2", "value": "opt2"}
        ]
      }
    ],
    "outputs": [
      {
        "key": "result_id",
        "name": "Result ID",
        "desc": "Returned job ID",
        "type": "string"
      }
    ]
  }
}
```

Default mapping from field `type` to form widget:

- `string` → text input (dropdown if `options` is provided; multiline textarea if `form_type: "textarea"`)
- `list` → checkboxes (with `options`) or table (`form_type: "table"` with `table.fields`)
- `int` → integer input
- `bool` → switch

Table field (`form_type: "table"`) schema example:

```json
{
  "key": "table_field",
  "name": "Table Field",
  "required": true,
  "type": "list",
  "form_type": "table",
  "table": {
    "meta": {
      "read_only": false,
      "import": false,
      "export": false
    },
    "fields": [
      {
        "key": "col_a",
        "name": "Column A",
        "required": true,
        "type": "string",
        "form_type": "input",
        "default": "default_value"
      }
    ]
  }
}
```

## V3.0.0 Space Config Extensions

When items in `list meta api` declare `"version": "v3.0.0"`, `uniform_api` supports the following options:

### Multiple Sources, `source_key`, and `catalog_mode`

`uniform_api.api` accepts multiple `api_key` entries, each rendered as a top-level plugin group. Multiple entries can share a `source_key` to reuse catalog governance and visibility settings. `catalog_mode` supports `live` (real-time queries, default) and `synced` (reads from periodically synchronized catalog records).

### `enable_standard_response`

Configured under `uniform_api.common.enable_standard_response`:

- `false` (default): Requires a JSON response and checks the boolean `result` field.
- `true`: Determines success from HTTP status codes (200–299) and accepts JSON or plain-text responses.

### Custom `headers`

Attach extra HTTP headers per API source for metadata and execution requests (sensitive auth headers are masked in logs):

```json
{
  "api": {
    "default": {
      "meta_apis": "https://bkapi.example.com/api/meta_list/",
      "api_categories": "https://bkapi.example.com/api/categories/",
      "display_name": "Business API Plugins",
      "source_key": "default",
      "headers": {
        "X-Custom-Source": "bkflow"
      }
    }
  },
  "common": {
    "enable_standard_response": "true"
  }
}
```

## Post-Request Polling

**Use Case**: When an API call only starts an asynchronous external job, enable `polling` so BKFlow periodically queries job status and advances the workflow node accordingly.

![API Plugin Polling](assets/uniform_api_polling.png)

**Steps**:

1. Return a task identifier (such as `task_tag`) from the trigger endpoint.
2. Expose a `GET` `polling_url` endpoint accepting `task_tag`.
3. Declare `polling` in `detail meta api`. `key`, `data_key`, and `msg_key` support JMESPath expressions:

```json
{
  "url": "https://bkapi.example.com/api/trigger",
  "methods": ["POST"],
  "polling": {
    "url": "https://bkapi.example.com/api/status",
    "task_tag_key": "data.task_tag",
    "success_tag": {
      "key": "status",
      "value": "success",
      "data_key": "data.result"
    },
    "fail_tag": {
      "key": "status",
      "value": "fail",
      "msg_key": "error.message"
    },
    "running_tag": {
      "key": "status",
      "value": "running"
    }
  }
}
```

- When `success_tag.data_key` is set, the extracted value is written to the node's `data` output.
- When `fail_tag.msg_key` is set, the extracted error message is written to `ex_data`.

## Post-Request Callback

**Use Case**: When downstream systems can push completion notifications back to BKFlow, use `callback` to avoid polling overhead.

![API Plugin Callback](assets/uniform_api_callback.png)

**Steps**:

1. Capture the `node_id` sent by BKFlow during task triggering.
2. After the external job finishes, call BKFlow's `operate_task_node` endpoint with `node_id` and callback `data`.
3. Declare `callback` rules (with optional `data_key` and `msg_key`) in `detail meta api`:

```json
{
  "result": true,
  "message": "",
  "data": {
    "url": "https://bkapi.example.com/api/trigger",
    "methods": ["POST"],
    "callback": {
      "success_tag": {
        "key": "status",
        "value": "success",
        "data_key": "result.data"
      },
      "fail_tag": {
        "key": "status",
        "value": "fail",
        "msg_key": "result.message"
      }
    }
  }
}
```

## V4.0.0 Open Plugin Protocol Overview

For open plugins requiring **multi-version management, native complex forms, and full async lifecycle control**, BKFlow provides `uniform_api v4.0.0`:

- **Separated Wrapper and Business Versions**: `wrapper_version: "v4.0.0"` identifies the protocol wrapper while `plugin_version` (e.g., `v1.0.0`, `legacy`) identifies the plugin's own business version. The catalog endpoint exposes `default_version`, `latest_version`, `versions`, and `meta_url_template`.
- **Enhanced Form Protocol**: Supports declarative native form descriptors, `form_context`, remote-data dropdowns, and dynamic field linkages.
- **Frozen Execution Snapshots**: Validates plugin governance status and freezes metadata snapshots at task creation and start time so in-flight tasks remain stable.
- **Unified Runtime and Cancellation**: Supports synchronous completion, async polling, async callbacks, and external cancellation when a BKFlow task is revoked.

For the full V4 specification, see [API Plugin V4.0.0 Protocol](https://github.com/TencentBlueKing/BKFlow/blob/master/docs/guide/api_plugin_v4.md).
