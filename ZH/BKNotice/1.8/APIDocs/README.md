# API 文档

消息通知中心的开放接口通过蓝鲸 API 网关提供。应用需要先在开发者中心申请对应网关的权限，再使用应用身份或用户身份调用。


## 通用说明

### 认证方式

| 认证方式 | 适用接口 | 说明 |
| --- | --- | --- |
| 应用身份 | 获取当前公告、注册接入应用 | 使用 `bk_app_code` + `bk_app_secret` 调用 |
| 用户身份 | 获取用户公告 | 使用用户登录态调用，支持浏览器跨域访问（供前端 SDK 使用） |
| 应用身份 + 用户身份 | 发布公告 | 需要应用认证和用户认证；网关豁免用户认证时需在请求体中传 `publisher` |


## 接口列表

| 接口 | 方法 | 路径 | 认证 |
| --- | --- | --- | --- |
| 获取当前公告 | GET | `/apigw/v1/announcement/get_current_announcements/` | 应用身份 |
| 获取用户公告 | GET | `/apigw/v1/get_user_announcement/` | 用户身份 |
| 注册接入应用 | POST | `/apigw/v1/register/` | 应用身份 |
| 发布公告 | POST | `/apigw/v1/publish_announcement/` | 应用身份 + 用户身份 |


## 获取当前公告

### 请求参数

| 字段 | 类型 | 必选 | 说明 |
| --- | --- | --- | --- |
| `platform` | string | 是 | 应用 ID（`bk_app_code`） |
| `language` | string | 否 | 返回语言，可选 `zh-cn`、`en`；未指定时按请求 Cookie 或默认语言处理 |
| `limit` | int | 否 | 每页返回条数 |
| `offset` | int | 否 | 返回结果的起始位置 |

### 返回示例

```json
{
  "result": true,
  "code": 0,
  "data": [
    {
      "id": 1,
      "title": "这是通知标题",
      "content": "这是通知内容",
      "content_list": [
        {
          "language": "zh-cn",
          "content": "这是通知内容"
        }
      ],
      "announce_type": "event",
      "start_time": "2026-11-11 10:00:00 +0800",
      "end_time": "2026-11-12 10:00:00 +0800"
    }
  ],
  "message": "success"
}
```

`content` 为按 `language` 匹配后的公告正文（匹配不到时优先回退到 `en`，否则返回第一条）。


## 获取用户公告

参数和返回结构与“获取当前公告”一致，区别是使用用户登录态调用并开启了跨域配置，适用于蓝鲸页面内通过前端 SDK 直接拉取公告。


## 注册接入应用

### 请求参数

无需请求体参数。接口会自动读取 API 网关认证后的调用方应用 ID（`bk_app_code`），并从 PaaS3 同步应用的中英文名称。

### 返回示例

```json
{
  "result": true,
  "code": 0,
  "data": {
    "code": "bk_sops",
    "name": "标准运维"
  },
  "message": "success"
}
```


## 发布公告

### 请求参数

| 字段 | 类型 | 必选 | 说明 |
| --- | --- | --- | --- |
| `publisher` | string | 条件必填 | 发布人。通过用户态调用且能从登录态获取到用户时可不传；网关豁免用户认证时必填 |
| `title` | string | 是 | 公告标题，最长 200 个字符 |
| `announce_type` | string | 是 | 公告类型：`announce`（平台公告）或 `event`（活动通告） |
| `content_list` | list | 是 | 公告内容列表，每项包含 `language`（`zh-cn` 或 `en`）和 `content` |
| `start_time` | string | 是 | 生效开始时间，支持带时区偏移的时间字符串，如 `2026-11-11 22:00:00+0800` |
| `end_time` | string | 是 | 生效结束时间，支持带时区偏移的时间字符串，如 `2026-11-12 02:00:00+0800` |
| `is_all_platform` | bool | 是 | 是否全平台公告。为 `true` 时 `received_platforms` 必须为空；与 `received_platforms` 不能同时为空 |
| `received_platforms` | list | 是 | 发布公告的应用 ID 列表 |

### 请求示例

```json
{
  "publisher": "admin",
  "title": "平台维护通知",
  "announce_type": "announce",
  "content_list": [
    {
      "content": "今晚 22:00 进行平台维护，请提前保存工作。",
      "language": "zh-cn"
    }
  ],
  "start_time": "2026-11-11 22:00:00+0800",
  "end_time": "2026-11-12 02:00:00+0800",
  "is_all_platform": false,
  "received_platforms": ["bk_sops"]
}
```

### 返回示例

```json
{
  "result": true,
  "code": 0,
  "data": {
    "title": "平台维护通知",
    "announce_type": "announce",
    "content_list": [
      {
        "content": "今晚 22:00 进行平台维护，请提前保存工作。",
        "language": "zh-cn"
      }
    ],
    "start_time": "2026-11-11 22:00:00+0800",
    "end_time": "2026-11-12 02:00:00+0800",
    "is_all_platform": false,
    "received_platforms": ["bk_sops"],
    "publisher": "admin"
  },
  "message": "success"
}
```


## 错误说明

`code` 为 `0` 表示成功，非 `0` 表示失败，具体原因见 `message`。常见错误包括：

- 没有目标应用的公告发布权限。
- `received_platforms` 中的应用未在消息通知中心注册。
- `is_all_platform` 与 `received_platforms` 同时为空或同时非空。
- 开始时间晚于或等于结束时间。
