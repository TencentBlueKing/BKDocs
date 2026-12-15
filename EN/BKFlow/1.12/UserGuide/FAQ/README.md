# FAQ

## 1. Why do debug tasks not appear in the regular task list?

To prevent debugging runs from cluttering production task views, BKFlow separates debug/Mock tasks from the standard task list by default and excludes them from operational statistics (adjustable via `STATISTICS_INCLUDE_MOCK`). Switch to the debug task view or query by task ID to inspect debug runs.

## 2. Does `space_plugin_config` block plugin execution?

No. `space_plugin_config` only controls **panel visibility** in the workflow canvas (`allow_all`, `allow_list`, or `deny_list`) and is not an execution permission switch. Changing visibility does not interrupt running tasks, though hiding a plugin used by existing workflows may prevent those nodes from being edited in the canvas.

## 3. Why didn't changing `canvas_mode` update existing workflows?

`canvas_mode` (`horizontal` or `vertical`) only applies to **newly created workflows** so existing workflow layouts are not disrupted.

## 4. How should I choose among API plugin protocols `v2.0.0`, `v3.0.0`, and `v4.0.0`?

- **V2 (`v2.0.0`, default)**: Suitable for basic single-version API integrations.
- **V3 (`v3.0.0`)**: Set `"version": "v3.0.0"` in the `list meta api` response when you need `enable_standard_response` (HTTP status-based success detection) or custom `headers`.
- **V4 (`v4.0.0`)**: Designed for open plugins requiring multiple business versions, native forms, execution snapshots, and async cancellation. See [API Plugin Development](../SystemAccess/api_plugin.md).

## 5. Why did a composite Token request fail or auto-renewal not take effect?

- **Composite requests**: Verify that `BKAPP_TOKEN_COMPOSITE_ENABLED=true` is enabled (default), pass only `grants` (1 to 32 entries) without mixing top-level `resource_type`/`resource_id`/`permission_type` fields.
- **Auto-renewal**: `token_auto_renewal` (default `true`) refreshes expiration only when re-applying for the same grant set or calling the explicit renewal endpoint. Ordinary API verification requests do not renew tokens, and expired or revoked tokens cannot be renewed.

## 6. Why did a Mako expression fail to render or an HTTP plugin request get blocked?

- **Mako whitelist**: BKFlow enables `BKFLOW_MAKO_WHITELIST_MODE=enforce` by default to block disallowed root identifiers and prevent template injection. Blocked expressions remain unrendered.
- **HTTP domain allowlist**: For security, the built-in HTTP request plugin only permits requests to domains allowed in deployment configuration. Contact your environment administrator to allow additional domains.

## 7. What should I watch for when upgrading to Python 3.11 and Django 4.2?

- Upgrade the runtime to Python 3.11 and Django 4.2 (with `bamboo-pipeline 4.0.6` and `bamboo-engine 3.0.7`) and ensure all migrations in `bin/pre_release.sh` complete cleanly.
- BKFlow ships with a built-in Django 4.2 compatibility patch for MySQL 5.7 environments. For legacy BlueKing platform environments, set `BKFLOW_PLATFORM_API_MODE=legacy` to retain legacy notification, approval, and user-selector APIs.
- Before switching to `BKFLOW_CREDENTIAL_CIPHER=SM4`, upgrade all services that read or write credentials to a version capable of decrypting SM4 first; historical AES ciphertexts remain readable after enabling SM4 writes.
