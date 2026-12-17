## Resource Management

Use **Resources** to manage compute and storage clusters available to the project. Compute resources provide CPU and memory for workloads such as real-time and batch processing. Storage resources hold results and serve queries and downstream tasks.

Select **Resources** in the top navigation bar to open **Resource Management**.

![Resource overview](../media/Resource-overview.jpg)

### View resources

The list shows names and IDs, types, ownership, usage, status, tags, last modified times, and actions.

Filter by resource category (all, compute, or storage) and ownership (all, platform shared, project private, or shared with this project). Search by name in the upper-right corner.

#### Compute resources

Compute resources support workloads such as real-time and batch computation. The list shows CPU and memory utilization and used and total capacity.

Verify that compatible compute resources are available before starting a task. Insufficient, unhealthy, or offline resources can prevent tasks from starting or running reliably.

#### Storage resources

Storage resources write datasets to specific storage engines. The list shows utilization, used and total capacity, and potentially counts of related or authorized objects.

Before configuring loading, check storage type, status, maximum retention, and project permissions.

### Understand resource ownership

- **Platform shared** resources are provided centrally for eligible projects.
- **Project private** resources are registered and managed by the project and available within it by default.
- **Shared with this project** resources are registered elsewhere and authorized for this project. This project can typically use them without managing their settings, online status, or registration.

Ownership determines management privileges. Tags identify environment, purpose, or data domain. Review ownership, type, and status when filtering.

### Register a storage resource

Select **Register Resource** in the upper-left corner, then select **Storage Resource**. Supported types may include Elasticsearch, MySQL, Kafka, HDFS, Redis, VictoriaMetrics, Doris, and Tspider.

![Storage resource registration](../media/Resource-register-storage.jpg)

1. Select the storage type.
2. Enter the name, alias, tags, and purpose.
3. Set the maximum data retention. Consider capacity and governance before selecting unlimited retention.
4. Enter the domain name or IP address, port, version, and authentication required by the selected type.
5. Add the platform's source IP addresses to the cluster allowlist as instructed.
6. Review advanced settings and select **Test Connection**.
7. After the test passes, verify the settings and select **Submit Registration**.

Connection fields and advanced settings depend on the storage type. A passing test verifies current connectivity and authentication. Also check account permissions, capacity, version compatibility, and source load.

> Enter passwords, tokens, authentication headers, private keys, and internal addresses only in approved forms.

### Register a compute resource

Select **Compute Resource**, then **Batch Computation** or **Real-Time Computation**.

![Compute resource registration](../media/Resource-register-compute.jpg)

1. Select the workload.
2. Enter the name, alias, tags, and purpose.
3. Decide whether to authorize other projects to use the resource.
4. Select the BCS project, cluster, and namespace.
5. Verify the workload and cluster and select **Submit Registration**.

Choose names that identify the environment and purpose. Real-time and batch tasks have different requirements. BKBase checks available resources for the node type when you start a task.

### View resource details

Select a resource name to view status, tags, resource ID, purpose, ownership, authorization scope, creation and modification information, and CPU, memory, or storage usage.

#### Compute resource details

Review CPU and memory use and related tasks. Filter by running, error, or not started, or search by task name.

![Compute resource details](../media/Resource-compute-detail.jpg)

Check related tasks before editing, taking a resource offline, or removing it. Changes can interrupt active computation or prevent redeployment.

#### Storage resource details

Review capacity usage and the tables or storage tasks using the resource.

![Storage resource details](../media/Resource-storage-detail.jpg)

Before changing connections, retention, or status, check related tables, task status, and downstream consumers.

### Authorize other projects

For a resource the current project manages, select **Authorize** in the actions column to open the authorization settings.

![Resource authorization](../media/Resource-authorization.jpg)

Enable **Allow Other Projects to Use This Resource** to make it visible and available to authorized projects. Check capacity, security, network access, and account permissions. Agree on capacity, retention, and incident ownership with consumers.

Revoking authorization can affect running tasks. Before saving any change, confirm the resource, authorization scope, and related tasks.

### Edit a resource

Select **Edit** to change supported details, authorization, or connection settings. Editable fields depend on resource type.

Before changing addresses, authentication, clusters, or namespaces, check dependent tasks. Test connectivity and status after editing. Keep credentials in approved configuration forms.

### Bring resources online or take them offline

The resource details page shows the **Online** or **Offline** status and the available action.

- **Bring Online** makes the resource available for allocation and use.
- **Take Offline** stops making the resource available to tasks and can affect starts, restarts, or running workloads.

Before taking a resource offline, assess status, affected tasks, and impact, and agree on a maintenance window with consumers.

### Remove a resource

The **More** menu for project-private resources contains **Remove**.

![Remove resource action](../media/Resource-remove-menu.jpg)

Removing a resource unregisters it from BKBase. Check the confirmation dialog for any impact on the underlying cluster or stored data. The action may be disabled while the resource is online or in use.

1. Verify that tasks have stopped using the resource.
2. Migrate or stop related compute tasks, storage tasks, and tables as applicable.
3. Remove shared authorizations.
4. Back up or migrate data that must be retained.
5. Decide how to handle the underlying cluster and data.

> **Before removing:** Complete migration, authorization cleanup, and backups. Verify the resource name and impact in the confirmation dialog.
