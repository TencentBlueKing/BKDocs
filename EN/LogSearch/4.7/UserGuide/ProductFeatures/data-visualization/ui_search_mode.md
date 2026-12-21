# UI Search Mode

**UI Search Mode** lets you construct queries through visual selection and condition tags, lowering the barrier to Lucene syntax and making it ideal for daily high-frequency troubleshooting and flexible multi-condition combinations.

## Adding Query Conditions

Click the **+ Add Condition** button on the left side of the query bar (or press `/` directly in the input box) to open the condition configuration panel. The entire panel supports efficient keyboard-only navigation: `↑ / ↓` to move the cursor, `Enter` to select a field, `Esc` to close the panel, and `Cmd + Enter` to submit the query directly.

![BKLog UI Search Mode - Add Condition (English)](media/en_02_retrieve_ui_mode.png)

Adding a condition follows three steps—**Select Field → Select Operator → Enter or Select Search Value**. Supported capabilities vary by field type:

### Full-text Search

- **How to Use**: Select **Full-text Search** on the left side of the panel, or click directly in the query bar input area, type your keywords, and press `Enter`. The system matches the keywords across all field values.
- **Supported Operators**: Contains.

### Text Field Search (`t`)

- **Description**: Text fields (such as `log`) are tokenized fields that only support manual input and **do not provide field value auto-complete**.
- **Supported Operators**: Contains, Does not contain, Exists, Does not exist.
- **Wildcard Mode**: When your input includes `*` or `?`, check **Use Wildcards** to enable fuzzy wildcard matching; uncheck it to perform exact text matching.
- **Multi-Value Logic**: When entering multiple values in a single condition, use **Group Relation** to switch freely between `AND` and `OR`.

### String Field Search (`Str`)

- **Description**: The system automatically fetches valid field values within the selected time range for type-ahead suggestions, while also supporting direct manual input.
- **Supported Operators**: `=`, `!=`, Contains, Does not contain, Exists, Does not exist.

### Numeric Field Search (`#`)

- **Description**: Fetches valid field values within the target time range for suggestions, or accepts manually entered numeric values.
- **Supported Operators**: `=`, `!=`, `<`, `<=`, `>`, `>=`, Exists, Does not exist.

### IP Selector

For host and service instance logs, you can use the IP Selector component to quickly filter target host logs by business topology, static IP, or dynamic group.

### Quick Type-Ahead Suggestions

When typing keywords directly in the blank area of the query bar, the dropdown automatically suggests matching field names (Keys). Select a field to quickly convert it into a key-value condition, or press `Enter` directly to run a full-text search. (Note: Text and Time fields do not support field value auto-complete.)

## Showing/Hiding, Editing, and Collapsing Conditions

Submitted search conditions appear as tags in the query bar for effortless refinement:

- **Click to Edit**: Click any condition tag to modify its operator and search values.
- **Temporarily Hide**: Toggle an individual condition to hidden (inactive without deleting it) and click again to re-enable it—ideal for A/B comparison during troubleshooting.
- **Delete**: Remove the condition tag in one click.
- **Multi-Condition Folding**: When many conditions are present, the query bar automatically collapses overflow tags into a `+N` badge; hover over it to inspect all condition details in a tooltip.

## Common Quick Actions

- **Set filter (Pinned Filters)**: Click the filter configuration icon on the right side of the query bar to pin high-frequency fields (such as `serverIp` or `path`) below the query bar for quick dropdown selection. Pinned filters combine with top query conditions using `AND`, while multiple values within the same field combine using `OR` (see [Common Filter Fields](common_filters.md)):

![BKLog UI Search Mode - Add Condition (English)](media/en_02_retrieve_ui_mode.png)

- **Copy and Clear**: Click the copy icon on the right to copy the Lucene query statement equivalent to your current UI conditions in one click; click the clear icon to remove all conditions.
- **Favorites**: Click the star icon to save the current query to personal Favorites or a shared team group. When editing an existing favorite, you can choose **Overwrite** or **Save As** (see [Favorites](favorites_and_sharing.md)).
