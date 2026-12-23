
### 请求方法

POST


### 请求地址

/api/c/compapi/v2/monitor_v3/update_partial_strategy_v2/


### 通用参数

| 字段 | 类型 | 必选 |  描述 |
|-----------|------------|--------|------------|
| bk_app_code  |  string    | 是 | 应用 ID     |
| bk_app_secret|  string    | 是 | 安全密钥(应用 TOKEN)，可以通过 蓝鲸智云开发者中心 -> 点击应用 ID -> 基本信息 获取 |
| bk_token     |  string    | 否 | 当前用户登录态，bk_token 与 bk_username 必须一个有效，bk_token 可以通过 Cookie 获取 |
| bk_username  |  string    | 否 | 当前用户用户名，应用免登录态验证白名单中的应用，用此字段指定当前用户 |


### 功能描述

批量更新策略局部配置

### 请求参数



#### 接口参数

| 字段      | 类型 | 必选 | 描述           |
| -------- | ---- | ---- | -------------- |
| edit_data | dict | 是   | 待修改数据 |
| ids       | list | 是   | 待修改策略 ID 列表 |
| bk_biz_id | int  | 是   | 业务 ID         |

#### edit_data

| 字段                | 类型    | 必选 | 描述       |
| ------------------ | ------- | ---------- | ---------- |
| is_enabled          | bool | 否  | 启用状态   |
| notice_group_list   | list    | 否 | 告警组配置 |
| labels | dict | 否 | 直接更新 `edit_data.labels` 时传对象，例如 `{"labels": ["production"]}`。下方 `strategy_config.labels` 则使用字符串列表。 |
| trigger_config      | dict    | 否  | 触发条件   |
| recovery_config     | dict    | 否  | 恢复条件   |
| alarm_interval      | int     | 否  | 通知间隔   |
| send_recovery_alarm | bool    | 否  | 恢复通知   |
| message_template    | string  | 否  | 通知模板   |
| no_data_config      | dict    | 否 | 无数据配置 |
| target              | list    | 否  | 监控目标   |
| strategy_config | dict | 否 | 按字段修改策略。使用时，`edit_data` 中只能包含这一项。 |

#### 使用 strategy_config 局部更新

`ids` 是本次要修改的策略 ID 列表。把需要修改的字段放在 `edit_data.strategy_config` 中，同一份修改会应用到列表中的每条策略。使用这种方式时，`edit_data` 中只能包含 `strategy_config`，不能同时传入上表中的其他字段。

下面只修改一条策略的名称和通知组。示例仅列出业务参数，请将业务、策略和告警组 ID 替换为当前业务中的实际值。

```json
{
  "bk_biz_id": 2,
  "ids": [1001],
  "edit_data": {
    "strategy_config": {
      "name": "APM 服务异常",
      "notice": {"user_groups": [1, 2]}
    }
  }
}
```

| 字段 | 类型 | 更新规则 |
| --- | --- | --- |
| `name` | string | 策略名称，在同一业务内必须唯一。 |
| `scenario` | string | 监控场景。 |
| `items` | list[dict] | 按监控项 ID 更新。未列出的监控项保留，传 `[]` 表示不修改监控项。 |
| `detects` | list[dict] | 整体替换检测配置，结构与保存策略时相同。 |
| `notice` | dict | 只支持 `user_groups`。传 `{}` 保留通知组，传 `{"user_groups": []}` 清空通知组。不会联动更改处理套餐。 |
| `labels` | list[string] | 最终的完整标签列表，传 `[]` 清空标签。 |
| `expected_labels` | list[string] | 可选的原标签快照，仅与 `labels` 一起使用。若当前标签与快照不同，更新会被拒绝。比对时忽略顺序和首尾的 `/`。 |

每个 `items` 元素的 `id` 必须属于当前策略。只有原策略和请求中都恰好有一个监控项时，才能省略 `id`。其余可选字段为 `name`、`expression`、`functions`、`metric_type`、`query_configs` 和 `algorithms`。`expression` 可用空字符串清空，`functions` 可用 `[]` 清空。传入 `query_configs` 或 `algorithms` 会整体替换该项的对应配置，`query_configs` 不能为空。算法与检测条件还要通过完整策略校验。

未传入的字段保留原值。不要用 `null` 表示保留或清空。策略、监控项和通知对象都只接受已声明的字段。

**更新后核对**。更新前先读取原策略。更新后按 ID 逐条回查名称和通知组，对比未要求修改的监控项、检测条件和处理套餐。批量更新按策略分别提交，某条更新失败时，之前已成功的策略仍保留变更。重试前先确认哪些策略尚未更新。

#### 直接使用 edit_data 原有字段的示例

```json
{
    "bk_app_code": "xxx",
    "bk_app_secret": "xxxxx",
    "bk_token": "xxxx",
    "ids": [
        23121
    ],
    "edit_data": {
        "notice_group_list": [
            4644
        ]
    },
    "bk_biz_id": 883
}
```

### 响应参数

| 字段    | 类型   | 描述               |
| ------- | ------ | ------------------ |
| result  | bool   | 请求是否成功       |
| code    | int    | 返回的状态码       |
| message | string | 描述信息           |
| data    | list   | 更新成功的策略 id 表 |

#### 示例数据

```json
{
  "result": true,
  "code": 200,
  "message": "OK",
  "data": [
    23121
  ]
}
```
