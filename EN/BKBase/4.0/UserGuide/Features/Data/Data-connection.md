## Data Connections

A data connection stores reusable settings for an external database, message queue, or REST API. Data sources use these settings to access external systems during ingestion. Data connections, data sources, and datasets are managed separately.

In the top navigation bar, select **`Data`**, then select **`Data Connections`** in the sidebar.

![Data connection list](../media/Data-connection-list.png)

### View data connections

The list shows each connection's display name, unique ID, type, number of linked data sources, and creation and modification details. You can edit or delete a connection from the list.

Check linked data sources before changing the host, port, authentication, or database scope. Changes can interrupt multiple ingestion tasks.

### Create a data connection

Use the creation button to open the form. Depending on your environment, supported types include MySQL, MongoDB, Kafka, and REST API.

![Available connection types](../media/Data-connection-types.png)

For a database connection:

1. Select the connection type.

2. Enter the display name and unique ID.

3. Add the platform's outbound IP addresses to the target system's allowlist as instructed on the page.

4. Enter the host, port, user name, password, database name, and character set.

5. Set the maximum number of connections, connection wait time, and query timeout as needed.

6. Select **`Test Connection`** to verify network access, authentication, and basic permissions.

7. Review the settings and submit.

MongoDB, Kafka, and REST API have different fields. Follow the selected form for authentication, connection parameters, and advanced settings.

### Configuration guidelines

- Use a dedicated account with only the permissions required for collection.
- Allow only the outbound addresses and ports required by the platform.
- Match connection limits, timeouts, and collection frequency to the source system's capacity.
- For REST API, define the request method, authentication, pagination, rate limits, retries, and response structure.
- For Kafka, check the brokers, topics, starting offsets, and authentication.
- A successful connection test verifies current network access and authentication. Validate the schema, data volume, and ongoing ingestion separately.

Enter passwords, tokens, authentication headers, private keys, and internal endpoints only in approved configuration forms. Keep them out of unsecured channels.

### Edit and reuse connections

Data sources can reuse existing connections. Before editing, review linked data sources, ingestion status, and the maintenance window. After editing, rerun the connection test and check the latest ingestion time and endpoint status for the linked data sources.

### Delete a data connection

Deleting a connection with linked data sources can interrupt ingestion. First migrate or stop those sources and decide how to handle the credentials in the external system.

> **Before deleting:** Verify the connection name and affected sources again in the final confirmation dialog.
