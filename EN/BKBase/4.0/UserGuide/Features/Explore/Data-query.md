## Data Query

Use **Explore** to query result tables in the current project. Select a table and storage type, run BKSQL or PromQL, and inspect query hints, execution details, and results. Save common queries and reopen them from the query list or history.

Select **Explore** in the top navigation bar to open **Data Query**.

![Explore workspace layout](../media/Explore-walkthrough-01-overview.png)

- **Query tabs** keep multiple saved or untitled queries open.
- **Editor** runs, saves, or duplicates BKSQL and PromQL queries.
- **Feedback panel** contains **Query Hints**, **Query Details**, and **Query Results**.
- **Result Tables** lists tables by business and lets you inspect fields and choose storage.
- **Toolbar** provides functions, the query list, query history, formatting, word wrap, help, and full-screen mode.

The BKSQL example uses Doris storage for `1_data_from_job_by_nek`. The PromQL example shows what happens when a selected table lacks VictoriaMetrics (VM) storage. Running queries leaves source data unchanged.

### Select a result table

In **Result Tables** on the right:

1. Select a business.
2. Search for the result table ID.
3. Expand the row to see its alias, last modified time, storage types, and fields.
4. Select the icon for the storage you want to query.
5. Select the run icon next to the table to generate default SQL for that schema and storage.

![Result table fields and storage options](../media/Explore-walkthrough-02-table-schema.png)

The example table has Doris, HDFS, and MySQL storage. Its business fields include `name`, `gender`, `age`, `height`, `weight`, `length`, `event_title`, `event_dt`, `version`, and `ip`, along with storage-specific time fields.

> Storage can affect queryable fields, performance, and execution details. Select storage and inspect its schema before writing SQL.

### Query with BKSQL

Use BKSQL for structured storage such as HDFS, MySQL, and Doris. For Doris, the generated SQL includes actual fields, a filter on the current `thedate`, and `limit 10`.

```sql
select
  `thedate`,
  `dtEventTime`,
  `dtEventTimeStamp`,
  `localTime`,
  `name`,
  `gender`,
  `age`,
  `height`,
  `weight`,
  `length`,
  `event_title`,
  `event_dt`,
  `version`,
  `ip`
from 1_data_from_job_by_nek.doris
where thedate = 20260902
limit 10
```

Select **Run** to see returned records, elapsed time, and result expiry. A sample execution returned 10 records in 232 ms.

#### Run an aggregate query

Count records by gender:

```sql
select
  gender,
  count(1) as sample_count
from 1_data_from_job_by_nek.doris
where thedate = 20260902
group by gender
limit 10
```

![BKSQL aggregate query results](../media/Explore-walkthrough-07-aggregate-result.png)

A sample execution returned two groups in 187 ms. The result pane shows query time, expiry, record count, and a download action. Line, bar, pie, and scatter views are also available where the returned types are suitable.

> Adjust `thedate` to match the target data and retain the appropriate filters and limit.

### Review query hints

**Query Hints** checks SQL before execution. For example, this query triggers a broad-scan warning:

```sql
select * from 1_data_from_job_by_nek.doris
```

![BKSQL query hints](../media/Explore-walkthrough-05-query-tips.png)

| Severity | Hint | What to do |
| --- | --- | --- |
| Error | Missing LIMIT | Set a reasonable row limit |
| Warning | The wildcard retrieves all fields, reducing query and transfer efficiency | Select only the fields you need |
| Warning | No filter, such as `WHERE thedate='20230214'` | Add a date or business filter to narrow the scan |

Explicit fields, a date filter, and a limit clear these hints.

### Inspect query details

**Query Details** shows each execution stage and its duration.

![BKSQL query details](../media/Explore-walkthrough-04-query-detail.png)

| Stage | Example duration |
| --- | --- |
| Submit query | 16 ms |
| Connect to storage | 6 ms |
| Execute query | 165 ms |
| Total | 187 ms |

Doris shows stage timings and does not expose a detailed query process in this view. Details vary by storage type.

If a query fails, start with the displayed error and check table existence and permissions, storage configuration and status, field names against the selected storage schema, and the SQL syntax, functions, date range, and data types.

### View query results

After a query succeeds, **Query Results** shows the query time, expiry and retention deadline, elapsed time and record count, table and chart views, and the download action.

![Query results and schema pane](../media/Explore-walkthrough-03-bksql-result.png)

Saved definitions can remain after their results expire. Rerun a query when its stored results are no longer available.

