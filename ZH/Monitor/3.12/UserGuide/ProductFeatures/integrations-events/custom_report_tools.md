# 使用 bkmonitorbeat 上报自定义数据

`bkmonitorbeat` 支持通过本机 GSE Agent 或 `bkmonitorproxy` 的 HTTP 接口上报自定义事件和时序数据。工具会在发送前校验 JSON 结构。下面用一条登录失败事件演示两种上报方式。

## 准备数据 ID 和参数

在「集成」选择「自定义事件」或「自定义指标」，创建或选择对应的数据源。将其数据 ID 保存到环境变量 `DATA_ID`。请在测试数据源中运行示例。

在工具所在目录执行以下命令，查看已安装版本支持的上报参数。

```bash
./bkmonitorbeat -h
```

| 参数 | 用途 |
|---|---|
| `-report` | 启用上报模式。 |
| `-report.bk_data_id` | 本次上报使用的数据 ID。 |
| `-report.type` | `agent` 通过本机 Agent 上报，`http` 通过代理上报。 |
| `-report.agent.address` | Agent 的 IPC 地址，原示例默认为 `/var/run/ipc.state.report`。 |
| `-report.http.server`、`-report.http.token` | HTTP 代理的主机和端口、数据源的上报 Token。 |
| `-report.message.kind` | 事件使用 `event`，时序数据使用 `timeseries`。 |
| `-report.message.body` | 符合数据源格式的 JSON 请求体。 |
| `-report.event.name`、`-report.event.target`、`-report.event.content` | 分别指定事件名、目标和描述。 |
| `-report.event.timestamp` | 指定事件发生的毫秒时间戳，省略时使用默认时间。 |

## 方式一：使用 GSE Agent

确认本机 Agent 正常工作。以下命令按字段传参，不需要手动拼接 JSON。

```bash
./bkmonitorbeat -report -report.type agent \
  -report.message.kind event -report.bk_data_id "$DATA_ID" \
  -report.event.name login_failed -report.event.target example-host \
  -report.event.content 'Test login failed'
```

要指定发生时间，可在同一条命令末尾追加 `-report.event.timestamp "$EVENT_TIME_MS"`，将变量设置为事件实际发生时的 13 位毫秒时间戳。Agent 模式可能没有返回内容，需通过事件检索验证。

## 方式二：使用 HTTP 代理

设置 `REPORT_SERVER` 为当前云区域的代理地址，格式为 `主机:端口`，例如 `<proxy-host>:10205`。使用与数据 ID 对应的 `ACCESS_TOKEN`。命令行参数可能对主机上的其他进程可见，请在受控环境运行，避免在终端历史和日志中写入 Token。

```bash
./bkmonitorbeat -report -report.type http \
  -report.http.server "$REPORT_SERVER" -report.http.token "$ACCESS_TOKEN" \
  -report.message.kind event -report.bk_data_id "$DATA_ID" \
  -report.event.name login_failed -report.event.target example-host \
  -report.event.content 'Test login failed'
```

HTTP 模式可检查返回体中的 `code`、`result` 和 `message`。如果使用 HTTP 客户端直接发送请求，完整地址、JSON 字段与示例见[自定义事件 HTTP 上报](./custom_events_http.md)。

## 用 JSON 传递维度或批量数据

要发送自定义维度，可使用 `-report.message.body`。以下示例用 `jq` 生成请求体，`DATA_ID` 与命令行参数保持一致。根据所选上报方式执行其中一条发送命令即可。

```bash
BODY=$(jq -n '{
  data_id: (env.DATA_ID | tonumber),
  access_token: env.ACCESS_TOKEN,
  data: [{
    event_name: "login_failed",
    target: "example-host",
    event: {content: "Test login failed"},
    dimension: {module: "db"},
    timestamp: (now * 1000 | floor)
  }]
}')
```

**GSE Agent**

```bash
./bkmonitorbeat -report -report.type agent -report.bk_data_id "$DATA_ID" \
  -report.message.kind event -report.message.body "$BODY"
```

**HTTP**

```bash
./bkmonitorbeat -report -report.type http -report.bk_data_id "$DATA_ID" \
  -report.http.server "$REPORT_SERVER" -report.http.token "$ACCESS_TOKEN" \
  -report.message.kind event -report.message.body "$BODY"
```

上报时序数据时，将 `-report.message.kind` 设为 `timeseries`，选择指标数据 ID，并按[自定义指标上报格式](../integrations-metrics/custom_metrics_http.md)构造包含 `metrics` 的请求体。指标请在[指标检索](../data-visualization/explore_metrics.md)中核对。

## 核对上报结果

1. 在「集成 → 自定义事件」按事件组名称查到数据 ID，确认选中的是上报时使用的业务。可先从检查视图了解数据接收情况。
2. 在「数据探索 → [事件检索](../data-visualization/explore_events.md)」选择「自定义上报事件」，再选相同的数据 ID。设置覆盖事件发生时间的范围。
3. 先按事件名 `login_failed` 查询，再按目标或维度缩小范围。查看总趋势，并在明细中核对时间、事件名、目标和内容。可选维度取决于数据源。

如果结果为 0 条，暂时移除维度条件，再核对业务、数据 ID、事件来源和时间戳单位。收到成功回执只表示上报请求已被接受，仍需在检索结果中确认事件。

![事件发生时间和名称](../../assets/monitor-312/event-list.png)
