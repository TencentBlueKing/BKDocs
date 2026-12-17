## Product Benefits

BKBase connects the stages from data generation to consumption, reducing context switching, duplicate development, and inconsistent metric definitions.

### Ingest data from different sources

Ingest data from built-in systems, logs, databases, message queues, and REST APIs. Reuse external connection settings through data connections. Use data sources to define what to collect and track its status.

From a single entry point, check the latest ingestion time, raw samples, ingestion endpoint status, notification history, and operation history.

![Data source list and status](../Features/media/Data-source-list.png)

### Clean data visually

The cleaning editor brings together sample data, a data tree, an operator canvas, output configuration, and end-to-end debug results so you can inspect processing logic that would otherwise be scattered across scripts.

Review each node's inputs and outputs before publishing. Verify field extraction, format conversions, error handling, and the final schema before unstructured data reaches downstream consumers.

![Cleaning operators and rule chain](../Features/media/Data-source-cleaning-chain.png)

### Orchestrate real-time and batch tasks

Dataflow connects input, processing, and storage nodes in a visual graph. Use the same canvas to configure real-time and batch computation, splits and merges, metric computation, and custom Flink logic. Maintain flows through task logs, operation history, and version history.

![Dataflow node palette and canvas](../Features/media/Task-dataflow-03-editor-node-palette.png)

### Reuse business logic

Create UDFs, UDAFs, or UDTFs for text processing, masking, aggregation, or splitting logic that is difficult to reuse in plain SQL. Once debugged and published, a function can be used by multiple Dataflows. Use version history and related tasks to assess the impact of changes.

![Custom function list](../Features/media/Task-custom-function-01-list.png)

### Choose storage for each access pattern

BKBase can write result data to Elasticsearch (ES), Doris, HDFS, MySQL, VictoriaMetrics, Redis, and Queue, with configurable retention periods and field properties.

Select storage for search, real-time analytics, batch processing, time-series queries, or low-latency reads according to how users consume the data.

![Storage resource details](../Features/media/Resource-storage-detail.jpg)

### Validate data faster

Use **Explore** to query data with BKSQL or PromQL. Inspect result table schemas, use the function browser, review query details, save frequently used queries, and revisit query history to validate development output.

![BKSQL query and results](../Features/media/Explore-walkthrough-03-bksql-result.png)

### Monitor and trace the data pipeline

From ingestion, cleaning, and loading to Dataflow execution and result queries, BKBase provides status, logs, alerts, versions, operation history, and related objects. If data is missing, delayed, or unexpected, trace the issue along the pipeline.

### Collaborate securely within projects

Projects organize data development work. The **Project administrators** and **Project observers** fields grant role permissions to the people you add. Use **Permission Management** to configure more granular actions and limit the objects they apply to.

![Project roles and member management](../Features/media/Project-permission-01-role-overview.png)

### Deliver data sooner

Ingestion, cleaning, computation, storage, and querying share a consistent result data model. Developers can reuse the same pipeline across consumers, and business users get continuously updated data with a stable structure and clear access controls.