Select **Download** to save the results locally. Download only required fields and handle the file within the table's sensitivity and permitted usage.

### Use the function browser

Select **Functions** in the toolbar and search by name or description, or browse categories.

![BKSQL function browser](../media/Explore-walkthrough-06-function-panel.png)

Categories include math, control flow, date and time, strings, conversion, aggregation, encryption and decryption, and other functions. Aggregation includes `MIN`, `AVG`, `COUNT`, `SUM`, `MAX`, `PERCENTILE`, `GROUP_CONCAT`, and window functions. Selecting a function inserts its name at the cursor and shows a success message. Place the cursor first, then fill in the arguments.

> Functions vary by version, storage type, and query context. Check editor hints and execution results for availability.

### Save a query

Use **Save** to update the current saved query. Use **Save As** to create a separate query definition. Enter a name of up to 50 characters and optional tags to identify or filter the query.

![Save As form](../media/Explore-walkthrough-08-save-form.png)

After you submit, the button shows **Saved**, and the new query appears in the query list. Search by name or tag to reopen it.

> **Save As** adds a copy suffix by default. Verify the name and tags before submitting and check the resulting entry in the query list.

### View saved queries

Select **Query List** to find saved queries.

![Saved query list](../media/Explore-walkthrough-09-query-list.png)

| Field | Description |
| --- | --- |
| Query name | Select to open the query in a tab |
| Tags | Tags assigned when saving |
| Last modified by | User who last updated the query |
| Last modified at | Most recent save time |

Search by name, tag, or user who last modified the query. The row menu contains additional actions. Deleting a saved query removes its definition and leaves the result table intact.

### View query history

Select **Query History** to see queries run in the project.

![Query history](../media/Explore-walkthrough-10-query-history.png)

Filter by query name, result table, or user. The list shows query time, table, user, duration, and record count.

BKSQL runs appear at the top. Sample runs returned 10 detail records in 232 ms and two aggregate records in 187 ms. Select **Load More** at the bottom for older entries.

### Query with PromQL

Use PromQL to query metric result tables configured with VictoriaMetrics (VM) storage.

#### Switch query languages

Switching languages in a populated tab prompts you to either keep or clear the existing content.

- **Open in New Tab** preserves the current query and opens a tab in the other language.
- **Clear and Switch** clears the current tab and switches its language.

#### Configure PromQL

![PromQL query configuration](../media/Explore-walkthrough-11-promql-config.png)

| Setting | Description |
| --- | --- |
| Data table | Select a result table for the current business. Execution checks VM storage. |
| Time range | Defaults to the last 30 minutes. Presets and custom ranges are available. |
| Step | Automatically calculated or set manually |
| PromQL | Enter a metric selector or expression |

#### Set the time range

![PromQL time range picker](../media/Explore-walkthrough-13-promql-time-range.png)

Presets include the last 30 minutes, last hour, last 12 hours, today, yesterday, and last three days. Use the two-month calendar and time picker for custom start and end times.

#### Set the query step

![Custom PromQL step](../media/Explore-walkthrough-14-promql-step.png)

Use automatic calculation or enter a custom step in seconds, minutes, hours, or days. Use a larger step for a longer interval to avoid overly dense results.

#### Validate VM storage

Run the following expression against a result table without VM storage to see the storage validation behavior.

```promql
{__name__=~".+"}
```

![PromQL VM storage validation](../media/Explore-walkthrough-12-promql-validation.png)

In this scenario, **Query Details** reports that the selected result table has no VM loading configuration.

The table picker accepts ordinary result tables, and the query engine checks for VM storage at execution. For a successful query, choose a table configured for VM loading. If necessary, create a metric result table and configure VM storage in **Data** or **Tasks** first.

VM loading generates ongoing writes and consumes resources. Review storage, field mapping, and retention when configuring it.

### Use editor tools

- **Format** indents and breaks lines in the current statement.
- **Word Wrap** controls whether long statements wrap.
- **Help** opens data query help.
- **Full-screen** expands the editor.

Use tabs to work with multiple queries. Closing a tab with unsaved changes prompts you to confirm whether to discard them.

### Handle query data safely

- BKSQL and PromQL queries read data without modifying the source table.
- **Save** and **Save As** retain query definitions without copying or materializing result data.
- A download creates a local file. Limit fields and sharing according to sensitivity.
- Select only required fields, filter by date, and set a limit to avoid unnecessary query load.
- Deleting a saved query removes the definition and leaves the table and its data intact.

> **Before deleting:** Verify the saved query name and who uses it.
