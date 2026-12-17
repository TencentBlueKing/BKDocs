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

Use **Code Mode** or **AI Agent Mode**. Code Mode supports Python and Java.

The documented Python form specifies Python 3.6.9. Implement a method named `call`, with the configured parameter count, types, and order. The return value must match the return type.

This UDF trims and uppercases a string:

```python
def call(value):
    if value is None:
        return None
    return str(value).strip().upper()
```

Use one `string` input parameter and a `string` return type. The null check avoids string operations on `None`.

If using AI Agent Mode, verify generated parameters, return type, error handling, and dependencies through debugging.

### Configure dependencies

Add Python dependencies in the definition form.

![Python function definition form](../media/Task-custom-function-05-dependency-table.png)

- Enter the name used by `pip install`, which can differ from the import name. For example, install `pycryptodome` and import `Crypto`.
- Supported version constraints include `==`, `>=`, `~=`, and ranges such as `>=1.20,<2.0`.
- Standard-library modules such as `json`, `re`, `os`, and `sys` are already available.
- Add preset packages individually or in bulk.
- The dependency table shows source, package name, version, description, and actions.

Pin versions or specify compatible ranges to make builds reproducible. Check package origin, license, security, and runtime compatibility.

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
- Review version history and related tasks to assess changes.
- Stop adding references and migrate existing callers before unpublishing.
- Deleting a function removes its definition and can prevent dependent tasks from being edited or restarted. Verify that no tasks reference it, assess impact, make backups, and obtain approval first.
