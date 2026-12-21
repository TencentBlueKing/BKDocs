# Query Syntax Mode

**Query Syntax Mode (`[/]`)** is designed for developers and SREs familiar with Elasticsearch QueryString / Lucene syntax, offering unrestricted expression input, smart auto-complete, AI semantic parsing, and real-time syntax error correction. For complete syntax rules and regular expression details, see the [Query Syntax Guide](query_string.md).

## Syntax Auto-Complete and AI Parsing

Click the mode switch button on the left side of the query bar to switch to **`[/]`**, then enter Lucene query statements directly:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

- **Guided Query Auto-Complete**: As you type, the system automatically presents completion suggestions in the sequence **Key (field name) → Operator → Value (field value)** (for instance, after entering a field name, it suggests `:` for equals a value and `*` for exists in any form). The dropdown also matches relevant personal Favorites and provides a direct **Query Syntax** link in the top-right corner.
- **`⌘ + ↵` AI Parse**: To quickly convert natural language or semi-structured criteria into standard query syntax, use **`⌘ + ↵ AI Parse`** at the top of the panel (or press `Tab` to switch to [AI Search Mode](search_modes.md)).
- **Standard Workflow**: Enter field name (Key) → enter operator → enter field value (Value) → enter logical operator (`AND` / `OR` / `AND NOT`) → press `Enter` to submit. Typing keywords without specifying a field defaults to full-text search.

## Logical Operators and Keyword Escaping Enhancements

The platform supports three logical operators—`AND`, `OR`, and `AND NOT`—and includes compatibility enhancements for common writing pitfalls:

| Enhancement | Standard Syntax | Compatible Syntax Example |
| --- | --- | --- |
| Case-insensitive logical operators | `log: 123 AND path: /tmp AND time: 12763213987` | `log: 123 and path: /tmp AND time: 12763213987` |
| Direct comparison on numeric fields | `num:>5 and phone:>213` | `num>5 and phone>213` |

## Real-Time Syntax Error Correction

If the query expression contains syntax errors (such as unclosed quotes, mismatched parentheses, or malformed operators), the query box highlights the error location and displays a specific explanation. Click the **Replace** button next to the prompt to fix it in one click.

## Common Quick Actions

- **Copy and Clear**: Click **Copy** on the right side of the query bar to copy the current query statement in one click; click **Clear** to erase all input.
- **Set filter (Pinned Filters)**: Works seamlessly with the pinned filter bar below the query box. Pinned filters combine with the top query statement using `AND`, and multiple values within a single pinned field combine using `OR` by default (see [Common Filter Fields](common_filters.md)).
- **Favorites**: Click the star icon on the right side of the query bar to save the current statement to personal Favorites or a team group. When editing an existing favorite, you can choose **Overwrite** or **Save As** (see [Favorites](favorites_and_sharing.md)).
