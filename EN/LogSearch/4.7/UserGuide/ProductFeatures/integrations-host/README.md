# Host Log Ingestion (Plugin)

In this guide, we use `/var/log/messages` as an example to demonstrate how to onboard host logs.

# 1. Log Capacity Assessment

The default storage capacity on BlueKing Log Platform (BKLog) is **4 TB per business**, intended only for evaluating platform features or small-scale testing.

If your daily log volume exceeds 20 GB, we recommend onboarding a dedicated ES cluster under **Manage → Cluster Management** before ingesting production logs. Contact your platform administrator if you need assistance.

# 2. Install the Log Collector (Required)

Log collection relies on the `bkunifylogbeat` collector, which is typically installed by **business O&M engineers**. If you are a **developer or product manager**, we recommend contacting your **business O&M team** to complete the installation.

For installation instructions, refer to [Monitoring Collector Installation](bkunifylogbeat.md). The installation process is shown below.

![](media/90762408.png)

![](media/90762401.png)

# 3. Configure Log Collection

Navigate to **Manage -> Log Collection -> Create**, as shown below.

![BKLog New Collection Item Wizard (English)](media/en_10_manage_collection_wizard.png)

Note: The log path `/var/log/messages` in the screenshot is a log file. You must specify an accessible log file path. Regular expression / wildcard matching is supported—for example, `/var/log/*.log` matches all files ending with `.log` in that directory.

**Log Types**

- **Line Log**: Suitable for collecting single-line logs.
- **Multiline Log**: Suitable for collecting multi-line logs, such as stack traces.
- **Windows Event Log**: Collects Windows system event logs.

**Select Targets**

- **Dynamic Topology**: Automatically updates collection targets when host IPs change under the topology.
- **Static Topology**: Retains only the initial collection targets; IP changes under the topology do not update the targets.
- **Service Template**: Collects from targets defined by a CMDB Service Template.
- **Set Template**: Collects from targets defined by a CMDB Set Template.
- **Custom Input**: Allows manual entry of IP addresses.

Note: Only one target selection type can be used at a time; mixing types is not supported.

# 4. Field Extraction

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

# 5. Configure Storage

Configure storage settings such as retention period and hot/cold data tiers, as shown below.

![BKLog ES Cluster Management (English)](media/en_22_manage_es_cluster.png)

![BKLog ES Cluster Management (English)](media/en_22_manage_es_cluster.png)

Use the dropdown menu to set the log storage duration (Retention Period). You can choose 1 day, 3 days, or 7 days, or enter a custom value if you need more than 7 days. Please note that custom retention periods exceeding 7 days require a Dedicated ES Cluster.

You can also configure the number of ES data Replicas and Shards.

# 6. Collection Configuration Complete

![BKLog Collection Items & Index Sets (English)](media/en_09_manage_collection_list.png)

# 7. Explore Data

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

## Related Documentation

- [Log Collector Installation](bkunifylogbeat.md)
- [Windows Event Log Ingestion](win_event_log_collection.md)
- [Collector Benchmark Results](collector_benchmark.md)
