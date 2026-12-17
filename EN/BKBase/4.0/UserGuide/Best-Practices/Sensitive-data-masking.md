## Mask Sensitive Data with UDFs and Dataflow

Business logs and user data may contain phone numbers, identity document numbers, email addresses, IP addresses, or player IDs. Sharing raw values for analytics, testing, or visualization increases exposure. Encapsulate masking logic in a custom function and call it from Dataflow to make processing reusable and traceable.

### Goals

- Apply consistent masking rules to the same types of sensitive fields.
- Make masked output the default for downstream consumers.
- Track function versions and related tasks to assess change impact.
- Define behavior for nulls, invalid values, and edge cases.
- Limit queries and sharing of raw sensitive values.

### Recommended pipeline

> Unmasked result data → Create a masking UDF → Debug with SQL → Publish → Call from Dataflow → Write a masked result table → Grant analyst access

### Choose a function type

Use a **UDF** to mask values row by row in `SELECT`. A UDAF aggregates rows and a UDTF expands a row into multiple rows. A scalar UDF suits masking individual phone or identity numbers.

![Custom function type selector](../Features/media/Task-custom-function-02-create-form.png)

### Design the function interface

Keep the signature stable and descriptive. For example:

```text
udf_mask_sensitive(value, sensitive_type) → string
```

- `value` is the original string.
- `sensitive_type` identifies the rule, such as `phone`, `id_card`, or `email`.
- Return the masked string, or a null or safe placeholder for unrecognized inputs according to your policy.

Before publishing, define behavior for `NULL`, empty strings, invalid lengths, and unknown types. Verify that retained characters meet business needs and that the function always honors its declared return type.

The definition form includes basic information, inputs and output, code, and dependencies. Match parameter names, types, and order to the implementation.

![Custom function parameters and code](../Features/media/Task-custom-function-07-parameters-code.png)

### Debug the function

| Input category | Expected behavior |
| --- | --- |
| Valid phone number | Retain only the permitted leading and trailing characters |
| Null | Return `NULL` or the agreed value without throwing an exception |
| Too short | Return a safe result without exposing the full value |
| Nonnumeric input | Follow an explicit rule |
| Unknown sensitivity type | Return a safe result or fail explicitly |

Use authorized samples for debugging. Keep real personal information out of screenshots.

![Function debug editor](../Features/media/Task-custom-function-12-debug-sql.png)

### Call the function in Dataflow

Verify the function name, status, version, parameter order, and return type, then write SQL that matches the input schema.

```sql
SELECT
  event_time,
  game_id,
  zone_id,
  player_id,
  udf_mask_sensitive(CAST(phone AS STRING), 'phone') AS masked_phone,
  login_result
FROM <input_result_table_id>
```

Use a published function available in your environment. Verify that the parameters and use case pass validation.

Omit raw `phone` from the output unless downstream consumers need it. If retention is required, assign different access scopes to the raw and masked tables.

![Calling a custom function in Dataflow](../Features/media/Flow-udf-pii-mask-demo.png)

### Manage version impact

Review **Related Tasks** and **Version History** before editing a function. Changes to parameter count or order, input or return types, null or error handling, masking rules, and dependency versions can break callers.

If you cannot update all callers at once, create a separate function or retain a compatible version.

![Custom function version history](../Features/media/Task-custom-function-09-version-record.png)

Before unpublishing or editing, identify all Dataflows using the function.

![Tasks that reference the custom function](../Features/media/Task-custom-function-10-related-tasks.png)

### Verify the result

1. Dataflow logs contain no function loading, parameter, or return type errors.
2. Downstream sample queries return only masked sensitive fields.
3. Valid, null, and invalid inputs produce the specified results.
4. The raw result table remains accessible only to those who need it.
5. Function details show the tasks using the version.

Control access to sensitive output through project roles and object-scoped permissions.

![Object scope in project permissions](../Features/media/Project-permission-10-operation-object.png)

### Security practices

- Minimize data collection, output, and indexing to the sensitive fields the business requires.
- Grant raw data access only to roles that need it.
- Use masked samples in screenshots, queries, and logs.
- Retain versions, operation history, and related tasks for traceability.
- Verify that all callers have migrated before unpublishing or deleting a function.

See [Custom Functions](../Features/Flow/Custom-function.md), [Dataflow](../Features/Flow/Dataflow.md), and [Permission Management](../Features/Project/Permission-management.md).
