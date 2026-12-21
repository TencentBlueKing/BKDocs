# Chart Analysis

> Chart Analysis requires SQL query support on the backing cluster. Contact your platform administrator to enable it.

BlueKing Log Platform (BKLog) adds **Chart Analysis** capabilities, enabling users to run statistical queries and visualize log data using SQL syntax.

## SQL Mode
SQL Mode delivers powerful analytical capabilities, allowing you to analyze logs with SQL syntax and functions—even for raw, unparsed logs.
#### Query Input
When you click the **Chart Analysis** tab, the system automatically generates an SQL query based on your current search conditions—synchronizing the time range and query filter statements—and executes it to output the resulting table. **(Note: Full-text search is incompatible with SQL syntax, so full-text search terms are not automatically converted.)**
![](media/27279411.png)
#### SQL Controls
![](media/27279418.png)
- **Syntax**: Standard SQL syntax (no `FROM` clause required). For commonly used functions, refer to the [SQL Functions Reference](sql_functions.md).
- **Query**: After entering your SQL statement, click **Query** to execute it and return the result set, which you can then visualize with charts.
- **Abort**: If an SQL query covers too large a scope or runs too long, you can manually abort execution.
- **Sync Syntax**: Synchronizes the current page's search conditions and **overwrites** the previously entered SQL statement.
- **Favorites**: Save the current SQL query to **Favorites**. When you reopen it from Favorites later, both the SQL statement and its saved chart configuration will be loaded together.
#### Chart Configuration
The current version supports multiple visualization types, including **Table**, **Line Chart**, **Bar Chart**, **Pie Chart**, and **Value (Single Stat)**, allowing you to produce different charts through configuration:
- **Line Chart**: Supports dimensions, time dimensions, and metrics (requires at least one metric and one dimension).
  When configured with a dimension and metric, the metric is plotted on the Y-axis and the dimension on the X-axis, producing the following chart:
![](media/27279419.png)
  When a time dimension is added, it switches to a time-series chart:
![](media/27279420.png)
- **Bar Chart**: Supports dimensions, time dimensions, and metrics (requires at least one metric and one dimension).
  When configured with a dimension and metric, the metric is plotted on the Y-axis and the dimension on the X-axis:
![](media/27279414.png)
  When a time dimension is added, it switches to a time-series bar chart:
![](media/27279415.png)
- **Pie Chart**: Supports dimensions and metrics (requires one metric and at least one dimension).
  The resulting chart is shown below; adding multiple dimensions further subdivides the slices:
![](media/27279416.png)
- **Table**: Displays all queried fields by default, with options to hide specific columns:
![](media/27279412.png)
- **Value (Number)**: Supports one or more metrics.
  Displays aggregated numeric results directly in the chart area—ideal for total counts and KPI summaries:
![](media/27279413.png)
#### Results Display Area
##### Table Display
The table supports searching and sorting so you can quickly locate the exact output rows you need:
![](media/27279410.png)
##### Table View
Allows you to inspect the underlying dataset feeding the chart in tabular form, making data verification and troubleshooting straightforward:
![](media/27279417.png)
