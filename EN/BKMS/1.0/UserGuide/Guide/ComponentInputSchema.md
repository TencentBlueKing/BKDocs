# Component Input Template Guide

## 1. Overview

A **component input template** declares the **input parameters** a component exposes. When someone uses the component, they fill in these parameters. The values are injected into the component output template, referenced as `{{ .parameterName }}`, and rendered into Kubernetes resources.

In YAML mode, the input template is an **array of parameter objects** (a YAML list). Each item is one parameter definition.

```yaml
- name: port
  type: INT
  options: []
  defaultValue: 8080
  description: service port
- name: protocol
  type: STRING
  options: []
  defaultValue: TCP
  description: protocol
```

---

## 2. Fields

Each parameter object has these fields:

| Field | Type | Required | Description |
| --- | --- | --- | --- |
| `name` | string | Yes | Parameter name. **This is the variable name in the output template**, that is `{{ .name }}`. It must be unique in the same template. camelCase is recommended (for example `targetPort`). Use only letters, digits, and underscores, and start with a letter. |
| `type` | string (enum) | Yes | Parameter type. It decides the input control and value validation when the component is used. See **Type system** below. |
| `options` | array | No | Dropdown choices. **Required only for `SELECT`**. Keep an empty array `[]` for other types. See **Dropdown options** below. |
| `defaultValue` | depends on `type` | No | Default value, used when the user leaves the field empty. The literal type should match `type` (a number for `INT`, a boolean for `BOOL`). |
| `description` | string | No | Parameter description, shown under the form label so users know what the parameter is for. Keep it short and clear. |

---

## 3. Type System (`type`)

`type` supports these six values (**they must be uppercase**):

| `type` | Meaning | Input control | Example `defaultValue` |
| --- | --- | --- | --- |
| `STRING` | Single-line string | Single-line input | `defaultValue: TCP` |
| `INT` | Integer | Number input (integer, precision 0) | `defaultValue: 8080` |
| `TEXT` | Multi-line text | Text area | `defaultValue: "line one\nline two"` |
| `BOOL` | Boolean | `true` / `false` radio | `defaultValue: true` |
| `SELECT` | Single-choice enum | Dropdown | `defaultValue: TCP` (must be one of `options`) |
| `MAP` | Key-value map | Key-value editor | `defaultValue: {}` |

### Notes for Each Type

- **`INT`**: `defaultValue` must be a numeric literal (`8080`). Do not quote it as `"8080"`.
- **`BOOL`**: Use `true` or `false`. Do not write the string `"true"`.
- **`TEXT`**: If the value contains newlines or special characters, wrap it in quotes or use a YAML block scalar (`|`).
- **`SELECT`**: `defaultValue` should be one of the values in `options`. If it is left empty, the first item is used.
- **`MAP`**: The value is an object (key-value pairs). `defaultValue` can be `{}` or concrete pairs, such as `{ env: prod }`.

---

## 4. `options` (dropdown)

`options` applies only when `type: SELECT`. It declares the choices. For other types, keep `options: []`.

**Simple form (recommended)** — a string array. The first item is the default:

```yaml
- name: protocol
  type: SELECT
  options:
    - TCP
    - UDP
  defaultValue: TCP
  description: protocol
```

**Form with display names** — each item is an object. `value` is the real value, and `label` is the text shown in the UI (optional):

```yaml
- name: mountType
  type: SELECT
  options:
    - value: DirectoryOrCreate
      label: Create the directory if it does not exist
    - value: Directory
      label: The directory must already exist
  defaultValue: DirectoryOrCreate
  description: mount type
```

---

## 5. Relationship to the Output Template

Each parameter `name` in the input template becomes a variable the output template can reference, `{{ .name }}`.

Input template:

```yaml
- name: port
  type: INT
  options: []
  defaultValue: 8080
  description: service port
- name: targetPort
  type: INT
  options: []
  defaultValue: 80
  description: target port
```

Reference in the output template:

```yaml
spec:
  ports:
    - port: {{ .port }}
      targetPort: {{ .targetPort }}
```

> **If you change `name`, also change the matching `{{ .name }}` reference in the output template.** Otherwise rendering fails or produces an empty value.

---

## 6. Full Example

A more complete input template for a Service component:

```yaml
- name: port
  type: INT
  options: []
  defaultValue: 8080
  description: service port
- name: protocol
  type: SELECT
  options:
    - TCP
    - UDP
  defaultValue: TCP
  description: protocol
- name: targetPort
  type: INT
  options: []
  defaultValue: 80
  description: target port
- name: enableHealthCheck
  type: BOOL
  options: []
  defaultValue: false
  description: whether to enable the health check
- name: labels
  type: MAP
  options: []
  defaultValue: {}
  description: extra labels
```

---

## 7. Authoring Rules and Validation

1. The whole document must be valid YAML, and **the top level must be an array** (each item starts with a hyphen).
2. Each item must include `name` and `type`. `type` must be one of the uppercase values in **Type system**.
3. `name` must be **unique** in the same template, start with a letter, and contain only letters, digits, and underscores.
4. The literal type of `defaultValue` must match `type` (`INT` → number, `BOOL` → boolean, `MAP` → object).
5. Keep `options` as `[]` for non-`SELECT` types. For `SELECT`, `defaultValue` must be one of `options`.
6. Indent with **2 spaces**. Do not use tabs.

### Common Mistakes

| Incorrect | Problem | Correct |
| --- | --- | --- |
| `type: int` | Type is not uppercase | `type: INT` |
| `defaultValue: "8080"` (`type` is `INT`) | A number was written as a string | `defaultValue: 8080` |
| `defaultValue: "true"` (`type` is `BOOL`) | A boolean was written as a string | `defaultValue: true` |
| `SELECT` with `options: []` | The dropdown has no choices | Fill in the `options` list |
| Two parameters with the same `name` | Variable name conflict | Rename to a unique `name` |
