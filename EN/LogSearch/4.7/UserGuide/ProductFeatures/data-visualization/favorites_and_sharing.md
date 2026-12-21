# Query Favorites & Sharing

Log Search provides **Favorites** and **Favorites Panel** management capabilities, allowing you to organize frequently used log search queries, Index Sets, and Chart Analysis configurations into groups—supporting both one-click personal reuse and team-wide troubleshooting knowledge sharing through public groups.

## Creating and Updating Favorites

After configuring your query conditions in the search bar (supported in both UI mode and Statement mode), click the **Star (Favorite Current Query)** icon on the right side of the search bar to open the **New Favorite** dialog:

![BKLog Query Favorites (English)](media/en_08_retrieve_favorites.png)

- **Favorite Name**: Enter a clear, meaningful business name (for example, `Core API Timeout Troubleshooting` or `Gateway 5xx Error Summary`).
- **Group**:
  - **Personal Favorites (Visible only to you)**: Private to the currently logged-in user; ideal for temporary or personal troubleshooting queries.
  - **Public Group**: Select an existing shared business group or create a new one so all members within the same business space can view and reuse the query.
- **Index Set and Query Statement**: Automatically populates the currently selected Index Set and full query statement. Verify the details and click **Confirm** to save.

> Tip: When you modify the query conditions of an already selected favorite, clicking the favorite icon again allows you to **Overwrite** the existing favorite or **Save As** a new favorite, making it easy to iterate on or clone query templates.

## Managing the Favorites Sidebar

Click the **Favorites** icon in the upper-left corner of the **Explore** page to expand or collapse the left-hand **Favorites** sidebar at any time:

![BKLog Query Favorites (English)](media/en_08_retrieve_favorites.png)

- **Dual-Tab Categorization**: Separates saved queries into **Raw log** and **Chart Analysis** tabs at the top with live item counts.
- **Quick Search and Scope Filtering**:
  - Use the top search box to perform fuzzy search by favorite name.
  - Check **Current Index Set Only** to display only favorites associated with the currently selected Index Set, reducing visual clutter.
- **Group and Order Management**: Supports creating new groups, reordering groups, expanding/collapsing all groups, refreshing the list, and editing, moving, or deleting existing favorites.
- **One-Click Query Recall**: Click any favorite in the sidebar to automatically switch to its associated Index Set, populate its query conditions, and trigger a search immediately.
