## Glossary

This glossary defines common terms used throughout the BKBase documentation. See the relevant feature guide for fields and procedures.

| Term | Definition |
| --- | --- |
| Business | The primary scope for data ownership. Data sources and result data generally belong to a business. |
| Project | A workspace for data development, team collaboration, and permission management. Dataflows and custom functions are managed in a project. |
| Project administrator | A role responsible for project information and membership. Adding a person to **Project administrators** grants that role's permissions. |
| Project observer | A role primarily for viewing, monitoring, and collaboration. Adding a person to **Project observers** grants that role's permissions. |
| Data connection | Reusable external connection settings, including connection type, endpoint, and authentication. |
| Data source | A specific ingestion configuration that defines the source type, collection scope, reporting method, status, and notifications. |
| Raw data | Ingested data that has yet to be structured. |
| Sample data | Recent records from a data source that you can use to design and debug cleaning rules. |
| Cleaning task | A continuously running task that converts raw input into structured result data. |
| Cleaning operator | A node that parses, extracts, transforms, filters, or restructures data. Available operators depend on the current node's data type. |
| Output data configuration | Where you define the result table, field sources, names, types, descriptions, and time field. This is where BKBase V4 maps output fields. |
| Schema | The structure of the data, including field names, types, descriptions, dimension properties, and time settings. |
| Dataset | Result data that is cleaned or computed, configured for storage, and available for queries or downstream tasks. |
| Result table | The table-level identifier of a dataset, typically made up of a business identifier and an English table name. |
| Dataflow | A data processing task defined visually with nodes and connections. Also called a Flow. |
| Data source node | A Dataflow input node that selects an existing real-time event table, batch event table, or dimension table. |
| Processing node | A Dataflow node that performs real-time, batch, or metric computation, splits or merges streams, or applies custom logic. |
| Storage node | A node that writes upstream result data to a specified storage destination. |
| Real-time computation | Continuously processes incoming data. Suitable for real-time transformations, filters, joins, and windowed aggregation. |
| Batch computation | Processes a specified range of data on a schedule. Suitable for batch transformations and periodic output. |
| Window | A time-based processing rule for real-time or batch statistics. Options include no window and tumbling, sliding, cumulative, or session windows. |
| Data time | A field representing event time or processing time. Available fields depend on the result table schema. |
| BKSQL | The SQL dialect used in BKBase for data development and exploration. See editor validation for supported syntax and functions. |
| PromQL | A query language for time-series metrics. Use it to query and compute metrics when the storage requirements are met. |
| UDF | A user-defined scalar function that returns one value per input row. |
| UDAF | A user-defined aggregate function that combines multiple input rows into one result. |
| UDTF | A user-defined table function that can expand one input row into multiple output rows. |
| Loading task | A task that continuously writes cleaned or computed data to target storage. |
| Storage resource | A destination for result data, such as Elasticsearch (ES), Doris, HDFS, MySQL, or VictoriaMetrics. |
| Compute resource | A resource that runs real-time, batch, or other computation tasks. |
| Retention period | How long data remains in target storage. Expired data is handled according to the storage policy. |
| Data lineage | The record of where data came from, how it was transformed, and which downstream consumers use it. |
| Operation permission | A permission that specifies what a member can do with projects, data, tasks, functions, or resources. |
| Object scope | The specific objects on which a member can exercise an assigned operation permission. |
