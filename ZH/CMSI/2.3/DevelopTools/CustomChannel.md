# 自定义消息渠道协议（`custom_channel_url`）

当租户渠道配置了非空的 `custom_channel_url` 时，`bk-cmsi` 不会调用内置或插件适配器，而是将消息请求通过 HTTP `POST`（`Content-Type: application/json`）直接转发至该 URL。该机制替代了 7.2 及之前版本 ESB 组件中的 `dest_url` 配置方式。

如需更深度地控制地址类型、路由分批或请求头凭据透传，可参考 [适配器插件开发指南](PluginAdapter.md)。

## 通用约定

- **配置方式**：通过 `configure_channel` 或 `./scripts/bk-admin.sh cmsi` 为对应渠道设置 `"custom_channel_url": "https://..."`，详见 [渠道配置与迁移](../UserGuide/Feature/Channels.md)。
- **用户名自动解析**：调用方传入 `receiver__username`（邮件渠道还包含 `cc__username`）时，`bk-cmsi` 会先向 `bk-user` 查询对应联系方式（邮箱、手机号、微信 ID），再写入转发请求体的 `receiver` / `cc` 字段，转发体中不再包含 `*__username`。
- **无效用户名处理**：在 `bk-user` 中不存在或未登记对应渠道联系方式的用户名会放入 `invalid_usernames` 列表。若所有收件人均无法解析，则不调用 `custom_channel_url`，直接向调用方返回 HTTP 400（`INVALID_RECEIVER`）。
- **内容自动解码**：原请求中开启了 Base64 编码的正文（`is_content_base64` / `is_message_base64`）会由 `bk-cmsi` 在转发前自动解码为 UTF-8 明文字符串。
- **响应判定**：自定义服务端返回 HTTP 2xx 且响应 JSON 中 `result` 不为 `false` 视为转发成功。

## 一、邮件（`mail`）

### 请求参数

| 字段 | 类型 | 必选 | 描述 |
| --- | --- | --- | --- |
| `receiver` | `list[str]` | 是 | 邮件接收者邮箱地址列表 |
| `title` | `string` | 是 | 邮件主题 |
| `content` | `string` | 是 | 邮件正文（已自动 Base64 解码） |
| `sender` | `string` | 否 | 发件人地址 |
| `cc` | `list[str]` | 否 | 抄送人邮箱地址列表 |
| `body_format` | `string` | 否 | 邮件格式，可选 `"Html"`、`"Text"`，默认 `"Html"` |
| `is_content_base64` | `bool` | 否 | 原请求是否 Base64 编码（正文已解码，可忽略） |
| `attachments` | `list[dict]` | 否 | 邮件附件列表 |
| `invalid_usernames` | `list[str]` | 否 | 解析失败的蓝鲸用户名列表 |

`attachments` 元素结构：

| 字段 | 类型 | 必选 | 描述 |
| --- | --- | --- | --- |
| `filename` | `string` | 是 | 文件名 |
| `content` | `string` | 是 | 附件内容 |
| `type` | `string` | 否 | 文件类型，默认为文件名后缀（如 `png`） |
| `disposition` | `string` | 否 | `Content-Disposition`，图片默认 `"inline"`，其他默认 `"attachment"` |
| `content_id` | `string` | 否 | 内嵌图片 `Content-ID`，默认 `<filename>` |

### 请求示例

```json
{
    "receiver": ["admin@example.com"],
    "sender": "noreply@example.com",
    "title": "This is a Test",
    "content": "<html>Welcome to BlueKing</html>",
    "invalid_usernames": ["ghost_user"]
}
```

## 二、短信（`sms`）

### 请求参数

| 字段 | 类型 | 必选 | 描述 |
| --- | --- | --- | --- |
| `receiver` | `list[dict]` | 是 | 短信接收者列表，每项包含 `phone`（手机号）与 `phone_country_code`（国际区号，如 `"86"`） |
| `content` | `string` | 是 | 短信正文（已自动 Base64 解码） |
| `is_content_base64` | `bool` | 否 | 原请求是否 Base64 编码（正文已解码，可忽略） |
| `invalid_usernames` | `list[str]` | 否 | 解析失败的蓝鲸用户名列表 |

### 请求示例

```json
{
    "content": "This is a test",
    "receiver": [
        {
            "phone": "13800000000",
            "phone_country_code": "86"
        }
    ],
    "is_content_base64": false
}
```

## 三、语音（`voice`）

### 请求参数

| 字段 | 类型 | 必选 | 描述 |
| --- | --- | --- | --- |
| `auto_read_message` | `string` | 是 | 自动语音播报文本 |
| `receiver` | `list[dict]` | 是 | 语音接收者列表，每项包含 `phone` 与 `phone_country_code` |
| `invalid_usernames` | `list[str]` | 否 | 解析失败的蓝鲸用户名列表 |

### 请求示例

```json
{
    "auto_read_message": "This is a test",
    "receiver": [
        {
            "phone": "13800000000",
            "phone_country_code": "86"
        }
    ]
}
```

## 四、微信（`weixin`）

### 请求参数

| 字段 | 类型 | 必选 | 描述 |
| --- | --- | --- | --- |
| `receiver` | `list[str]` | 是 | 接收者微信 ID（`wx_userid` / OpenID）列表 |
| `heading` | `string` | 是 | 通知头部文字 |
| `message` | `string` | 是 | 通知正文（已自动 Base64 解码） |
| `date` | `string` | 否 | 通知发送时间，例如 `"2026-01-01 12:00"` |
| `remark` | `string` | 否 | 通知尾部备注 |
| `is_message_base64` | `bool` | 否 | 原请求是否 Base64 编码（正文已解码，可忽略） |
| `invalid_usernames` | `list[str]` | 否 | 解析失败的蓝鲸用户名列表 |

### 请求示例

```json
{
    "heading": "BlueKing Alarm",
    "message": "CPU usage > 90%",
    "date": "2026-01-01 12:00",
    "receiver": ["wx_user_1", "wx_user_2"],
    "remark": "Please check immediately."
}
```
