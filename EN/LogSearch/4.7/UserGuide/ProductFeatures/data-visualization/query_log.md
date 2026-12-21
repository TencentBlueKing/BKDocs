# Standard Log Search (Overview)

The Log Search interface has been completely redesigned, integrating Standard Search and Scenario-based Search while offering three query entry points—**UI Mode**, **Query Syntax Mode (Lucene)**, and **AI Natural Language Mode**. The interactive experience has also been comprehensively enhanced for high-frequency O&M workflows including field statistical analysis, multi-mode highlighting, quick token-based search, and linked contextual troubleshooting.

# Space Selection

You can view and switch between spaces you have access to from the business/space dropdown menu on the left side of the top navigation bar. If you do not have permission for a space, click **Apply for Permission** on the permission guidance page to request access.

**What is a Space?**

Through a unified space abstraction, the platform connects namespaces from different platforms, including CMDB businesses, BCS (BlueKing Container Service) projects, SaaS applications developed on BlueKing PaaS, and CI build projects.

In BlueKing Monitor (BKMonitor) and BlueKing Log Platform (BKLog), spaces mainly fall into three categories:

- **Business**: Unique business entries registered in CMDB that own host resources. Typically, one business represents an independent game or product line.
- **Container Project**: A single business can contain multiple container projects, typically created in BCS. You can view logs of associated container projects under the business space; to modify management configurations, switch to the corresponding container project space.
- **R&D Project & BlueKing App**: Applications created on the BlueKing PaaS platform, or spaces created by users through Custom Reporting.

# Feature Overview

## 2.1 Query Configuration and Quick Actions

The top of the redesigned Explore page integrates a unified toolbar for **Mode Switching / Index Set Selection / History Query / Time Range & Auto-Refresh**, followed by a unified query bar that provides rich high-frequency controls and integrations beyond syntax input:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

- **History Query**: Click the **History Query** button at the top to view recent search history (recording both the search mode and query conditions used, displaying up to the last 20 entries). Click any entry to refill and re-run it in one click.
- **Copy and Clear**: The right side of the query bar provides **Copy Query Statement** and **Clear** icons to copy the complete current query expression or clear all search conditions with one click.
- **Pinned Filters (Set filter)**: Click the filter configuration icon on the right side of the query bar to expand the **Set filter** area below the query bar. You can pin frequently used filter fields (such as host IP, module, or environment) for quick one-click filtering at any time.
- **Favorites and Favorites Panel**: Click the star icon on the right side of the query bar to save the current query conditions to Favorites. Click the Favorites icon in the top-left corner of the page to expand or collapse the left-hand Favorites list, which supports group management and one-click refilling of common queries.
- **Time Range and Auto-Refresh**: The top-right area supports quickly selecting relative or absolute time ranges, stepping backward/forward in time, enabling scheduled auto-refresh (default: `off`), sharing the current search link, and jumping to data management.
- **Monitoring and Dashboard Integration**: The top-right corner of the results area supports one-click **Add to Dashboard** (configure chart name, target folder, and target dashboard) and **Add Alert Policy**, seamlessly bridging log search with visual monitoring and alerting.
- **Common Query Settings**: Click the settings icon in the top-right corner to customize preferences, including the submission shortcut key, keeping the query statement when switching Index Sets, and enabling automatic search upon condition changes.

## 2.2 Index Set Selection

At the top of the page, you can switch between **Standard Search** and **Scenario-based Search**, and click the Index Set selector (or press `Cmd+O` / `Ctrl+O` at any time) to choose a target Index Set or Collection Item. Each Index Set display name consists of its index name and unique data name, and supports the following features:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

