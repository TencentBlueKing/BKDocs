# System Access

## Integration Modes

BKFlow provides three primary integration modes so integrated systems can pick the right level of coupling.

### 1. Embed the BKFlow Canvas

The integrated system embeds BKFlow's workflow editor, debugging, or task execution canvas into its own web application via iframes, allowing end users to design and run workflows seamlessly without noticing BKFlow.

After registering a space bound to its `app_code`, the integrated system manages space resources via APIGW and requests BKFLOW-TOKENs (single-resource or composite) for end users before opening the embedded canvas.

Interaction flow:

![Embedded Canvas Flow](assets/system_access_with_canvas.png)

### 2. Custom Canvas with `pipeline_tree`

If your platform already implements its own workflow editor and only needs BKFlow as an execution engine, assemble workflows using BKFlow's `pipeline_tree` schema and create templates or template-free tasks directly via APIGW.

Interaction flow:

![Custom Canvas Flow](assets/system_access_with_pipelinetree.png)

### 3. Simplified Protocol Integration (A2Flow)

For AI Agents, automation scripts, and lightweight integrations, BKFlow provides the simplified A2Flow JSON protocol (v2 object format recommended). Instead of manually assembling low-level `pipeline_tree` edges and coordinates, use the following endpoints (see [API Documentation](../../APIDocs/README.md) for details):

1. Query available space plugins: `list_plugins`
2. Retrieve full plugin input/output schema: `get_plugin_schema`
3. Dry-run validate A2Flow definitions: `validate_a2flow`
4. Import A2Flow JSON to create a template: `create_template_with_a2flow`

Interaction flow:

![A2Flow Integration Flow](assets/system_access_with_a2flow.png)

## Quick Integration Steps

All BKFlow APIs are published through BlueKing APIGW. After applying for API gateway permissions in the BlueKing Developer Center, follow these steps (see [API Documentation](../../APIDocs/README.md) for endpoint paths and examples):

1. **Create a Space**: Call `create_space` or create one in the Admin console bound to your `app_code`.
2. **Configure Space Settings**: Call `renew_space_config` or use the Space Config Center to configure administrators, Token expiration/auto-renewal, gateway credentials, canvas mode, versioning, and API plugin sources.
3. **Create a Workflow Template**: Call `create_template` (or `create_template_with_a2flow`), or design and publish one in the Admin console.
4. **Issue Embedded Canvas Tokens (for embedded UI)**:
   - User-authenticated issuance: Call `apply_token` for a single resource or pass `grants` to authorize multiple resources (`TEMPLATE`, `TASK`, `SCOPE`) with permissions (`VIEW`, `EDIT`, `OPERATE`, `MOCK`).
   - Application-authenticated issuance: Call `apply_token_by_app` with app credentials to issue a single or composite Token for a specified username.
   - Revocation: Call `revoke_token` to invalidate an issued Token.
5. **Create and Run Tasks**: Call `create_task`, control execution with `operate_task`, and poll execution state via `get_task_states`.

> For templates bound to a BlueKing application, you can also invoke `get_template_detail_by_app`, `create_task_by_app`, `operate_task_by_app`, and `get_task_states_by_app` directly with app credentials. See [API Documentation](../../APIDocs/README.md).

## Extensibility

Integrated systems can extend BKFlow through plugins, event subscriptions, and callbacks:

1. **BlueKing Plugins**: Build standard plugins with [bk-plugin-framework-python](https://github.com/TencentBlueKing/bk-plugin-framework-python).
2. **API Plugins**: Expose business endpoints using the Uniform API protocol (V2/V3 and V4 open plugin protocol). See [API Plugin Development](api_plugin.md).
3. **Webhook Subscriptions**: Call `apply_webhook_configs` (see [API Documentation](../../APIDocs/README.md)) to subscribe to 9 lifecycle events:
   - Template events: `template_create`, `template_update`, `template_release`
   - Task events: `task_create`, `task_finished`, `task_failed`, `task_paused`, `task_resumed`, `task_revoked`
4. **Workflow HTTP Callbacks**: Configure HTTP callbacks on workflows to notify external services upon task success or failure, with delivery history visible in task details.
5. **Space Variables and Credentials**: Share common parameters and encrypted password variables across templates, and manage scoped credentials centrally.

## Resource Isolation

By default, all spaces execute on the shared `default-engine` module, meaning tasks share compute queues and storage resources. High-volume workloads in one space may affect scheduling latency in others.

BKFlow supports per-space resource isolation configured by the environment administrator in two granularities:

1. **Compute Isolation Only**: Allocates dedicated engine processes and Celery queues for task scheduling and execution.
2. **Compute + Storage Isolation**: Isolates both engine compute queues and task database storage.
