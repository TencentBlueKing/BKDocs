## Datasets

**Datasets** is the central entry point for project data assets. Once ingested data is cleaned and loaded or computed output is written to storage, the resulting tables can be queried, analyzed, or referenced by downstream tasks.

In the top navigation bar, select **`Data`**, then select **`Datasets`** in the sidebar.

![Dataset list](../media/Data-set-list.png)

### View datasets

Filter datasets in the left pane by source or use. Available views include all datasets, cleaning output, computation output, direct mappings, virtual joins, and favorites. The list on the right shows:

- Dataset name, result table ID, and storage type.
- Numbers of fields and related tasks, and the data source.
- Creation and modification details.
- Actions such as **`Data Query`** and **`Analysis`**.

Search by table name or alias. Before using a dataset, verify the result table ID, source, storage type, and last modification time. Similarly named datasets may use different business definitions.

### Create a dataset

Use the creation button to choose one of four methods.

![Dataset creation methods](../media/Data-set-create-modes.png)

- **Direct Mapping** maps an external physical table to a dataset one-to-one for computation or analysis without copying the raw data.
- **Virtual Join** saves join logic between compatible datasets as a reusable virtual dataset.
- **Ingest, Clean, and Load** collects data from a data source, cleans it, and configures storage for the resulting dataset.
- **Compute and Load** creates a new result table from the output of a real-time or batch computation task.

Direct mapping requires a working data connection. Cleaning and loading require a data source and storage. Computing and loading require a task, compute resources, and target storage.

### View dataset details

Select a dataset name. The left pane shows storage type, source, tags, notes, confidentiality level, and creation and modification details. The right pane provides data preview, schema, data analysis, and related tasks.

#### Data preview

Use **Data Preview** to spot-check recent data. The preview typically shows a limited number of rows and offers refresh or query options.

Check the confidentiality level and field contents first. Keep raw records containing account names, phone numbers, identity document numbers, internal addresses, or other sensitive information out of unsecured channels.

#### Schema

**Schema** shows field names, display names, types, descriptions, and data classifications. Search for fields or filter by dimensions or measures.

![Dataset schema](../media/Data-set-fields.png)

The schema is the contract between queries, cleaning tasks, and computation tasks. Check that:

- Field names and types match upstream output.
- Display names, descriptions, and classifications are accurate.
- Time fields, business keys, and sensitive fields are clearly defined.
- The fields you plan to change are safe to update given downstream dependencies.

#### Data analysis

Use **Data Analysis** to inspect field distributions and data quality. Available features depend on the dataset, storage type, and permissions. Verify business definitions separately.

#### Related tasks

**Related Tasks** lists objects that consume or produce the dataset. Filter by dashboard, computation task, or cleaning task.

![Related dataset tasks](../media/Data-set-related.png)

Before editing field definitions, changing storage, or deleting a dataset, review related tasks and downstream consumers to assess the impact on queries, computations, and dashboards.

### Query and analyze data

Select **`Data Query`** in the list to open the result table in **Explore**. Select **`Analysis`** to open the business analysis view. Available actions depend on data permissions and storage type.

> **Before deleting:** Review related tasks, data permissions, and downstream dependencies. Verify the target dataset in the confirmation dialog.
