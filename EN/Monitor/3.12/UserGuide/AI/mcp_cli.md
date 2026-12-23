# Connect with MCP and the CLI

Use the Model Context Protocol (MCP) to let an AI assistant query BlueKing Monitor while you investigate a timeout. Use `bk-cli monitor` to reproduce a query in a terminal, run it on a schedule, or limit the number of records returned. For recurring tasks, [Agent Skills](./skills.md) can capture the queries to run and the checks to perform.

## Prepare your account and permissions

In BlueKing Monitor, check the deployment, tenant, business, and resource you want to query. Use service URLs and an API gateway template from the same deployment. Both the scope of your personal access token and your [business permissions](../QuickStart/perm.md) must allow the request.

| Access method | What to do |
| --- | --- |
| MCP client with OAuth 2.0 | After adding a server, follow the prompt to sign in to BlueKing and authorize each selected server. |
| MCP with a personal access token | In the target deployment, create a personal access token. Set its name and expiration date and select the MCP servers you need. |
| BK-CLI | Grant the token access to the required `bk-monitor` gateway APIs. To share a token with MCP, select both the relevant MCP servers and the APIs. |

Save the token in a trusted credential manager as soon as you generate it. Keep it out of chats, repositories, command history, and screenshots. Even when a server supports personal access tokens, check whether the individual tool accepts them.

## Connect an AI client to MCP

1. Copy the **Streamable HTTP** URL for each server from your deployment’s MCP marketplace. For an index set search, connect to `log-query` if you already know the `bk_biz_id` for the business or space. If you only have a name, also connect to `metadata-query`. Use `search_spaces` to identify the space, then check `space_type_id`. For a business (`BKCC`), pass `space_id` as `bk_biz_id` to `list_index_sets`. For a DevOps project (`BKCI`) or SaaS application (`BKSAAS`), use the negative of `id`.
2. In your client's MCP settings, add a remote server and enter its name and URL. For OAuth, follow the authorization prompt. For a personal access token, use the client's secure credential settings to supply the `Authorization` header in the form `Bearer <personal-access-token>`. In a multi-tenant deployment, follow the server instructions to select a tenant.
3. Reload the server list. Check that the client connects and lists the tools. Run a read-only query and verify the business, index set, and time window the assistant used.

> Find [business name]. If several spaces match, ask me to choose one. List the log index sets I can access in that business. Wait for me to select one, then search the last 15 minutes for `ERROR`. Return up to five redacted samples. If there are no matches, keep the original filters and tell me whether the query ran successfully.

