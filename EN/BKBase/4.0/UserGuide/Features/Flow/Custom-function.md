## Custom Functions

Use **Custom Functions** to package reusable processing logic as SQL functions. Published functions can be called in real-time Dataflow SQL for normalization, masking, parsing, aggregation, or expanding a row into multiple rows.

In the top navigation bar, select **Tasks**, then select **Custom Functions** in the sidebar.

### View the function list

![Custom function list](../media/Task-custom-function-01-list.png)

Search by function name or filter by category, status, and tags.

| Field | Description |
| --- | --- |
| Function name and alias | SQL identifier and display name |
| Function type | UDF, UDAF, or UDTF |
| Category and tags | Purpose and organizational tags |
| Status | Published or unpublished |
| Language | Python or Java |
| Version | Current function version |
| Related tasks | Count of Dataflows using the function or a link to them |
| Creation and update details | Creator, created time, and last modified time |

Use published functions for production dependencies. Review related tasks and referenced versions before editing.

### Choose a function type

Select **+ Function**. The wizard takes you through **Basic Information & Definition**, **Debug Function**, and **Finish**.

![New function and function types](../media/Task-custom-function-02-create-form.png)

| Type | Input and output | Use case |
| --- | --- | --- |
| UDF (row-by-row processing) | `[A] → [B]`, one to one | Transform or compute each row, such as masking phone numbers or extracting JSON fields |
| UDAF (aggregation) | `[A, A, A...] → [B]`, many to one | Combine rows, such as finding the five most frequent tags |
| UDTF (row expansion) | `[A] → [B, B, B...]`, one to many | Turn one row into multiple rows, such as splitting a comma-separated string |

The type determines the code interface and SQL call. Create a separate function if you need a different input and output relationship.

### Enter basic information

| Setting | Description |
| --- | --- |
| Function name | BKBase adds the `udf_` prefix. Choose a stable, readable name without temporary environment details. |
| Function alias | Display name |
| Category | Groups functions by business use, such as text processing or security and privacy |
| Tags | Support more specific searches and management |
| Description | Explain the logic, input, and intended use |
| Usage example | Include a SQL example with the current function name |
| Example result | Show a representative return value |

![Completed function information form](../media/Task-custom-function-11-filled-definition.png)

Use the actual parameter order and types in examples. For masking, encryption, decryption, and parsing functions, explain null, invalid, and unexpected inputs.

### Define inputs and output

In **Function Definition**, configure one or more inputs and a return type.

![Inputs, output, and function code](../media/Task-custom-function-07-parameters-code.png)

Each input has a name that corresponds to a method parameter, a data type such as `string`, `int`, `long`, `double`, or `float`, and a description of its meaning, format, and allowed values.

Match the declared return type to the implementation. If the number, type, or order of parameters changes, update the implementation and all SQL callers to avoid debug or runtime errors.

### Write function logic

Use **Code Mode** or **AI Agent Mode**. Code Mode supports **Python (3.6.9)** and **Java (JDK 1.8)**.

After you select a function type and configure the inputs and return types, the page generates a matching code skeleton. If you use AI Agent Mode, review the generated parameters, return type, error handling, and dependencies, and verify them through debugging.

### Development guide by function type

#### General guidelines and type mapping

Follow these rules to avoid compilation, validation, or runtime failures:

- **Runtime versions**: **JDK 1.8** for Java and **Python 3.6.9** for Python.
- **Function and class naming**:
  - BKBase automatically adds the `udf_` prefix. The full function name must be 5 to 80 characters long and contain only lowercase letters, digits, and single underscores (no consecutive or trailing underscores).
  - For Java, the class name must be the PascalCase form of the function name (for example, `udf_concat_str` maps to `UdfConcatStr`). Keep the generated `package com.tencent.bk.base.dataflow.udf.functions;`, parent class, default imports, and entry method names unchanged.
- **Signature consistency**: Parameter count, types, order, and return types in the code must match the form definition.
- **Data type mapping**:

| Configured type | Java input type | Java return type | Python type |
| --- | --- | --- | --- |
| `string` | `String` | `String` | `str` |
| `int` | `int` | `Integer` | `int` |
| `long` | `long` | `Long` | `int` |
| `float` | `float` | `Float` | `float` |
| `double` | `double` | `Double` | `float` |

