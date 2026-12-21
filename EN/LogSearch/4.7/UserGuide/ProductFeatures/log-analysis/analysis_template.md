# Parsing Templates

Parsing Templates let you consolidate common log parsing rules (JSON, Delimiter, Regular Expression, and **Grok Mode**), field schemas, and advanced parsing settings into reusable shared templates that can be referenced and maintained in bulk across multiple Collection Items.

**Key Upgrade Highlights:**

- **Full-Lifecycle Template Management**: A redesigned template list supporting **associated Collection Item counts**, **One-Click Sync** to push template changes to linked Collection Items, and **bulk import/export** across businesses or spaces.
- **Built-in Grok Parsing Capability**: **Grok Mode** is now integrated into Regular Expression parsing, supporting semantic `%{PATTERN:field_name}` syntax, autocomplete and live preview triggered by typing `%{`, plus dedicated **Grok Management** (with ~300 built-in patterns, custom pattern authoring, and online debugging).
- **Visual Selection and Bidirectional Reuse**: On the Collection Item parsing page, you can filter templates by type and preview their output fields in real time, as well as click **Save as Template** to turn manually debugged rules into a shared template.

---

# 1. Parsing Templates Management

Navigate to **Manage → Parsing → Parsing Templates** from the top navigation bar to view, filter, sync, import, and export all Parsing Templates in the current space.

![BKLog Parsing Templates (English)](media/en_14_manage_parsing_templates.png)

## 1. List Capabilities and One-Click Sync

- **Multi-dimensional search and sorting**: Search by template name, filter by `Parsing Method` (JSON / Delimiter / Regular Expression) or `Created By` / `Last Updated By`, and sort by `Field Count` or `Associated Collection Items`.
- **One-Click Sync**: When a template's parsing rules or field configurations are updated and the template is linked to Collection Items, the **One-Click Sync** button in the Actions column becomes active. Click it to push the latest template configuration to all associated Collection Items in bulk without editing each item individually. If all associated Collection Items are already up to date, the button is disabled with the tooltip "This template is already synced to associated Collection Items; no sync needed."
- **Edit and Delete**: Click **Edit** to modify the template name, description, parsing rules, and field settings, or click **Delete** to remove templates that are no longer needed.

## 2. Template Import and Export

To reuse standardized parsing rules across multiple businesses and environments, Parsing Templates support file-based import and export:

- **Export**: Click the **Export** button in the upper-left corner of the list, search and select one or more Parsing Templates in the dialog, and click **Export** to download the template configuration file.
- **Import**: Open the Parsing Templates page in the target business/space, click **Import**, and upload the exported configuration file to batch-create the templates with their original or adjusted names.

![BKLog Parsing Templates (English)](media/en_14_manage_parsing_templates.png)

---

# 2. Creating and Debugging Parsing Templates (with Grok Mode)

Click **Create** in the upper-left corner of the Parsing Templates list to open the creation page, where you can author rules, debug them online, and configure fields and advanced settings end to end.

## 1. Basic Information and Debug Data

- **Basic Information**: Enter the required `Template Name` and an optional `Template Description` (up to 128 characters; describing the applicable log format and business scenario helps teammates choose the right template).
- **Debug Data Source**: Select an existing Collection Item from the dropdown and click `Refresh` to pull live reported logs, or paste desensitized sample logs directly into the `Log Sample` input box to verify parsing results in real time.

## 2. Configuring Parsing Modes and Grok Syntax

The platform supports three parsing modes: **JSON**, **Delimiter**, and **Regular Expression**. When **Regular Expression** is selected, the **Grok Mode** toggle is enabled by default:

- **Why use Grok Mode**: Traditional regular expressions require writing verbose, hard-to-maintain named capture groups (such as `(?P<ip>...)`). Grok lets you compose semantic pattern blocks using `%{PATTERN:field_name}` to extract structured fields, greatly lowering the authoring barrier and improving readability. For example, given the following sample log:

```text
[10.0.12.24] 2026-12-14T17:30:05Z POST /api/v1/orders/create 200 42ms
```

With Grok Mode, you only need a single, highly readable expression:

```text
\[%{IP:client_ip}\] %{TIMESTAMP_ISO8601:req_time} %{WORD:http_method} %{URIPATH:request_path} %{NUMBER:status_code} %{NUMBER:latency_ms}ms
```

- **Autocomplete and definition preview**: With **Grok Mode** enabled, typing `%{` in the expression editor automatically opens the **Grok Pattern Autocomplete Panel**. Fuzzy-search built-in and custom patterns on the left while previewing the selected pattern's **Definition**, **Sample**, and **Output** in real time on the right. Use `↑ / ↓` to navigate candidates and press `Cmd + Enter` (`Ctrl + Enter` on Windows) to insert immediately.

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

> **Tip**: To write native Golang regular expressions, turn off the `Grok Mode` switch to return to standard regex input. When Grok Mode is enabled, you can also mix Grok syntax and standard regex within the same expression.

## 3. Online Debugging and Advanced Settings

