## Dataflow

Use **Dataflow** to orchestrate processing tasks on a visual canvas. Select real-time or batch result tables, add computation, split, or merge nodes, and write output to target storage. Once the flow is published, you can monitor its graph, status, logs, and history.

In the top navigation bar, select **Tasks**, then select **Dataflow** in the sidebar.

### View the Flow list

![Dataflow list](../media/Task-dataflow-01-list.png)

Search project flows by name or filter by all flows, alerts in the last 24 hours, favorites, runtime status (running, error, or not started), or tags.

The list shows name and alias, runtime status, output datasets, tags, creator, last modified time, start or stop status, and available actions. For troubleshooting, check runtime status first, then verify the output datasets and last modified time.

### Create a Flow

Select **New** in the upper-right corner of the list and complete the **New Flow** form.

![New Flow form](../media/Task-dataflow-10-create-form.png)

| Setting | Description |
| --- | --- |
| Flow name | BKBase generates an initial value prefixed with `flow-`. Use 2–50 characters and follow the character rules in the form. |
| Flow alias | Display name that describes the purpose of the task |
| Tags | Used for filtering and classification |
| Description | Data source, processing logic, output, and intended use |

Choose names and aliases that identify the environment, data domain, and purpose. For periodic or critical tasks, document update frequency, ownership, and downstream uses.

### Understand the editor

Open a Flow and select **Edit** to enter the visual editor.

![Dataflow editor and node palette](../media/Task-dataflow-03-editor-node-palette.png)

- **Node palette** groups draggable source, processing, and storage nodes.
- **Canvas** shows the path from input through computation to storage.
- **Node configuration pane** contains input, SQL, output, window, or storage parameters.
- **Top toolbar** opens task logs, operation history, and version history. It also lets you save a draft or publish and start.
- **Canvas tools** zoom, fit the graph, and locate nodes.

**Save Draft** preserves edits separately. **Publish and Start** runs the new version. Before editing a running flow, assess downstream impact from field, window, and storage changes.

### Choose nodes

| Category | Nodes |
| --- | --- |
| Data sources | Real-time event table, batch event table, real-time dimension table, batch dimension table |
| Processing | Real-time computation, batch computation, metric computation, split, merge, Flink |
| Storage | VictoriaMetrics, Doris, Elasticsearch (ES), Queue, Redis, HDFS, MySQL, Tspider |

![Node help](../media/Task-dataflow-04-node-help.png)

| Processing node | Use case |
| --- | --- |
| Real-time computation | Use streaming SQL for cleaning, filtering, transforms, joins, aggregation, and windowed computation |
| Batch computation | Process offline data in batches |
| Metric computation | Compute metrics with PromQL |
| Split | Split a stream into branches by field or property, preserving the schema |
| Merge | Combine streams with the same schema |
| Flink | Use custom Flink logic for processing that is difficult to express in SQL |

Choose storage for the downstream workload. Doris supports real-time analytics, ad hoc queries, warehousing, and high-concurrency OLAP. HDFS suits batch processing and long-term retention. Redis and Queue serve low-latency reads and message consumption respectively. Node availability depends on project resources and the result schema.

### Build a processing pipeline

A typical Dataflow connects an input, a processing node, and storage. One example uses a real-time result table, calls a custom function in streaming SQL, and writes to Doris.

![Example of a Dataflow run view](../media/Task-dataflow-02-running-overview.png)

1. Drag a source node onto the canvas and select a result table you can access.
2. Add a real-time, batch, or other processing node and connect the upstream output.
3. Verify input fields and write the SQL or processing logic.
4. Configure the output table name, fields, and data time.
5. Add a storage node and configure the resource, retention period, and storage type.
6. Save a draft and verify the graph.
7. Publish and start, then verify the pipeline in task logs.

Check type and schema compatibility before connecting nodes. Split branches can lead to different processing or storage nodes. Merge inputs must share the same schema.

### Configure a real-time SQL node

Real-time computation combines input fields, SQL, window settings, and the output table in one form.

![Example of a SQL node configuration](../media/Task-dataflow-05-realtime-sql-config.png)

#### Input data

The input pane shows the upstream table and its schema. Use the displayed field names and types. If the upstream schema changes, SQL can become invalid and BKBase prompts you to review the configuration.

