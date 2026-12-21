# Search Modes

To accommodate different user habits and troubleshooting complexity, Log Search provides four query modes—**UI Search Mode**, **Query Syntax Mode (Lucene)**, **AI Search Mode (`Tab`)**, and **Grep Search Mode**—allowing you to switch seamlessly based on your scenario.

## Comparison of the Four Search Modes

| Search Mode | Switch Entry / Shortcut | Best Suited For | Details |
| --- | --- | --- | --- |
| **UI Search Mode** | Switch the left side of the query bar to `UI`, or press `/` | Beginners or high-frequency point-and-click troubleshooting with visual conditions and no syntax memorization | [UI Search Mode](ui_search_mode.md) |
| **Query Syntax Mode** | Switch the left side of the query bar to `[/]` | Developers and SREs familiar with Lucene / ES QueryString syntax who need complex boolean, range, fuzzy, and regex combinations | [Query Syntax Mode](query_syntax_mode.md) |
| **AI Search Mode** | Click **AI Mode** on the right side of the query bar, or press `Tab` | Rapidly describing complex troubleshooting intent in natural language, automatically translated into query conditions and time ranges by AI | See details below |
| **Grep Search Mode** | Switch after narrowing data to a bounded scope (gray-release / specific scenarios) | Developers accustomed to filtering raw text iteratively with Linux CLI `grep` pipelines | [Grep Search Mode](grep_search_mode.md) |

## AI Search Mode (`Tab`)

The redesigned query bar includes a built-in **AI Mode** that lets you initiate log searches directly in natural language, greatly lowering the learning curve for complex field names and Lucene syntax:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

- **Quick Entry and Exit**: Click the **AI Mode** button on the right side of the query bar, or press `Tab` in the input box, to switch into the purple-bordered AI input state. Press `Tab` again at any time to return to standard search mode.
- **Natural Language Querying**: Simply describe what you want to investigate along with the time window (for example: `Find error logs from the last 3 days`), then click the send button on the right or press `Enter`. The system automatically interprets your request against the current Index Set schema and generates the corresponding query statement and time range.
- **Integration with Query Syntax Mode**: When typing natural language or partial query fragments in `[/]` Query Syntax Mode, you can also use the `⌘ + ↵ AI Parse` shortcut in the dropdown panel to help generate a standard query statement.

## Common Quick Actions Across Modes

On the right side of the query bar, the platform provides a unified set of high-frequency shortcuts available across all modes:

- **Copy**: Copy the complete query statement for the current search in one click, making it easy to share or paste into alert policies and dashboards.
- **Clear**: Remove all search conditions from the query bar in one click.
- **Set filter (Pinned Filters)**: Expand or collapse the **Set filter** area beneath the query box to pin frequently used fields as persistent filter controls (see [Common Filter Fields](common_filters.md)).
- **Favorites**: Click the star icon to save the current query conditions to personal Favorites or a shared team group for one-click reuse (see [Favorites](favorites_and_sharing.md)).
