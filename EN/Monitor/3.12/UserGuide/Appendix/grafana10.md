# Changes in Grafana 10.x compared with 9.x

This guide covers the dashboard controls and panel options in the BlueKing Monitor upgrade from Grafana 9.x to 10.x. Available visualizations depend on the plugins installed in your environment.

## Changes to existing features

### Dashboard toolbar

In 9.x, the share icon appeared beside the dashboard title and the star. The toolbar on the right contained the icon for adding a panel, followed by the save and settings icons.

<!-- FIGURE-PENDING EN-0007 -->

In 10.x, the star stays beside the dashboard title. Use **Share** on the right to share or export the dashboard. The **Add** menu is between the settings icon and **Share**.

<!-- FIGURE-PENDING EN-0008 -->

In 9.x, selecting the add-panel icon opened a set of tiles above the dashboard.

<!-- FIGURE-PENDING EN-0009 -->

In 10.x, choose the corresponding action from the **Add** menu.

| Task | Grafana 9.x | Grafana 10.x |
|---|---|---|
| Create a panel | Add a new panel | Add → Visualization |
| Group panels in a row | Add a new row | Add → Row |
| Reuse a library panel | Add a panel from the panel library | Add → Import from library |

<!-- FIGURE-PENDING EN-0010 -->

### Dashboard settings

In 9.x, the dashboard settings sections appeared in a vertical menu on the left. The save buttons were below the menu.

<!-- FIGURE-PENDING EN-0011 -->

In 10.x, open the dashboard's settings icon and use the tabs across the top. Select **General** to change the dashboard title, tags, folder, or time options. The remaining tabs include **Annotations**, **Variables**, **Links**, **Versions**, **Permissions**, and **JSON Model**. The upper-right corner contains **Close**, **Save as**, and **Save dashboard**.

<!-- FIGURE-PENDING EN-0012 -->

### Dashboard configuration

In 9.x, the settings icon at the bottom of the dashboard sidebar opened **Configuration**, with tabs for **Data sources**, **Plugins**, and **Preferences**.

<!-- FIGURE-PENDING EN-0013 -->

In 10.x, that icon opens **Administration**. Use **Default preferences** or **Plugins** for organization settings. To find or manage data sources, follow **Go to connections** in the banner.

<!-- FIGURE-PENDING EN-0014 -->

To select a source for a specific panel, edit the panel and open the **Data source** selector on the **Query** tab. Select **Open advanced data source picker** at the bottom of the list for more options.

<!-- FIGURE-PENDING EN-0015 -->

### Alert list panel

The tag filter has a new layout. In the **Alert list** editor, expand **Filter**, enter a tag in **Tags**, and press Enter or select **Add**. You can also filter by alert name, dashboard title, and folder. Use **State filter** to narrow the list by alert state.

<!-- FIGURE-PENDING EN-0016 -->

### Annotations list panel

The **Annotations list** editor also uses the updated tag input. Under **Annotation query**, select **All dashboards** or **This dashboard**, choose the time range, and enter the tags to match. Use **Limit** to control the number of results. Under **Display**, choose whether to show the user, time, and tags.

<!-- FIGURE-PENDING EN-0017 -->

## New features in Grafana 10.x

### Search for panels

Open a dashboard and select **Dashboards** in the breadcrumb to return to the dashboard browser.

<!-- FIGURE-PENDING EN-0018 -->

Switch to list view, select **Include panels**, and enter the panel name in the search box. You can narrow the results further by tag.

<!-- FIGURE-PENDING EN-0019 -->

### Share a dashboard publicly

In 9.x, **Share** offered **Link** and **Export**. The **Link** tab lets you lock the time range, choose a theme, shorten the URL, and copy the link.

<!-- FIGURE-PENDING EN-0020 -->

In 10.x, **Share** also has a **Public dashboard** tab. Review the warnings before you decide whether to generate a public URL.

- A public URL exposes the entire dashboard. Check every panel for sensitive data.
- The public dashboard view in this version does not support template variables or frontend data sources. Check the list of unsupported sources in the dialog. Panels that use them may fail to display data.
- Each view runs queries and may increase costs.

If the dashboard is suitable for public access and you are authorized to publish it, review the acknowledgments and select **Generate public URL**.

<!-- FIGURE-PENDING EN-0021 -->

### Copy and paste a dashboard time range

In 9.x, open the time picker and set **From** and **To**, or select a quick range. Select **Apply time range** to use the interval.

<!-- FIGURE-PENDING EN-0022 -->

In 10.x, the time picker adds two icons beside **Apply time range**. Use the first icon to copy a range. Open the target dashboard's time picker, select the second icon to paste, check **From** and **To**, and select **Apply time range**.

<!-- FIGURE-PENDING EN-0023 -->

### Comparison of the nine new visualizations

Open **Add → Visualization** and search by name. The upgraded installation adds nine entries to the visualization picker.

| Entries | Status shown in the picker |
|---|---|
| Canvas, Flame Graph, Clock, Polystat, Funnel | Listed without a status badge |
| DeepFlow Topo, DeepFlow Tracing | Unsigned |
| Trend, XY Chart | Beta |