Start with `metadata-query`, `metrics-query`, `log-query`, `tracing`, and `alarm`. These five read-only servers cover common troubleshooting tasks. The table uses server name suffixes from the [BlueKing Monitor server definitions](https://github.com/TencentBlueKing/bk-monitor/blob/master/bkmonitor/support-files/apigw/mcp-servers.md). Check the full names and tool parameters your client discovers in your deployment.

| Task | Where to start | Other operations |
| --- | --- | --- |
| Traces and performance | Use `tracing` for applications, services, spans, and traces, and `profiling-query` for existing flame graphs. | Compare performance samples from normal and affected periods. |
| Metrics and collection | Use `metrics-query` to discover metrics and run PromQL, and `metric-collector-query` to check collection settings and deployment status. | Manage collection tasks with `metric-collector-edit` and recording rules with `recording-rule`. |
| Logs and collection | Use `log-query` for index sets, surrounding records, and fields, or `log-scene-search` to search by host or container. | Configure collection and parsing with `log-collector` or manage one-time extractions with `log-extract`. |
| Alerts and events | Use `alarm` for alerts, related resources, and rule snapshots at trigger time. Use `event-query` for events. | Use `alarm-handling` to review or change rules, silences, alert groups, routing, and actions. |
| Dashboards | Use `dashboard-query` for folders, dashboard details, and variable values. | Use `dashboard-edit` to create or update dashboards. |
| Uptime checks | Use `uptime-check-query` to inspect nodes, tasks, task groups, availability, and latency. | Use `uptime-check-edit` to manage tasks and associate them with existing groups when creating or updating a task. Create, edit, or dissolve groups on the [Synthetic Monitoring](../ProductFeatures/scene-synthetic/synthetic_monitor.md) page. |
| Spaces and relationships | Use `metadata-query` for business spaces and clusters, and `relation-query` for resource relationships. | Reconstruct the relationships between pods, nodes, and services at the time of an incident. |
| Tools across domains | On `unified`, use `lookup_tool` to find a tool and `lookup_tool_schema` to check its current inputs and prerequisites. | Verify the business, resource, and permissions, then call the selected tool with `execute_tool`. |

For troubleshooting, connect only the query services you need. With `unified`, obtain target IDs from `lookup_metadata` or the prerequisite queries. Use `lookup_permissions` if you need to check access.

**Before changing configuration, running a task, or exporting data**, preview the targets, parameters, and expected effects. Only after the user explicitly approves the operation should you set `confirm=true` in the `tool_args` passed to `execute_tool`. Check both the request status and the operation result. For example, after starting a log extraction on a host, check the task status and the extracted files.

## Use BK-CLI in a terminal

Download a build that includes `monitor` for your operating system and architecture from [BK-CLI releases](https://github.com/TencentBlueKing/bk-cli/releases). The Bash and Zsh examples below use a separate context named `monitor-demo`.

### Create a context and verify your identity

For first-time setup, replace the example URL with the API gateway template from your administrator. Keep `{gateway_name}` as written. Add `--tenant_id` when creating the context if your deployment requires it. If you already have a context, set `BK_CONTEXT` to its name and skip the creation command.

```bash
bk-cli version
bk-cli monitor --help
BK_CONTEXT='monitor-demo'
bk-cli context create "$BK_CONTEXT" \
  --bk_api_url_tmpl='https://bkapi.example.com/api/{gateway_name}/'
```

Use your credential manager to supply the personal access token in the `BK_CLI_PERSONAL_TOKEN` environment variable for this shell. Use only this credential type for login. Clear the temporary variable after signing in, then check the connection.

```bash
bk-cli auth login --context "$BK_CONTEXT"
unset BK_CLI_PERSONAL_TOKEN
bk-cli monitor status --context "$BK_CONTEXT"
```

A value of `pass` for `authenticated_api` means the Monitor API authenticated your request. Run a query in the target business to check access to the data you need.

### Find a business and preview queries

Replace the sample business name with your own. The command below previews the request. Once you have checked the environment and filters, remove `--dry-run` to run it and select the target business from the results.

```bash
bk-cli monitor space search_spaces --context "$BK_CONTEXT" \
  --space_name 'business-name' --dry-run
```

In the same shell, set `BIZ_ID` to the business ID, `INDEX_SET_ID` to the log index set ID, `PROMQL` to an expression you have tested in the console, and `APP_NAME` to the APM application name. Preview each command independently as needed.

```bash
bk-cli monitor permission list --context "$BK_CONTEXT" \
  --bk_biz_id "$BIZ_ID" --dry-run

bk-cli monitor metric execute_range_query --context "$BK_CONTEXT" \
  --bk_biz_id "$BIZ_ID" --promql "$PROMQL" --since 15m --dry-run

bk-cli monitor log search_logs --context "$BK_CONTEXT" \
  --bk_biz_id "$BIZ_ID" --index_set_id "$INDEX_SET_ID" \
  --query_string '"ERROR"' --since 15m --limit 5 --dry-run

bk-cli monitor apm search_spans --context "$BK_CONTEXT" \
  --bk_biz_id "$BIZ_ID" --app_name "$APP_NAME" --since 15m --limit 5 --dry-run

bk-cli monitor alert list_alerts --context "$BK_CONTEXT" \
  --bk_biz_id "$BIZ_ID" --since 1h --page_size 5 \
  --show_aggs false --show_overview false --dry-run
```

When comparing MCP and CLI results, use the same business, resource, filters, start time, and end time. A relative window such as “the last 15 minutes” moves between runs. See the [BK-CLI Monitor guide](https://github.com/TencentBlueKing/bk-cli/blob/master/docs/monitor.md) for more options.

## Troubleshoot common problems

| Symptom | What to check first |
| --- | --- |
| The client connects but a tool is missing | Verify the server, reload the tool list, and check which tools are published and authorized in this deployment. |
| You receive a 401 or repeated sign-in prompts | Check the server URL and authentication method. Check whether the token expired, was revoked, or failed to load. For OAuth, authorize the affected server again. |
| You receive a 403 | Check the token's server or API scope, tenant, business permissions, and resource permissions separately. |
| You receive a 504 or `result_too_large` | Shorten the time window, limit the result count, or query one service or instance at a time. |
| The query succeeds but returns no results | Check the time range, time zone, resource, filters, and data ingestion. An empty result does not establish service health. |

See [AI best practices](./best_practices.md) for examples of tracing retries within one request, checking traffic after scaling out, and following an alert through notification routing.