#### SQL logic

The editor supports field selection, casting, filters, joins, aggregation, and calls to custom functions. For example, call a published masking function in `SELECT`:

```sql
SELECT
  event_title,
  event_host,
  event_dt,
  name,
  udf_mask_pii_test2(CAST(id_card AS STRING), 'id_card') AS masked_id_num,
  udf_mask_pii_test2(CAST(phone AS STRING), 'phone') AS masked_phone_num,
  project AS project_name,
  role,
  status,
  team
FROM 1_nek_ramdom_event_data
```

Match the function's parameter count, order, and types. Use `CAST(... AS STRING)` to pass numeric or other fields to a string function as needed.

#### Window configuration

| Window | Description |
| --- | --- |
| No window | Process each incoming record independently for transformations or filtering |
| Tumbling window | Divide time into fixed, nonoverlapping intervals |
| Sliding window | Move by a fixed interval, allowing windows to overlap |
| Cumulative window | Gradually extend the aggregation range within a period |
| Session window | Group events into sessions separated by a gap |

Configure a window only for time-based aggregation. Set window size, slide interval, and data time according to your metric definition to avoid duplicate counts, delays, or boundary errors.

#### Output data

Verify the result table name and alias, output field names, types and descriptions, and event time or data time field. Check that fields match the SQL aliases and expressions and that sensitive fields are masked or omitted as required.

### Configure Doris storage

Connect the processing node to a Doris node and configure the storage resource, retention, model, and indexes.

![Doris storage configuration](../media/Task-dataflow-06-doris-storage-config.png)

| Setting | Description |
| --- | --- |
| Storage cluster | Select an available Doris resource |
| Expiration | Set the retention period |
| Data profiling | Enable or disable profiling for result data |
| Storage model | Choose Duplicate Key, Primary Key, Aggregate Key, or Unique Key according to write and update patterns. Unavailable models are disabled. |
| Key fields | Choose stable fields that represent the business key |
| Fields and indexes | Verify data types, field order, and query indexes |

The Doris form recommends keeping a single table at or below one billion rows. For larger workloads, plan partitioning, retention, field width, and query patterns before publishing.

### Publish and manage a running Flow

Select **Save Draft**, then **Publish and Start**. The run toolbar provides task logs, node reruns, stop, restart, edit, and more actions.

- **Stop** interrupts processing. Incoming data can accumulate.
- **Restart** starts the same configuration again, for example after a runtime error.
- **Rerun Node** reprocesses data for a selected node. Verify the starting point, impact, and downstream idempotency.
- **Edit** opens the draft. Publish it to apply the new settings.

Before stopping, restarting, or rerunning, verify upstream replay, downstream write idempotency, monitoring, and tolerance for interruptions.

### View task logs

Select **Task Logs** for resource metrics, ingestion, and real-time task status.

![Dataflow task log panel](../media/Task-dataflow-07-task-logs.png)

Review runtime status, consumption and backlog, ingestion and computation execution, resource metrics, and errors. When output is missing or delayed, check that the source is sending data, the task is running, no backlog or SQL or function errors are blocking progress, storage is writable, and the output table has new records.

### View operation history

![Dataflow operation history](../media/Task-dataflow-08-operation-history.png)

**Operation History** records who performed each action, what happened, the outcome, and the raw log. It shows when a task was saved, published, started, stopped, or edited. Use timestamps and version history to identify changes.

### View version history

![Dataflow version history](../media/Task-dataflow-09-version-history.png)

- **Drafts** let you continue unpublished edits.
- **Local cache** restores temporary editor contents.
- **Historical versions** show previously saved or published graphs and configuration.

Before restoring an older version, check the running version and downstream dependencies.

### Maintain flows

- Give flows, nodes, and output tables descriptive names.
- Select fields explicitly in streaming SQL so new upstream fields do not enter the output unexpectedly.
- Review downstream tasks and destinations before changing field types, keys, windows, or consumption offsets.
- Monitor backlog, latency, resource metrics, and writes.
- Identify owners, impact, and recovery options before stopping, restarting, rerunning, or deleting.
- Verify that output tables have no downstream consumers before deleting a Flow, and follow permission and approval requirements.