- **Security checks**:
  - **Python**: Before execution, the platform runs syntax and AST checks. You must define the required entry functions for the chosen function type. Relative imports without a module name are not supported, and imports blocked by the sandbox policy (such as `os`) are rejected.
  - **Java**: Before execution, the platform validates the function inside a `JavaSecurityManager` sandbox. Restricted operations such as file I/O, network access, and process execution are not allowed.
- **Performance guidance**: Because the underlying compute engines run on the JVM, Python functions incur cross-language invocation overhead through JEP. Prefer Java for high-throughput or latency-sensitive streaming jobs.

#### UDF (Scalar Function)

A UDF (User-Defined Scalar Function) maps zero, one, or more scalar inputs to a single scalar output (one to one).

**Java**

Extend `AbstractUdf` and implement `call`. Use boxed types (`String`, `Integer`, `Long`, `Float`, `Double`) for the return type. The following example concatenates two strings (inputs: `string`, `string`; return: `string`):

```java
package com.tencent.bk.base.dataflow.udf.functions;

import com.tencent.bk.base.dataflow.core.function.base.udf.AbstractUdf;

public class UdfConcatStr extends AbstractUdf {

  public String call(String a, String b) {
    if (a == null && b == null) {
      return null;
    }
    return (a == null ? "" : a) + (b == null ? "" : b);
  }
}
```

**Python**

Implement `call` without renaming it. The following example implements the same logic (inputs: `string`, `string`; return: `string`):

```python
# -*- coding: utf-8 -*-
def call(a, b):
    if a is None and b is None:
        return None
    return ("" if a is None else str(a)) + ("" if b is None else str(b))
```

**SQL usage**

```sql
SELECT
  udf_concat_str(field_a, field_b) AS merged_str
FROM <source_table>
```

#### UDTF (Table Function)

A UDTF (User-Defined Table Function) takes zero, one, or more scalar values and emits zero, one, or more rows with one or more columns (one to many).

**Java**

Extend `AbstractUdtf`, implement `public void call(...)`, and emit each output row with `collect(Object[] row)`. The length, order, and element types of `Object[]` must match the configured return fields. The following example splits a string by a delimiter and emits each token and its length (inputs: `string`, `string`; return: `string`, `int`):

```java
package com.tencent.bk.base.dataflow.udf.functions;

import com.tencent.bk.base.dataflow.core.function.base.udtf.AbstractUdtf;

public class UdfSplitStr extends AbstractUdtf {

  public void call(String str, String separator) {
    if (str == null || separator == null || separator.isEmpty()) {
      return;
    }
    for (String item : str.split(separator)) {
      Object[] row = new Object[2];
      row[0] = item;
      row[1] = item.length();
      collect(row);
    }
  }
}
```

**Python**

Keep the generated `_result_rows`, `collect(row)`, and `get_result()` helpers, and call `collect(row)` inside `call(...)` to emit each row. Pass a `list` or `tuple` matching the configured return columns to `collect`; do not remove or rename `get_result()`, which returns and clears the buffered rows. The following example implements the same logic (inputs: `string`, `string`; return: `string`, `int`):

```python
# -*- coding: utf-8 -*-
_result_rows = []


def collect(row):
    if not isinstance(row, (list, tuple)):
        raise TypeError("row passed to collect must be a list or tuple")
    _result_rows.append(list(row))


def get_result():
    global _result_rows
    result = _result_rows
    _result_rows = []
    return result


def call(text, separator):
    if text is None or not separator:
        return
    for item in str(text).split(separator):
        collect([item, len(item)])
```

**SQL usage**

Invoke a UDTF with `LATERAL TABLE` using either `CROSS JOIN` or `LEFT JOIN`:

- **CROSS JOIN**: Joins each input row with every row emitted by the UDTF. If the UDTF emits no rows, the input row is omitted.

```sql
SELECT sss, word, word_len
FROM <source_table>, LATERAL TABLE(udf_split_str(sss, '-')) AS T(word, word_len)
```

- **LEFT JOIN**: Preserves input rows with `NULL` values for the UDTF columns when no rows are emitted. `ON TRUE` is required at the end.

```sql
SELECT sss, word, word_len
FROM <source_table>
LEFT JOIN LATERAL TABLE(udf_split_str(sss, '-')) AS T(word, word_len) ON TRUE
```

