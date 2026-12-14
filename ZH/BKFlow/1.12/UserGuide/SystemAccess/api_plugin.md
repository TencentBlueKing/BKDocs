# API 插件开发

API 插件可以帮助接入系统开发者在 BKFlow 上快速扩展自有业务能力。

接入系统开发者只需开发满足 API 统一协议的接口并注册到蓝鲸 APIGW，在空间配置中心完成 `uniform_api` 配置（以及网关凭证配置）后，即可在 BKFlow 批量生成对应的 API 插件。接入系统用户可直接通过动态渲染的表单配置参数并执行插件，结合 BKFlow 的流程编排能力构建自动化工作流。

## API 统一协议与版本说明

BKFlow 当前支持两类 API 插件协议：

- **`uniform_api v2.0.0 / v3.0.0`**：单版本 API 元数据协议。
  - `v2.0.0` 为默认版本，适合基础接入场景。
  - `v3.0.0` 新增 `enable_standard_response`（标准 HTTP 状态码响应模式）与自定义 `headers` 配置能力。
- **`uniform_api v4.0.0`**：面向开放插件的多业务版本协议，增加版本目录、原生表单描述、执行快照固化、统一运行态、回调与取消能力（详见下文「API 插件 V4.0.0 开放协议概要」）。

在 BKFlow 中，统一 API 的调用逻辑被封装在「API 插件」中。插件通过拉取元数据接口，将参数动态渲染为表单供用户填写，效果如下：

![API 插件选择](assets/uniform_api_selection.png)

![API 插件表单示例](assets/uniform_api_demo.png)

接入系统需要提供以下三个元数据接口，并在空间配置 `uniform_api` 中登记（支持在同一个空间内配置多个 `api_key` 来源，并可配置自定义请求头及共享 `source_key`）：

1. **category api**：获取接口分类信息。
2. **list meta api**：分页获取接口列表数据。
3. **detail meta api**：获取单个接口的详细元数据（用于渲染表单和声明执行/轮询/回调协议）。

![统一 API 元数据关系](assets/uniform_apis.png)

用户打开插件配置面板时的交互顺序如下：

![API 插件交互时序](assets/uniform_api_inter.png)

### category api

接口需要全量返回分类信息：

1. **输入**：`GET` 方法，形如 `category_api/?scope_value=xx&scope_type=xx`，其中 `scope_type` 与 `scope_value` 标识当前流程所属接入系统作用域（如业务或项目）。
2. **输出**：返回标准三段结构，`result` 为 `true` 时展示分类列表，`false` 时展示错误提示。

```json
{
  "result": true,
  "message": "",
  "data": [
    {"name": "c1", "id": "c1"},
    {"name": "c2", "id": "c2"}
  ]
}
```

### list meta api

接口需要分页返回 API 列表（含每个 API 的 ID 及对应的 `detail meta api` 地址）：

1. **输入**：`GET` 方法，分页采用 `limit` + `offset`，并支持按 `scope_type`、`scope_value`、`category` 和关键字过滤，形如：`list_meta_api/?limit=50&offset=0&scope_type=xx&scope_value=xxx&category=xxx`。
2. **输出**：返回标准三段结构。

`apis` 数组中每个对象支持的字段：

- `id`（必填）：API 唯一标识。
- `name`（必填）：API 显示名称。
- `meta_url`（必填）：拉取该 API 详细信息的 `detail meta api` 地址。
- `version`（可选）：指定使用的 `uniform_api` 协议版本，默认 `"v2.0.0"`；如需使用 `enable_standard_response` 或自定义 `headers`，请指定 `"v3.0.0"`。

```json
{
  "result": true,
  "message": "",
  "data": {
    "total": 1,
    "apis": [
      {
        "id": "api1",
        "meta_url": "https://bkapi.example.com/api/meta/api1",
        "name": "api1",
        "version": "v3.0.0"
      }
    ]
  }
}
```

### detail meta api

BKFlow 根据用户选中的 API 请求 `detail meta api` 获取完整元数据：

1. **输入**：`GET` 方法。
2. **输出**：返回标准三段结构，`data` 中声明实际执行地址、HTTP 方法、输入输出参数、可选 `credential_key` 以及轮询/回调配置。

```json
{
  "result": true,
  "message": "",
  "data": {
    "id": "api1",
    "name": "api1",
    "url": "https://bkapi.example.com/api/execute/api1",
    "methods": [
      "POST"
    ],
    "credential_key": "default_app",
    "inputs": [
      {
        "key": "string_field",
        "name": "字符串字段",
        "desc": "参数说明",
        "required": true,
        "type": "string",
        "form_type": "input",
        "default": "abc"
      },
      {
        "key": "textarea_field",
        "name": "多行文本",
        "required": true,
        "type": "string",
        "form_type": "textarea",
        "default": "default_value"
      },
      {
        "key": "int_field",
        "name": "整数字段",
        "required": true,
        "type": "int"
      },
      {
        "key": "bool_field",
        "name": "开关字段",
        "required": true,
        "type": "bool"
      },
      {
        "key": "select_field",
        "name": "下拉选项",
        "required": true,
        "type": "string",
        "options": [
          {"text": "选项一", "value": "opt1"},
          {"text": "选项二", "value": "opt2"}
        ]
      }
    ],
    "outputs": [
      {
        "key": "result_id",
        "name": "结果标识",
        "desc": "任务返回 ID",
        "type": "string"
      }
    ]
  }
}
```

字段类型（`type`）与默认表单控件映射关系：

- `string` → 单行输入框（配置 `options` 时渲染为下拉框，`form_type: "textarea"` 时渲染为多行文本框）
- `list` → 复选框（需提供 `options`）或表格（设置 `form_type: "table"` 并定义 `table.fields`）
- `int` → 整数输入框
- `bool` → 开关（switcher）