After writing the parsing rules, click **Debug** (or **Parse** in JSON / Delimiter mode). The **Parsing Results → Field List** section below immediately displays the extracted structured fields and their sample values:

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

Once the extracted results match expectations, refine the fields and advanced options:

| Configuration Area | Supported Capabilities |
| - | - |
|  **Field List**  |  Switch between `Visible Fields`, `Hidden Fields`, and `Show Built-in Fields`; adjust each field's `Type` (`string`, `int`, `long`, `double`, `object`, etc.), `Tokenization Delimiters` (No Tokenization / Natural Language Tokenization / Custom Delimiters), or visibility state.  |
|  **Raw Log**  |  Choose to `Retain` or `Discard` the full raw log text (when retained, you can configure tokenization delimiters and case sensitivity).  |
|  **Designate Log Time**  |  Uses `Log Reporting Time` by default, or switch to `Designate Field as Log Time` with a matching time format to use the business timestamp as the search timeline.  |
|  **Failed Logs**  |  Choose whether to `Retain` or `Discard` logs that fail parsing so malformed logs are not unexpectedly lost.  |
|  **Dynamic JSON Fields**  |  (JSON mode) When enabled, newly appearing JSON fields are automatically merged into the `__ext_json` field and can be queried directly via `__ext_json.xxx`.  |
|  **Path Metadata**  |  Define supplemental metadata attached to log records for downstream filtering by metadata dimensions.  |

After verifying all settings, click **Submit** at the bottom to save the Parsing Template.

---

# 3. Grok Pattern Management

To standardize reusable atomic parsing rules, BKLog provides a dedicated Grok pattern library under **Manage → Parsing → Grok Management**.

![BKLog Grok Management (English)](media/en_16_manage_grok.png)

## 1. Built-in Patterns and Search

- **Comprehensive built-in library**: The platform ships with approximately **300** common log Grok patterns covering IP addresses (`IP`, `IPV4`, `IPV6`), timestamps (`TIMESTAMP_ISO8601`, `DATESTAMP`), networking and URIs (`URIPATH`, `URIPARAM`, `IPORHOST`), and popular middleware and frameworks (Nginx, Redis, PostgreSQL, Syslog, Ruby/Rails, etc.).
- **Search and filtering**: Search across `Name`, `Description`, `Updated By`, and `Definition`, and filter by `Source` (`Built-in` / `Custom`). Built-in patterns are system-maintained (read-only), while custom patterns can be **Edited** or **Deleted** at any time.

## 2. Creating and Debugging Custom Grok Patterns

When your business uses recurring log segments (such as a unified gateway prefix, internal order ID, or protocol header), you can abstract them into a custom Grok pattern for reuse across all Parsing Templates and Collection Items in the space:

1. Click **Create** in the upper-left corner of the **Grok Management** page to open the **Create Grok Pattern** drawer on the right.
2. Enter a **Name** (uppercase letters and underscores are recommended, e.g., `ORDER_ACCESS_LOG`) and a **Description**.
3. Write a regular expression or nest references to existing built-in/custom Grok patterns in the **Grok Definition (can reference other patterns)** editor (typing `%{` also triggers autocomplete and syntax highlighting).
4. Paste a test log into **Debug → Input Sample** below and click **Debug**. The system validates the syntax immediately and displays `Debug Succeeded` along with a table of extracted fields.
5. Click **Submit** to save. You can then reuse the pattern in any parsing rule via `%{ORDER_ACCESS_LOG}`.

![BKLog Grok Management (English)](media/en_16_manage_grok.png)

---

# 4. Using and Saving Parsing Templates in Collection Items

Parsing Templates integrate seamlessly with Collection Item parsing, supporting bidirectional workflows: **Use Template** and **Save as Template**.

## 1. Applying an Existing Parsing Template

When creating a new Collection Item (Step 3: Field Extraction) or editing an existing Collection Item's parsing configuration:

1. Turn on **Enable Parsing** and switch the rule mode from `Configure Parsing Rules Manually` to **Use Template**.
2. Click **+ Select Parsing Template** to open the template selector dialog.
3. On the left side of the dialog, filter by category tabs (`All Log Types` / `JSON` / `Delimiter` / `Regex`) or use the search box to find a template. Clicking any template displays its name, parsing method, description, and each output field's `Field Name`, `Type`, `Tokenization`, and `Sample Value` in the **Template Output Field Preview** panel on the right.
4. Click **Confirm** and save the Collection Item parsing configuration to apply the template immediately and bind the Collection Item to the template (future template updates can then be rolled out in bulk via **One-Click Sync** in the template list).

![BKLog Parsing Templates (English)](media/en_14_manage_parsing_templates.png)

## 2. Saving Parsing Rules as a Template

After debugging rules with **Configure Parsing Rules Manually** on a Collection Item's parsing page, click **Save as Template** at the bottom of the page, enter a `Template Name` and `Template Description`, and confirm. The current parsing mode (including Grok expressions), field list, and advanced settings are saved as a space-level shared Parsing Template ready for reuse by similar Collection Items.
