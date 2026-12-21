# Index Set Management

## I. What Is an Index Set

In BlueKing Log Platform (BKLog), an **Index Set** organizes and manages unified search entry points to address three core needs:

1. **Unified Search Across Multiple Collection Items**: Group multiple Collection Items belonging to the same business or microservice call chain into a single Index Set for one-click combined search on the Explore page.
2. **Ingesting BKBase Logs**: Connect Elasticsearch result tables already parsed or stored in BKBase to BKLog for unified search and analysis.
3. **Ingesting Third-Party ES Cluster Logs**: Directly connect existing self-hosted, DBA-managed, or cloud-hosted Elasticsearch indices into BKLog without re-collecting logs.

Navigate to **Manage → Ingestion → Log Collection** in the top navigation bar. The left pane displays the **Index Set List**, and the right pane displays the corresponding **Collection Item List**.

![BKLog Collection Items & Index Sets (English)](media/en_09_manage_collection_list.png)

## II. Creating an Index Set (Cross-Item Unified Search)

When you want to aggregate multiple Collection Items by service domain or business module, create an Index Set directly from the left pane of the workspace:

1. Click the **+** button above the left-hand **Index Set List**, enter an **Index Set Name**, and click **Confirm** to finish creating it.
2. When creating or editing a Collection Item, select that Index Set under **Basic Info → Index Sets** to group multiple Collection Items under the same Index Set for unified management and search.

![BKLog Collection Items & Index Sets (English)](media/en_09_manage_collection_list.png)

## III. Ingesting Third-Party Logs (BKBase / Third-Party ES)

In the **Log Collection** workspace, click **+ Collection Item** to enter Step 1 (**Index Set Category**). Under **Third-Party Logs**, choose `BKBase Log Ingestion`, `Third-Party ES Log Ingestion`, or `Custom Reporting Log` as needed.

![BKLog New Collection Item Wizard (English)](media/en_10_manage_collection_wizard.png)

### 1. BKBase Log Ingestion

Applies to result tables already stored in Elasticsearch on BKBase:

1. Select **BKBase Log Ingestion** in Index Set Category and click **Next**.
2. Enter a **Collection Name** and optionally assign **Index Sets**.
3. In the **Data Source** section, click **+** to select authorized BKBase result tables under your business (multiple result tables are supported). The platform automatically retrieves field lists and data types.
4. Verify the **Field Settings** below (time field, time format, etc.) and click **Submit** to complete integration.

![BKLog New Collection Item Wizard (English)](media/en_10_manage_collection_wizard.png)

### 2. Third-Party ES Log Ingestion

Applies to self-hosted or externally managed Elasticsearch cluster logs:

1. **Register the ES Cluster**: First navigate to **Cluster → Cluster Management** in the left menu, click **New** on the **ES Cluster** tab to enter the cluster address, port, protocol, and authentication details, and pass the **Connectivity Test** (see How to Switch to a Dedicated ES Cluster).

![BKLog ES Cluster Management (English)](media/en_22_manage_es_cluster.png)

1. **Create a Third-Party ES Collection Item**: Click **New Index Set** in the cluster's Actions column, or choose **Third-Party ES Log Ingestion** via **Log Collection → + Collection Item** and proceed to Step 2.
2. Enter the **Collection Name**, select the registered **Cluster** under **Data Source**, click **+** to enter target ES index names (supports wildcards for daily rolling indices, such as `app-logs-*`), preview matched indices and the time field, and click **Submit**.

![BKLog New Collection Item Wizard (English)](media/en_10_manage_collection_wizard.png)

## IV. Exploring Index Set Logs

Once connected, open **Explore** from the top navigation bar (or click **Explore** in the Collection Item's Actions column), select the target Index Set from the top-left dropdown, and analyze logs using UI / Lucene / Grep query modes. See [Explore](../data-visualization/query_log.md) for details.

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)
