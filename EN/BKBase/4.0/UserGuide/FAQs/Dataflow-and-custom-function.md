## Dataflow and Custom Function FAQ

Troubleshoot custom function creation, debugging, and publishing, as well as Dataflow configuration, publishing, and execution.

![Custom function list and status](../Features/media/Task-custom-function-01-list.png)

### Why can't I call a UDF in Dataflow after creating it?

1. Verify that the function is published.
2. Use the full name shown in function details.
3. Check that the compute type supports the function.
4. Match parameter count, order, and types.
5. Verify that the project and your account have permission to use it.
6. Check whether it was unpublished or the referenced version is unavailable.

Check the current function list, function details, and BKSQL validation results.

![Custom function details](../Features/media/Task-custom-function-08-detail.png)

### Why does UDF debugging report a parameter type mismatch?

The form, implementation, and SQL call must agree on parameter count and order, compatible input types, and the return type. Use `CAST` when appropriate and check how the implementation processes the converted value.

![Function parameters, return type, and code](../Features/media/Task-custom-function-07-parameters-code.png)

### Why are some SQL clauses unavailable when debugging a UDF?

The debug editor uses a restricted set of SQL rules. For example, streaming debug may reject `LIMIT`. Follow the error message, select only required fields, and call the current function. Validate the production SQL again in the relevant Dataflow node.

### What if a Python dependency is unavailable?

Verify the package name used for installation, which can differ from the `import` name. Check the version constraint, Python runtime compatibility, whether the package is already part of the standard library, and whether its source and license are allowed.

Minimize third-party dependencies and pin a version or compatible range. If installation still fails, use a supported alternative or revise the implementation.

![Python function configuration](../Features/media/Task-custom-function-05-dependency-table.png)

### Why did existing Dataflows fail after I edited a UDF?

The signature or behavior may have changed. Common causes include parameter changes, return type changes, and dependency updates. Review **Version History** and **Related Tasks** for affected versions and flows. If you cannot upgrade them together, keep a compatible version or create a separate function.

![Custom function version history](../Features/media/Task-custom-function-09-version-record.png)

![Related tasks](../Features/media/Task-custom-function-10-related-tasks.png)

### What should I check when publishing a Dataflow fails?

1. Verify that the input result table is still available.
2. Check whether the input schema changed.
3. Validate SQL fields, aliases, and functions.
4. Check window settings, output table, and data time.
5. Verify that the storage node uses an available resource.
6. Confirm permissions to edit and run the flow.
7. Check logs for node-specific errors.

Identify the cause before publishing again or restarting.

![Dataflow editor and node palette](../Features/media/Task-dataflow-03-editor-node-palette.png)

### Why does a running Flow have no output?

Check for missing upstream records, consumer backlog, a filter that excludes all records, a window that has yet to trigger, UDF errors, output schema or storage errors, and a query using the wrong result table or time range. Follow the data from recent upstream records through logs, compute output, storage status, and the result table.

![Dataflow task log panel](../Features/media/Task-dataflow-07-task-logs.png)

### Which window type should I choose?

- **No window** for per-record cleaning, mapping, or masking.
- **Tumbling window** for nonoverlapping periods, such as every five minutes or every hour.
- **Sliding window** for overlapping intervals, such as recalculating the last five minutes every minute.
- **Cumulative window** for totals that grow during a period.
- **Session window** for sessions based on gaps in user or connection activity.

Use the window settings to aggregate by time. Group by business dimensions in SQL by default and avoid bucketing the platform time field again.

![SQL and window configuration](../Features/media/Task-dataflow-05-realtime-sql-config.png)

### Why do window counts differ from what I expect?

Check window size, slide interval, trigger frequency, data time, late records, and business filters. A sliding window can count an event more than once across windows. Adding the window totals therefore does not produce a distinct total. Reconcile a small set of known records and check events near the window boundaries separately.

### What should I do when the upstream schema changes?

Check the current input node fields, whether SQL references still exist, changes to types, UDF compatibility, SQL aliases and output fields, and storage keys, indexes, or fields. Save and validate your changes, then assess downstream impact before publishing.

### How do Save Draft and Publish and Start differ?

**Save Draft** saves edits separately from the running version. **Publish and Start** applies the new settings to the running pipeline and can change output. Review the version diff, field compatibility, window definitions, and storage schema before choosing when to publish.

![Dataflow version history](../Features/media/Task-dataflow-09-version-history.png)

### When should I stop, restart, or rerun a node?

- **Stop** interrupts processing for the entire Flow.
- **Restart** starts the task again with the same configuration.
- **Rerun Node** reprocesses data for a selected node.

These actions can cause backlogs, duplicate processing, or interruptions. Check the starting point, upstream replay availability, downstream idempotency, and recovery plan.

### How do I verify that a UDF works in Dataflow?

1. Confirm that the function is published.
2. Validate the Dataflow SQL.
3. Check task logs for function loading or execution errors.
4. Verify output field types.
5. Query samples for regular, null, and boundary inputs.
6. Check that the Dataflow appears in the function's related tasks.

![Dataflow runtime graph](../Features/media/Task-dataflow-02-running-overview.png)

See [Custom Functions](../Features/Flow/Custom-function.md) and [Dataflow](../Features/Flow/Dataflow.md).
