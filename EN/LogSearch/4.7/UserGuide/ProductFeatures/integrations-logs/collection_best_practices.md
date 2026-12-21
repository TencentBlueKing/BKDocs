# BKLog Collection Introduction & Best Practices

> This guide introduces BlueKing Log Platform (BKLog) log collection capabilities, underlying collector architecture, production best practices, and self-service troubleshooting.

## Platform Overview

**BlueKing Log Platform (BKLog)** provides a high-volume, low-cost, low-latency, one-stop log search and analysis solution. It spans data collection, querying and analysis, visualization, monitoring and alerting, and log clustering, helping reduce log troubleshooting costs and boost R&D and SRE productivity.

- **Console Entry**: Go to BKLog

---

## I. Log Collection Features

### 1.1 Platform Architecture & Core Advantages

BlueKing Log Platform supports large-scale service logging through an architecture combining **unified control-plane orchestration, low-overhead data-plane transmission, and integrated search and analysis**:

```text
[控制面]  BKLog ──► CMDB / 节点管理(bknodeman) / 作业平台(JOB) / bkmonitor-metadata / Consul / GSE-API
                        │ (自动部署采集器 & 下发订阅配置)
                        ▼
[数据面]  业务服务 / K8s Pod ──► bkunifylogbeat ──► GSE Agent ──► GSE DataServer ──► Kafka ──► Transfer(路由/清洗)
                                                                                                    │
                                                                         ┌──────────────────────────┴──────────────────┐
                                                                         ▼                                             ▼
[存储与消费]                                                  Elasticsearch (ES)                             BKBase / AIOps
                                                                         │
                                                           bk-unify-query + IAM 权限控制
                                                                         │
                 日志检索 · 日志导出 · 仪表盘 · 日志归档 · 日志聚类 · 日志采集 · 日志清洗 · 链路/集群/索引集管理
```

**Four Core Advantages:**

- **Automated Collector Deployment**: Powered by Node Management (BK-Nodeman) and CMDB, host and container collectors can be automatically deployed and configured;
- **Single-Host Resource Control**: Built-in CPU and memory protection mechanisms prevent sudden log spikes from creating backpressure on business processes;
- **Cross-Cloud-Area Transmission**: Leverages the GSE channel for reliable reporting across cloud areas and complex network environments;
- **Pipeline & Cluster Governance + AIOps Capabilities**: Full-link observability and dedicated cluster governance, paired with AIOps capabilities such as Log Clustering to accelerate troubleshooting.

### 1.2 Supported Collection Methods

| Environment | Supported Collection Methods | Applicable Scenarios |
| - | - | - |
|  **Physical Machine / VM**  |  Linux: files, `syslog`; Windows: files, `Event Log`  |  Traditional host-deployed services, system logs, and Windows Event Logs  |
|  **Kubernetes (K8s)**  |  Container standard output (`stdout/stderr`), container log files, node log files  |  Containerized workloads on BCS / TKE / STKE  |
|  **Active Reporting**  |  **OTLP**-based reporting (including OpenTelemetry SDK and HTTP reporting)  |  Diskless environments, cross-network segments, or direct reporting from application code  |

### 1.3 Host Collection vs. K8s Collection Characteristics

- **Host Log Collection**:

    - Dispatches collection tasks based on **CMDB host topology**;
    - Supports **dynamic topology**, automatically detecting host additions or removals during scaling and pushing configuration updates seamlessly.
    
- **K8s Log Collection**:

    - Supports multiple collection modes with **no code or container image modifications required**;
    - Supports flexible filtering by Namespace, Workload, Labels, and more to accurately target Pods;
    - Supports **real-time preview** of matched Pods to minimize the risk of misconfiguration.
    

### 1.4 Key Collection Parameters

#### 1) Log Path

- Supports wildcards for matching file scopes, where `**` matches **directories at any nesting depth**;
- **Paths must point to specific files** (for example, `*.log`), not just a directory;
- Supports **regular expressions** in path blacklists to exclude unwanted files;
- **When a Collection Item is created for the first time, only incremental logs are collected** (historical log contents are not backfilled).

**Wildcard Matching Comparison Examples:**

- Configuring `/data/gamesvr/logs/*.log` (matches only `.log` files directly under `logs`):

```text
logs/
├── component/
│   ├── chat.log              ❌ 不匹配（在子目录中）
│   └── chat.20241101.log     ❌ 不匹配（在子目录中）
├── out.txt                   ❌ 不匹配（后缀非 .log）
├── server.log                ✅ 匹配
└── server.20241101.log       ✅ 匹配
```

