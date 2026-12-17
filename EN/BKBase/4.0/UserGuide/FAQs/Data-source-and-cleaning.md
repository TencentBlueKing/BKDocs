## Data Source and Cleaning FAQ

Troubleshoot ingestion, samples, cleaning operators, the output schema, and loading in that order.

![Data source overview](../Features/media/Data-source-detail-overview.png)

### Why is there no new data even though the source is enabled?

The sender may have stopped sending records, the connection or allowlist may be incorrect, the collection scope or encoding may be wrong, or a collector instance may be unhealthy.

1. Check the latest ingestion time in the data source list.
2. In **Overview**, check per-minute volume and the latest raw records.
3. For active collection, check instances under **Ingestion Endpoint Status**.
4. Verify the connection, allowlist, collection scope, time zone, and encoding.
5. Check notification history and operation history for changes or disabling.
6. Review sender logs. Keep passwords, tokens, and authentication headers out of shared channels.

After recovery, the latest ingestion time should advance and the volume graph should update.

### Why is Ingestion Endpoint Status empty?

Sources that receive data passively, such as custom ingestion, may have no platform-managed collector instances. Check for fresh raw records in **Overview**, then check input and output in **Cleaning and Loading**.

![Ingestion endpoint status](../Features/media/Data-source-detail-access-status.png)

### Why is a cleaning operator unavailable for this node?

The editor shows operators based on the node type and context. For example, JSON Deserialization requires a string, while Split Object normally follows a structured node.

1. Check whether the current value in the data tree is a string, object, or array.
2. Make sure you selected **+** on the correct output branch.
3. Parse raw strings into structured values first.
4. Select Split Object, Delete Element, Insert Element, or another applicable operator from the structured node.
5. Use the operator list and forms in your current version.

![Select and configure cleaning operators](../Features/media/Data-source-cleaning-help.png)

### Why is there no assignment operator?

The BKBase V4 cleaning editor maps field names, types, sources, descriptions, and time fields under **Output Data Configuration** at the bottom of the canvas. If an operator has output but the schema is missing a field, check the selected source path.

![Output data configuration](../Features/media/Data-source-cleaning-walkthrough-08-output-config.png)

### Why does a cleaning node return no output?

Common causes include an unmatched group or condition, a JSON, CSV, regex, or separator mismatch, an incorrect object path or array index, missing upstream output, or an incompatible input type. Run nodes from upstream to downstream and compare inputs, outputs, and errors. An empty `Else` branch can indicate that the sample matched the normal branch.

### Why does Global Debug fail when individual nodes produce output?

Individual runs check local rules. **Global Debug** also checks the full flow, field mappings, field types, time settings, and final schema. Verify that source paths exist, array indexes are in range, source values convert to the target types, timestamp units and formats and time zones are correct, required fields have values, and the error handling policy suits the data.

![End-to-end debug results and output](../Features/media/Data-source-cleaning-walkthrough-09-debug-result.png)

### Why do only some samples enter the error branch?

The source format may have changed, or the rules may cover only one format. Compare field counts, nesting, delimiters, timestamp formats, and nulls. Determine whether the input is invalid, comes from a different producer version, or is missing a cleaning rule before adding branches, changing rules, or discarding it.

### Why does editing an operator leave the output schema unchanged?

The output schema and operator paths are configured separately. Renaming, deleting, or restructuring an operator can invalidate mappings. Reopen **Output Data Configuration**, verify each field's source, type, and sample, and run **Global Debug**. If downstream tasks use the fields, assess the impact on loading and Dataflow.

### How do I configure the time field?

- Distinguish Unix seconds from milliseconds.
- Match the configured format to the source string.
- Use the time zone of the system producing the event.
- Explicitly mark the time field in output configuration.

Compare the original, converted, and platform-generated values during debugging. For a large date offset, check the unit. For a fixed offset of a few hours, check the time zone.

![Time field configuration](../Features/media/Data-source-cleaning-walkthrough-07-time-field.png)

### Why is there no queryable data even though cleaning is running?

Cleaning produces result data. A loading task must also write it to queryable storage. Expand the cleaning task and verify that loading has started, storage and the resource are correct, the last write time advances, latency and errors do not keep increasing, and the query targets the table and storage actually in use.

![Cleaning and related loading tasks](../Features/media/Data-source-cleaning-overview.png)

Check the loading task's status, retention period, and cluster to verify the destination.

![Loading task status](../Features/media/Data-source-storage-observe.png)

### Why can't I create a regular cleaning task for a CDC source?

Change data capture (CDC) sources typically synchronize schemas and configure target storage during ingestion. BKBase processes changes directly. To change fields or storage, review the CDC schema and destination in ingestion settings. For further processing, use Dataflow on the CDC output if supported in your environment.

### What should I do if a rule is wrong after publishing?

Identify when the problem started, how much data is affected, and whether loading and downstream Dataflows consumed it. Update the rule, run **Global Debug** with representative samples, and publish as instructed.

For consumption ranges, historical replay, or possible duplicate writes, verify idempotency and the recovery plan before stopping, starting, or changing offsets. Configure notifications and suppression rules for missing data, errors, fluctuations, or delays.

![Data source notification settings](../Features/media/Data-source-detail-notification-config.png)

See [Data Sources](../Features/Data/Data-source.md).
