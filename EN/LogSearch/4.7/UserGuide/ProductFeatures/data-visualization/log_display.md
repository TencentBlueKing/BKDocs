# Log Display

The search results area integrates a **Total Trend Chart with Log Level Coloring**, **Raw / Table / KV / JSON multi-format views**, **multi-mode highlighting and formatting controls**, **token quick-search actions**, **log download**, and **Real-time Logs & Context integration**—supporting end-to-end troubleshooting from macro trend insights down to single-line execution context.

## 1. Total Trend Chart and Log Level Display

The **Total Trend** bar chart at the top displays the total number of matched logs and query latency for the selected time range in real time. The default **Convergence cycle** is `auto`, which you can adjust manually, or click the arrow in the upper-left corner to collapse the chart and maximize space for the log details table.

### Log Level Display

Click the gear icon in the upper-right corner of the trend chart to open the **Log Level Display** configuration panel:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

- **Default Log Level Coloring**: When **Level Display** is enabled, the platform matches standard log level keywords (`fatal`, `error`, `warn`, `info`, `debug`, `trace`, `others`) using regular expressions by default and highlights the left edge of each log row with color-coded vertical bars so errors and warnings stand out immediately.
- **Custom Field Classification**: You can switch **Field Settings** from the default configuration to any parsed field and define custom colors and matching rules (up to 6 categories), which are also reflected in the trend chart breakdown.

## 2. View Modes, Formatting Options, and Multi-Mode Highlighting

The results toolbar provides comprehensive layout, formatting, and highlighting controls:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

### View Modes and Sorting

- **Raw / Table Toggle**: **Raw** mode displays logs as continuous `Key: Value` pairs for smooth reading; **Table** mode aligns fields into columns and supports drag-to-resize column widths as well as column sorting.
- **Log Sorting**: Click **Log Sorting** to customize sorting fields and ascending/descending order.

### Formatting Options

- **Show Line Number**: Adds a line number column on the far left of the table to make it easy for teammates to reference the exact same record.
- **Wrap**: Displays each field on its own vertical line, making wide log entries easier to inspect.
- **More Formatting Options (`⋮` Menu)**:
  - **Expand Long Fields**: Disabled by default; when checked, overly long log fields are fully expanded automatically instead of requiring row-by-row expansion.
  - **JSON Parsing**: Automatically renders nested JSON structures as collapsible trees with quick copy support at any level.
  - **Show Empty Fields**: Empty fields are hidden by default; enable this option to display field names that have empty values.
  - **Time Formatting**: Enabled by default to automatically convert raw timestamps into standard human-readable date-time formats.

### Multi-Mode Highlighting

Enter keywords in the **Highlight** input box on the right side of the toolbar and press `Enter` to highlight matches on the current page. You can freely combine the three quick toggles on the right:

- **`Aa`**: Case-sensitive matching
- **`ab`**: Whole-word matching
- **`.*`**: Regular expression matching

### Single-Row Expansion (KV / JSON View)

Click the expand arrow (`▸`) on the far left of any log row to view all fields for that entry. You can toggle between structured **KV** and **JSON** views, filter fields using the **Search Fields** box at the top, copy values with one click, and follow host/instance jump links (in **KV** view, you can also click tokens to trigger quick search actions):

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

## 3. Tokenized Display and Quick Token Actions

BKLog segments text fields in the UI according to Elasticsearch tokenization rules: when you hover over log text, any segment with a **blue highlighted underline** represents an individual token. Enabling [Custom Tokenization and Case Sensitivity](../log-analysis/customize_analyzer.md) ensures that token boundaries closely match underlying search results.

Click any token to open the quick-action menu:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

- **Copy**: Quickly copy the selected token text.
- **Highlight**: Add the token to the results page highlight list.
- **Add to this search**: Append the token as a positive filter condition to the query bar (click the external-link icon on the right to open in a new tab).
- **Exclude from this search**: Append the token as an exclusion filter to the query bar (supports opening in a new tab).
- **New Search**: Launch a new search using this token as the initial filter condition (supports opening in a new tab).

## 4. Log Download

Click the download icon on the right side of the results toolbar to open the **Download Logs** dialog and export logs locally. The top of the dialog displays the **Current Data Volume**, **Estimated Download Duration**, and a **View Download History** link in real time:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

- **Full Download**: Downloads all matched logs in strict chronological order, optionally including platform-enriched fields. Packaging runs asynchronously in the background, after which you can download the file from **View Download History** or receive it via email.
- **Sample Download (First 10,000 Rows)**: Quickly fetches the first 10,000 matched log entries and initiates a direct browser download.
- **Download Scope**: Choose among **All Fields**, **Current Display Fields**, or **Specified Fields** as needed.

## 5. Context and Real-time Logs

Hover over any log row to access **Real-time** (Real-time Logs), **Context**, or **AI**-assisted analysis from the floating action bar. Clicking **Context** opens the full-screen contextual troubleshooting view, where you can apply include/exclude filters, toggle case sensitivity, highlight keywords, pad **N lines before / N lines after**, switch between Log and Code views, customize display fields, and use the bottom **Raw Log Search Results** panel to adjust queries and click other raw logs to inspect their context seamlessly:

![BKLog Contextual Search (English)](media/en_25_retrieve_contextual.png)

For required fields and full usage instructions for Real-time Logs (Live Tail) and Context, see [Real-time Logs & Context](realtime_and_context.md).
