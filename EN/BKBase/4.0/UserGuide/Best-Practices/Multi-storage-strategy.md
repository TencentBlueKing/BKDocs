## Design a Multi-Storage Strategy

The same result data may serve log search, operational analytics, offline archives, metrics monitoring, and low-latency reads. Using a single store for every workload can create trade-offs in performance, data modeling, cost, and retention. BKBase lets you configure multiple destinations for cleaning or Dataflow output.

In the data source details, expand a task under **Cleaning and Loading** to see its loading tasks, storage types, statuses, retention periods, and clusters.

![Loading tasks for cleaned data](../Features/media/Data-source-cleaning-overview.png)

### Start with access requirements

- Do queries use exact filters, full-text search, or multidimensional aggregation?
- Is the data at record level, aggregated, or a dimension table?
- Do existing records need updates?
- How much data do you have, and how fast is it growing?
- What query latency do you need?
- How long must data be retained?
- Do downstream consumers use queries, caches, or messages?

### Compare storage options

| Storage | Suitable workloads | Design considerations |
| --- | --- | --- |
| ES | Log search, multi-condition filtering, full-text search | Indexed fields, text analysis, retention, sensitive fields |
| Doris | Detailed analysis, aggregations, high-concurrency OLAP | Storage model, keys, field types, partitions, data volume |
| HDFS | Long-term retention, batch processing, historical recomputation | Lifecycle, file layout, batch dependencies |
| MySQL | Relational queries, small results, application reads | Primary keys, indexes, update patterns, capacity |
| VictoriaMetrics | Time-series queries and monitoring | Metrics, labels, time fields, cardinality |
| Redis | Low-latency key-value reads and dimension lookups | Keys, expiration, capacity, update strategy |
| Queue | Downstream subscriptions and stream processing | Consumers, backlog, duplicate consumption, ordering |

See the project UI for available resources and settings.

![Storage type selector](../Features/media/Data-source-storage-selection.png)

### Combine log search with long-term archiving

> Standardized logs → ES for recent searches + HDFS for long-term retention

Use this pattern for troubleshooting, audits, and historical recomputation. Keep a shorter search window in ES and retain data longer in HDFS as required. Write the same result data to both and monitor the two loading tasks separately. Retention and deletion in each store are managed independently.

### Combine operational analysis with event lookup

> Cleaned records → Doris for multidimensional analysis + ES for individual log searches

Use Doris to aggregate by game, zone, channel, and version. Use ES to find individual records by player, request, or error. Configure fields and indexes separately for each store.

### Combine metrics monitoring with analytics

> Dataflow metrics → VictoriaMetrics for time-series monitoring + Doris for reporting and analysis

Use VictoriaMetrics to track trends by time and label. Use Doris for periodic reports and multidimensional analytics. Keep label cardinality manageable by avoiding labels such as individual player IDs.

### Combine application reads with analytics

> Standardized dimension data → Redis for online reads + Doris or MySQL for management and analysis

Redis provides low-latency reads. Doris or MySQL keeps manageable, queryable results. Align refresh and expiry policies to avoid serving stale cached values.

The Dataflow storage node shows options for the selected storage type. For example, Doris requires a resource, storage model, key, and field settings.

![Doris storage node](../Features/media/Task-dataflow-06-doris-storage-config.png)

### Tailor fields and permissions to each workload

- Keep troubleshooting fields in searchable logs.
- Keep only business dimensions and measures in operational analytics.
- Cache only the keys and values the application reads.
- Retain raw fields in archives according to compliance requirements.
- Mask, omit, or restrict sensitive fields according to their use.

### Manage each storage lifecycle

For each store, record the data owner, retention period, capacity estimate, consumers, expiry and deletion rules, and recovery plan if the task stops.

Review downstream dependencies before shortening retention, changing keys, or changing the storage model. Use resource details to check ownership, status, connectivity, and authorization. Limit cross-project access to the projects that need it.

![Storage resource details](../Features/media/Resource-storage-detail.jpg)

![Cross-project resource authorization](../Features/media/Resource-authorization.jpg)

### Verify the configuration

1. Each loading task is healthy and its latest write time advances.
2. Differences in record counts across stores for the same period can be explained.
3. Queries use the intended storage.
4. Fields, indexes, keys, and labels support the relevant access pattern.
5. Retention fits capacity and budget.
6. Projects and downstream users have only the access they need.

See [Data Sources: Cleaning and loading](../Features/Data/Data-source.md#cleaning-and-loading), [Resource Management](../Features/Resource/Resource-management.md), and [Datasets](../Features/Data/Data-set.md).
