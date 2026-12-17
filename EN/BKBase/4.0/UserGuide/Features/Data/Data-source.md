## Data Sources

Use **Data Sources** to manage ingestion configurations for a project. Ingest data from built-in systems, logs, databases, message queues, or REST APIs. In the source details, configure cleaning, define result tables, and set up loading.

In the top navigation bar, select **Data**, then select **Data Sources** in the sidebar.

![Data source list](../media/Data-source-list.png)

### View data sources

The left pane shows counts and filters by source type. The list shows the name, ID, type, status, latest ingestion time, creation and modification details, and actions to enable, disable, or edit a source.

If data stops updating, check the source status, whether the latest ingestion time advances, the connection and allowlist or ingestion endpoints, cleaning inputs and outputs and discarded records, and loading status and latency.

### Create a data source

Open the creation form, choose a source type, and follow the wizard to configure the source, test connectivity, and create it.

![Data source type selector](../media/Data-source-type-selection.png)

Available types include:

- **Built-in:** Log collection and custom ingestion.
- **Database:** MySQL and MongoDB. MySQL supports scheduled polling and change data capture (CDC).
- **Message queue:** Kafka.
- **REST API:** Scheduled polling or incoming pushes.

For a typical source, ingest data, select a sample, configure cleaning, define the output, and load it to storage to create a dataset. For CDC, the wizard typically synchronizes the schema and configures storage during ingestion. Follow the wizard to determine whether a separate cleaning task is needed.

Before connecting to an external system, prepare network allowlists, least-privilege accounts, access scopes, and collection schedules. Keep passwords, tokens, authentication headers, and internal addresses in approved configuration forms.

### View data source details

Select a source name. The header shows the name, status, ID, description, DataID, time zone, creation and modification details, ingestion type, and character encoding. Available actions include edit, enable or disable, and delete. Check dependent tasks and downstream usage before deleting a source.

The details page has seven tabs.

#### Overview

![Data source overview](../media/Data-source-detail-overview.png)

**Overview** shows ingestion trends and collected records. Trends show per-minute volume over the last hour and daily volume over the last seven days. The raw data table shows records, ingestion times, and actions to copy or open the full record. Verify permissions and mask sensitive information before viewing, copying, or sharing samples as required.

#### Ingestion settings

![Data source ingestion settings](../media/Data-source-detail-report-config.png)

**Ingestion Settings** provides instructions for the source type. The custom ingestion example explains the `report` command, data ID, target, event name, event content, and agent endpoint. Replace the example values and keep credentials, headers, and internal addresses out of unsecured channels.

#### Ingestion endpoint status

![Ingestion endpoint status](../media/Data-source-detail-access-status.png)

**Ingestion Endpoint Status** shows active collector instances and their status. Custom ingestion receives data passively, so endpoint status may be unavailable. Check recent records in **Overview** and task inputs under **Cleaning and Loading**.

#### Cleaning and Loading tab

![Cleaning and Loading tab](../media/Data-source-detail-clean-store.png)

Create cleaning tasks, search cleaning or loading tasks, check status, and expand related loading tasks. A new source may have an empty list. Configured tasks show status, related loading task counts, error counts, the latest cleaning time, and actions.

#### Notification settings

![Notification settings](../media/Data-source-detail-notification-config.png)

Configure alerts, scenarios, trigger conditions, delivery channels, recipients or groups, and suppression rules. Scenarios include missing data, invalid data, volume fluctuations, and delays. Channels include WeCom, email, SMS, phone calls, and WeCom group chats. Set how often the condition must occur within the evaluation window and how long to wait between notifications while the alert remains active. Select **Save** to apply changes.

#### Notification history

![Notification and alert event history](../media/Data-source-alert-event-histories.png)

Filter by event type, status, time, or keyword. The list shows notification time, event type, details, recipients, and recovery status. Use it to verify when an alert fired, who received it, and whether it cleared.

#### Operation history

![Data source operation history](../media/Data-source-detail-operation-history.png)

Filter by date and actor, or show only your actions. The history records actions such as enabling, disabling, and updating. Use **View Diff** for configuration changes.

### Cleaning and loading

**Cleaning and Loading** converts raw records to a stable result table and writes it to one or more storage destinations.