<!-- FIGURE-PENDING EN-0024 -->

### New time series features

In the **Time series** editor, expand **Tooltip**. Set **Hover proximity** to control how close the pointer must be to a point, in pixels, to display the tooltip. Set **Max width** and **Max height** to limit its size. Under **Legend**, choose **Table** to display series names in the **Name** column.

<!-- FIGURE-PENDING EN-0025 -->

Under **Axis → Scale**, choose **Symlog** for a symmetric logarithmic scale. The editor displays **Log base** and **Linear threshold** controls.

<!-- FIGURE-PENDING EN-0026 -->

Under **Graph styles**, use **Disconnect values** to choose **Never** or **Threshold**. This setting is separate from **Connect null values**.

<!-- FIGURE-PENDING EN-0027 -->

Under **Standard options**, enable **Field min/max** to calculate a separate minimum and maximum for each field. Under **Thresholds**, two additional display options use dashed lines, either on their own or with filled regions.

<!-- FIGURE-PENDING EN-0028 -->

### Bar chart

In the **Bar chart** section, enable **Highlight full area on hover** to emphasize the entire area associated with a bar when you move the pointer over it.

<!-- FIGURE-PENDING EN-0029 -->

Use **Tooltip → Max width** and **Max height** to limit the tooltip size. Use **Axis → Show border** to display an axis border.

<!-- FIGURE-PENDING EN-0030 -->

In **Standard options**, enable **Field min/max** for individual field ranges. Under **Thresholds**, use **Show thresholds** to choose how thresholds appear.

<!-- FIGURE-PENDING EN-0031 -->

### Stat

Under **Stat styles**, choose **None**, **Value**, **Background Gradient**, or **Background Solid** for **Color mode**. Enable **Show percent change** to add a direction arrow and percentage below each value. **Field min/max** is available under **Standard options**.

<!-- FIGURE-PENDING EN-0032 -->

### Gauge

Use **Neutral** to set the starting point for the gauge. Leave it empty to use the minimum. Enable **Field min/max** to calculate the range separately for each field.

<!-- FIGURE-PENDING EN-0033 -->

### Bar gauge

Use **Value display** to show numbers in the value color or text color, or hide them. Set **Name placement** to **Auto**, **Top**, or **Left**. Choose **Auto** or **Manual** for **Bar size**. Use **Field min/max** when each field needs its own range.

<!-- FIGURE-PENDING EN-0034 -->

### Table

- Set **Cell height** to **Small**, **Medium**, or **Large**.
- Under **Table footer**, use **Fields** to choose which fields to include in calculations.
- Under **Cell options**, select the cell type and enable **Cell value inspect** to inspect a value in a separate window.
- Under **Standard options**, use **Field min/max** to calculate ranges by field.

<!-- FIGURE-PENDING EN-0035 -->

### Pie chart

Under **Tooltip**, set **Max width** and **Max height**. Under **Standard options**, use **Field min/max** to calculate each field's range separately.

<!-- FIGURE-PENDING EN-0036 -->

### State timeline

Set **Disconnect values** to **Never** or **Threshold**. Use the maximum width and height settings under **Tooltip**, and enable **Field min/max** under **Standard options** if each field needs its own range.

<!-- FIGURE-PENDING EN-0037 -->

### Heatmap

To invert the color scale, open **Colors**, choose **Scheme**, and enable **Reverse**. Set **Tooltip mode** to **Single**, **All**, or **Hidden**. The heatmap also supports **Field min/max**.

<!-- FIGURE-PENDING EN-0038 -->

### Status history

Set **Max width** and **Max height** under **Tooltip**. Use **Field min/max** under **Standard options** to calculate a separate range for each field.

<!-- FIGURE-PENDING EN-0039 -->

### Histogram

In **Histogram**, set **Bucket count** to specify the approximate number of buckets. **Bucket size** and **Bucket offset** are separate controls. The histogram also supports **Field min/max**.

<!-- FIGURE-PENDING EN-0040 -->

### Text

Under **Text → Mode**, select **Code** and choose a **Language**. You can turn on **Show line numbers** and **Show mini map**. **Markdown** and **HTML** remain available as display modes.

<!-- FIGURE-PENDING EN-0041 -->

### Dashboard list

To carry the current dashboard context into a linked dashboard, enable **Include current time range**, **Include current template variable values**, or both.

<!-- FIGURE-PENDING EN-0042 -->

### Candlestick

Under **Axis → Scale**, choose **Symlog** for a symmetric logarithmic scale. Under **Standard options**, enable **Field min/max** to calculate ranges separately.

<!-- FIGURE-PENDING EN-0043 -->

## Features removed in Grafana 10.x

### Removed bar chart options

In 9.x, **Bar label max length** truncated labels to a specified length. The upgraded bar chart editor no longer has this setting. When reviewing an existing chart, check long labels and adjust the X-axis label rotation or minimum spacing if they overlap.

<!-- FIGURE-PENDING EN-0044 -->
