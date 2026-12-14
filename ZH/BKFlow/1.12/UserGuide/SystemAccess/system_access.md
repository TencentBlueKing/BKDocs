# 系统接入

## 接入方式

BKFlow 提供三种主要接入方式，接入系统可根据自身形态和集成深度灵活选择。

### 1. 接入系统嵌入 BKFlow 画布

接入系统将 BKFlow 的流程编排、调试或任务执行画布以 iframe 方式嵌入自有应用，让终端用户直观地创建、编辑和管理流程，而无需感知 BKFlow 平台本身。

接入系统在 BKFlow 注册并绑定空间后，通过调用 APIGW 接口管理空间资源，并在终端用户访问画布前为其申请 BKFLOW-TOKEN（支持单资源授权与多资源组合授权）。用户携带 Token 与对应资源 ID 打开嵌入页面，即可在授权范围内操作流程或任务。

交互流程如下：

![嵌入画布交互流程](assets/system_access_with_canvas.png)

### 2. 接入系统自建画布（使用 `pipeline_tree`）

若接入系统已具备自有画布与流程管理界面，仅希望复用 BKFlow 的任务执行能力，可直接按照 BKFlow 的 `pipeline_tree` 协议组装流程结构，通过 APIGW 创建模板或直接创建无模板任务并驱动执行。

交互流程如下：

![自建画布交互流程](assets/system_access_with_pipelinetree.png)

### 3. 简化协议接入（A2Flow）

面向 AI Agent、自动化脚本或轻量级接入系统，BKFlow 提供简化流程 JSON 协议（A2Flow，推荐使用 v2 对象格式）。接入系统无需手动拼接复杂的 `pipeline_tree` 连线与坐标，可通过以下接口完成插件发现、结构预校验与流程创建（完整参数详见 [API 文档](../../APIDocs/README.md)）：

1. 查询空间可用插件：`list_plugins`
2. 获取插件完整参数 Schema：`get_plugin_schema`
3. 预校验 A2Flow 流程定义：`validate_a2flow`
4. 导入简化 JSON 创建模板：`create_template_with_a2flow`

交互流程如下：

![A2Flow 接入交互流程](assets/system_access_with_a2flow.png)

## 快速接入

BKFlow 的所有开放 API 均通过蓝鲸 APIGW 注册和发布。接入系统在蓝鲸开发者中心申请网关调用权限后，按以下步骤即可完成基础接入（各接口路径与请求示例详见 [API 文档](../../APIDocs/README.md)）：

1. **创建空间**：调用 `create_space` 或在 Admin 管理端创建空间并绑定接入系统 `app_code`。
2. **完成空间配置**：调用 `renew_space_config` 或在空间配置中心配置管理员、Token 有效期/自动续期、网关凭证、画布模式、版本控制、插件来源等参数。
3. **创建流程模板**：调用 `create_template`（或 `create_template_with_a2flow`），或在 Admin 管理端编排并发布模板。
4. **申请嵌入画布 Token（嵌入场景）**：
   - 用户态代申请：调用 `apply_token`，支持单项申请或通过 `grants` 一次申请多个资源（`TEMPLATE`、`TASK`、`SCOPE`）的组合权限（`VIEW`、`EDIT`、`OPERATE`、`MOCK`）。
   - 应用态代指定用户申请：调用 `apply_token_by_app`，仅需应用认证即可为指定用户名签发单资源或组合 Token。
   - 权限收回：调用 `revoke_token` 撤销指定票据。
5. **创建并执行任务**：调用 `create_task` 创建任务，再调用 `operate_task` 启动、暂停、恢复或撤销任务，并通过 `get_task_states` 查询执行状态。

> 对于已绑定蓝鲸应用的流程模板，也支持直接通过 `get_template_detail_by_app`、`create_task_by_app`、`operate_task_by_app`、`get_task_states_by_app` 等应用态直调接口完成调用，详见 [API 文档](../../APIDocs/README.md)。

## 业务拓展

接入系统可通过插件扩展、事件订阅与回调机制深度融合自身业务：

1. **蓝鲸插件开发**：基于蓝鲸开发者中心与插件框架开发标准插件，详见 [bk-plugin-framework-python](https://github.com/TencentBlueKing/bk-plugin-framework-python)。
2. **API 插件开发**：通过统一 API 协议（支持 V2/V3 协议及面向开放插件的 V4 多业务版本协议）批量接入自有业务接口，详见 [API 插件开发](api_plugin.md)。
3. **Webhook 事件订阅**：调用 `apply_webhook_configs`（见 [API 文档](../../APIDocs/README.md)）订阅平台事件。当前支持以下 9 类事件：
   - 模板事件：`template_create`（模板创建）、`template_update`（模板更新）、`template_release`（模板发布）
   - 任务事件：`task_create`（任务创建）、`task_finished`（任务完成）、`task_failed`（任务失败）、`task_paused`（任务暂停）、`task_resumed`（任务恢复）、`task_revoked`（任务撤销）
4. **流程 HTTP 回调**：可在流程中配置 HTTP 回调，在任务执行成功或失败后主动通知外部系统，并在任务详情中追溯每次投递记录与响应状态。
5. **空间变量与凭证管理**：通过空间变量实现跨流程公共参数及密码变量的安全复用；通过凭证管理统一托管应用、登录态、Basic Auth 与自定义凭证，并按作用域控制开放范围。

## 资源隔离

默认情况下，所有空间共享同一个默认引擎模块（`default-engine`），即不同空间的任务共用计算队列与存储资源。当某个空间出现大流量或高并发任务时，可能影响其他空间的任务调度速度。

BKFlow 支持按空间配置资源隔离，如需启用请联系环境管理员提前申请并配置独立引擎模块。当前支持两种隔离粒度：

1. **仅计算隔离**：为空间分配独立的任务执行引擎进程与队列，仅隔离节点流转与任务计算资源。
2. **计算隔离 + 存储隔离**：在计算隔离的基础上，进一步隔离该空间的任务数据库存储资源。