![Cleaning and loading task overview](../media/Data-source-cleaning-overview.png)

Cleaning tasks are the primary rows. Expand one to view related loading tasks. Cleaning tasks show the result table ID, status, related loading task count, error count, latest cleaning time, and creation and modification information. Loading tasks show storage type, status, retention period, and cluster.

A cleaning result can be loaded to several destinations. MySQL suits relational queries, HDFS suits long-term storage or batch processing, and Doris suits analytics. Evaluate retention, capacity, query patterns, and cost for each destination.

#### Configure cleaning rules

Select **Edit** on a cleaning task to open the visual editor.

- **Raw sample** selects a recent ingested record for debugging.
- **Data tree** shows node output to help locate object fields and array positions.
- **Operator canvas** connects nodes into a cleaning pipeline.
- **Output Data Configuration** defines the result table and final schema.
- **Global Debug results** show inputs, outputs, and errors by node.
- **Editor tools** import, export, search, zoom, debug, publish, and exit.

Debug samples with phone numbers, identity document numbers, or internal IP addresses only in approved environments. Avoid copying, downloading, or sharing raw values.

##### How operators work

The selector shows operators compatible with the node's data type. BKBase V4 has no assignment operator. Map result table field names, types, and sources in **Output Data Configuration**.

##### Cleaning operator reference

Select **+** next to a raw log or node to open the operator selector and search by name. The raw log exposes 12 operators. Downstream string or structured nodes expose additional processing operators. Across the available input contexts, the 17 operators fall into three categories.

![Operator help](../media/Data-source-cleaning-help.png)

| Category | Operator | Behavior | Output |
| --- | --- | --- | --- |
| Parsing | JSON Deserialization | Parse a JSON string as a dictionary. Invalid input raises an error. | `dict` |
| Parsing | CSV Deserialization | Parse CSV, for example `a,b,c`, into a list | `list` |
| Parsing | URL Deserialization | Parse URL parameters | `dict` |
| Parsing | Base64 Decode | Decode Base64-encoded content | `str` |
| Parsing | PProf Deserialization | Parse PProf profiling data | `dict` |
| Processing | Split | Split a string by a delimiter | `list` |
| Processing | Regex Extraction | Extract fields with a regular expression, including named fields in logs | `dict` |
| Processing | Key-Value Extraction | Extract key-value pairs | `dict` |
| Processing | Convert Time Format | Convert a time string to the target format using the specified formats and time zone | `str` |
| Processing | Replace | Replace text in a string | `str` |
| Processing | Iterate | Iterate over array or list elements | `list` |
| Processing | Delete Element | Delete specified fields | `dict` |
| Processing | Zip | Combine two lists | `list` |
| Processing | Split Object | Split an object into fields | `list` |
| Processing | Insert Element | Insert a field | `dict` |
| Processing | Conditional Branch | Select a cleaning branch based on matching conditions for a field | Depends on the branch |
| Other | Custom Operator | Implement business-specific cleaning with the operator framework | Depends on the implementation |

Check the operator tooltip for behavior and output. Some tooltips give only a generic description. Select an operator to add it to the canvas, then configure it in the form on the right.

> Availability depends on node type and context. The raw log can offer JSON, CSV, URL, Base64, and PProf parsers. Downstream menus can instead offer operators such as Iterate, Delete Element, Zip, Split Object, and Insert Element.

##### Example rule chain

To parse JSON with an event object and delimited text:

1. Parse the raw log using **JSON Deserialization**.
2. Use **Split Object** to select fields from the dictionary. This operator appears in compatible structured contexts.
3. In one branch, select `type` and `version` from `agent`. In the other, select array index `0`, then `event` and `event_name`. Select `content` from `event`.
4. Use **Split** with source `partition_out_33.content`, delimiter `|`, and maximum split count `10`. The output array is `split_result`.
5. Map indexes `0` through `5` to six result fields. Map the event name, original timestamp, version, and source address separately.

Node cards show configured rules. **Split Object** shows branches such as `Group 1`, `Group 2`, and `Else`. **Split** shows its source, delimiter, and split limit. You can edit, run, or delete a node. Check connections and field mappings before deleting.

##### Output data configuration

Select **Output Data Configuration** at the bottom of the canvas. The form includes:

- **Result table source:** The example uses **New RT**.
- **Basic information:** Result table name and alias.
- **Data sensitivity:** Confidential, private, or public.
- **Cleaning error handling:** Discard or custom handling.
- **Schema:** Field order, name, alias, type, description, source, sample, time field, and actions.

The example marks `event_dt` as the time field. Sources can be dictionary paths or array-index paths. Each field also shows its error handling policy.

##### Walkthrough: Clean custom data from JOB

This example uses the source named “每5分钟都有来自JOB的自定义数据” (custom data from JOB every five minutes).

| Setting | Example value |
| --- | --- |
| Cleaning task name | `JOB自定义数据完整清洗演练` (JOB custom data cleaning walkthrough) |
| Result table | `1_data_from_job_clean_walkthrough_20260901` |
| Result table alias | `JOB自定义数据完整清洗演练` |
| Data sensitivity | Private |
| Cleaning error handling | Discard |
| Consumption option | Consume in order (recommended in the UI) |
| Loading tasks | None configured. Add one after starting cleaning if needed. |

Map final field names, types, and source paths in **Output Data Configuration**.

###### 1. Select operators

Select **+** next to the raw log or node. Choose **JSON Deserialization** for a raw JSON string.

![Select JSON Deserialization](../media/Data-source-cleaning-walkthrough-01-operator-selection.png)

After the node appears, configure its input and rules in the right-hand form. On a structured node, select **Split Object** and configure matching `Group` outputs and the fallback `Else` output.

![Split Object form](../media/Data-source-cleaning-walkthrough-02-operator-form.png)

Enter fields or indexes. The node card displays the rules and output node names, so you can continue from the appropriate branch.

![Completed Split Object settings](../media/Data-source-cleaning-walkthrough-03-operator-parameters.png)

###### 2. Configure the operator chain

Four **Split Object** nodes process `agent`, `data[0]`, the event object, and `event.content`. Finally, **Split** processes the content string.

| Step | Operator | Input | Key settings | Main output | What it contains |
| --- | --- | --- | --- | --- | --- |
| 1 | JSON Deserialization | Raw log | Default JSON parsing | `json_de_4` | Dictionary with `agent`, `data`, `timestamp`, and other fields |
| 2 | Split Object | `json_de_4/agent` | Group 1 selects `type`. Group 2 selects `version`. | `partition_out_8`, `partition_out_10`, fallback `partition_out_9` | Agent type and version |
| 3 | Split Object | `json_de_4/data` | Select index `0` | `partition_out_17`, fallback `partition_out_18` | First event object in `data` |
| 4 | Split Object | `partition_out_17/0` | Group selects `event` and `event_name` | `partition_out_24`, `event_title`, fallback `partition_out_25` | Event and event title, with `target` and other fields in the fallback |
| 5 | Split Object | `partition_out_24/event` | Group selects `content` | `partition_out_33`, fallback `partition_out_34` | Event content string |
| 6 | Split | `partition_out_33/content` | Delimiter `\|`, maximum split count `10` | `split_result` | Six segments at indexes `0`–`5` |

The **Split** form requires the source, delimiter, maximum split count, and output node name.

![Split operator form](../media/Data-source-cleaning-walkthrough-04-split-form.png)

Enter `|` and a maximum split count of `10`. The node card displays the settings.

![Split operator settings](../media/Data-source-cleaning-walkthrough-05-split-parameters.png)

Run the node to see indexes `0`–`5` in the output. The `Else` branch is empty because the sample matched a group.

![Output after running cleaning operators](../media/Data-source-cleaning-walkthrough-06-operator-output.png)

###### 3. Configure output and time fields

In **Output Data Configuration**, map parser and split output to result fields. For `event_dt`, select `json_de_4/timestamp`, mark it as the time field, choose Unix timestamp (seconds), and set the time zone to UTC+8.

![Time field configuration](../media/Data-source-cleaning-walkthrough-07-time-field.png)

BKBase also shows built-in fields such as `dtEventTime`, `localTime`, `dtEventTimeStamp`, and `timestamp` in debug results.