- **Single Selection and Multi-Selection (Joint Query)**: Four tabs are provided at the top: **Single**, **Multiple**, **History**, and **My Favorites**. Switching to **Multiple** lets you select multiple Index Sets simultaneously for a joint query with unified result display (note: due to cross-index log sorting constraints, direct log download is not currently supported in joint query mode).
- **Tag Filtering**: Quickly filter Index Sets using business tags at the top of the list (such as environment tags, cluster tags, or `Data Fingerprint`). The **Data Fingerprint** tag identifies Index Sets with Log Clustering enabled.
- **No-Data Filtering**: The system periodically inspects the reporting status of each Index Set. Enable **Hide No Data** to automatically hide Index Sets that currently have no data, reducing visual clutter.
- **Favorites and History**: Favorite frequently used Index Sets to pin them in the **My Favorites** tab or at the top of the list. The **History** tab lists recently viewed Index Sets for fast switching.
- **Collection Item Drill-Down**: For Index Sets containing multiple Collection Items, click the expand arrow on the left to view and individually select a child `[Collection Item]` for focused querying.

## 2.3 Query Statements

The platform uses Lucene query syntax under the hood and offers three query modes in the query bar: **UI Mode**, **Query Syntax Mode (`[/]`)**, and **AI Mode (`Tab`)**. Click the mode switch button on the left side of the query bar or **AI Mode** on the right side to switch freely.

### 2.3.1 Query Syntax Mode (`[/]`)

Query Syntax Mode lets you directly enter standard Lucene syntax for efficient searching. For full syntax rules, see the [Query Syntax Guide](query_string.md). The platform provides auto-complete suggestions, keyword escaping, AI syntax parsing, and syntax error correction to lower the learning curve:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

#### Query Auto-Complete

Typing in the input box automatically triggers guided suggestions in the order **Key (field name) → Operator → Value (field value)**. The dropdown panel also displays matching operator descriptions (such as `:` for equals a value, `*` for exists in any form), matching personal Favorites, a direct **Query Syntax** link in the top-right corner, and the `⌘+↵` **AI Parse** shortcut.

Workflow: enter the field name (Key) → select or type an operator → enter the field value (Value) → enter a logical operator (`AND` / `OR`) → press `Enter` to submit. If you type keywords directly without specifying a field name, a full-text search is executed by default.

#### Keyword Escaping and Syntax Enhancements

To reduce syntax errors during day-to-day Lucene query authoring, the platform includes compatibility enhancements for common patterns:

| Description | Standard Syntax | Compatible Syntax Example |
| - | - | - |
| Case-insensitive logical operators | `log: 123 AND path: /tmp AND time: 12763213987` | `log: 123 and path: /tmp AND time: 12763213987` |
| Direct comparison on numeric fields | `num:>5 and phone:>213` | `num>5 and phone>213` |

#### Syntax Error Correction

When the entered query contains syntax errors, the input box highlights the erroneous segment and explains the specific cause. Click the **Replace** button next to the prompt to fix it in one click.

### 2.3.2 UI Mode

After switching to **UI Mode**, you can build complex queries through visual condition tags, supporting quick enable/disable, editing, and deletion of individual conditions—combining ease of use with precision.

![BKLog UI Search Mode - Add Condition (English)](media/en_02_retrieve_ui_mode.png)

#### Visual Selection (`+ Add Condition`)

Click **+ Add Condition** on the left side of the query bar to open the condition configuration panel (fully keyboard-accessible: `↑ / ↓` to move the cursor, `Enter` to select, `Esc` to close, `Cmd + Enter` to submit the query directly). The left side of the panel lists **Full-text Search** and all available fields of the current Index Set:

- **Full-text Search**: Select **Full-text Search**, enter the search term on the right, and confirm to quickly locate keywords anywhere in the log.
- **Key-Value Search**: Select a specific field, then choose an operator such as contains, does not contain, exists, does not exist, or greater than / less than (defaults to contains). A single condition supports entering multiple values simultaneously.
- **Advanced Wildcards and Multi-Value Logic**: Configure the logical relationship (`AND` / `OR`) between multiple values. When `*` or `?` is detected in the input, **Use Wildcards** is checked automatically; uncheck it to perform an exact match.

#### Quick Input and Type-Ahead Suggestions

Click the input box to the right of **+ Add Condition** (or press `/`) to type keywords directly for full-text search. As you type, matching field names (Keys) are filtered and suggested below—select a field to quickly turn it into a key-value condition, or press `Enter` directly to run a full-text search.

### 2.3.3 AI Mode (`Tab`)

