# Real-time Logs & Context

BlueKing Log Platform (BKLog) provides **Real-time Logs (Live Tail)** and **Context** viewing capabilities, allowing you to stream the latest log output online without logging in to target hosts and reconstruct the surrounding execution context of any matched log entry in its original write order.

## Prerequisites

BKLog locates the exact source log file and line order using specific combinations of fields. Depending on the collection scenario, one of the following four field sets must be present (if required fields are missing, the **Real-time Logs** and **Context** actions will be unavailable):

| Collection Scenario | Required Field Combination |
| --- | --- |
| Container Collection | `{"gseindex", "container_id", "logfile", "_iteration_idx"}` |
| Local Collection | `{"gseindex", "ip", "path", "_iteration_idx"}` |
| Server-side Collection (Method 1) | `{"gseIndex", "serverIp", "path", "_iteration_idx"}` |
| Server-side Collection (Method 2) | `{"gseIndex", "serverIp", "path", "iterationIndex"}` |

> Note: `gseindex` / `gseIndex` and `iterationIndex` / `_iteration_idx` must be **numeric types**, and all other fields must be **string types**.

## Key Capabilities

- **Real-Time Streaming**: Provides online `tail -f`-style live streaming and dynamic log appending, with one-click pause/resume and copy support.
- **Include/Exclude Filtering & Highlighting**: Filter logs in real time with **Include / Exclude** conditions, optional **Case Sensitivity**, and multi-keyword highlighting.
- **Surrounding Context Padding**: Even after filtering, you can configure **Show N lines before / N lines after** to preserve complete call stacks around matched lines.
- **Multiple Views & Custom Fields**: Switch between **Log / Code** views with one click and select additional display fields as needed.
- **Integrated Raw Log Drawer**: Includes a built-in **Raw Log Search Results** panel at the bottom of the dialog, letting you adjust search queries and switch to inspect the context of other logs without closing the window.

## How to Use

### 1. Open Real-time Logs or Context

In the log search results list, hover over any log entry to reveal the inline quick-action bar with three entry points: **Real-time**, **Context**, and **AI** (AI-assisted single-log analysis):

![BKLog Contextual Search (English)](media/en_25_retrieve_contextual.png)

### 2. View Real-time Logs (Live Tail)

Click **Real-time** to open the full-screen Real-time Logs window. The top bar displays the host `IP` and `Log Path` of the current log, the upper-right controls allow you to **Pause / Resume** streaming and **Copy Current Logs**, and the toolbar provides live filtering, keyword highlighting, and **Log / Code** view switching:

![BKLog Contextual Search (English)](media/en_25_retrieve_contextual.png)

### 3. Inspect Context and Switch Logs Seamlessly

Click **Context** to enter the contextual troubleshooting view. By default, the anchor log line (line `0`) is highlighted in blue, with adjacent logs expanded above and below. The top legend distinguishes between **Default Anchor**, **Context Match**, and **Newly Added** lines; click **Locate Current Line** at any time to jump back to the anchor line.

To investigate multiple error entries consecutively, expand the **Raw Log Search Results** panel at the bottom of the dialog, modify your query conditions, and click another log row to switch context immediately:

![BKLog Contextual Search (English)](media/en_25_retrieve_contextual.png)