- Configuring `/data/matchsvr/logs/**/*.log` (recursively matches `.log` files under `logs` and any subdirectories):

```text
logs/
├── component/
│   ├── chat.log              ✅ 匹配
│   └── chat.20241101.log     ✅ 匹配
├── out.txt                   ❌ 不匹配（后缀非 .log）
├── server.log                ✅ 匹配
└── server.20241101.log       ✅ 匹配
```

#### 2) Log Filtering

Filtering log content **on the collector side** before transmission significantly saves reporting bandwidth and storage costs while improving search efficiency. **Only logs matching the filter conditions are reported; all other logs are discarded directly.**

```text
# 原始日志
[2024-11-01 10:00:00] [ERROR] page not found
[2024-11-01 10:00:01] [INFO] user login success
[2024-11-01 10:00:02] [ERROR] connection timeout
[2024-11-01 10:00:03] [ERROR] connection refused
[2024-11-01 10:00:04] [DEBUG] module loaded
[2024-11-01 10:00:05] [WARNING] catch IOException
[2024-11-01 10:00:06] [WARNING] user does not exist

# 过滤后实际仅上报命中条件的日志（例如仅保留特定 ERROR / WARNING）
[2024-11-01 10:00:00] [ERROR] page not found
[2024-11-01 10:00:03] [ERROR] connection refused
[2024-11-01 10:00:05] [WARNING] catch IOException
```

#### 3) Log Type: Line Log vs. Multiline Log

- **Line Log**: Splits log entries by the newline character `\n`. Even if a log message spans multiple lines, you can still view it continuously and completely in the platform's **Contextual Search** mode after reporting as a Line Log.
- **Multiline Log**: Merges a multi-line entry (such as a Java or Python exception stack trace) into a single complete log record. **Note: Multiline Log is strictly a log-splitting mechanism; to filter out unwanted entries, combine it with log filtering rules.**

Using a sample log containing a Python exception stack trace and multi-line messages:

- **Line Log splitting result (split into 14 separate log entries)**:

```text
1  [2024-11-01 10:00:00] [DEBUG] module loaded
2  [2024-11-01 10:00:01] [ERROR] Caught an exception!
3  Traceback (most recent call last):
4    File "example.py", line 17, in <module>
5      main()
6    File "example.py", line 12, in main
7      result = divide(10, 0)
8    File "example.py", line 6, in divide
9      return a / b
10 ZeroDivisionError: division by zero
11 [2024-11-01 10:00:02] [DEBUG] send message with multiline: line1
12 line2
13 line3
14 [2024-11-01 10:00:03] [INFO] send message success!
```

- **Multiline Log splitting result (merged into 4 complete log entries using a leading-line timestamp regex)**:

```text
1  [2024-11-01 10:00:00] [DEBUG] module loaded
2  [2024-11-01 10:00:01] [ERROR] Caught an exception!
   Traceback (most recent call last):
     File "example.py", line 17, in <module>
       main()
     File "example.py", line 12, in main
       result = divide(10, 0)
     File "example.py", line 6, in divide
       return a / b
   ZeroDivisionError: division by zero
3  [2024-11-01 10:00:02] [DEBUG] send message with multiline: line1
   line2
   line3
4  [2024-11-01 10:00:03] [INFO] send message success!
```

---

## II. Log Collection Architecture & Mechanics

Understanding how collection configurations are delivered and how the collector manages file lifecycles helps prevent common issues such as log loss, duplicate logs, and lingering file handles.

### 2.1 Configuration Delivery Pipeline

- **Physical / Virtual Machine Scenario**:

    `BKLog` watches `CMDB` topology changes ──► dispatches collection tasks and renders configs via `Node Management (BK-Nodeman)` ──► pushes collection configs to target hosts through `Job Platform (BK-JOB)`.

- **K8s Scenario**:

    `BKLog` dispatches custom resources `CR (bklogconfigs)` to the K8s cluster ──► `bk-log-collector` inside the cluster watches both `CR changes` and `Pod changes`, dynamically updating collection tasks.

### 2.2 Collector Lifecycle

#### 1) File Discovery (Scan)