> Note: Support for `LEFT JOIN LATERAL TABLE(...) ON TRUE` depends on the target compute engine. Validate it in the target node before publishing.

#### UDAF (Aggregate Function)

A UDAF (User-Defined Aggregate Function) aggregates multiple rows (one or more columns) into a single scalar value (many to one).

**Java**

Extend `AbstractUdaf<Map<K, V>, ReturnType>`, use `Map` as the accumulator container, and implement all five methods:

- `createAccumulator()`: Initialize the accumulator `Map`.
- `accumulate(Map<K, V> acc, ...)`: Update the accumulator with each incoming row.
- `merge(Map<K, V> acc, Map<K, V> other)`: Merge accumulators across distributed partitions.
- `getValue(Map<K, V> acc)`: Compute and return the final aggregate value.
- `resetAccumulator(Map<K, V> acc)`: Reset the accumulator at the end of a computation window.

Do **not** define inner classes, and keep intermediate state in `Map`. The following example calculates the average of a `long` column (input: `long`; return: `double`):

```java
package com.tencent.bk.base.dataflow.udf.functions;

import com.tencent.bk.base.dataflow.core.function.base.udaf.AbstractUdaf;
import java.util.HashMap;
import java.util.Map;

public class UdfCalcAvg extends AbstractUdaf<Map<String, Long>, Double> {

  public Map<String, Long> createAccumulator() {
    Map<String, Long> acc = new HashMap<String, Long>();
    acc.put("sum", 0L);
    acc.put("count", 0L);
    return acc;
  }

  public Double getValue(Map<String, Long> acc) {
    if (acc == null || acc.get("count") == null || acc.get("count") == 0L) {
      return null;
    }
    return (double) acc.get("sum") / acc.get("count");
  }

  public void accumulate(Map<String, Long> acc, long value) {
    acc.put("sum", acc.get("sum") + value);
    acc.put("count", acc.get("count") + 1L);
  }

  public void merge(Map<String, Long> acc, Map<String, Long> other) {
    acc.put("sum", acc.get("sum") + other.get("sum"));
    acc.put("count", acc.get("count") + other.get("count"));
  }

  public void resetAccumulator(Map<String, Long> acc) {
    acc.put("sum", 0L);
    acc.put("count", 0L);
  }
}
```

**Python**

Define all five entry functions (`init`, `get_value`, `accumulate`, `merge`, `reset_accumulator`) and follow these rules:

- Keep the generated `from <func_name>_util import convert_dict` import and `@convert_dict` decorators, which convert the Java `Map` accumulator into a Python `dict`.
- In the dictionary returned by `init()`, all keys must share the same type and all values must share the same type.
- `accumulate`, `merge`, and `reset_accumulator` must return the updated accumulator dictionary.

The following example calculates the average of a `long` column for a function named `udf_calc_avg` (input: `long`; return: `double`):

```python
# -*- coding: utf-8 -*-
from udf_calc_avg_util import convert_dict


def init():
    return {"sum": 0, "count": 0}


@convert_dict
def get_value(accumulator):
    if accumulator.get("count", 0) == 0:
        return None
    return float(accumulator.get("sum", 0)) / accumulator.get("count")


@convert_dict
def accumulate(accumulator, value):
    if value is not None:
        accumulator["sum"] += value
        accumulator["count"] += 1
    return accumulator


@convert_dict
def merge(accumulator1, accumulator2):
    accumulator1["sum"] += accumulator2["sum"]
    accumulator1["count"] += accumulator2["count"]
    return accumulator1


@convert_dict
def reset_accumulator(accumulator):
    accumulator["sum"] = 0
    accumulator["count"] = 0
    return accumulator
```

**SQL usage**

```sql
SELECT
  category,
  udf_calc_avg(amount) AS avg_amount
FROM <source_table>
GROUP BY category
```

### Configure dependencies

Configure dependencies in the definition form according to the language: Java functions support Maven dependencies, while Python functions only support preset packages preinstalled in the platform runtime.

![Python function definition form](../media/Task-custom-function-05-dependency-table.png)

**Python dependencies**:

