# Line Log Collection

A **Line Log** is a text log in which **each single line represents one complete log record** (such as Nginx access logs or standard service logs). If your logs contain multi-line stack traces or pretty-printed JSON, see [Multiline Log Collection](fullregex_log_collection.md).

---

## I. Collection Workflow

Onboarding a Line Log in BlueKing Log Platform (BKLog) takes 4 core steps:

1. **Select Index Set Category**: Specify the log source type (Host Log, Windows Events, Container File / Standard Output, or Third-Party Logs).
2. **Configure & Deploy Collection**: Set target hosts/topology, log paths (with wildcards and path blacklists), character encoding, filter rules, and the reporting pipeline. The platform automatically pushes the configuration to target hosts via Node Management (BK-Nodeman).
3. **Field Extraction (Log Parsing)**: Optionally parse unstructured logs into structured fields (supporting JSON, Delimiter, Regular Expression, and Grok patterns) and configure tokenization delimiters.
4. **Storage Configuration**: Select a Shared Cluster or Dedicated ES Cluster (supporting ES / Doris), configure the index name, Retention Period, and Replicas, and save to view logs in **Explore**.

---

## II. Create a Collection Item

### 1. Open the Log Collection Workspace

Log in to BlueKing Log Platform, click **Manage** in the top navigation bar → **Ingestion → Log Collection** in the left menu to enter the collection workspace. Click **+ Collection Item** to start creating a new collection task.

![BKLog Collection Items & Index Sets (English)](media/en_09_manage_collection_list.png)

### 2. Select Index Set Category (Step 1)

On the **Index Set Category** page, ingestion methods are grouped into three source categories:

- **Host Collection**: `Host Log` (file collection on Linux / Windows physical machines and VMs), `Windows Events Log`.
- **Container Collection**: `File Collection`, `Standard Output` (BCS / K8s container logs).
- **Third-Party Logs**: `BKBase Log Ingestion`, `Third-Party ES Log Ingestion`, `Custom Reporting Log`.

For Line Log collection, **Host Log** is selected by default. Click **Next**.

![BKLog New Collection Item Wizard (English)](media/en_10_manage_collection_wizard.png)

---

## III. Configure Collection Settings (Step 2)

### 1. Basic Info & Source Log Info

Fill in the fields on the **Collection Configuration** page as needed:

- **Basic Info**:
  - **Collection Name**: A recognizable Chinese or English display name for the service.
  - **Data Name**: Used to generate the underlying index and BKBase data source; supports only letters, digits, and underscores (5–50 characters), and must be unique within the same business.
  - **Index Sets**: Optionally assign this Collection Item to an existing Index Set for unified cross-item search (see [Index Set Management](index_set_management.md)).
  - **Description**: Additional notes such as log purpose and owner.
- **Source Log Info**:
  - **Log Type**: Select **Line Log**.
  - **Collection Target**: Click **+ Select Target** to specify the hosts or topology nodes to receive the collection task.
  - **Log Path**: Enter the absolute path to the log files. Click `+` to add multiple paths; standard wildcards are supported (see [Wildcard Guide](wildcard.md) for syntax details). Expand **Path Blacklist** to exclude unwanted files using regular expressions (for example, `.*\.gz$` to exclude historical compressed archives).
  - **Character Encoding**: Defaults to `UTF-8`. For Chinese Windows environments, select `GBK` / `GB18030` or another encoding matching the source logs.
  - **Collection Scope**:
    - `Collect new logs after deployment only` (Recommended): Starts incremental collection from the end of the file once deployed, avoiding bandwidth saturation and ES write spikes from large historical files.
    - `Collect full logs`: Reads all historical content from the beginning of matched files.

![BKLog New Collection Item Wizard (English)](media/en_10_manage_collection_wizard.png)

### 2. Select Collection Targets

Clicking **+ Select Target** opens the unified BlueKing **IP Selector**, which supports 6 target selection modes:

| Selection Mode | Description & Applicable Scenarios |
| --- | --- |
| **Static Topology** | Select specific host IPs from the CMDB business topology tree; suitable for fixed machines or temporary troubleshooting |
| **Dynamic Topology** (Recommended) | Bind to Set/Module nodes so collection configs are automatically deployed or removed as hosts scale in or out |
| **Dynamic Group** | Reuse dynamic grouping rules defined in CMDB to automatically match target hosts |
| **Service Template / Set Template** | Batch-select standardized service nodes by template; ideal for large-scale standardized businesses |
| **Manual Input** | Paste IPv4 / IPv6 lists directly to quickly target specific hosts |

> Tip: The BlueKing Agent status on target hosts must be **Normal** for collection configs to be deployed and logs to be reported successfully.

![BKLog New Collection Item Wizard (English)](media/en_10_manage_collection_wizard.png)

### 3. Log Filtering, Device Metadata & Pipeline Configuration

Scroll down to configure the following advanced options:

- **Log Filtering**: When enabled, only logs matching the filter rules are retained; non-matching logs are dropped directly on the collector side, significantly reducing transmission and storage costs. Supports **String Filtering** (combining include/exclude conditions) and **Delimiter Filtering** (matching by specific columns).
- **Device Metadata**: When enabled, automatically attaches CMDB metadata fields from the host to each log entry, making it easy to aggregate and analyze by business attributes.
- **Data Pipeline**: Select the log reporting pipeline (uses the platform's default available pipeline; if your business has a dedicated pipeline, select it from the dropdown).

![BKLog New Collection Item Wizard (English)](media/en_10_manage_collection_wizard.png)

Click **Next**. The platform automatically pushes the collection task to target hosts and advances to **Field Extraction** once deployment completes and sample logs arrive.

---

## IV. Field Extraction (Step 3)

If your raw logs follow a consistent structure (JSON, Delimiter, Regular Expression, or Grok), we recommend extracting key values into structured fields during **Field Extraction** so you can run precise filters, statistical aggregations, and dashboards in Explore.

- If structured parsing is not needed yet, turn off the parsing toggle and proceed to the next step (full-text search remains available).
- For complete parsing rules and tokenization settings, see [Field Extraction / Log Parsing](../log-analysis/log_simple_format.md), [Parsing Templates](../log-analysis/analysis_template.md), and [Custom Tokenization & Case Sensitivity](../log-analysis/customize_analyzer.md).

---

## V. Storage Configuration (Step 4)

On the **Storage** page, choose the target storage cluster and confirm index parameters:

- **Cluster Selection**: Supports **ES Clusters** and **Doris Clusters**, divided into:
  - **Shared Cluster**: Public cluster provided by the platform by default; suitable for testing or quick onboarding with small-to-medium log volumes.
  - **Dedicated ES Cluster**: Exclusive cluster hosted for a specific business; ideal for high-volume writes or mission-critical production services. Clusters can be switched smoothly at any time without losing historical data (see Dedicated ES Integration and How to Switch to a Dedicated ES Cluster).
- **Storage Info**: Confirm the generated ES **Index Name** (defaults to `{bk_biz_id}_bklog_{data_name}`) and configure **Retention Period**, **Replicas**, **Shards**, and other parameters as needed.

![BKLog ES Cluster Management (English)](media/en_22_manage_es_cluster.png)

Click **Submit** to finish setup. You can then click **Explore** on the right side of the task in the Collection Item list to open the [Explore](../data-visualization/query_log.md) page and view real-time reported logs.
