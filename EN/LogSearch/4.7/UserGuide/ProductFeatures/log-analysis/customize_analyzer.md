# Custom Tokenization & Case Sensitivity

In Log Search, Lucene uses **Natural Language Tokenization** by default (splitting words according to standard English grammatical boundaries). However, operational and application logs frequently contain file paths, error codes, underscore-separated identifiers, or hyphenated hostnames (such as `sshd_config.1`, `log_level`, and `10.0.12.24`). Natural language tokenization may treat these strings as a single unbroken word, preventing exact substring keyword matches.

With BlueKing Log Platform (BKLog)'s **Custom Tokenization** and **Case Sensitivity** settings, you can flexibly define splitting rules and case-matching behavior for the raw log or for individual structured fields to meet precise search requirements across complex log formats.

---

# 1. Core Concepts

## 1. Tokenization

A tokenizer splits a string of log text into discrete segments according to specified rules, with each segment called a **Token**. Tokenization rules directly determine the matching granularity during log searches:

| Sample Text | Natural Language Tokenization | With Custom Delimiters (`_`, `.`, etc.) Added | Search Impact |
| --- | --- | --- | --- |
| `sshd_config.1` | Split into `sshd_config.1` (whole token) | Split into `sshd`, `config`, `1` | Searching `config` does not match under default settings; adding `_` and `.` allows direct matches on `config`. |
| `/etc/ssh/sshd_config` | Split into `etc`, `ssh`, `sshd_config` | Split into `etc`, `ssh`, `sshd`, `config` | Enables flexible search by module or configuration name. |
| `app-node-01` | Treated as a single token unless `-` is a delimiter | Split into `app`, `node`, `01` when `-` is included | Lets you choose between exact full-hostname matching and prefix/index token matching. |

## 2. Case Sensitivity

Controls whether searches strictly distinguish between uppercase and lowercase letters, improving match precision for log keywords, business codes, and similar values:

> **Case Sensitivity Matching Notes**
>
> - **Case Sensitivity Enabled**: Queries strictly distinguish letter case. For example, if a log contains `ERROR`, searching `ERROR` matches while searching `error` returns no results.
> - **Case Sensitivity Disabled (Default)**: Queries ignore letter case. Searching either `ERROR` or `error` matches logs containing `ERROR`.

## 3. Raw Log (`log` Field)

By default, the platform retains the raw log, storing the full original text of each reported log in the built-in `log` field.
- If you choose **Retain Raw Log**, you can configure tokenization delimiters and case sensitivity directly on the `log` field.
- If you choose **Discard Raw Log** (to save storage space), you must enable Field Extraction to output the fields you need to search, and then configure tokenization strategies per field.

---

# 2. Configuration Methods

Open the parsing configuration page through either of the following entry points to configure tokenization and case sensitivity for the raw log and parsed fields:
- **Collection Item level**: `Manage → Ingestion → Log Collection` (Actions column `⋮ → Parsing`) or `Manage → Parsing → Parsing List` (click `Edit`)
- **Template level**: `Manage → Parsing → Parsing Templates` (configure when creating or editing a template to reuse across multiple Collection Items)

## 1. Configuring the Raw Log (`log` Field)

In the **Advanced Settings → Raw Log** section at the bottom of the parsing page:

1. Select **Retain** for Raw Log to expand the `Tokenization Delimiters` and `Case Sensitivity` options below.
2. **Tokenization Delimiters** supports two modes:
   - **Natural Language Tokenization (Default)**: Automatically tokenizes text using standard natural language rules.
   - **Custom**: Displays a delimiter input field pre-populated with `@&()='",;:<>[]{}/ \n\t\r\\`, where you can add or remove characters to match your log characteristics.
3. To enforce case-sensitive queries, check **Case Sensitivity** on the right.

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

## 2. Independent Configuration per Parsed Field

After enabling Field Extraction and debugging your structured fields, you can configure each field independently in **Parsing Results → Field List**:

- **Supported types**: Tokenization and case sensitivity can only be enabled on fields of type **`string`**. Numeric and object types (`int`, `long`, `double`, `object`, etc.) do not support tokenization and display `Not Required` in the list.
- **Enabling Natural Language Tokenization**: Click the **Tokenization Delimiters** column of a target `string` field to open the configuration popover, toggle on **Tokenization** (which defaults to **Natural Language Tokenization**), and optionally toggle **Case Sensitivity**. Click **Confirm**, and the cell displays the active policy (for example, `Natural Language Tokenization / Case Sensitive: No`).

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

- **Configuring Custom Delimiters and Case Sensitivity**: In the configuration popover, switch the delimiter mode to **Custom**. The system automatically populates the default delimiter set:

```text
@&()='",;:<>[]{}/ \n\t\r\\
```

You can add or remove any delimiter characters as needed (for example, adding `_`, `.`, or `-`), toggle **Case Sensitivity** if required, and click **Confirm** to save the field's configuration. Each field is configured independently and can use its own set of delimiters.

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

> **Editing Tip**: When customizing delimiters, be sure to keep the **space character** (there is a space between `/` and `\n` in the default character set). Most text logs rely on whitespace to separate tokens; accidentally removing the space prevents sentences from being split on whitespace.

---

# 3. Search Behavior and Best Practices

## 1. Tokenization Display on the Explore Page

Once configured and new logs are ingested, open the **Explore** page to inspect log entries. The log text is segmented into interactive tokens according to each field's active tokenization rules:
- Hover over the log text to visually inspect token boundaries.
- Click any token to open a quick-action menu supporting **Copy**, **Highlight**, **Add to Current Search**, **Exclude from Current Search**, or **New Search**, significantly speeding up troubleshooting.

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

## 2. Common Recommendations

- **Tailor settings to field characteristics**:
  - **Enumerations / Identifier fields** (such as `service_name`, `trace_id`, `status`, `client_ip`): Keep **No Tokenization** to enable exact matching, aggregations (TopN / Chart Analysis), and lower inverted index overhead.
  - **Log body / File path / Stack trace fields** (such as `log`, `body`, `request_path`, `error_msg`): Enable **Tokenization**, and choose `Natural Language Tokenization` or `Custom` delimiters based on your log formatting conventions.
- **Effective scope of changes**: Tokenization rules and case sensitivity are stored as underlying index mapping configurations. After saving changes, the new rules apply only to **newly ingested data or newly rolled-over indices** and do not retroactively alter how historical logs are tokenized.
