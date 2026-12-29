## What Is BKBase?

BlueKing Base Computing Platform (BKBase) is designed for business operations, deployment management, data development, and analytics. It ingests data from business systems, logs, databases, message queues, and APIs. In one workspace, you can clean, structure, transform, store, and query data for analytics, monitoring, visualization, and other applications.

### What problems does BKBase solve?

Business data is often scattered across systems with different formats, update frequencies, and access patterns. Common issues include:

- Unstructured logs are difficult to search by field.
- Teams calculate the same metric in different ways.
- Processing scripts are scattered, with no central view of runtime status or version history.
- Users are unsure where to query data stored across multiple backends.
- Data permissions, project membership, and resource ownership are managed separately.

BKBase brings ingestion, cleaning, development, storage, exploration, and governance together to produce structured data with consistent definitions and continuous updates.

### Who uses BKBase?

| User | Typical work |
| --- | --- |
| Data engineers | Ingest data, define schemas, build Dataflows, and maintain real-time or batch processing tasks |
| Business operations teams | Query business data, save common queries, and analyze campaigns or operational metrics |
| Data analysts | Query result data with BKSQL or PromQL, verify definitions, and analyze data |
| Platform administrators | Manage project members, permissions, and compute and storage resources |

### Core capabilities

1. **Data ingestion.** Connect logs, databases, message queues, REST APIs, and built-in sources through data connections and data sources.

2. **Data cleaning.** Configure cleaning operators with real samples to turn text or semi-structured input into stable fields.

3. **Data development.** Orchestrate real-time, batch, split, merge, metric computation, and storage nodes on the Dataflow canvas.

4. **Custom functions.** Encapsulate reusable business logic in UDFs, UDAFs, or UDTFs and call them in Dataflow.

5. **Data storage.** Select storage for search, analysis, long-term retention, time-series queries, or low-latency access.

6. **Data exploration.** Query result data with BKSQL or PromQL and inspect schemas, query details, results, and history.

7. **Project governance.** Manage collaboration through projects, roles, permissions, data lineage, notifications, and operation history.

### Key screens

The data source details page brings ingestion trends, raw samples, cleaning and loading, notifications, and operation history into one view.

![Data source details and raw samples](../Features/media/Data-source-detail-overview.png)

The cleaning editor uses a data tree, operator canvas, and output data configuration to turn raw logs into structured result data.

![Visual cleaning editor](../Features/media/Data-source-cleaning-overview-v2.png)

In Dataflow, nodes and connections show how data moves through input, computation, and storage and display runtime status.

![Running Dataflow](../Features/media/Task-dataflow-02-running-overview.png)

In **Explore**, select a result table, inspect its schema, write BKSQL or PromQL, and view query results.

![Explore workspace](../Features/media/Explore-walkthrough-01-overview.png)

### Data lifecycle

A typical pipeline looks like this:

> Generate data in a business system → Ingest it through a data source → Sample data and configure cleaning → Define the output schema → Configure loading → Process further in Dataflow → Write to target storage → Query or serve downstream applications

A data connection stores reusable external connection settings. A data source defines what to collect and from where. A dataset makes cleaned or computed result data available to queries and downstream consumers. Dataflows define how that data is transformed over time.

### Typical use cases

- Standardize game server logs and write them to Elasticsearch (ES) for searches by player, game server, event, and time.
- Mask sensitive fields, such as phone and identity document numbers, before sharing data with analysts.
- Calculate operational metrics such as login volume, failure rate, and concurrent users in real time.
- Write the same result data to Doris, HDFS, or ES for analytics, archiving, and search.
- Use project roles and operation permissions to control who can view, develop, and maintain data.

To build your first end-to-end pipeline, start with [Ingest game logs](../Quick-Starts/1.Access-game-log.md).
