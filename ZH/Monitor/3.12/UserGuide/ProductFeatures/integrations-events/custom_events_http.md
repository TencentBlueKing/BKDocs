# 通过 HTTP 上报自定义事件

在程序中向 `bkmonitorproxy` 发送 JSON 数据即可上报自定义事件，上报端无需安装 Agent。自定义指标使用[指标上报格式](../integrations-metrics/custom_metrics_http.md)。

![自定义事件的 HTTP 上报路径](media/15887429342933.jpg)

## 创建事件组并选择地址

1. 进入「集成 → 自定义事件」，新建或选择事件组，获取数据 ID 和对应的上报 Token。按事件组分别保存配置。
2. 选择上报主机所在的云区域。直连区域使用管理员部署的代理，非直连区域通常使用 GSE Proxy 所在主机上的代理。按页面提供的上报地址配置客户端，确保从上报主机可以访问。
3. 在运行环境中设置 `DATA_ID`、`ACCESS_TOKEN` 和 `REPORT_URL`。以默认部署为例，完整上报地址为 `http://<proxy-host>:10205/v2/push/`。代理地址和端口以实际部署为准。

![创建自定义事件组](media/16613202752414.jpg)

![新建自定义事件时的数据 ID、Token、数据标签和监控对象](../../assets/monitor-312/figures/event-group.png)

![检查视图](media/16613203148233.jpg)

## JSON 字段

| 字段 | 含义 |
|---|---|
| `data_id` | 数值型数据 ID。同一事件组共用一个 ID。 |
| `access_token` | 与数据 ID 匹配的上报 Token。 |
| `data` | 事件对象数组。以下字段属于每个事件。 |
| `event_name` | 事件标识，如 `login_failed`。 |
| `target` | 事件发生的目标。 |
| `event.content` | 描述事件的字符串。 |
| `dimension` | 自定义维度。维度值用字符串表示。 |
| `timestamp` | 事件发生时间，使用 13 位 Unix 毫秒时间戳。 |

## 发送一个测试事件

以下两种方法任选一种。示例使用当前时间，实际补报历史事件时应使用原发生时间。请在测试事件组中运行，避免触发生产策略。

### curl

示例使用 `jq` 构造 JSON，并通过标准输入传给 curl。

```bash
jq -n '{
  data_id: (env.DATA_ID | tonumber),
  access_token: env.ACCESS_TOKEN,
  data: [{
    event_name: "login_failed",
    target: "example-host",
    event: {content: "Test login failed"},
    dimension: {module: "db", location: "test"},
    timestamp: (now * 1000 | floor)
  }]
}' | curl --request POST --header 'Content-Type: application/json' \
    --data-binary @- "$REPORT_URL"
```

### Python

以下示例使用 `requests`。

```python
import os
import time

import requests

payload = {
    "data_id": int(os.environ["DATA_ID"]),
    "access_token": os.environ["ACCESS_TOKEN"],
    "data": [{
        "event_name": "login_failed",
        "target": "example-host",
        "event": {"content": "Test login failed"},
        "dimension": {"module": "db", "location": "test"},
        "timestamp": int(time.time() * 1000),
    }],
}
response = requests.post(os.environ["REPORT_URL"], json=payload, timeout=10)
response.raise_for_status()
result = response.json()
print(result.get("code"), result.get("result"), result.get("message"))
```

检查 HTTP 响应及响应体。原协议的成功示例中，`code` 为 `"200"`、`result` 为 `"true"`，消息为 `"success"`。如需排查失败请求，保留响应中的 `request_id`，避免记录完整请求体。

## 核对上报结果

1. 在「集成 → 自定义事件」按事件组名称查到数据 ID，确认选中的是上报时使用的业务。可先从检查视图了解数据接收情况。
2. 在「数据探索 → [事件检索](../data-visualization/explore_events.md)」选择「自定义上报事件」，再选相同的数据 ID。设置覆盖事件发生时间的范围。
3. 先按事件名 `login_failed` 查询，再按目标或维度缩小范围。查看总趋势，并在明细中核对时间、事件名、目标和内容。可选维度取决于数据源。

如果结果为 0 条，暂时移除维度条件，再核对业务、数据 ID、事件来源和时间戳单位。收到成功回执只表示上报请求已被接受，仍需在检索结果中确认事件。

以下以事件检索的筛选和趋势为例。实际事件名以本次上报为准。

![事件名维度中五条 oom 事件及趋势](../../assets/monitor-312/event-dimension.png)

![七天时间范围内五条事件的总趋势](../../assets/monitor-312/event-trend.png)

## 上报限制与部署说明

- 原部署示例的频率限制为每分钟 1,000 次，单次请求体上限为 500 KB。请核对所在环境的限制，数据量更大时可评估插件采集。也可以使用[命令行工具](./custom_report_tools.md)上报。
- 直连区域需由环境管理员部署 `bkmonitorproxy`，并保证代理端口对上报主机可用。使用下列部署工具的环境可参考以下步骤。部署的目标主机会显示为直连云区域的上报地址。

```bash
source /data/install/utils.fc
ssh "$BKMONITORV3_MONITOR_IP"
workon bkmonitorv3-monitor
./bin/manage.sh deploy_official_plugin --plugin_name bkmonitorproxy \
    --target_hosts "${target_ip}"
```

- 非直连区域通常在创建自定义上报配置后自动下发，默认与 GSE Proxy 部署在同一主机。原部署示例约需 5 分钟。实际可用时间以配置下发状态为准。各云区域也可分别配置指向代理的域名。
