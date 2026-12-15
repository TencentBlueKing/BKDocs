# How to Pass Parameters Between Steps

> When a workflow contains multiple steps, downstream nodes often need results produced by earlier steps (using an output as a subsequent input). Standard OPS supports cross-step parameter passing through the `<SOPS_VAR>key:value</SOPS_VAR>` log marker.

## Understanding `<SOPS_VAR>key:value</SOPS_VAR>`

Wrap the key-value data inside `<SOPS_VAR></SOPS_VAR>` and print it to the JOB execution log using `echo` (Shell) or `print` (Python). Both single-line and multi-line text values are supported for `value`.

Shell:

```bash
echo "<SOPS_VAR>key:val</SOPS_VAR>"
```

Python:

```python
print("<SOPS_VAR>key:val</SOPS_VAR>")
```

Example:

```bash
message="hello blueking"
echo "<SOPS_VAR>message:$message</SOPS_VAR>"
# Extracts key "message" with value "hello blueking"
```

## Hands-On Walkthrough

Suppose a flow has two steps: Step 1 runs a JOB script that outputs `"hello blueking"`, and Step 2 consumes that value.

### 1. Emit `<SOPS_VAR>` in Step 1

![Step 1 script output](image/pass-variables/1.png)

```bash
message="hello blueking"
echo "<SOPS_VAR>message:$message</SOPS_VAR>"
```

Expose the `log_outputs` output parameter of Step 1 as a global variable. Any `<SOPS_VAR>key:val</SOPS_VAR>` marker printed in the log is extracted into `log_outputs['key']` with value `val`.

### 2. Reference Step 1's Output in Step 2

![Step 2 variable reference](image/pass-variables/2.png)

```bash
echo ${log_outputs["message"]}
```

### 3. Execution Result

Step 1 execution:

![Step 1 result](image/pass-variables/3.png)

Step 2 execution:

![Step 2 result](image/pass-variables/4.png)

You can also click the JOB execution history link to inspect the detailed script logs:

![JOB execution detail](image/pass-variables/5.png)

The two key requirements for cross-step parameter passing are emitting `<SOPS_VAR>key:val</SOPS_VAR>` in the script log and exposing `log_outputs` as a global variable.

## Advanced Usage

### Passing Parameters Across Multiple Steps

When multiple steps emit log variables (for example, Step 1 -> Step 2 -> Step 3), rename each step's exposed output variable key (such as `log_outputs_step1`, `log_outputs_step2`) to avoid key collisions:

![Multi-step pass 1](image/pass-variables/6.png)

![Multi-step pass 2](image/pass-variables/7.png)

![Multi-step pass 3](image/pass-variables/8.png)

![Multi-step pass 4](image/pass-variables/9.png)

### Emitting Multiple Variables from One Step

Print multiple `<SOPS_VAR>` lines with distinct keys in the same script:

```bash
echo "<SOPS_VAR>message1:123</SOPS_VAR>"
echo "<SOPS_VAR>message2:456</SOPS_VAR>"
```

Reference them downstream as `${log_outputs['message1']}` (`123`) and `${log_outputs['message2']}` (`456`).

### Transforming Values with Python Expressions

```text
Example 1:
Raw output: <SOPS_VAR>message:123|456|789</SOPS_VAR>
Expression: ${'\n'.join(log_outputs_xxxx['message'].split('|'))}
Rendered value:
123
456
789

Example 2:
Raw output: <SOPS_VAR>message:1.1.1.1@name1|2.2.2.2@name2|3.3.3.3@name3</SOPS_VAR>
Expression: ${'\n'.join(' '.join(log_outputs_xxxx['message'].split('@')).split('|'))}
Rendered value:
1.1.1.1 name1
2.2.2.2 name2
3.3.3.3 name3
```
