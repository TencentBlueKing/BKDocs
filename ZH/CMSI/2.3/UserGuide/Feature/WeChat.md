# 微信通知接入

蓝鲸消息管理（`bk-cmsi`）的 `weixin` 渠道支持**企业微信**和**微信公众号**两种通知方式。配置前请先根据企业实际网络条件与使用场景选择其一。

## 方式对比

| 通知方式 | 用户端要求 | `bk-cmsi` 服务端要求 | 微信侧配置 |
| --- | --- | --- | --- |
| **企业微信**（`wx_type=qy`） | 可访问企业微信相关域名 | 可访问 `https://qyapi.weixin.qq.com` | 创建自建应用、设置可见范围与授权回调域 |
| **微信公众号**（`wx_type=mp`） | 可访问微信公众号相关域名 | 可访问 `https://api.weixin.qq.com` | 配置 IP 白名单、服务器配置与消息模板 |

## 网络前提准备

1. **`bk-cmsi` 所在集群节点**需能通过 HTTPS 访问对应微信 API 域名：

```text
# 企业微信 API
qyapi.weixin.qq.com

# 微信公众号 API
api.weixin.qq.com
```

2. **用户端浏览器**在进行微信绑定时需能访问微信相关域名：

```text
# 企业微信
open.work.weixin.qq.com
rescdn.qqmail.com
js.aq.qq.com

# 微信公众号
mp.weixin.qq.com
```

## 一、接入企业微信（推荐）

### 1. 企业微信管理后台配置

登录企业微信管理后台（`https://work.weixin.qq.com/`）：

1. **创建或选择自建应用**：进入「应用管理 → 自建」，新建或选择用于蓝鲸消息通知的应用，并将应用可见范围设置为需要接收通知的人员或部门。
2. **获取应用凭据**：
   - `corp_id`：在「我的企业 → 企业信息」中获取企业 ID（CorpID）。
   - `agent_id`：在目标应用详情页获取 AgentId。
   - `corp_secret`：在目标应用详情页获取 Secret。
3. **配置授权回调域**（如需用户通过扫码绑定）：在目标应用详情页进入「企业微信授权登录 → Web 网页」，将蓝鲸用户管理/桌面访问域名配置为授权回调域（非 80 / 443 端口需附带端口）。

### 2. 配置 `bk-cmsi` 微信渠道

在中控机使用 `./scripts/bk-admin.sh cmsi weixin '<JSON>'`，或在 `bk-cmsi` Pod 内执行：

```bash
python manage.py configure_channel default --config '{
    "channel_type": "weixin",
    "enabled": true,
    "settings": {
        "wx_type": "qy",
        "corp_id": "<corp_id>",
        "corp_secret": "<corp_secret>",
        "agent_id": "<agent_id>"
    }
}'
```

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| `wx_type` | 是 | 固定填写 `"qy"`（兼容 `"qywx"`） |
| `corp_id` | 是 | 企业微信 CorpID |
| `corp_secret` | 是 | 自建应用 Secret（自动加密存储） |
| `agent_id` | 是 | 自建应用 AgentId |

企业微信发送时，`bk-cmsi` 会自动获取并缓存 `access_token`（依赖 Redis 缓存），并将请求中的 `heading`、`message`、可选 `date` 和 `remark` 按行拼接为文本消息发送。

## 二、接入微信公众号

### 1. 微信公众号后台配置

登录微信公众平台（`https://mp.weixin.qq.com/`）：

1. **添加消息模板**：进入「模板消息 → 模板库」，添加用于告警/任务通知的模板（如搜索「蓝鲸消息提醒」或按行业规范申请自定义模板），获取模板 ID（`wx_template_id`）。
   - `bk-cmsi` 内置模板参数映射关系如下：

| `bk-cmsi` 请求参数 | 微信消息模板变量 | 说明 |
| --- | --- | --- |
| `heading` | `first` | 通知标题 |
| `message` | `keyword1` | 通知正文 |
| `date` | `keyword2` | 通知时间（未传时默认填充当前 UTC 时间） |
| `remark` | `remark` | 底部备注 |

2. **配置 IP 白名单**：进入「开发 → 基本配置 → 公众号开发信息 → IP 白名单」，添加 `bk-cmsi` 所在集群的出口 IP，确保获取 `access_token` 不被微信拦截。
3. **获取开发者凭据**：
   - `wx_app_id`：开发者 ID（AppID）。
   - `wx_secret`：开发者密码（AppSecret）。
   - `wx_token`：服务器配置中的令牌（Token，可选）。

### 2. 配置 `bk-cmsi` 微信渠道

在中控机使用 `./scripts/bk-admin.sh cmsi weixin '<JSON>'`，或在 `bk-cmsi` Pod 内执行：

```bash
python manage.py configure_channel default --config '{
    "channel_type": "weixin",
    "enabled": true,
    "settings": {
        "wx_type": "mp",
        "wx_app_id": "<wx_app_id>",
        "wx_secret": "<wx_secret>",
        "wx_token": "<wx_token>",
        "wx_template_id": "<wx_template_id>"
    }
}'
```

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| `wx_type` | 是 | 固定填写 `"mp"` |
| `wx_app_id` | 是 | 微信公众号 AppID |
| `wx_secret` | 是 | 微信公众号 AppSecret（自动加密存储） |
| `wx_template_id` | 是 | 模板消息 ID |
| `wx_token` | 否 | 公众号服务器配置 Token |

`bk-cmsi` 会将公众号 `access_token` 集中存储在数据库中，并在过期或微信返回 token 失效错误码（`40001` / `40014` / `42001`）时自动刷新重试。

## 三、用户微信绑定与验证

7.3 版本中，接收通知所需的用户微信标识（企业微信 UserID 或公众号 OpenID，即 `wx_userid`）由**用户管理（`bk-user`）**维护：

1. 在用户管理中维护用户资料的 `wx_userid` 字段，或引导用户登录蓝鲸后在**个人中心**按平台配置绑定企业微信 / 微信公众号。
2. `bk-cmsi` 按 `receiver__username` 发送微信消息时，会自动向 `bk-user` 查询接收人的 `wx_userid` 并下发通知。
3. 可通过蓝鲸 API 网关的 `bk-cmsi` 网关在线调试 `send_weixin` 接口，确认接收人能正常收到消息。

## 常见问题

- **获取 `access_token` 失败**：检查 `bk-cmsi` 容器出口网络能否连通 `qyapi.weixin.qq.com` 或 `api.weixin.qq.com`；公众号模式还需确认集群出口 IP 已加入微信公众平台 IP 白名单。
- **提示用户缺少联系方式（`INVALID_RECEIVER`）**：确认目标用户在用户管理中已绑定微信或已填写 `wx_userid`；`bk-cmsi` 对用户资料有 10 分钟进程内缓存，修改后可等待缓存失效再试。
- **需要接入非微信 IM（如飞书、钉钉）**：可通过 [自定义消息渠道协议](../../DevelopTools/CustomChannel.md) 或 [适配器插件开发指南](../../DevelopTools/PluginAdapter.md) 扩展。
