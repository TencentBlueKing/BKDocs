# MCP 与 CLI 接入

想在对话中追查一次超时，可以通过模型上下文协议（MCP）让 AI 助手调用蓝鲸监控的查询工具。需要在终端里复现查询、定期执行脚本或控制返回条数时，可以使用 `bk-cli monitor`。如果经常重复同一组操作，可用 [Agent Skills](./skills.md) 保存查询步骤和检查方法。

## 准备账号和权限

先在监控平台确认目标环境、租户、业务和要查的资源。服务地址和 API 网关模板要取自同一套部署。个人令牌的授权范围和账号的[业务权限](../QuickStart/perm.md)都需要满足请求要求。

| 使用方式 | 准备工作 |
| --- | --- |
| 支持 OAuth 2.0 的 MCP 客户端 | 添加服务后按客户端提示登录蓝鲸，逐个授权所选服务。 |
| 用个人令牌连接 MCP | 在目标环境的个人令牌管理页新建令牌，设置名称和有效期，按需勾选要用的 MCP 服务。 |
| 使用 BK-CLI | 为个人令牌授权所需的 `bk-monitor` 网关 API。若要与 MCP 共用令牌，同时勾选相应的 MCP 服务和 API。 |

生成令牌后立即保存到受信任的凭据管理工具。不要将令牌粘贴到对话、代码仓库、命令历史或截图中。服务支持个人令牌时，也要确认具体工具允许这种认证方式。

## 在 AI 客户端连接 MCP

1. 在当前部署的 MCP 市场复制所需服务的 **Streamable HTTP** 地址。已知业务或空间对应的 `bk_biz_id` 时，接入 `log-query` 即可按索引集检索。只有名称时，还需接入 `metadata-query`，用 `search_spaces` 查找空间。确认唯一匹配项后，按 `space_type_id` 确定传给 `list_index_sets` 的 `bk_biz_id`。业务（`BKCC`）用 `space_id`，研发项目（`BKCI`）和蓝鲸应用（`BKSAAS`）用 `id` 的负值。
2. 打开客户端的 MCP 设置，添加远程服务，填写名称和地址。选择 OAuth 时按提示授权。使用个人令牌时，通过客户端的安全凭据设置提供 `Authorization` 请求头，值格式为 `Bearer <个人令牌>`。多租户环境还需按服务说明选择租户。
3. 重新加载服务列表，确认服务已连接且能列出工具。发起一次只读查询，检查助手实际使用的业务、索引集和时间范围。

> 查找业务「业务名」，如有多个匹配项，先让我选择。列出该业务中我能访问的日志索引集。等我选定一个后，查询最近 15 分钟包含 `ERROR` 的日志，最多返回 5 条脱敏样本。没有命中时保留原条件，说明查询是否成功执行。

