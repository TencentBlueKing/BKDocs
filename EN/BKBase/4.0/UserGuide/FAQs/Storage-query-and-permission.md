## Storage, Query, and Permission FAQ

Troubleshoot loading, querying, and access after result data is generated, as well as project role and permission settings.

![Dataset lookup](../Features/media/Common-dataset-not-found.png)

### Why can't I query data after cleaning?

Cleaned result data must also be written by a running loading task. Verify that storage has been added, the task has started, the resource is online and available to the project, the latest write and latency metrics are healthy, the correct table is selected, the query range includes the data, and you have query permission.

### How do I identify the storage used by a result table?

- In the data source details, open **Cleaning and Loading** and expand the cleaning task.
- In dataset details, check storage and related tasks.
- On the Dataflow canvas, check storage nodes connected to the output.
- In **Explore**, select the table and inspect the available schema and storage.

Verify storage using one of these views.

![Cleaning task and related storage](../Features/media/Data-source-cleaning-overview.png)

### How do I choose between ES, Doris, and HDFS?

- **ES** for log search, multi-condition filtering, and full-text search.
- **Doris** for multidimensional analysis, row-level queries, and high-concurrency OLAP.
- **HDFS** for long-term retention, batch processing, and historical recomputation.

Consider data volume, update patterns, retention, query latency, and downstream usage. Configure more than one store if the same result data must serve different access patterns.

### Why is a storage resource unavailable in the form?

The resource may be unauthorized for your project, offline, incompatible with the node, unavailable to your account, or incompatible with the result schema. Check resource status and project authorization in **Resource Management**, then return to the task. Resolve the existing access or status issue before creating another resource.

![Cross-project resource authorization](../Features/media/Resource-authorization.jpg)

### Why is the latest write time unchanged even though loading is running?

Check whether upstream cleaning or Dataflow produces new records, then inspect loading latency and errors. If the upstream is healthy, check resource status, field compatibility, keys or indexes, and storage capacity. Assess impact on existing data and downstream queries before changing fields, the storage model, or retention.

### Why does my BKSQL query return no records?

Check the result table name, schema, queryable storage, time and business filters, selected storage, and query permission. Review query hints for missing `LIMIT`, `SELECT *`, or missing filters. Start with explicit fields and a small `LIMIT`, then add filters, aggregates, and functions as needed.

![Result table schema](../Features/media/Explore-walkthrough-02-table-schema.png)

![BKSQL query hints](../Features/media/Explore-walkthrough-05-query-tips.png)

### Why can I view a dataset but can't query its records?

Metadata and data access require different permissions. You may see the table, fields, and lineage without being able to read its rows. Verify query permission and confirm that the object scope includes the table. Follow existing access controls when copying data.

![Project roles and members](../Features/media/Project-permission-01-role-overview.png)

### Why can I view a Flow but can't edit or start it?

Viewing, editing, and running are separate permissions. In **Permission Management**, verify your role, its validity period, operation permissions, and object scope. Assess impact before starting, stopping, or restarting a task.

![Object scope for Flow permissions](../Features/media/Permissions-flow-dev-demo.png)

### How do project administrators and observers differ?

Adding a member to either field grants the corresponding role's permissions. Project administrators maintain and manage the project. Project observers primarily view, monitor, and collaborate. For details, see the role definition in **Permission Management**. Use more granular object scopes where appropriate.

### Why can't a newly added member perform an action?

Check that the person has the right role, the grant was saved and is active, it has not expired, the role includes the action, the scope includes the project, data, or task, and the page is using the correct project. Reopen the target project and verify before expanding the grant.

### How do I troubleshoot slow queries?

- Select only required fields and avoid `SELECT *`.
- Add time and business filters.
- Set a reasonable `LIMIT`.
- Verify that the storage suits the workload.
- Avoid returning large sets of raw records.
- Check whether common filter fields are configured for the storage engine.
- Use Dataflow to materialize repeatedly used aggregates as a stable result table.

Use ad hoc queries for verification and a data processing task for results that need to be reused continuously.

![BKSQL query results](../Features/media/Explore-walkthrough-03-bksql-result.png)

### What happens if I change retention?

Shorter retention can expire historical records sooner. Longer retention increases capacity needs and cost. Review compliance, query ranges, historical recalculation needs, and capacity. Each store applies its own expiry policy.

### What should I check before deleting a source, Flow, function, or resource?

Deletion may interrupt ingestion, computation, loading, or downstream use. Check runtime status and ownership, cleaning and loading tasks, Dataflows, downstream lineage, function dependencies, authorized projects, hosted tasks, backup and recovery, and the approval and change window. Review the impact in the final confirmation dialog.

![Remove action in the resource menu](../Features/media/Resource-remove-menu.jpg)

See [Data Query](../Features/Explore/Data-query.md), [Resource Management](../Features/Resource/Resource-management.md), and [Permission Management](../Features/Project/Permission-management.md).
