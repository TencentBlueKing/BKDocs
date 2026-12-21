# Common Filter Fields

To reduce the effort of repeatedly typing and configuring frequently used filter fields, Log Search provides **Common Filter Fields (Set filter / Pinned Filters)**. You can pin your most frequently used troubleshooting fields (such as `serverIp`, `path`, business module, or environment tag) directly below the search box for instant autocomplete filtering.

## Enabling and Configuring Pinned Filters

1. Click the **Filter Settings** icon on the right side of the search bar to expand the pinned filters bar below the query box.
2. Click the **Set filter** button on the left to open the dual-column field selector.
3. Search for or select the fields you want to pin from the **Available** list to move them to the **Pinned Filters** list on the right (supports **Add All** and **Clear**), then click **Confirm** to apply:

![BKLog Common Pinned Filters (English)](media/en_06_retrieve_pinned_filters.png)

## Filtering with Pinned Filters

Once configured, the selected fields remain pinned as standalone filter items beneath the search box:

![BKLog Common Pinned Filters (English)](media/en_06_retrieve_pinned_filters.png)

- **Value Autocomplete & Multi-Select**: Click the **Select or Enter** input box for any pinned field to view autocomplete suggestions for valid values within the current time range. You can pick from the dropdown or manually enter multiple values.
- **Switch Operators**: Click the operator symbol (such as `=`) between the field name and input box to switch operators as needed (for example, `!=`, contains, does not contain).
- **One-Click Clear**: Click the clear icon at the far right of the pinned filters bar to reset all entered filter values while keeping your pinned field layout intact.

## Rules and Usage Notes

- **Persistence Scope**: Pinned filter configurations are saved independently per **User + Index Set**, allowing you to maintain tailored high-frequency filter fields for each Index Set.
- **Combination Logic**:
  - Pinned filter conditions are combined with the main query bar conditions (UI or Statement mode) using **`AND`** logic.
  - Multiple values entered within the same pinned filter field are combined using **`OR`** logic by default.
- **Collapsing and Removing**: Click the filter settings icon on the right side of the search bar at any time to expand or collapse the pinned filters bar. To remove a pinned field, click **Set filter** again, remove the field from the right-hand list (or click **Clear**), and confirm to save.