The redesigned query bar introduces **AI Mode**. Click the **AI Mode** button on the right side of the query bar or press `Tab` in the input box to enter AI Mode (press `Tab` again to switch back to standard mode):

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

In AI Mode, you can describe your troubleshooting intent in natural language (for example: `Find error logs from the last 3 days`). Click the send button on the right or press `Enter`, and the system will automatically parse your intent against the current Index Set schema to generate the corresponding query conditions and time range, significantly reducing the effort required to write complex log queries.

## 3. Field Statistics

On the left side of the page, the **Field Statistics** panel groups all fields in the current Index Set into **Display Fields**, **Available Fields**, and **Built-in Fields**. You can quickly filter fields by name using the search box at the top, or click the collapse button to fold the sidebar for a wider log reading area.

![BKLog Global Settings & Field Display (English)](media/en_05_retrieve_global_settings.png)

The platform uses distinct icons to indicate field data types:

| Icon | Field Type | Description |
| - | - | - |
| `#` | Numeric | Integer, floating-point, and other numeric fields supporting range and numeric comparisons |
| `t` | Text | Tokenized full-text search fields (e.g., `log`) supporting clickable tokens and keyword search |
| `Str` | String | Keyword string fields (e.g., `serverIp`, `path`) ideal for exact aggregation and grouping |
| `Obj` | Object | Nested JSON / Object structure fields (e.g., `__ext`) |
| Clock icon | Time | Log timestamp fields (e.g., `dtEventTimeStamp`, `time`) |
| Built-in group | Built-in Fields | System metadata fields automatically appended by the platform upon log ingestion |
| Conflict badge | Conflicting Fields | Fields with the same name but mismatched types across multiple Index Sets during a joint query |

### 3.1 Display Settings

Display settings directly control the visible columns and reading layout in the log results area:

- **Show and Hide**: Hover over any field row and click the eye icon on the right to move it between Display Fields and Available Fields, immediately showing or hiding that column in the results table.
- **Drag-and-Drop Reordering**: Drag the handle on the left of any item under **Display Fields** up or down to change its column order in the results table.
- **Field Configuration Templates**: Click the gear icon next to the **Display Fields** heading (or the rightmost gear icon in the results toolbar) to batch-add or clear display fields, and click **Save as Template** to reuse your column layout later.

### 3.2 Field Analysis

Hover over any field that supports aggregation and click the line-chart icon on the right to open the **Field Analysis** popover, which provides:

- **Coverage Overview**: Displays **Total Rows**, **Present Rows**, and **Log Percentage** within the current query scope.
- **TOP 5 Time Series Chart**: Visualizes trends over time for the top 5 most frequent values of the field (numeric fields also support distribution statistics).
- **Distinct Value Statistics**: Lists distinct field values sorted in descending order by percentage with progress bars. Next to each value, magnifying-glass icons let you `+` include it in the current search or `-` exclude it from the current search, and the top-right corner supports one-click export of the statistics.

## 4. Log Results Display

At the top of the results area, the **Total Trend** bar chart shows the hit count and query duration, with controls to adjust the **Convergence cycle** or collapse the chart. Below it is the log details area, which supports one-click switching between **Raw** and **Table** views, as well as clicking **Log Sorting** to customize sort fields and ascending/descending order.

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

On the right side of the results toolbar, a multi-mode **Highlight** input box lets you enter keywords and press `Enter` to highlight matches on the current page, with three matching modes:

- `Aa`: Case-sensitive match
- `ab`: Whole-word match
- `.*`: Regular expression match

### 4.1 Format Settings

Customize log display details to fit your troubleshooting scenario:

- **Show Line Number**: Displays a sequence number on the far left of each log entry for easy team collaboration and cross-referencing.
- **Wrap**: Wraps single-line logs vertically by field, making long logs with many fields easier to read.
- **More Format Options (`⋮` menu)**: Click the `⋮` icon to the right of **Wrap** for additional controls:

    - **Expand Long Fields**: Off by default. When enabled, oversized log fields are fully expanded automatically without manual per-row expansion.
    - **JSON Parsing**: Automatically renders multi-level nested JSON content with structured hierarchical indentation.
    - **Show Empty Fields**: Controls whether fields with empty values are displayed.
    - **Format Time**: Enabled by default; automatically formats raw timestamps into human-readable standard date-time strings.