- The collector scans (`scan`) the configured collection paths every **10 seconds** to obtain the list of matching files;
- File identity is tracked by `device + inode`, so **simply renaming a file with `mv`** does not cause it to be treated as a new file;
- The collector maintains a local **DB file** to persist the current collection `offset` for each file;
- If a file has never appeared in the DB before, a collection thread starts reading from the beginning of the file (**except when a Collection Item is deployed for the first time**, in which case it tails from the end to collect only incremental logs).

#### 2) File Change Detection & Handle Management

During each `scan` cycle, the collector inspects file status and applies the following policies:

| File State Change | Collector Decision & Handling Policy |
| - | - |
|  **File size increases**  |  Normal append write; continues reading from the last recorded `offset`  |
|  **File size decreases**  |  Treated as file truncation (`truncate`); **restarts collection from the beginning of the file**  |
|  **File size unchanged**  |  Indicates end of file has been reached; if **no new content is written for 2 consecutive minutes**, the file handle is automatically released  |
|  **File deleted**  |  Attempts to finish reading any remaining unread content, and **forcibly releases the file handle after 1 minute**  |

> Troubleshooting tip: On the host, you can run `lsof` to inspect the log file handles currently held by the collector (`bkunifylogbeat`).

#### 3) Data Reading & Batch Sending

- Each time, the collector reads **16 KB** of log content from a file and splits it into log records according to the configured rule (Line Log / Multiline Log);
- Once **more than 10 log entries** accumulate or a **1-second timeout** is reached, the batch is immediately sent to `gse_agent`;
- Reported data automatically includes two built-in fields, `gseIndex` and `iterationIdx`, which serve as the key basis for restoring strict log ordering on the search side.

#### 4) Lifecycle Summary

```text
每 10s 扫描路径(设备名+inode) ──► 查询本地 DB(offset) ──► 判断 size 增/减/不变/删除
        ──► 每次读取 16KB 并切分 ──► 满 10 条或达 1s 发送至 gse_agent(带 gseIndex / iterationIdx)
        ──► 2 分钟无写入 / 删除 1 分钟后自动释放文件句柄
```

---

## III. Log Collection Best Practices

### 3.1 Performance & Resource Threshold Guidelines

| Dimension | Production Recommendations & Limits | Notes & Contributing Factors |
| - | - | - |
|  **CPU Usage**  |  Host collection ≤ **1 core**; Container collection ≤ **2 cores**  |  Affected by log throughput and complexity of filter conditions (regular expressions)  |
|  **Memory Usage**  |  Line Log **< 100 MB**; Multiline Log **< 500 MB**; recommended single log entry ≤ **10 KB**  |  Both `GSE Agent` and K8s enforce memory protection; oversized single logs or multiline logs spanning too many lines increase memory usage  |
|  **Collected File Count**  |  Max simultaneously active collected files: **1,000**  |  Every **100,000 files** under a matched path adds roughly **500 MB** of memory consumption (scanning overhead applies even without active writes)  |
|  **Collection Rate**  |  Single-host / single-node average limit **50 MB/s**; recommended total per Collection Item ≤ **20 MB/s**  |  If peak business traffic exceeds 20 MB/s, contact your platform administrator in advance for pipeline and storage capacity evaluation  |

### 3.2 Log Rotation Recommendations

- **Single-file rotation size**: Recommended around **100 MB per file**;
- **Rotation strategy**: Given the collector's `device + inode` tracking and `10s` periodic scan mechanism, use **rename old file + create new file** (such as `rename + create`). **Avoid reusing old files (copytruncate) or high-frequency truncation**, and keep the rotation interval at **10 seconds or longer**;
- **Historical log cleanup**: Regardless of the rotation strategy, configure periodic cleanup to prevent large numbers of old files from accumulating in the directory and driving up collector scan overhead and disk usage.

### 3.3 Container Log File Collection Precautions

- **Symlinks are not supported**: Container log collection does not support symbolic links (`symlink`); configure the actual log file path directly;
- **No extra mounts required**: Container log paths to be collected do not require extra volume mounts—the collector can locate and collect them directly;
- **Avoid duplicate collection caused by mounts**: By default, the collector automatically discovers and collects the configured path inside each container. If the workload also mounts the log directory via `emptyDir` or `hostPath`, **logs may be collected twice**.

### 3.4 Self-Service Troubleshooting Checklist

When encountering collection anomalies, check the following items by symptom:

| Common Symptom | Priority Checks |
| - | - |
|  **No logs found in search**  |  1. Verify the collection path specifies concrete files (not just a directory);  <br/>2. Verify log filter rules are correct (only logs matching the rules are reported);  <br/>3. Verify new log content is actively being written (newly created Collection Items do not backfill historical logs);  <br/>4. Container collection: verify the log path does not use a symlink.  |
|  **Missing logs**  |  1. Check whether log rotation **reuses old files** (truncate and overwrite);  <br/>2. Check whether log rotation occurs too frequently (**under 10 seconds**);  <br/>3. Check whether the number of simultaneously collected files exceeds the **1,000-file** limit.  |
|  **Duplicate logs**  |  1. Container collection: check whether the log directory uses an `emptyDir` or `hostPath` mount;  <br/>2. Check whether the log file had **no writes for over 1 month** and then resumed appending, triggering re-collection from the start of the file.  |

> If the issue persists after completing the checklist above, contact your platform administrator for further assistance.

---

## IV. Quick Start Example (4 Steps)

The end-to-end onboarding workflow consists of 4 steps: **Step 1 Config Delivery ──► Step 2 Log Parsing ──► Step 3 Storage Configuration ──► Step 4 Explore Logs**.

### Step 1: Config Delivery

**Navigation**: Top Navigation Bar > `Manage` > `Log Collection` > `New Collection Item`

#### Option A: Host Collection

1. Enter the **Collection Name** (display name);
2. Enter the **English Name** (unique identifier);
3. Select the **Collection Environment** (`Linux` / `Windows`);
4. Select the **Data Category**;
5. Select the **Collection Target Hosts** (supports static IPs or CMDB dynamic topology);
6. Configure the **Log Paths** (optionally configure filter rules, multiline splitting, and path blacklists);
7. Click **Next** to deliver the configuration.

![BKLog New Collection Item Wizard (English)](media/en_10_manage_collection_wizard.png)

#### Option B: Container Collection

> **Prerequisite**: Enable the `bk-log-collector` component for the target BCS cluster in BCS (BlueKing Container Service). The platform also supports DaemonSet and **Sidecar deployment mode** (see [Container Log Collection (Sidecar Mode)](../integrations-k8s/container_sidecar.md)). contact your platform administrator for details.

1. Enter the **Collection Name** (display name);
2. Enter the **English Name** (unique identifier);
3. Select the **Collection Environment** (`Container` / `Node` / `Standard Output`);
4. Select the **Data Category**;
5. Select the target **K8s Cluster**;
6. Configure the **Collection Scope** (supports real-time preview of matched Pods);
7. Optionally add **additional metadata fields** (such as Pod Labels, Annotations, environment variables, etc.);
8. Click **Next** to deliver the configuration.

### Step 2: Log Parsing

Extract structured fields before logs are indexed to improve search and aggregation efficiency:

1. Configure **Tokenization** rules (supports custom delimiters and Case Sensitivity);
2. Select a **Parsing Mode** (JSON, Delimiter, Regular Expression, etc.);
3. Paste a **Log Sample** and run debugging to verify extraction results;
4. Click **Next** to proceed to storage configuration.

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

### Step 3: Storage Configuration

Persist collected and parsed logs into an Elasticsearch cluster:

1. Select a **Storage Cluster** (platform Shared Cluster or Dedicated ES Cluster);
2. Configure the **Retention Period** (in days);
3. Configure **Replicas** (for high availability);
4. Click **Next** to complete the collection configuration.

![BKLog ES Cluster Management (English)](media/en_22_manage_es_cluster.png)

### Step 4: Explore Logs

Once configuration is complete and new logs are written, go to the **Explore** page to query them:

1. Select the corresponding **Index Set**;
2. Set the **query time range**;
3. Enter **search conditions** (keywords, field filters, etc.);
4. Click **Search**;
5. Inspect the **log volume trend chart** and **raw log results** (supporting Contextual Search and field statistical analysis).

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

---

## V. Further Reading

- **Collection Configuration Details**: [Line Log Collection](simple_log_collection.md) · [Multiline Log Collection](fullregex_log_collection.md) · [Wildcard Guide](wildcard.md) · [Index Set Management](index_set_management.md)
- **Container & Active Reporting**: [Container Log Collector Installation](../integrations-k8s/container_collector_install.md) · [Container Log Collection (Sidecar Mode)](../integrations-k8s/container_sidecar.md) · [Custom Reporting](custom_log_push.md)
- **Advanced Parsing & Storage**: [Field Extraction / Log Parsing](../log-analysis/log_simple_format.md) · [Log Archiving](../tools/log_archive.md)