日常排障可以从 `metadata-query`、`metrics-query`、`log-query`、`tracing` 和 `alarm` 五个只读服务开始。下表采用[蓝鲸监控服务清单](https://github.com/TencentBlueKing/bk-monitor/blob/master/bkmonitor/support-files/apigw/mcp-servers.md)中的名称后缀。完整名称和工具参数以客户端在当前环境中发现的结果为准。

| 场景 | 查询入口 | 其他可选操作 |
| --- | --- | --- |
| 调用链与性能 | `tracing` 查看应用、服务、Span 和 Trace，`profiling-query` 查看已有火焰图 | 对比正常与异常时段的性能样本 |
| 指标与采集 | `metrics-query` 查找指标并执行 PromQL，`metric-collector-query` 查看采集配置和下发状态 | `metric-collector-edit` 管理采集任务，`recording-rule` 管理预计算规则 |
| 日志与采集 | `log-query` 检索索引集、上下文和字段，`log-scene-search` 按主机或容器检索 | `log-collector` 配置采集与清洗，`log-extract` 处理临时提取任务 |
| 告警与事件 | `alarm` 查告警、关联对象和触发时的策略快照，`event-query` 查事件 | `alarm-handling` 查询或调整策略、屏蔽、告警组、分派和处理套餐 |
| 仪表盘 | `dashboard-query` 获取目录、仪表盘详情和变量取值 | `dashboard-edit` 创建或更新仪表盘 |
| 服务拨测 | `uptime-check-query` 查看拨测节点、任务、任务组、可用率和耗时 | `uptime-check-edit` 管理拨测任务，创建或更新任务时可关联已有任务组。新建、编辑或解散任务组请前往[综合拨测](../ProductFeatures/scene-synthetic/synthetic_monitor.md)页面。 |
| 空间与关系 | `metadata-query` 查业务空间和集群，`relation-query` 查资源关系 | 还原故障时刻 Pod、节点和服务之间的关系 |
| 跨领域工具调用 | 在 `unified` 中用 `lookup_tool` 查找工具，用 `lookup_tool_schema` 查看当前版本的参数和前置条件 | 核对业务、资源和权限后，用 `execute_tool` 调用所选工具。 |

排障时按需接入查询服务。通过 `unified` 调用工具时，先通过 `lookup_metadata` 或前置查询确认目标 ID。需要核对权限时可用 `lookup_permissions`。

**写入配置、执行任务或导出数据前**，先预览目标、参数和影响范围。用户明确确认后，才在 `execute_tool` 的 `tool_args` 中传入 `confirm=true`。执行后同时检查请求状态与业务结果。例如，发起主机日志提取后还需核对任务状态和提取结果。

## 在终端使用 BK-CLI

从 [BK-CLI 发布页](https://github.com/TencentBlueKing/bk-cli/releases)下载适配操作系统和架构、包含 `monitor` 子命令的版本。以下示例适用于 Bash 或 Zsh，使用独立的连接名称 `monitor-demo`。

### 创建连接并验证身份

首次配置时，将示例 URL 换成管理员提供的 API 网关模板，保留字面量 `{gateway_name}`。如果需要指定租户，在创建连接时添加 `--tenant_id` 参数。已有连接时，把 `BK_CONTEXT` 设为现有连接名，跳过创建步骤。

```bash
bk-cli version
bk-cli monitor --help
BK_CONTEXT='monitor-demo'
bk-cli context create "$BK_CONTEXT" \
  --bk_api_url_tmpl='https://bkapi.example.com/api/{gateway_name}/'
```

通过凭据管理工具将个人令牌注入当前终端的 `BK_CLI_PERSONAL_TOKEN` 环境变量，只使用这一种凭据登录。登录后清除临时变量，再检查连接。

```bash
bk-cli auth login --context "$BK_CONTEXT"
unset BK_CLI_PERSONAL_TOKEN
bk-cli monitor status --context "$BK_CONTEXT"
```

`authenticated_api` 为 `pass` 表示监控接口的身份验证通过。还需在目标业务查询一次，确认能访问所需数据。

### 查找业务并预览查询

将业务名替换为实际名称。下面的命令只预览请求。确认环境和条件后，去掉 `--dry-run` 执行查询，从结果中选定目标业务。

```bash
bk-cli monitor space search_spaces --context "$BK_CONTEXT" \
  --space_name '业务名' --dry-run
```

在同一终端设置下列变量，按需执行对应命令。业务 ID 用 `BIZ_ID`，日志索引集 ID 用 `INDEX_SET_ID`，已在平台验证的 PromQL 表达式用 `PROMQL`，APM 应用名用 `APP_NAME`。每条命令都可单独预览。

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

对照 MCP 与 CLI 结果时，使用相同的业务、对象、过滤条件和起止时间。两次执行“最近 15 分钟”的实际时间窗会随执行时间移动。更多参数见 [BK-CLI 监控指南](https://github.com/TencentBlueKing/bk-cli/blob/master/docs/monitor.md)。

## 常见问题

| 现象 | 优先检查 |
| --- | --- |
| 客户端已连接，但找不到工具 | 确认服务是否选对，重新加载工具列表，检查该环境发布的工具和授权。 |
| 返回 401 或反复要求登录 | 核对服务地址和认证方式。检查令牌是否过期、撤销或未正确加载。使用 OAuth 时重新授权对应服务。 |
| 返回 403 | 分开检查令牌的服务或 API 范围、租户、目标业务和资源权限。 |
| 返回 504 或 `result_too_large` | 缩短时间窗，限制返回条数，按服务或实例分批查询。 |
| 查询成功但结果为空 | 核对时间、时区、对象、过滤条件和数据上报情况。空结果不能证明服务正常。 |

参见 [AI 最佳实践](./best_practices.md)，了解如何用同一条 Trace 核查重试、判断扩容后的接流情况，以及追查告警通知去向。
