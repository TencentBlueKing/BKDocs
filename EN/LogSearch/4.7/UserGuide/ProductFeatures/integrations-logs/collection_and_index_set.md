# Collection & Index Set Management

Log Collection configuration management is the central entry point in BlueKing Log Platform (BKLog) for managing log ingestion and grouped search. Navigating to **Manage → Ingestion → Log Collection** opens a two-column workspace with the **Index Set List** on the left and the **Collection Item List** on the right, providing one-stop management for host, container, and third-party log ingestion, operations governance, and Index Set organization.

> **Core Concepts**
>
> - **Collection Item**: Represents the specific ingestion configuration for a single data source (such as application logs on a group of hosts, standard output from a container workload, a BKBase result table, or a Custom Reporting channel). Once created, a Collection Item can immediately be queried on its own.
> - **Index Set**: Represents a logical grouping of multiple Collection Items for unified search **across storage clusters, ingestion types, and businesses/spaces**. A single Collection Item can be associated with multiple Index Sets at the same time.

![BKLog Collection Items & Index Sets (English)](media/en_09_manage_collection_list.png)

---

# I. Collection Item Management

Click **All Collection Items** at the top of the left-hand Index Set list to view every Collection Item in the current space and perform creation, filtering, tag governance, detail inspection, and daily operations.

## 1. Collection Item List, Filtering & Search

The top toolbar and table headers provide multi-dimensional lookup and view customization to help locate target Collection Items quickly at scale:

- **Multi-dimensional Sorting**: Sort ascending or descending by `Collection Name`, `Daily Usage`, `Total Usage`, `Retention Period`, `Updated At`, or `Created At`.
- **Multi-field Search**: Entering keywords in the search box matches across `Data ID`, `Collection Name`, `Data Name`, `Storage Cluster`, and `Storage Name`.
- **Column Filtering & Custom Columns**: Columns such as `Storage Cluster / Retention Period`, `Ingestion Type`, `Tags`, `Collection Status`, `Index Sets`, and `Log Type` support direct filtering. Click the settings icon (⚙) in the top-right corner of the Actions column to show or hide columns on demand (core columns are shown by default; additional columns include Storage Name, Collection Status, Last Updated, Index Sets, Log Type, Creator/Created At, etc.).
- **Quick Tag Management**: Hover over the `Tags` column of a row to edit tags inline or click `+ Add Tag`. Configured tags automatically sync to the Index Set selector on the Explore page for quick filtering by business, cluster, or environment.

| Column | Description |
| --- | --- |
| **Collection Name / Data Name** | Displays the collection type icon, Collection Item name, `[Data ID]`, and Data Name; incomplete configurations are marked `Incomplete`. Click the name to open the **Collection Details** page. |
| **Daily Usage / Total Usage** | Displays the volume of logs added today and the cumulative storage currently used by the Collection Item, supporting capacity planning and cost visibility. |
| **Storage Cluster / Retention Period** | Displays the target storage cluster name and the data retention period in days. |
| **Ingestion Type** | Identifies the data source type (e.g., Host Log, Container Standard Output, Container File Collection, Custom Reporting, BKBase, etc.). |
| **Tags** | Custom classification tags for the Collection Item; supports inline addition/removal and syncs with filters on the Explore page. |
| **Storage Name / Collection Status / Index Sets** | Expandable via the column settings icon in the top right to view the underlying index storage name, runtime status (Normal / Abnormal / Disabled), and associated Index Sets. |

## 2. Creating a Collection Item & Ingestion Types

Click **+ Collection Item** in the upper-left corner of the list to launch the standardized 4-step onboarding wizard: **① Index Set Category → ② Collection Configuration → ③ Field Extraction → ④ Storage**.

In Step 1 (**Index Set Category**), all ingestion methods are organized into three categories—**Host Collection**, **Container Collection**, and **Third-Party Logs**—spanning 7 ingestion types:

![BKLog New Collection Item Wizard (English)](media/en_10_manage_collection_wizard.png)

| Category | Ingestion Type | Applicable Scenarios & Core Capabilities |
| --- | --- | --- |
| **Host Collection** | **Host Log** | Collects text log files from Linux / Windows hosts; supports custom log paths, leading-line regex (multiline log merging), and filter conditions. |
| | **Windows Events Log** | Collects Windows host system event logs (such as Application, System, Security, and other event channels). |
| **Container Collection** | **File Collection** | Collects log files from specified paths inside Kubernetes containers; supports matching by Cluster, Namespace, Workload, or Pod Label. |
| | **Standard Output** | Collects Kubernetes container standard output (`stdout` / `stderr`) out of the box with no intrusion into application log paths. |
| **Third-Party Logs** | **BKBase Log Ingestion** | Directly connects pre-parsed or processed result tables in BKBase, avoiding duplicate storage. |
| | **Third-Party ES Log Ingestion** | Directly connects existing external Elasticsearch clusters and indices to gain unified BKLog search and alerting capabilities. |
| | **Custom Reporting Log** | Actively pushes log data via standard OpenTelemetry / HTTP protocols; ideal for agentless or serverless scenarios. |

