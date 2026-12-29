# 发送路由与治理

除基础渠道配置外，`bk-cmsi` 提供多维度发送路由、发送方绑定、配额限流、受保护用户过滤与可观测性能力，便于在多租户、多应用场景下统一管控消息发送。

以下命令均在 `bk-cmsi` 容器内执行。

## 一、配置发送路由（`configure_route`）

发送路由决定某个租户的消息交给哪个适配器（`ChannelAdapter`）投递，按「**租户 × 渠道 × 收件人来源**」匹配：

- **收件人来源（二选一）**：
  - `--data-source-id`：匹配按 `receiver__username` 发送的蓝鲸用户（对应用户在 `bk-user` 中所属的数据源 ID）。
  - `--contact`：匹配按 `receiver` 直接传入的联系方式（邮箱、手机号、微信 ID 等）。
- **渠道范围**：`--channel-type` 指定仅对单个渠道生效；省略时对该租户所有渠道生效（指定渠道的路由优先于通配路由）。
- **默认回退**：未命中路由时，直传联系方式依次回退至 `default` 租户路由和 `DEFAULT_ADAPTER_ID`（默认为 `builtin`）；蓝鲸用户直接回退至 `DEFAULT_ADAPTER_ID`。

```bash
# 指定数据源的蓝鲸用户走自定义适配器 acme
python manage.py configure_route my-tenant --data-source-id=1 --adapter-id=acme

# 另一数据源的用户走内置适配器 builtin（使用 bk-user 登记的邮箱/手机号投递）
python manage.py configure_route my-tenant --data-source-id=2 --adapter-id=builtin

# 仅对微信渠道覆盖路由
python manage.py configure_route my-tenant --data-source-id=1 --channel-type=weixin --adapter-id=builtin

# 配置直传联系方式的默认路由（所有租户可回退生效）
python manage.py configure_route default --contact --channel-type=mail --adapter-id=builtin
```

> `bk-cmsi` 会对 `bk-user` 查询的用户资料（含 `data_source_id` 和联系方式）做 10 分钟进程内缓存；调整用户所属数据源后，需等待缓存失效或滚动重启 `bk-cmsi` Pod 生效。

## 二、发送方身份绑定（`configure_sender` / `list_senders`）

可以将特定调用方应用（网关 JWT 认证的 `app_code`）在某租户、某渠道上绑定到指定的发送方身份，由对应适配器解释 `sender` 与 `type` 的具体含义：

```bash
# 创建或更新发送方绑定
python manage.py configure_sender \
  --tenant default \
  --app-code bk-monitor \
  --channel-type weixin \
  --type app \
  --sender bk-notice \
  --remark "监控告警通知"

# 查询绑定列表
python manage.py list_senders --tenant default --channel-type weixin

# 停用或删除绑定
python manage.py configure_sender --tenant default --app-code bk-monitor --channel-type weixin --disable
python manage.py configure_sender --tenant default --app-code bk-monitor --channel-type weixin --delete
```

## 三、发送配额管理（`configure_quota` / `list_quotas`）

配额按「**租户 × 应用（可选） × 渠道 × 自然日/自然月窗口**」计量成功发送的收件人次（需配置 Redis）。租户级规则与应用级规则同时存在时，按最严格的上限生效；超额请求将返回 `QUOTA_EXCEEDED`。

```bash
# 限制租户 acme 每日短信发送上限 5000 人次
python manage.py configure_quota --tenant acme --channel sms --window day --limit 5000

# 限制特定应用每月短信上限 10000 人次
python manage.py configure_quota --tenant acme --app-code bk-monitor --channel sms --window month --limit 10000

# 查询已配置的配额规则
python manage.py list_quotas --tenant acme
```

## 四、受保护用户过滤

可通过环境变量配置禁止普通应用向指定高敏账号（如平台内置管理员）发送通知：

| 环境变量 | 说明 | 示例 |
| --- | --- | --- |
| `PROTECTED_USERS` | 受保护账号列表，格式为逗号分隔的 `<tenant_id>:<bk_username>` | `default:admin,acme:boss` |
| `PROTECTED_USERS_ALLOWED_APP_CODES` | 允许向受保护用户发送通知的应用白名单（逗号分隔 `app_code`） | `bk_monitor,bk_itsm` |

若单次请求的所有接收人均被过滤，接口将返回 `ALL_RECEIVERS_FILTERED`。

## 五、可观测性

### 1. Prometheus 指标

服务暴露 `/metrics` 接口，核心业务指标包括：

- `cmsi_send_requests_total`：消息发送请求总数
- `cmsi_send_recipients_total`：发送收件人总数
- `cmsi_send_latency_seconds`：发送耗时分布
- `cmsi_send_failures_total`：发送失败计数

生产环境使用多 Gunicorn worker 时，需配置 `PROMETHEUS_MULTIPROC_DIR` 指向容器内共享目录，启动脚本会自动清理残留数据文件并聚合多进程指标。

### 2. OpenTelemetry 链路追踪

通过环境变量开启分布式追踪：

- `ENABLE_OTEL_TRACE=true`
- `OTEL_HTTP_URL`：完整的 OTLP/HTTP 上报地址（需包含路径，例如 `http://<host>:4318/v1/traces`）

开启后，Gunicorn worker 在加载 WSGI 入口时会自动初始化 `TracerProvider` 及 Django、Requests、PyMySQL、Logging 埋点。

### 3. 发送事件日志（`cmsi.send`）

每次消息发送都会由 `cmsi.send` logger 输出一条 `INFO` 级别的结构化 JSON 日志，包含租户、调用方应用、渠道、各适配器收件人成败统计与耗时，便于接入日志平台检索与审计。
