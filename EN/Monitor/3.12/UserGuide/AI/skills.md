# Agent Skills

Suppose you want to route timeout alerts for one endpoint to its on-call team and leave every other endpoint under the same rule unchanged. Ask your assistant to use the alert routing Skill to read the current configuration and simulate the change against past alerts. Review which alerts would reach different recipients before you decide whether to save.

A Skill describes the steps, checks, and expected results for a task in a `SKILL.md` file. The assistant selects a Skill by name and description, then loads references, templates, or scripts as needed. It uses tools in your environment to query metrics, read alerts, or save configuration changes. See [Connect with MCP and the CLI](./mcp_cli.md).

## Choose a Skill

These identifiers come from the [public BlueKing Monitor Skill package](https://github.com/TencentBlueKing/bk-monitor/blob/master/bkmonitor/support-files/bkai/README.md). Availability depends on the deployed version, the resources your administrator has synced, and the permissions granted to your assistant.

| Task | Skill | What to provide and what to check |
| --- | --- | --- |
| [Route alerts](../ProductFeatures/alarm-configurations/alarm_routing.md) | `bk-monitor-alert-assign` | Specify the alert rule, matching conditions, priority, and destination group. Review matches, unmatched alerts, and changes to recipients. |
| [Create or update an alert rule](../ProductFeatures/alarm-configurations/rules.md) | `bk-monitor-alert-create-verify` | Supply a threshold for one metric or a log keyword, the evaluation interval, trigger and recovery conditions, and recipients. Check the data source, similar rules, and estimated alert volume before reviewing the draft. |
| [Create or edit a dashboard](../ProductFeatures/data-visualization/dashboard.md) | `bk-monitor-grafana-dashboard` | For a new dashboard, specify a folder and metrics. Choose the visual query editor or PromQL. For a single panel, provide the dashboard UID and panel ID. Check the queries, variables, units, and returned series. |
| Search existing logs | `bk-log-query` | Provide an index set or identify the host, cluster, namespace, and Pod as applicable. Search by time and keyword, then inspect surrounding entries, field distributions, or log clusters. |
| Ingest new logs | `bk-log-ingest` | Specify the source (such as a host file, container stdout, or Windows events), targets, and a sample record format. Include the path for files. Review the targets and parsing preview. After deployment, read back the configuration and search for fresh records. |
| Export observability data in bulk | `bk-monitor-data-fetcher` | Specify the scope and output location for metrics, logs, traces, or alerts. Save the raw response as local JSON, compute statistics locally, and share only the summary the assistant needs. |

## Run your first query

1. **Check access to the business.** In BlueKing Monitor, verify the business, resource, and time range with your account. If you cannot see the data, check your [permissions](../QuickStart/perm.md).
2. **Make the Skill available to your assistant.** In BlueKing AIDEV, associate a synced Skill with your agent. If it is missing, ask your administrator to check resource synchronization and permissions. If your client supports local Skills, import a trusted package. For example, in a Cursor project, the extracted file should be at `.cursor/skills/skill-name/SKILL.md`.
3. **Connect the required services.** Connect and authorize the MCP servers in the same environment. The table lists name suffixes. Use the full server names shown in your deployment.
4. **Start with a small query.** Specify the Skill, business, time range, and result limit. Check the selected resource and filters, then compare a sample with the same record in the console.

| Task | MCP servers and runtime requirements |
| --- | --- |
| Route alerts | Use `alarm-handling` for configuration and `alarm` for the historical alerts needed to simulate routing. |
| Create or update an alert rule | Connect to `alarm-handling`, `alarm`, `metrics-query`, `metadata-query`, and `log-query`. |
| Create or edit a dashboard | Connect to `dashboard-query`, `dashboard-edit`, `metrics-query`, and `metadata-query`. The scripts require Python 3.10 or later. |
| Search or extract logs | Use `log-query` for index sets, `log-scene-search` for host or pod searches, and `log-extract` for one-time extraction. If you only have a name, use `search_spaces` on `metadata-query` and [derive the business ID from the space type](./mcp_cli.md). |
| Ingest logs | Connect to `log-collector`. To identify host targets by IP address, hostname, or topology, also connect to CMDB MCP in the same environment. |
| Export observability data in bulk | Connect to the query servers for the data you need. Install Python 3.10 or later, `requests`, and `PyYAML`. Set `BK_MCP_CONFIG_PATH` to the existing MCP configuration file for this environment. Each metric or log query can cover up to 24 hours. Split longer periods into windows and check for gaps or duplicates. |

**Example first query**

> Use `bk-log-query` in read-only mode. Use the business ID (`bk_biz_id`) I provided to find entries containing `ERROR` in [index set] over the last 15 minutes. Show the filters you used, the total number of matches, and up to five redacted samples. If several index sets share this name, ask me to choose one.

If the logs have not reached the platform, decide whether you need ongoing collection or a one-time extraction. Use the log ingestion Skill for ongoing collection. A one-time extraction runs a task on the host. Check extraction permissions, the target host, allowed paths, and the volume of data before you confirm.

## Review configuration changes

**Route alerts for one endpoint.** The alert rule determines when an alert fires. An alert group defines recipients. Routing rules select a group based on alert dimensions. For example, ask the assistant to do the following.

> Use `bk-monitor-alert-assign` to route alerts for [endpoint] under [alert rule] to [on-call group]. Preserve the other routing rules. Show the recipients before and after the change. Wait for my approval before saving.

1. **Check routing mode.** Verify that the destination group exists in the current business. Inspect `notice.options.assign_mode` on the alert rule. With only `only_notice`, alerts still go to the original group. To enable routing, preview the change to add `by_rule` and get separate approval. Keep `only_notice` and the original group so unmatched alerts still reach the original recipients.
2. **Simulate and review.** When adding or editing a routing rule for a specific alert rule, simulate routing against the last six hours of alerts. Check the endpoint dimension, priority, recipients for matches and nonmatches, and whether the other rules remain intact. Without historical samples, you cannot verify a match. A routing rule that targets no specific alert rule may affect several rules. Review its scope separately and skip this simulation.
3. **Verify the saved configuration.** Check that the intended rule is enabled (`is_enabled=true`). After approval, submit the full list, including unchanged rules. Read back the routing mode and group rules. Check the matching conditions, destination group, and fallback recipients.

**Edit one panel.** Supply the dashboard UID and panel ID. Ask for a comparison with the same period yesterday and leave other panels unchanged. Review the variable values and query preview. If the variables have no values, mark the query as unverified and test it after setting them.

**Confirm and verify.** Check the business, target, changes, and scope before authorizing a write. Read back the saved configuration. Verify that a rule was saved, a notification was delivered, or data arrived using separate evidence for each outcome.

## Work with applications and releases

If your environment provides additional Skills, you can use them for these tasks.

- **APM instrumentation and documentation.** Provide the language, framework, and reporting method. Ask the assistant to check instrumentation, the service name, and the reporting endpoint against the [OpenTelemetry guide](../ProductFeatures/integrations-traces/opentelemetry_overview.md). Configure credentials in the deployment environment.
- **APM service health checks.** For a [connected application](../ProductFeatures/scene-apm/apm_monitor_overview.md), compare request volume, success rate, timeout rate, and latency by service and time window. Break down anomalies by endpoint and error code, then check traces, logs, and events. For model calls, inspect token usage and failed steps by session.
- **[Monitoring as code](../QuickStart/as_code.md).** Version tested metric, alert rule, and dashboard configurations alongside the release. When reusing them in another business, map each data source, target, and recipient. Preview the changes, then verify queries and notifications after applying them.