### 4.2 Layout Settings

The system automatically remembers your reading preferences (including column order, column width, Log Sorting, and format settings) and restores them the next time you open the same Index Set. To reset or switch column layouts for different scenarios, reopen the field configuration dialog to reselect columns or apply a saved **Field Configuration Template**.

### 4.3 Tokenization Display and Quick Selection

When you hover over log content, any text segment shown with a **blue highlight and underline** represents an independent token. Click any token to open a quick action menu and drill down without typing query syntax manually:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

- **Copy**: Copy the token text in one click.
- **Highlight**: Immediately add the token to the current page's Highlight keyword list.
- **Add to Current Search**: Append the token as a positive filter condition to the current query (click the external link icon on the right to open in a new tab).
- **Exclude from Current Search**: Add the token as an exclusion filter to quickly filter out noisy logs (supports opening in a new tab).
- **New Search**: Start a fresh search using this token as the initial condition (supports opening in a new tab).

#### Why Does Token Highlighting Behave Unexpectedly or Fail to Match Queries?

By default, BKLog uses Elasticsearch's `standard` natural-language tokenizer, which segments text according to English lexical boundaries. Strings containing special connector characters may not split as expected, for example:

- `aaa.bbb`: Letters joined by `.` are not split into two separate tokens by default.
- `123,456`: Digits joined by `,` are treated as a single thousands-separated number and cannot be matched individually.

#### How to Resolve Tokenization Issues

Enable **Custom Tokenization** and **Case Sensitivity** in the Log Parsing step of your collection configuration or in field settings to define delimiter rules tailored to your logs (a default set of common delimiters `@&()='",;:<>[]{}/ \n\t\r\\` is provided and can be freely modified). For full configuration instructions and effect scope, see [Custom Tokenization and Case Sensitivity](../log-analysis/customize_analyzer.md).

> Note: Modifying tokenization settings changes the underlying index storage type of the field and only takes effect for newly reported logs after the configuration is saved.

### 4.4 Log Download

Click the download icon on the right side of the results toolbar to open the **Download Logs** dialog and export matched logs locally. The top of the dialog displays the **current data volume**, **estimated download time**, and a **View Download History** link in real time:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

- **Download Mode**:

    - **Full Download**: Downloads all matched logs in strict order, optionally including platform-appended fields. Once packaged asynchronously in the background, the file can be downloaded from **View Download History** or received via email.
    - **Sample Download (First 10,000 Entries)**: Quickly fetches the first 10,000 matched logs directly in the browser without waiting for an asynchronous task.

- **Download Scope**: Choose **All Fields**, **Current Display Fields**, or **Specified Fields** to control export file size and focus on key information.

### 4.5 Context / Real-time Logs

Hover over any log row to reveal an inline floating action bar with three entry points: **Real-time** (Real-time Logs), **Context** (Contextual Logs), and **AI** (AI-assisted analysis for a single log entry). Click **Context** to open the full-screen contextual troubleshooting view:

![BKLog Contextual Search (English)](media/en_25_retrieve_contextual.png)

- **Metadata and Log Filtering**: The header displays the host `IP` and `Log Path` of the anchor log. You can filter contextual logs using **Contains / Does Not Contain** keywords and toggle **Case Sensitivity**.
- **Keyword Highlighting and Status Legend**: Enter highlight terms to color-code matching text. The top-right legend clearly distinguishes **Default Position**, **Context Match**, and **Newly Added** log lines. Click **Locate Current Line** at any time to jump back to the anchor log.
- **Surrounding Lines Display**: While filtering context, enable **Show N lines before and N lines after** to retain adjacent records around each matched line so you never lose critical call context.
- **View Switching and Field Settings**: Switch between **Log** and **Code** reading styles in the top-right corner, or click the rightmost gear icon to add or adjust Display Fields.
- **Linked Raw Log Search Results**: A built-in **Raw Log Search Results** panel at the bottom of the dialog lets you modify query conditions and click other matched raw logs directly inside the Context view, switching seamlessly between contexts without repeatedly closing and reopening the modal.
