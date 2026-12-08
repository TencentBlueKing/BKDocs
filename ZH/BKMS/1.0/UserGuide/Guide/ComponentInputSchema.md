# 组件输入模板编写指南

## 1. 概述

「组件输入模板」用于声明一个组件对外暴露的**输入参数**。使用该组件时，用户需要为这些参数填值；这些参数值会被注入到「组件输出模板」中，通过 `{{ .参数名 }}` 的形式被引用，最终渲染出 Kubernetes 资源。

YAML 模式下，输入模板就是一个**参数对象数组**（YAML list），数组中每一项是一个参数定义。

```yaml
- name: port
  type: INT
  options: []
  defaultValue: 8080
  description: service 端口
- name: protocol
  type: STRING
  options: []
  defaultValue: TCP
  description: 协议
```

---

## 2. 字段说明

每个参数对象包含以下字段：

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `name` | string | 是 | 参数名。**对应输出模板中的变量名**，即 `{{ .name }}`。需在同一模板内唯一，建议使用 camelCase（如 `targetPort`），仅含字母、数字、下划线，且以字母开头。 |
| `type` | string（枚举） | 是 | 参数类型，决定使用组件时的输入控件与取值校验。可选值见下文「类型系统」。 |
| `options` | array | 否 | 下拉可选项，**仅 `SELECT` 类型需要**；其它类型保持空数组 `[]`。详见下文「下拉选项」。 |
| `defaultValue` | 随 `type` 变化 | 否 | 默认值。用户未填写时使用该值。其字面量类型应与 `type` 匹配（如 `INT` 用数字、`BOOL` 用布尔）。 |
| `description` | string | 否 | 参数说明，展示在表单标签下方，帮助使用者理解该参数用途。建议简短清晰。 |

---

## 3. 类型系统（`type`）

`type` 支持以下 6 种枚举值（**必须大写**）：

| `type` | 含义 | 输入控件 | `defaultValue` 写法示例 |
| --- | --- | --- | --- |
| `STRING` | 单行字符串 | 单行输入框 | `defaultValue: TCP` |
| `INT` | 整数 | 数字输入框（整数，精度 0） | `defaultValue: 8080` |
| `TEXT` | 多行文本 | 多行文本域 | `defaultValue: "多行\n文本"` |
| `BOOL` | 布尔值 | `true` / `false` 单选 | `defaultValue: true` |
| `SELECT` | 单选枚举 | 下拉选择框 | `defaultValue: TCP`（需是 `options` 中的某一项） |
| `MAP` | 键值对映射 | 键值对编辑器 | `defaultValue: {}` |

### 各类型注意事项

- **`INT`**：`defaultValue` 必须是数字字面量（`8080`），不要加引号写成 `"8080"`。
- **`BOOL`**：`defaultValue` 用 `true` / `false`，不要写成字符串 `"true"`。
- **`TEXT`**：含换行或特殊字符时，建议用引号包裹，或使用 YAML 块标量（`|`）。
- **`SELECT`**：`defaultValue` 应当是 `options` 列表中的一个值；若留空则默认取第一项。
- **`MAP`**：值为对象（键值对），`defaultValue` 可写 `{}` 或具体键值，如 `{ env: prod }`。

---

## 4. `options`（下拉选项）

`options` 仅在 `type: SELECT` 时生效，用于声明可选项列表。其它类型请保持 `options: []`。

**简单写法（推荐）** —— 字符串数组，列表中第一项默认为默认值：

```yaml
- name: protocol
  type: SELECT
  options:
    - TCP
    - UDP
  defaultValue: TCP
  description: 协议
```

**带显示名的写法** —— 数组项为对象，`value` 为实际值，`label` 为界面显示文案（可选）：

```yaml
- name: mountType
  type: SELECT
  options:
    - value: DirectoryOrCreate
      label: 目录不存在则创建
    - value: Directory
      label: 目录必须已存在
  defaultValue: DirectoryOrCreate
  description: 挂载类型
```

---

## 5. 与输出模板的关系

输入模板中每个参数的 `name`，都会成为输出模板可引用的变量 `{{ .name }}`。

输入模板：

```yaml
- name: port
  type: INT
  options: []
  defaultValue: 8080
  description: service 端口
- name: targetPort
  type: INT
  options: []
  defaultValue: 80
  description: 目标端口
```

输出模板中引用：

```yaml
spec:
  ports:
    - port: {{ .port }}
      targetPort: {{ .targetPort }}
```

> 因此：**修改了 `name`，请同步修改输出模板中对应的 `{{ .name }}` 引用**，否则渲染会失败或得到空值。

---

## 6. 完整示例

一个较完整的 Service 组件输入模板：

```yaml
- name: port
  type: INT
  options: []
  defaultValue: 8080
  description: service 端口
- name: protocol
  type: SELECT
  options:
    - TCP
    - UDP
  defaultValue: TCP
  description: 协议
- name: targetPort
  type: INT
  options: []
  defaultValue: 80
  description: 目标端口
- name: enableHealthCheck
  type: BOOL
  options: []
  defaultValue: false
  description: 是否启用健康检查
- name: labels
  type: MAP
  options: []
  defaultValue: {}
  description: 附加标签
```

---

## 7. 编写规范与校验要点

1. 整体必须是合法 YAML，且**顶层为数组**（每项以短横线开头）。
2. 每项必须包含 `name` 与 `type`；`type` 必须是上文「类型系统」列出的大写枚举之一。
3. `name` 在同一模板内**唯一**，命名以字母开头，仅含字母、数字、下划线。
4. `defaultValue` 的字面量类型需与 `type` 匹配（`INT` → 数字、`BOOL` → 布尔、`MAP` → 对象）。
5. 非 `SELECT` 类型的 `options` 保持 `[]`；`SELECT` 类型的 `defaultValue` 必须命中 `options`。
6. 缩进统一使用 **2 个空格**，不要使用 Tab。

### 常见错误

| 错误写法 | 问题 | 正确写法 |
| --- | --- | --- |
| `type: int` | 类型未大写 | `type: INT` |
| `defaultValue: "8080"`（`type` 为 `INT`） | 数字被写成字符串 | `defaultValue: 8080` |
| `defaultValue: "true"`（`type` 为 `BOOL`） | 布尔被写成字符串 | `defaultValue: true` |
| `SELECT` 但 `options: []` | 下拉无可选项 | 补全 `options` 列表 |
| 两个参数 `name` 相同 | 变量冲突 | 重命名为唯一 `name` |