- **Preset packages only**: The Python runtime does not run `pip install` dynamically for custom third-party packages. Only Python standard-library modules and platform-preinstalled preset packages are available (see the preset package list in the UI, such as `jieba`, `numpy`, `pandas`, or `scipy`).
- Standard-library modules such as `json`, `re`, `math`, and `datetime` are already built in and do not need to be added (modules restricted by the sandbox policy, such as `os`, are blocked during validation).
- Add preset packages individually or in bulk to declare and track them; the dependency table shows source, package name, version, description, and actions.
- If you need a third-party Python package that is not preinstalled, contact the platform administrator to install it in the runtime environment.

**Java dependencies**:

- Specify Maven coordinates (`groupId`, `artifactId`, and `version`).
- Coordinates cannot contain `<`, `>`, or `&`.
- During packaging, the platform injects the declared dependencies into the build configuration and resolves them from the configured Maven repository. Pin exact versions for reproducible builds, and review package origin, license, and security before adding them.

### Debug the function

Open **Debug Function**. The editor calls the current function from SQL and validates the SQL, arguments, and code before execution.

![Custom function SQL debug editor](../media/Task-custom-function-12-debug-sql.png)

Example debug query:

```sql
SELECT
  udf_doc_upper_trim_20260902(CAST(event_title AS STRING)) AS standardized_text
FROM 1_nek_ramdom_event_data
```

1. Use the name from the current function definition.
2. Match argument count, order, and types.
3. Use `CAST` if a source field needs conversion.
4. Follow streaming SQL validation. For example, the documented debug scenario does not support `LIMIT`.
5. Use a clear output alias.
6. Select only required data and keep sensitive raw values out of unsecured locations.

Select **Run** and inspect validation, code execution, return type, and output. **Create Only** and **Create and Publish** become available after successful debugging.

### Create or publish the function

- **Create Only** saves the definition for review or future work.
- **Create and Publish** creates the function and makes it available for tasks to reference.

Before publishing, verify name, type, parameters, return value, dependency versions, error handling, and SQL examples. Check compatibility with production tasks using the same function name.

### View function details

Select a function name for status, version, and definition. Available actions include editing, downloading, and unpublishing.

![Custom function details](../media/Task-custom-function-08-detail.png)

**Basic Information** includes name, alias, category, tags, description, type, language, status, version, parameters, return type, code, usage and result examples, and creation and modification details.

Use the SQL example to verify the call signature. For instance, a masking function may take a field and a sensitivity type and return a masked value. Adapt the example to your field type and version.

### View version history

![Custom function version history](../media/Task-custom-function-09-version-record.png)

**Version History** shows the version number, notes, who performed the action, related tasks, and available actions. Compare input count and order, input and return types, logic, null and error handling, and dependency constraints. Check whether any Dataflow still uses that version.

A signature change can break existing callers. Keep a compatible version or create a new function if callers cannot all be updated together.

### View related tasks

![Tasks that reference the custom function](../media/Task-custom-function-10-related-tasks.png)

**Related Tasks** shows the Dataflow, task type, referenced version, runtime status, and last update. Review compatibility for every caller before editing, unpublishing, or deleting a function.

### Call a function in Dataflow

You can call published functions directly in real-time SQL nodes.

![Example of a Dataflow SQL editor](../media/Task-dataflow-05-realtime-sql-config.png)

1. Verify the function name, published status, and version in its details.
2. Inspect the input schema in the Dataflow real-time SQL node.
3. Match the function signature and use `CAST` as needed.
4. Give the return value a clear field alias.
5. Save and publish the Flow, then check task logs for function errors.
6. Sample the downstream output to verify its format and keep sensitive raw values private.

### Maintain functions

- Keep function names and parameters stable.
- Handle nulls, invalid inputs, and boundary values explicitly.
- Use approved dependency sources and reproducible version ranges.
- Debug SQL with samples that match production field types before publishing.
- After republishing and enabling a custom function, restart the referencing Dataflow tasks for the new version to take effect (if the function signature changed, update and save the referencing SQL nodes before restarting).
- Switching the function type (UDF, UDTF, or UDAF) does not overwrite manually edited code; adjust the method signatures to match the selected type.
- Review version history and related tasks to assess changes.
- Stop adding references and migrate existing callers before unpublishing.
- Deleting a function removes its definition and can prevent dependent tasks from being edited or restarted. Verify that no tasks reference it, assess impact, make backups, and obtain approval first.
