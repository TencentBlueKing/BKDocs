# Grep Search Mode

To align with how developers troubleshoot logs in a terminal, BlueKing Log Platform (BKLog) offers **Grep Search Mode** in specific scenarios / gray-release environments, allowing you to iteratively filter raw text logs using Linux-style `grep` commands and pipe syntax.

## Prerequisites and Limitations

As a specialized search mode tailored for fine-grained text filtering, Grep Search Mode becomes available once the following conditions are met:

- **Data Volume Limit**: You must first narrow the log results within a bounded volume using the time range or standard search conditions. If the current dataset is too large, the switch button is disabled with the message *"Data range is too large; please filter to narrow the scope."* After switching, your prior filter conditions automatically appear as pinned filters beneath the input box.
- **Text Field Requirement**: Grep search operates on `text`-type fields and targets the `log` field by default. If the Index Set does not contain a `log` field, the system automatically selects another `text` field. If no `text` field exists, you will be prompted to adjust field types before using this mode.

## Supported Grep Syntax

- **Implicit `grep` Prefix**: You can type flags and search patterns directly (e.g., `-v "error"`), and the system automatically prepends `grep`.
- **Common Flags**: Supports `grep -i` (case-insensitive), `-v` (invert match / exclude), and `-e` (extended regular expressions, equivalent to `egrep`).
- **Pipe Chaining**: Supports chaining multi-stage filters with the pipe operator `|`, for example: `grep "03-01" | grep "timeout"`.

## Interface and Interaction Guide

### 1. Query Input

The top input box lets you write Grep pipeline expressions directly against the specified text field (default: `log`), with keyboard shortcut support for quick focus:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

### 2. Query Highlighting and Manual Highlighting

- **Query Condition Highlighting**: Automatically highlights terms matched by your Grep expression (for example, running `grep "03-01" | grep "timeout"` highlights both `03-01` and `timeout` in the results).
- **Manual Highlighting**: Configure additional highlight terms in the Highlight area on the right, supporting **Case-sensitive**, **Exact Match**, and **Fuzzy Match** modes. When a single highlight term is configured, use the navigation buttons to jump directly to the next match:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

### 3. Streaming Log Display

The results area renders raw log lines in a terminal-like view and supports iterative secondary filtering with Grep conditions, with incremental scroll loading (500 entries per page by default):

![BKLog Contextual Search (English)](media/en_25_retrieve_contextual.png)