> **Tip**: For detailed configuration parameters, reporting protocols, and onboarding examples for each data source, see the sibling documentation under "Log Ingestion / Log Data Ingestion".

## 3. Collection Item Details & Daily Operations

- **View Collection Details**: Click any Collection Item name in the list to open its details page, where you can view **Configuration Info**, **Collection Status** (deployment and runtime status per host/container), **Field Info**, **Data Storage**, **Data Status**, and **Usage Details**.
- **Quick Operations**: The Actions column on the right provides shortcuts for frequent operations; click `⋮` to expand additional options:

![BKLog Collection Items & Index Sets (English)](media/en_09_manage_collection_list.png)

| Action | Description |
| --- | --- |
| **Explore** | Jumps directly to the Explore page with the current Collection Item pre-selected for quick real-time log troubleshooting. |
| **Edit** | Modifies basic information, collection targets, path rules, associated Index Sets, and other settings. |
| **Log Parsing** | Opens Field Extraction settings to parse raw logs into structured fields via JSON, Delimiter, Regular Expression, etc., improving search and analysis efficiency. |
| **Log Desensitization** | Configures masking rules for sensitive fields (such as phone numbers, ID numbers, and tokens) to ensure query compliance and data security. |
| **Storage Settings** | Adjusts storage parameters such as Storage Cluster, Retention Period, Shards, and Replicas. |
| **Clone** | Copies the current Collection Item's configuration with one click to quickly create a similar Collection Item. |
| **Disable / Enable** | Pauses or resumes data collection for this Collection Item. |
| **Delete** | Removes an unused Collection Item. **Note**: To prevent accidental deletion, active Collection Items cannot be deleted directly—you must **Disable** them first. |

---

# II. Index Set Management

When troubleshooting a complete business request requires viewing logs across multiple services, clusters, or even different ingestion types (e.g., gateway host logs + application container stdout + BKBase logs), you can group related Collection Items into an **Index Set** for unified search and permission management.

The left-hand **Index Set List** supports the following common operations:
- **Search & Collapse**: Use the top search box to quickly filter Index Sets by name; click the collapse button on the sidebar edge to hide the left panel and expand the list view.
- **Rename & Delete**: Hover over or select any Index Set and click the `⋮` menu on the right to **Rename** or **Delete** it (deleting an Index Set does not delete the underlying data of its associated Collection Items).

## 1. Creating an Index Set

Click the **+** button in the upper-left corner of the left-hand Index Set list, enter an Index Set name in the dialog, and click **Confirm** to create an empty Index Set.

![BKLog Collection Items & Index Sets (English)](media/en_09_manage_collection_list.png)

## 2. Associating Collection Items with an Index Set

The platform provides two ways to add Collection Items to an Index Set, depending on your preferred workflow:

### Method 1: Batch Management Inside an Index Set (Recommended)

1. Select the target Index Set in the left-hand Index Set list to switch the right pane to that Index Set's view.
2. Above the list, the **Manage Associated Collection Items** button and an **Ownership** filter bar appear (supporting `All`, `Current Space`, and `Associated Spaces` to inspect cross-space aggregated sources).

![BKLog Collection Items & Index Sets (English)](media/en_09_manage_collection_list.png)

3. Click **Manage Associated Collection Items** to open the configuration dialog:
   - On the left, search by `Data ID`, `Collection Name`, or `Storage Name`, optionally check `Hide No Data / Disabled` to filter out inactive items, and select the Collection Items to include.
   - On the right, **Association Preview** displays the live count and list of selected Collection Items, supporting individual removal or one-click reset.
   - Review your selection and click **Save** to apply.

![BKLog Collection Items & Index Sets (English)](media/en_09_manage_collection_list.png)

### Method 2: Assigning Index Sets When Creating or Editing a Collection Item

In Step 2 (**Collection Configuration → Basic Info**) when creating or editing a Collection Item, use the **Index Sets** dropdown to select one or more Index Sets to associate. If the desired Index Set does not exist yet, click **+ New Index Set** at the bottom of the dropdown to create and bind it in place.

![BKLog Collection Items & Index Sets (English)](media/en_09_manage_collection_list.png)

## 3. How Index Sets Appear on the Explore Page

Once configured, open the **Explore** page and click the Index Set dropdown selector at the top to use your organized Index Sets:

- **Multiple Selection Modes**: The top bar supports `Single Select`, `Multi-Select` (for ad-hoc combined queries), `History`, and `Favorites`, along with keyword search and a `Hide No Data` filter.
- **Synced Tag Filtering**: Tags configured in the Collection Item list appear above the selector; click a tag to quickly filter matching Index Sets or Collection Items.
- **Expandable Index Set Hierarchy**:
  - Click an Index Set name to search aggregated logs across **all associated Collection Items** in that Index Set.
  - Click the expand arrow (`▸` / `▾`) to the left of an Index Set to view all its associated `[Collection Items]`, making it easy to verify scope or click an individual Collection Item for targeted search.

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)
