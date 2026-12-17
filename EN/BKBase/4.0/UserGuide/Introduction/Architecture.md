## Product Architecture

BKBase connects data sources, ingestion, cleaning, development, storage, and consumption. Project permissions, resource management, lineage, alerts, and audit records provide governance across the pipeline.

![BKBase product architecture](../Features/media/BKBase-product-architecture.png)

### Data sources

Business data can come from games or other business systems, client and server logs, relational or document databases, message queues, REST APIs, and built-in sources.

### Data ingestion and cleaning

A data connection stores reusable connection settings. A data source defines what to collect and from where. Once samples are available, you can use cleaning operators to parse, extract, transform, and handle invalid data, then define the final schema under **Output data configuration**.

For change data capture (CDC) sources, the ingestion wizard typically synchronizes table schemas and configures target storage. Follow the wizard for your source type. Separate cleaning and loading tasks are generally unnecessary.

### Data development

You can query cleaned output directly or process it further in Dataflow. A Dataflow combines real-time, batch, metric computation, split, merge, and storage nodes into a continuously running pipeline.

Use UDFs, UDAFs, and UDTFs to encapsulate reusable business logic. Published functions are available in compatible compute nodes.

### Data storage

Choose storage based on how the output will be used:

- Elasticsearch (ES) for log search and multi-condition filtering.
- Doris for detailed analysis, aggregation, and high-concurrency OLAP.
- HDFS for long-term retention and batch processing.
- MySQL for relational queries and small result sets.
- VictoriaMetrics for time-series metrics.
- Redis for low-latency key-value access.
- Queue for message subscriptions and downstream stream processing.

### Consumption scenarios

You can use data for log search, operational analytics, metrics monitoring, visualization, and downstream applications. The architecture diagram reserves **Data Services for AI** for a future capability. Its status is **Planned**.

### Governance

- **Projects and permissions** manage member roles, permitted actions, and the resources those permissions cover.
- **Resource management** tracks ownership, authorization, and status for compute and storage resources.
- **Lineage and dependencies** track the sources, transformations, and downstream consumers of result data.
- **Alerts and notifications** help detect missing data, errors, volume fluctuations, and delays.
- **Logs, versions, and operation history** support troubleshooting, change tracking, and configuration recovery.

### How the core objects relate

A business owns the data, and a project provides a workspace for development and collaboration. A data source ingests raw data and produces datasets through cleaning and loading. A Dataflow consumes one or more datasets and produces new result data. Storage determines how the output can be queried and consumed. Lineage records upstream and downstream relationships.
