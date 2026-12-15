# How to Use Branch Expressions Properly

## Expression Syntax

### 1. Comparison Operators

Standard OPS supports the following binary comparison operators: `==`, `!=`, `>`, `>=`, `<`, `<=`, `in`, and `notin`.

| Operator | Meaning | Example |
| --- | --- | --- |
| `==` | Equal to | `${v1} == True`, `${v1} == 1`, `"${v1}" == "hello"` |
| `!=` | Not equal to | `${v1} != 1` |
| `>` | Greater than | `${v1} > 1` |
| `<` | Less than | `${v1} < 1` |
| `>=` | Greater than or equal to | `${v1} >= 1` |
| `<=` | Less than or equal to | `${v1} <= 1` |
| `in` | Contained in | `${v1} in (1, 2)`, `"${v1}" in ('a', 'b')` |
| `notin` | Not contained in | `${v1} notin (1, 2)` |

### 2. Operands

- Supports global variables, such as `${int(key)}`.
- Supports common built-in functions and whitelisted modules allowed by deployment configuration (such as `datetime`, `re`, `hashlib`, `random`, `time`, `os.path`, and `json`—for example, `json.loads` to parse JSON strings into lists or dictionaries).
- Supports `True` / `true` and `False` / `false` as boolean operands.

> Security Note: Mako expressions execute in an isolated subprocess sandbox by default, and allowed import modules are governed by `BKAPP_SOPS_MAKO_IMPORT_MODULES` and `BKAPP_SOPS_MAKO_WHITELIST_MODE`. Ensure administrators configure the required modules in deployment settings when referencing modules like `datetime` or `json`.

## Combining Expressions

- Combine multiple conditions using the logical keywords `and` and `or`.

## Examples

- String comparison: `"${key}" == "my string"`
- Numeric comparison: `${int(key)} >= 3`
- Membership check: `${key} in (1, 2, 3)`
- Compound condition: `${key} > 3 and ${key} < 10`

## Evaluation Rules

When execution reaches an Exclusive Gateway or Conditional-Parallel Gateway, the engine evaluates every branch expression to `True` or `False`:

- **Exclusive Gateway**: Executes only the single branch that evaluates to `True`. If zero or multiple branches match, the gateway reports an error.
- **Conditional-Parallel Gateway**: Executes all branches that evaluate to `True` in parallel.

> Tips:
> - Pair an Exclusive Gateway with a single-select dropdown variable to guarantee exactly one branch matches.
> - Pair a Conditional-Parallel Gateway with a multi-select dropdown variable to trigger multiple branches concurrently.
