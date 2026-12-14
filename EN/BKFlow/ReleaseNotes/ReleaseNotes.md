# Release Notes

## V1.12 (Current `master`: `1.12.6`)

Summarizes major additions, improvements, and compatibility updates since V1.8.

### Added

- **Workflow Orchestration and Versioning**:
  - Added Stage-based canvas orchestration with draggable stages, jobs, and nodes, node parameter copying, and automatic canvas layout.
  - Added subprocess references (version selection, inline expansion, count/parameter looping) and looping subcanvas nodes with nested orchestration, loop rules, and output aggregation.
  - Added workflow versioning (drafts, auto-saved snapshots, history, publishing, rollback, and expired snapshot cleanup) and multi-level label management.
- **Workflow Debugging**:
  - Added global and single-step debugging with node mocking, failure injection, inline context variable editing, conditional gateway branch verification, reset/termination, and debug history.
  - Added isolated debug snapshots storing node names, configured inputs, and executed inputs, flagging stale results after edits; debug tasks are separated from normal task lists and excluded from statistics by default.
- **Plugins and Variables**:
  - Integrated the V4 open plugin protocol (multi-version catalog, search, native forms, frozen execution snapshots, sync/polling/callback/cancel) while enhancing API plugin V2/V3 support (multiple sources, `enable_standard_response`, custom `headers`, JMESPath extraction).
  - Added BlueKing plugin secondary authorization, usage scopes, and scheduled catalog sync; added `allow_all` / `allow_list` / `deny_list` canvas visibility controls via `space_plugin_config`.
  - Added built-in Value Assignment and Notification nodes, decision table import/export, space variables, encrypted password variables, variable autocomplete, and remote-data dropdowns.
- **Triggers, Callbacks, and Notifications**:
  - Added scheduled triggers and periodic tasks with Cron expressions, timezones, execution count limits, and a space-level switch for multiple triggers per workflow.
  - Expanded Webhook subscriptions to 9 template and task lifecycle events and added workflow HTTP callbacks with delivery history in task details.
- **Security, Permissions, and Credentials**:
  - Added Credential Management (`BK_APP`, `BK_ACCESS_TOKEN`, `BASIC_AUTH`, `CUSTOM`) with visibility scopes and optional SM4-GCM writes (`BKFLOW_CREDENTIAL_CIPHER=SM4`) compatible with historical AES ciphertexts.
  - Integrated BlueKing PaaS KMS for startup envelope decryption of sensitive configuration.
  - Added composite Tokens (`grants` for multiple resources in one request), application-authenticated Token issuance (`apply_token_by_app`), and app-direct `*_by_app` APIs for app-bound templates.
- **Gateway APIs and Operational Statistics**:
  - Added simplified A2Flow workflow JSON APIs (v1/v2), dry-run validation, plugin listing, and plugin parameter schema endpoints.
  - Added operational statistics across workflows, tasks, and plugins with optional dedicated database storage and BK-Vision dashboard integration.

### Improvements and Upgrades

- Upgraded runtime stack to Python `3.11.17`, Django `4.2`, DRF `3.17`, `bamboo-pipeline 4.0.6`, and `bamboo-engine 3.0.7`; upgraded `app_desc.yaml` to `specVersion: 3`; included MySQL 5.7 compatibility patches and `BKFLOW_PLATFORM_API_MODE=legacy` for older BlueKing environments.
- Redesigned Space Configuration into a grouped Config Center with search, Form/JSON switching, and reset-to-default; standardized the default admin username variable to `BKPAAS_ADMIN_USERNAME`.
- Added unified stuck-workflow governance switches (scanners, execution fencing, controlled auto/manual recovery), OpenTelemetry tracing for tasks and plugins, Mako root-identifier whitelist protection, and HTTP plugin domain allowlists.

## V1.8

- Added UI internationalization support.
- Improved community edition capabilities and quick-start space creation.
- Fixed multiple issues.
