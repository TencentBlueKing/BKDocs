# Scenario-based Search (Container & Host)

When a container issue occurs, you typically start with the cluster, Pod, and incident timestamp. Open **Scenario-based Search** and begin investigating right away with those clues. The platform automatically matches all ingested log sources in the current business that fit the scenario and that you have permission to view, allowing a single query to span multiple matching Collection Items. If you already know the exact Index Set, you can also query it directly via **Standard Search** on the same page.

## 1. Select a Scenario and Resources to Run Your First Query

1. Navigate to **BKLog → Explore → Scenario-based Search**, verify the business in the top-left corner, and select **Container**.
2. Select the affected cluster under **BCS Cluster**. If you know the target, also fill in **Namespace** and **Pod Name**. After typing a text filter, press **Enter**—the value is only applied once it turns into a tag. If the troubleshooting scope is still broad, start with the cluster and a short time window, then narrow down after inspecting initial results.
3. Choose a time range in the top-right corner, such as **Last 15 minutes**. When investigating a past incident, use **Date Picker** to align with the exact start and end times of the anomaly.
4. Click **Search**. Results appear in the **Total Trend** and **Raw log** areas below. If the page displays *"Current logs are not filtered"* or the Search button is disabled when first entering a scenario, add resource conditions in the scenario filter bar first.

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

*Figure 1: Select the Container scenario and target resources, then execute the query.*

| Known Incident Clues | Recommended Filter Fields |
| --- | --- |
| Cluster, application, or instance | BCS Cluster, Namespace, Workload Type & Name, Pod Name |
| A specific container inside a Pod | Container Name. To restrict the output source, also select Log Stream Type |
| Node or specific log file | Node IP, Log Path. Keep parent conditions that uniquely locate the resource |

For host issues, enter via the **Host** scenario. If you know the target machine, enter the **IP Address** or **Host ID**, and optionally add **Cloud Area**, **Log Path**, and time range. Available scenarios and fields depend on the current business configuration.

![BKLog UI Search Mode - Add Condition (English)](media/en_02_retrieve_ui_mode.png)

*Figure 2: Filter fields in the Host scenario differ from those in the Container scenario.*

## 2. Modify Conditions to Narrow or Expand the Search Scope

### Modify a Resource Condition

- **Change or remove values.** Click the target field, remove old tags, and add new values. Click the **×** on a tag to remove an individual value, or click the clear button on the right side of the input box to clear the field. For example, when narrowing multiple Pods down to one, keep the failing Pod and remove the rest one by one.
- **Change the matching operator.** Click the operator next to the field name. In the screenshot, Pod Name supports **Contains** and **Does Not Contain**. Dropdown fields such as Cluster and Log Stream display operators like **`=`**, depending on each field's menu.
- **Start over.** To rebuild the scope from scratch, click **Clear Query** in the top-right corner of the scenario area, then review both the upper resource filters and the lower query bar to add the conditions needed for the new pass.

After updating conditions, click **Search**, wait for the trend chart and log details to refresh, and evaluate the new results. Always verify conditions after switching scenarios as well.

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

*Figure 3: Click the blue operator to change the matching mode, or click × on a tag to remove the value.*

### Adjust Log Stream and Time Range

- To inspect standard output from container processes, select **Stdout**. To inspect ingested log files inside containers, select **Container File** and add **Log Path** as needed. When switching log streams, double-check whether previous paths or container names still apply.
- If too many results are returned, align the exact anomaly window first, then add Namespace, Pod, or keywords. If results are empty, verify the cluster, log stream, and time range first, then relax Path, Pod, or keywords one at a time. Changing one condition per query makes it much easier to tell which filter narrowed out the logs.

![BKLog UI Search Mode - Add Condition (English)](media/en_02_retrieve_ui_mode.png)

*Figure 4: Choose Stdout or Container File based on how logs are written.*

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

*Figure 5: Use Quick Ranges for fast initial checks and Date Picker to align with a known incident window.*

### Add Keywords or Field Conditions

The resource section scopes which log sources to query. To search within that scope for specific errors, endpoints, or request identifiers, click **Add Condition** in **UI Mode**, select **Full-text Search** or a specific field, enter the value and apply, then click **Search**. If you already have a query expression, switch to **Query Syntax Mode**. If you want assistance building conditions, start from **AI Mode**, review the generated conditions, and then run the query.

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

*Figure 6: Select Full-text Search or a specific field, then enter your search value.*

## 3. Inspect Trends, Verify Logs, and Adjust Display

Start with **Total Trend** to see which time buckets contain the heaviest log volume, then inspect the records for that same period in the details list below. Trend bars reflect log volume within the query scope—always inspect the log entries themselves to confirm the actual anomaly.

- **Switch reading views.** **Raw** is ideal for reading full single log entries, while **Table** is suited for column-by-column comparison. Search for fields in the left sidebar and add the ones you need to **Display Fields**—for instance, placing time, Pod, and log path side by side to verify where a log originated.
- **Locate specific records.** Use **Log Sorting** to adjust chronological order and toggle **Show Line Number** and **Wrap** as needed. Type keywords into **Highlight** and press `Enter` to mark matching text within the results. To change the matched dataset itself, return to the query bar to add conditions and re-run the search.
- **Inspect Context.** Once you locate a key log line, open **Context** on that record to view neighboring entries and correlate events from the same moment. When cross-referencing across multiple log sources, prioritize a Request ID or Trace ID if present to confirm records belong to the same request.

![BKLog Contextual Search (English)](media/en_25_retrieve_contextual.png)

*Figure 7: Use the trend chart to pinpoint time windows, and Table view with Display Fields to verify individual records.*

## 4. Configure Common Filter Fields and Reuse Queries

**Configure the Scenario Filter Bar.** Click the gear icon next to **Clear Query**. Move fields between **Available Fields** and **Selected Fields**, drag selected fields into your preferred order, or set a default operator per field, then click **Confirm**. This customizes the layout of the current scenario's filter bar; if you only want to change filter values for the current search, edit them directly in the filter bar.

![BKLog Common Pinned Filters (English)](media/en_06_retrieve_pinned_filters.png)

*Figure 8: Keep frequently used fields in the filter bar and click Confirm after editing.*

**Reuse History Queries.** Open **History Query** from the top toolbar, select a previous entry to refill, and verify the business, scenario, resources, and time range. Since this replays a saved set of conditions, pay special attention to whether a relative time range still covers the original incident.

**Share the Exact Troubleshooting Scope.** Click **Share** at the top, select the time format and link expiration, and click **Generate & Copy Link**. Use **Static Time** when conducting an incident postmortem to lock in exact start and end timestamps, and **Dynamic Time** for routine inspections—for example, letting anyone who opens the link view the latest 15 minutes at the time they open it.

## Troubleshooting When No Logs Are Returned

| Page State | Next Step |
| --- | --- |
| Displays *"Current logs are not filtered"* | Return to the scenario bar above and select a cluster or fill in host resource conditions first |
| Query completes with empty results | Align the anomaly window, verify the business, resources, and log stream in order, then relax keywords or paths one by one |
| Logs appear in Standard Search for a known Index Set, but Scenario-based Search returns empty | Compare conditions under the same business and time range; check whether the target logs are ingested and matched to the current scenario, and ask the collection maintainer to verify resource labels and access permissions if needed |
