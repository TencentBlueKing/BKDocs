# Multiline Log Collection

## I. Multiline Log Scenarios

In day-to-day troubleshooting, many logs are not emitted on a single line—instead, **multiple consecutive lines together form one complete log record**. Common examples include:

**Scenario 1: Multi-line pretty-printed JSON logs**

```json
{
  "timestamp": "2026-12-14T10:12:03Z",
  "level": "ERROR",
  "service": "order-api",
  "trace_id": "4bf92f3577b34da6a3ce929d0e0e4736",
  "message": "failed to commit transaction"
}
```

**Scenario 2: Java / Python exception stack trace logs**

```text
2026-12-14 10:15:22.104 ERROR [http-nio-8080-exec-12] c.e.order.OrderService - Create order failed
java.lang.NullPointerException: Cannot invoke "User.getId()" because "user" is null
    at com.example.order.OrderService.createOrder(OrderService.java:84)
    at com.example.order.OrderController.submit(OrderController.java:42)
    at java.base/jdk.internal.reflect.NativeMethodAccessorImpl.invoke0(Native Method)
```

If collected using the default "Line Log" mode, stack traces like these are split into fragmented entries, making it impossible to see the full stack trace when searching for an exception keyword. Using **Multiline Log Collection**, you can define a **Leading-Line Regex** to automatically merge consecutive lines into a single complete log record before indexing.

## II. Configuring Multiline Log Collection

1. Navigate to **Manage → Ingestion → Log Collection**, click **+ Collection Item**, select **Host Log** (or Container Collection) in Step 1, and click **Next**.
2. In Step 2 (**Collection Configuration → Source Log Info**), switch **Log Type** to **Multiline Log**.
3. Configure the following core Multiline Log parameters:

    - **Leading-Line Regex**: Identifies the starting line of a new log record. Whenever the collector matches this regex, it starts a new record, and subsequent consecutive lines that do not match are merged into the current record.
    
        - Starting with a timestamp (e.g., `2026-12-14 10:15:22 ...`): `^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}`
        - Starting with a bracketed timestamp (e.g., `[2026-12-14 ...]`): `^\[\d{4}-\d{2}-\d{2}`
        - Starting with an opening brace for multi-line JSON: `^\{`
        
    - **Debug**: Click **Debug** to the right of Leading-Line Regex and paste a real log sample to validate splitting boundaries online before deploying.
    - **Max Lines Matched**: The maximum number of lines allowed to merge into a single Multiline Log record (default: `50` lines). Once exceeded, the record is automatically split to prevent abnormally large stack traces from exhausting memory.
    - **Max Wait Time (seconds)**: Timeout for waiting for subsequent lines to be merged (recommended: `1s`–`2s`; setting this too high causes reporting delays or backlogs).
    
4. Complete the remaining **Collection Target**, **Log Path**, **Character Encoding**, and **Data Pipeline** settings (see [Line Log Collection](simple_log_collection.md) for details), then click **Next** to deploy the configuration.

![BKLog New Collection Item Wizard (English)](media/en_10_manage_collection_wizard.png)

## III. Storage Cluster Configuration

After configuration delivery and optional [Field Extraction](../log-analysis/log_simple_format.md), select the target cluster for your Multiline Log in Step 4 (**Storage**):

- For evaluation or small-to-medium log volumes, use the **Shared Cluster**.
- For core production services or high daily log volumes, select a **Dedicated ES Cluster** to guarantee write stability and dedicated storage quota (see Dedicated ES Integration and How to Switch to a Dedicated ES Cluster).

![BKLog ES Cluster Management (English)](media/en_22_manage_es_cluster.png)

## IV. Exploring Multiline Logs

After submitting, click **Explore** on the Collection Item row to open the [Explore](../data-visualization/query_log.md) page. Each multi-line log now appears as a single complete record—combined with keyword highlighting, line wrapping (`Wrap`), and Contextual Search, you can pinpoint full exception stack traces immediately.

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)