表格字段（`form_type: "table"`）定义格式：

```json
{
  "key": "table_field",
  "name": "表格字段",
  "required": true,
  "type": "list",
  "form_type": "table",
  "table": {
    "meta": {
      "read_only": false,
      "import": false,
      "export": false
    },
    "fields": [
      {
        "key": "col_a",
        "name": "列 A",
        "required": true,
        "type": "string",
        "form_type": "input",
        "default": "default_value"
      }
    ]
  }
}
```

## V3.0.0 空间配置扩展

当 `list meta api` 中为接口声明 `"version": "v3.0.0"` 时，空间配置 `uniform_api` 支持以下扩展项：

### 多来源与 `source_key` / `catalog_mode`

空间配置 `uniform_api.api` 支持配置多个 `api_key`，每个 `api_key` 生成一个独立的顶层插件入口。多个入口可配置相同的 `source_key` 以共享目录来源与空间插件开关。`catalog_mode` 可选 `live`（默认实时查询）或 `synced`（读取定时同步的本地插件目录）。

### `enable_standard_response` 配置

在 `uniform_api.common.enable_standard_response` 中配置响应判定方式：

- `false`（默认，非标准响应模式）：响应必须为 JSON，依据 `result` 字段为 `true` / `false` 判断成功或失败。
- `true`（标准响应模式）：依据 HTTP 状态码判断，200–299 视为成功，支持 JSON 或纯文本响应体。

### 自定义 `headers` 配置

可在每个 API 来源下通过 `headers` 为元数据拉取和执行请求追加自定义 HTTP 请求头（日志中会自动屏蔽敏感认证请求头）：

```json
{
  "api": {
    "default": {
      "meta_apis": "https://bkapi.example.com/api/meta_list/",
      "api_categories": "https://bkapi.example.com/api/categories/",
      "display_name": "业务 API 插件",
      "source_key": "default",
      "headers": {
        "X-Custom-Source": "bkflow"
      }
    }
  },
  "common": {
    "enable_standard_response": "true"
  }
}
```

## 让 API 插件支持请求后轮询

**背景**：当单次 API 调用仅能触发异步作业（如启动作业平台任务）时，可通过轮询（`polling`）持续查询外部任务状态，并根据轮询结果驱动流程节点状态流转。

![API 插件轮询时序](assets/uniform_api_polling.png)

**操作步骤**：

1. 触发接口返回可唯一标识外部任务的字段（如 `task_tag`）。
2. 提供 `GET` 轮询接口 `polling_url`，接收 `task_tag` 参数查询状态。
3. 在 `detail meta api` 中声明 `polling` 配置。`success_tag` 与 `fail_tag` 的 `key`、`data_key`、`msg_key` 均支持 JMESPath 语法：

```json
{
  "url": "https://bkapi.example.com/api/trigger",
  "methods": ["POST"],
  "polling": {
    "url": "https://bkapi.example.com/api/status",
    "task_tag_key": "data.task_tag",
    "success_tag": {
      "key": "status",
      "value": "success",
      "data_key": "data.result"
    },
    "fail_tag": {
      "key": "status",
      "value": "fail",
      "msg_key": "error.message"
    },
    "running_tag": {
      "key": "status",
      "value": "running"
    }
  }
}
```

- 配置 `success_tag.data_key` 后，轮询成功时将按路径提取结果写入节点的 `data` 输出。
- 配置 `fail_tag.msg_key` 后，轮询失败时将按路径提取错误信息写入节点的 `ex_data` 输出。

## 让 API 插件支持请求后回调

**背景**：若下游系统支持任务结束后主动推送结果，可使用回调（`callback`）模式避免频繁轮询。

![API 插件回调时序](assets/uniform_api_callback.png)

**操作步骤**：

1. 在触发请求时接收并记录 BKFlow 传递的 `node_id`。
2. 异步任务完成后，调用 BKFlow 的 `operate_task_node` 接口携带 `node_id` 与回调 `data` 通知节点结束。
3. 在 `detail meta api` 中声明 `callback` 判定规则（支持 `data_key` 与 `msg_key`）：

```json
{
  "result": true,
  "message": "",
  "data": {
    "url": "https://bkapi.example.com/api/trigger",
    "methods": ["POST"],
    "callback": {
      "success_tag": {
        "key": "status",
        "value": "success",
        "data_key": "result.data"
      },
      "fail_tag": {
        "key": "status",
        "value": "fail",
        "msg_key": "result.message"
      }
    }
  }
}
```

## API 插件 V4.0.0 开放协议概要

针对标准运维开放插件等需要**多业务版本治理、原生复杂表单与完整异步生命周期**的场景，BKFlow 新增了 `uniform_api v4.0.0` 开放协议：

- **双版本分离**：使用 `wrapper_version: "v4.0.0"` 标识包装协议版本，使用 `plugin_version`（如 `v1.0.0`、`legacy`）标识开放插件自身的业务版本，列表接口通过 `default_version`、`latest_version`、`versions` 与 `meta_url_template` 暴露完整版本目录。
- **表单协议增强**：在通用表单基础上支持声明式原生表单描述与 `form_context` 运行上下文，支持远程数据源下拉框与表单联动。
- **执行快照固化**：创建任务和启动执行时对开放插件元数据进行治理校验与快照固化，确保运行期不受后续插件元数据变更影响。
- **统一运行态与取消协议**：支持同步完成响应、异步轮询、异步回调以及任务撤销时的外部取消接口调用。

完整 V4 协议规范与字段定义请参考 BKFlow 仓库文档 [API 插件 V4.0.0 开放协议](https://github.com/TencentBlueKing/BKFlow/blob/master/docs/guide/api_plugin_v4.md)。
