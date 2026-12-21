# Mastering Search Fields

BlueKing Log Platform (BKLog) supports structured field extraction from raw logs during log collection and parsing. Extracted fields are automatically indexed for field filtering, statistical analysis, and customized display on the **Explore** page.

## Field Categories and Data Types

The left-hand **Field Statistics** panel organizes all fields in the current Index Set into three groups—**Display Fields**, **Available Fields**, and **Built-in Fields**—and provides a search box at the top to quickly filter by field name:

- **User Fields**: Business fields extracted via log parsing rules, or custom fields generated from collection configurations.
- **Built-in Fields**: System metadata fields automatically appended by the platform upon ingestion (such as collection timestamps and host/container environment metadata).

### Field Types and Icon Reference

| Icon / Type | Field Meaning | Usage Notes |
| --- | --- | --- |
| `t` (Text) | Text field | Typically stores long text content (such as `log`). Supports full-text tokenized search; you can configure [Custom Tokenization and Case Sensitivity](../log-analysis/customize_analyzer.md) during parsing. |
| `Str` (String) | String field | Not tokenized (such as `serverIp`, `path`). Supports exact matching, aggregation analysis, and grouping as a dimension. |
| `#` (Number) | Numeric field | Integer or floating-point values (such as `bk_host_id`, `cloudId`). Supports range queries, numeric comparisons, and distribution statistics. |
| `Obj` (Object) | Object / nested field | Nested JSON structure fields (such as `__ext`). Supports expanding to leaf-level subfields or displaying the parent object as JSON. |
| Clock icon (Date) | Timestamp field | Log timestamp fields (such as `dtEventTimeStamp`, `time`). |
| `Ext` / `ext_json` | Platform-enriched & dynamic JSON fields | Host/container metadata fields automatically appended by the platform, as well as fields dynamically captured when dynamic JSON parsing is enabled. |
| `Bool` | Boolean field | Boolean values (`true` / `false`). |
| Conflicting field | Same-name, different-type field | In multi-index federated queries, fields that share the same name across Index Sets but have incompatible data types are marked as conflicting fields. |

## Field Display Controls and Field Analysis

The left-hand field panel serves two core functions: **table column layout control** and **single-field statistical drill-down**.

![BKLog Global Settings & Field Display (English)](media/en_05_retrieve_global_settings.png)

### 1. Visibility Control and Drag-and-Drop Sorting

- **Quick Show/Hide**: Hover over any field row and click the eye icon on the right to move it immediately between **Display Fields** and **Available Fields**. For multi-level Object fields, you can add individual subfields or add the parent field to render it as JSON.
- **Drag-and-Drop Ordering**: Drag the handle on the left of any item under **Display Fields** up or down to change its column order in the results table.
- **Field Display Templates**: Click the gear icon next to the **Display Fields** header or on the right side of the results toolbar to bulk-select or clear Display Fields, and save frequently used column layouts via **Save as Template** for personal or team reuse.

### 2. Field Analysis (TOP 5 Time-Series Chart & Distinct Value Statistics)

Hover over an aggregatable field and click the line-chart icon on the right to open the **Field Analysis** popover:

- **Coverage Metrics**: Clearly displays the **Total Rows**, **Matched Rows**, and **Log Percentage** within the current search scope.
- **TOP 5 Time-Series Chart**: Displays trends over time for the top 5 most frequent values (numeric fields also provide distribution statistics).
- **Distinct Value Statistics**: Lists distinct field values ranked by occurrence ratio with visual progress bars. Each value includes quick filter buttons on the left—`+` to **Add to this search** and `-` to **Exclude from this search**—plus a one-click export button in the upper-right corner.

## Field Aliases and Global Settings

Click **Global Settings** (the gear icon) in the upper-right corner of the page to configure unified field naming styles and log rendering preferences:

![BKLog Global Settings & Field Display (English)](media/en_05_retrieve_global_settings.png)

- **Field Name Settings**: Switch between **Field Name** and **Alias** with one click. Click **Go to "Batch Edit Aliases"** to assign human-readable business aliases to fields; once configured, aliases can be used both for querying in the search bar and for clearer readability in results.
- **Text Overflow (Ellipsis Settings)**: Choose between `ab...` (trailing ellipsis) and `...yz` (leading ellipsis) to suit reading long file paths, URLs, and similar values.
- **Result Display**: Switch between **Single-line** and **Three-line** compact display modes to balance screen density against information completeness.
