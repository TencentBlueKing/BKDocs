# API 文档

BKFlow 的开放 API 通过蓝鲸 API 网关（APIGW）统一暴露。接入系统在蓝鲸开发者中心申请对应接口调用权限后，即可按应用态、用户态或 BKFLOW-TOKEN 方式调用接口。

完整接口字段与参数示例可查阅 BKFlow 代码仓库中的 [APIGW 接口文档目录](https://github.com/TencentBlueKing/BKFlow/tree/master/bkflow/apigw/docs/zh)。

## 通用说明

### 认证方式

| 认证方式 | 适用场景 | 说明 |
| --- | --- | --- |
| 应用认证 | 空间、模板、任务、标签、变量、凭证、Webhook 及 `*_by_app` 接口 | 通过网关传递 `bk_app_code` 与 `bk_app_secret`，BKFlow 校验应用与目标空间的绑定关系 |
| 应用 + 用户认证 | `apply_token` 及部分需要用户身份的 SDK 接口 | 除应用认证外，网关同步校验用户登录态（`bk_token` / `access_token`） |
| BKFLOW-TOKEN | 嵌入画布与 SDK 联调接口 | 接入系统通过 `apply_token` 或 `apply_token_by_app` 申请票据，前端在请求中携带票据访问授权资源 |

### 通用响应结构

```json
{
  "result": true,
  "data": {},
  "message": ""
}
```

## 核心接口清单

### 空间与空间配置

| 接口名称 | 方法 | 路径 | 说明 |
| --- | --- | --- | --- |
| `create_space` | POST | `/create_space` | 创建空间并绑定应用 |
| `get_space_configs` | GET | `/space/{space_id}/get_space_configs/` | 获取空间配置 |
| `renew_space_config` | POST | `/space/{space_id}/renew_space_config/` | 更新/刷新空间配置 |
| `grant_apigw_permission_to_app` | POST | `/space/{space_id}/grant_apigw_permissions_to_app/` | 授权应用调用网关接口 |

### 凭证与空间变量

| 接口名称 | 方法 | 路径 | 说明 |
| --- | --- | --- | --- |
| `create_credential` | POST | `/space/{space_id}/create_credential/` | 创建空间凭证 |
| `update_credential` | PUT | `/space/{space_id}/credential/{credential_id}/update_credential/` | 更新空间凭证 |
| `create_variable` | POST | `/space/{space_id}/create_variable/` | 创建空间变量 |
| `update_variable` | PUT | `/space/{space_id}/variable/{variable_id}/update_variable/` | 更新空间变量 |
| `delete_variable` | POST | `/space/{space_id}/variable/{variable_id}/delete_variable/` | 删除空间变量 |
| `get_variable_list` | GET | `/space/{space_id}/get_variable_list/` | 获取空间变量列表 |

### 流程模板与版本管理

| 接口名称 | 方法 | 路径 | 说明 |
| --- | --- | --- | --- |
| `create_template` | POST | `/space/{space_id}/create_template/` | 创建流程模板（支持水平/垂直/Stage 画布） |
| `update_template` | PUT | `/space/{space_id}/template/{template_id}/update_template/` | 更新流程模板 |
| `delete_template` | DELETE | `/space/{space_id}/template/{template_id}/delete_template/` | 删除单个流程模板 |
| `batch_delete_template` | POST | `/space/{space_id}/batch_delete_template/` | 批量删除流程模板 |
| `get_template_list` | GET | `/space/{space_id}/get_template_list/` | 查询流程列表（支持多 ID、标签、创建人/更新人筛选） |
| `get_template_detail` | GET | `/space/{space_id}/template/{template_id}/get_template_detail/` | 获取流程详情 |
| `release_template` | POST | `/space/{space_id}/template/{template_id}/release_template/` | 发布流程版本 |
| `rollback_template` | POST | `/space/{space_id}/template/{template_id}/rollback_template/` | 回滚流程到历史版本 |
| `validate_pipeline_tree` | POST | `/space/{space_id}/validate_pipeline_tree/` | 校验 `pipeline_tree` 结构是否合法 |

### A2Flow 简化协议与插件 Schema

| 接口名称 | 方法 | 路径 | 说明 |
| --- | --- | --- | --- |
| `list_plugins` | GET | `/space/{space_id}/list_plugins/` | 查询空间可用插件列表 |
| `get_plugin_schema` | GET | `/space/{space_id}/get_plugin_schema/` | 查询单个插件的完整参数 Schema |
| `validate_a2flow` | POST | `/space/{space_id}/validate_a2flow/` | 预校验 A2Flow v2 流程定义 |
| `create_template_with_a2flow` | POST | `/space/{space_id}/create_template_with_a2flow/` | 导入简化流程 JSON（v1/v2）并创建模板 |

### 任务创建、执行与查询

| 接口名称 | 方法 | 路径 | 说明 |
| --- | --- | --- | --- |
| `create_task` | POST | `/space/{space_id}/create_task/` | 基于模板创建任务 |
| `create_task_without_template` | POST | `/space/{space_id}/create_task_without_template/` | 创建无模板任务 |
| `create_mock_task` | POST | `/space/{space_id}/create_mock_task/` | 创建 Mock 调试任务 |
| `operate_task` | POST | `/space/{space_id}/task/{task_id}/operate_task/{operation}/` | 操作任务（`start`/`pause`/`resume`/`revoke`） |
| `operate_task_node` | POST | `/space/{space_id}/task/{task_id}/node/{node_id}/operate_node/{operation}/` | 操作任务节点（重试、跳过、回调等） |
| `get_task_list` | GET | `/space/{space_id}/get_task_list/` | 查询任务列表（支持状态、ID 列表、标签、来源筛选） |
| `get_task_detail` | GET | `/space/{space_id}/task/{task_id}/get_task_detail/` | 获取任务详情 |
| `get_task_states` | GET | `/space/{space_id}/task/{task_id}/get_task_states/` | 获取任务执行状态 |
| `get_tasks_states` | POST | `/space/{space_id}/get_tasks_states/` | 批量获取任务状态 |
| `get_task_node_detail` | GET | `/space/{space_id}/task/{task_id}/node/{node_id}/get_task_node_detail/` | 获取任务节点执行详情与快照配置 |
| `get_task_operation_record` | GET | `/space/{space_id}/task/{task_id}/get_task_operation_record/` | 获取任务操作记录 |
| `delete_task` | DELETE | `/space/{space_id}/task/{task_id}/delete_task/` | 删除任务 |

### 标签、Token 授权与 Webhook

| 接口名称 | 方法 | 路径 | 说明 |
| --- | --- | --- | --- |
| `create_label` / `update_label` / `delete_label` | POST / PATCH | `/space/{space_id}/create_label/` 等 | 管理空间标签 |
| `get_label_list` / `get_label_tree` / `get_label_ref_count` | GET | `/space/{space_id}/get_label_tree/` 等 | 查询标签列表、标签树及引用数量 |
| `update_template_labels` / `update_task_labels` | POST | `/space/{space_id}/template/{template_id}/update_labels/` 等 | 更新模板或任务标签 |
| `apply_token` | POST | `/space/{space_id}/apply_token/` | 用户态申请单资源或组合 Token |
| `apply_token_by_app` | POST | `/space/{space_id}/apply_token_by_app/` | 应用态为指定用户申请 Token |
| `revoke_token` | POST | `/space/{space_id}/revoke_token/` | 撤销指定 Token |
| `apply_webhook_configs` | POST | `/space/{space_id}/apply_webhook_configs/` | 配置空间 Webhook 订阅 |

### 应用直调接口与 SDK 接口

- **应用直调接口（无需空间 ID）**：流程模板绑定蓝鲸应用后，可通过 `get_template_detail_by_app`、`create_task_by_app`、`operate_task_by_app`、`get_task_states_by_app` 直接使用应用凭证查询和驱动任务。
- **画布与联调 SDK 接口（`/sdk/...`）**：提供草稿与自动保存快照、版本发布/回滚、全局调试与单步调试（`/sdk/template/debug/*`）、触发器控制、画布自动排版及任务节点日志查询等接口，供接入系统前端 SDK 或定制画布调用。

## 常用接口示例

### 申请组合 Token（`apply_token` / `apply_token_by_app`）

调用 `POST /space/{space_id}/apply_token/`（或应用态接口 `POST /space/{space_id}/apply_token_by_app/`，额外传入 `user` 字段）：

```json
{
  "user": "alice",
  "grants": [
    {
      "resource_type": "TEMPLATE",
      "resource_id": "100",
      "permission_type": "EDIT"
    },
    {
      "resource_type": "TASK",
      "resource_id": "200",
      "permission_type": "OPERATE"
    }
  ]
}
```

- `resource_type` 可选 `TEMPLATE`、`TASK`、`SCOPE`（作用域 `resource_id` 形如 `biz_100`）。
- `permission_type` 可选 `VIEW`、`EDIT`、`OPERATE`、`MOCK`。
- 如需沿用旧版单项申请，可省略 `grants`，直接传入顶层 `resource_type`、`resource_id` 和 `permission_type`。

### 使用 A2Flow v2 创建流程模板（`create_template_with_a2flow`）

调用 `POST /space/{space_id}/create_template_with_a2flow/`：

```json
{
  "a2flow": {
    "version": "2.0",
    "name": "定时消息通知流程",
    "nodes": [
      {
        "id": "n1",
        "name": "等待 5 秒",
        "code": "sleep_timer",
        "data": {
          "bk_timing": "5"
        }
      },
      {
        "id": "n2",
        "name": "消息展示",
        "code": "bk_display",
        "data": {
          "bk_display_message": "任务执行完成"
        }
      }
    ]
  },
  "creator": "admin"
}
```

### 创建并启动任务（`create_task` & `operate_task`）

1. 调用 `POST /space/{space_id}/create_task/`：

```json
{
  "template_id": 100,
  "name": "每日巡检任务",
  "creator": "admin",
  "constants": {
    "${target_env}": "prod"
  }
}
```

2. 获取返回的任务 ID 后，调用 `POST /space/{space_id}/task/{task_id}/operate_task/start/` 启动任务执行。
