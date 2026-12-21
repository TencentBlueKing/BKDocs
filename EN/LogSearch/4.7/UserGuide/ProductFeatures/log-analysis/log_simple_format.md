# Field Extraction / Log Parsing

When raw logs follow a recognizable pattern (such as JSON, space/pipe-delimited columns, or regex/Grok patterns), you can use **Field Extraction** (Log Parsing) to break the raw text into structured fields. Once parsed, you can perform exact field-level filtering, sorting, aggregation, and statistical analysis in [Log Search](../data-visualization/query_log.md), or configure monitoring alerts and dashboards.

---

## 1. Entry Points

You can configure field extraction through either of the following entry points:

1. **During Collection Item creation**: Configure directly in Step 3 (**Field Extraction**) when creating a new Collection Item under **Manage → Ingestion → Log Collection**.
2. **Standalone parsing management**: Go to **Manage → Parsing → Parsing List** in the top and left navigation to view all parsing tasks under the current business, create new tasks, or edit existing ones.

![BKLog Log Parsing List (English)](media/en_13_manage_parsing_list.png)

---

## 2. Basic Parsing Workflow

After opening **Edit Parsing** (or Step 3 of the Collection Item wizard), the configuration page is divided into two main sections:

- **Parsing Settings**:
  1. Confirm the **Debug Data Source**, then click **Reported Logs** or **Refresh** to fetch the latest raw log samples (or paste sample log text manually for debugging).
  2. Toggle on **Enable Parsing**, then choose either **Configure Parsing Rules Manually** or **Use Template** (see [Parsing Templates](analysis_template.md) for details).
  3. Select an appropriate **Parsing Mode** (`JSON`, `Delimiter`, or `Regular Expression` / `Grok Mode`), and click **Parse / Debug** to verify the extracted output.
- **Parsing Results**:
  1. Inspect the extracted `Visible Fields` and `Hidden Fields` in the **Field List** (check `Show Built-in Fields` to view system fields such as `log` and `dtEventTimeStamp`).
  2. Verify the **Field Name**, **Type** (`string`, `int`, `long`, `double`, `object`, etc.), and **Tokenization Delimiters** (full-text tokenization or custom tokenization) for each extracted field.
  3. Once verified, click **Save** at the bottom (you can also click **Save as Template** to reuse the configuration across other Collection Items).

---

## 3. Parsing Modes Explained

### 1. JSON Mode

Ideal for standard JSON-formatted logs (such as structured application logs, Kubernetes container stdout, and OpenTelemetry logs).

- Select **Parsing Mode → JSON** and click **Parse**. The platform automatically detects top-level JSON keys, generates the corresponding field names, and infers their data types.
- Nested JSON structures are recognized as the `object` type. If you need to search or aggregate inner attributes independently, adjust them in the Field List.

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

### 2. Delimiter Mode

Ideal for logs with columns separated by a fixed character (such as space-delimited Nginx logs, comma-delimited CSV logs, or pipe `|` / tab-delimited transaction logs).

- Select **Parsing Mode → Delimiter**, then choose the delimiter used in your logs from the dropdown below (such as `Space`, `|`, `,`, `;`, or `Tab`).
- Click **Debug** to split the sample log by the delimiter and list each column's value. Enter a standardized **Field Name** and **Type** for each column you want to keep, and hide any columns that do not need to be indexed.

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

### 3. Regular Expression and Grok Mode

Ideal for complex, irregular logs or logs combining multiple contextual segments (such as system `syslog`, composite Apache/Nginx logs, and custom Java exception logs).

- **Standard Regular Expression**: Turn off the `Grok Mode` switch and use named capture groups `(?P<field_name>pattern)` to extract target fields. For example:
  ```regex
  (?P<client_ip>\d+\.\d+\.\d+\.\d+)\s+\[(?P<req_time>[^\]]+)\]\s+"(?P<method>\w+)\s+(?P<path>\S+)"\s+(?P<status>\d+)
  ```
- **Grok Mode** (Recommended): Turn on the **Grok Mode** switch to reference built-in or custom Grok syntax directly (such as `%{COMMONAPACHELOG}`, `%{IP:clientip}`, `%{TIMESTAMP_ISO8601:log_time}`). This lets you quickly parse common log formats without writing lengthy regular expressions by hand. You can maintain custom Grok patterns under **Parsing → Grok Management** in the left menu.

![BKLog Grok Management (English)](media/en_16_manage_grok.png)

---

## 4. Key Tips for Field Types and Tokenization

1. **Choose field types appropriately**:
   - Set numeric metrics (such as `latency`, `status`, and `bytes`) to `int`, `long`, or `double` so you can run range filters (`status >= 500`) and statistical aggregations (`avg`, `max`, `p95`) in Explore and Dashboards.
   - Set identifier fields (such as `trace_id`, `span_id`, and `order_id`) to `string` with **No Tokenization** enabled, which ensures exact matching while significantly reducing index size.
2. **Custom tokenization and case sensitivity**:
   - If a log field contains special file paths, domain names, or error codes, switch its tokenization strategy in the **Tokenization Delimiters** column of the Field List. See [Custom Tokenization and Case Sensitivity](customize_analyzer.md) for details.
3. **Save reusable Parsing Templates**:
   - For similar services (such as multiple Nginx deployments or a standardized microservice framework), click **Save as Template** in the bottom-left corner once the rules are verified. New Collection Items can then **Use Template** for instant reuse. See [Parsing Templates](analysis_template.md) for details.
4. **Understand the effective scope**:
   - After modifying field extraction rules on an existing Collection Item, the new rules apply only to **newly reported logs going forward** and do not retroactively rewrite historical indexed data. If you change the data type of an existing field, the change takes effect only after the index rolls over (or a new index is created).