| Field | Type | Source | Alias or purpose |
| --- | --- | --- | --- |
| `name` | string | `split_result/0` | Name |
| `gender` | string | `split_result/1` | Gender |
| `age` | string | `split_result/2` | Age |
| `height` | string | `split_result/3` | Height (cm) |
| `weight` | string | `split_result/4` | Weight (kg) |
| `length` | string | `split_result/5` | Sixth value (cm) |
| `event_title` | string | `partition_out_17/0/event_name` | Event title |
| `ip` | string | `partition_out_25/target` | Target address |
| `event_dt` | long | `json_de_4/timestamp` | Event time, marked as the time field |
| `version` | string | `partition_out_10/version` | Version |

![Output data configuration](../media/Data-source-cleaning-walkthrough-08-output-config.png)

###### 4. Debug the full pipeline

Select **Global Debug**. This run displays a success message and an elapsed time of `00:00`. The output contains 10 business fields plus the built-in time fields.

![Successful end-to-end debug output](../media/Data-source-cleaning-walkthrough-09-debug-result.png)

- Verify that the full run succeeds.
- Check that indexes `0`–`5` have values and map to the six intended fields.
- Verify the paths for `event_title`, `ip`, `event_dt`, and `version`.
- Check that the built-in time fields are populated and the seconds-based `event_dt` uses UTC+8.
- Check that matched groups produce output and `Else` is empty for this sample.

###### 5. Publish and run

Review the rules, result table, and impact. Select **Publish and Run**, retain **Consume in Order** in the cleaning range dialog, and confirm. The details page reports a successful start. The new task moves from **Enabling** to **Running**. Its row shows table `1_data_from_job_clean_walkthrough_20260901`, zero related loading tasks, and zero errors. Existing tasks continue running.

![Cleaning task after publishing and starting](../media/Data-source-cleaning-walkthrough-10-publish-result.png)

A running task consumes records and produces result data. Add a loading task with a storage type, resource, and retention policy to persist results to HDFS, Doris, or MySQL.

##### Debug, publish, and exit

The editor toolbar provides import, export, global debugging, **Publish and Run**, **Publish**, and exit. The canvas supports node search, automatic layout, fit, and zoom. Publish actions are disabled until you make a change.

**Publish and Run** saves the rules and starts the task. Follow the UI prompt for when **Publish** takes effect. Before publishing, run global debugging and review the schema, consumption range, and downstream impact.

#### Monitor cleaning

Select **Monitor Data** for input, output, and discarded record trends over a selected time range.

![Cleaning task metrics](../media/Data-source-cleaning-observe.png)

- **Input without output:** Check parsing paths, filters, field types, and the time field.
- **Sudden output drop:** Check for new input formats, operator mismatches, and rules that discard entire records.
- **Rising discard counts:** Use debug results to identify the node and field before restarting.
- **No input:** Check ingestion settings and endpoint status.

#### Add a loading task

Select **Add Loading Task** on a cleaning task. Choose a storage type and available cluster, then configure retention and storage-specific fields.

![New loading task](../media/Data-source-storage-new.png)

The form includes business fields and platform time fields, such as `dtEventTime`, `dtEventTimeStamp`, `localTime`, and `thedate`. Options vary by storage type.

For MySQL, specify retention and check whether each field is indexed or used for deduplication.

![Edit MySQL loading settings](../media/Data-source-storage-edit-mysql.png)

Index frequently filtered, joined, or sorted fields. Select stable deduplication fields that match update or overwrite behavior. Match retention to business traceability, compliance, and capacity. Review compatibility and downstream queries before editing an existing task.

#### Monitor loading

Select **Monitor** on a loading task to see load volume, P95 loading latency, and P95 event-time lag.

![Loading task metrics](../media/Data-source-storage-observe.png)

- **Load volume:** Verify that writes continue and roughly match cleaning output.
- **Loading latency:** Time from platform processing to persistence.
- **Event-time lag:** Difference between business event time and current processing time.

If cleaning output is healthy but load volume drops, check task status, capacity, field compatibility, and write errors. High event-time lag with normal loading latency may indicate late arrival or bad event timestamps.

#### Manage task status and changes

Cleaning and loading tasks offer start, stop, edit, and more actions. Changes can interrupt processing or alter the schema or storage behavior. Assess dependencies, impact, and rollback options first.

> **Before deleting:** Review related tasks, result tables, and consumers. Verify the target and impact in the final confirmation dialog.
