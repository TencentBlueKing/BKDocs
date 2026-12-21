# BlueKing Log Platform

Console entry: Go to BKLog

For access permissions, apply for the target business permissions in BlueKing IAM (Permission Center).

# Log Archiving

Log Archiving provides durable, long-term storage for logs. When historical logs need to be inspected, you can restore them on demand from the archive and discard the restored data once querying is finished. Although Elasticsearch supports hot-cold tiering, historical logs are rarely queried—for example, only once every six months during an audit. Keeping them in ES cold storage is cost-ineffective, so offloading them to cheaper storage is a much better choice.

BKLog supports archiving logs to three storage backends: **COS, HDFS, and local storage**, allowing logs to be retained for months, years, or even decades and solving long-term ES storage capacity constraints.

# Workflow

Using Log Archiving involves three steps:

**1. Create an Archive Repository**: Configure the storage destination for archived logs.

**2. Create an Archive**: Archive selected log indexes as needed.

**3. Restore Data**: Select an archived index and time range to decompress and extract logs back into ES for querying.

# Data Lifecycle

ES storage can be configured with hot-cold tiering or hot storage only. Log Archiving dumps logs after they expire in ES. The lifecycle is illustrated below:

![Log Archiving Data Lifecycle](media/archive_lifecycle.jpg)

# Creating an Archive Repository

## 1. HDFS Repository

> The ES cluster must have the HDFS repository plugin installed: [https://www.elastic.co/guide/en/elasticsearch/plugins/current/repository-hdfs.html](https://www.elastic.co/guide/en/elasticsearch/plugins/current/repository-hdfs.html)

How to obtain HDFS storage:

- Contact your organization's storage or O&M team to obtain an HDFS cluster endpoint.
- Tencent Cloud CHDFS: [https://cloud.tencent.com/product/chdfs](https://cloud.tencent.com/product/chdfs)
- Self-hosted HDFS: [https://hadoop.apache.org/docs/r1.2.1/hdfs_design.html](https://hadoop.apache.org/docs/r1.2.1/hdfs_design.html)

Obtain the final HDFS URI, for example: `"hdfs://<host>:<port>/"`.

> If Kerberos authentication is enabled, complete the following additional configuration:  
> 1. Create a Kerberos principal for Elasticsearch in HDFS and export its corresponding keytab file.  
> 2. Place the keytab file in the corresponding directory on every ES node.  
> 3. Specify the keytab's principal when configuring the snapshot repository.

![BKLog Archive Repository (English)](media/en_17_manage_archive_store.png)

## 2. COS Repository

> COS is only supported on Tencent Cloud ES or ES clusters with the Tencent Cloud COS repository plugin installed.

Go to the Tencent Cloud COS console to create or retrieve bucket details.
COS repository parameters:

> `appid`: the numeric suffix after the hyphen (`-`) in the Tencent Cloud COS bucket name.  
> `bucket`: the string prefix before the hyphen (`-`) in the COS bucket name.

![BKLog Archive Repository (English)](media/en_17_manage_archive_store.png)

# Creating an Archive

## Go to the Archive List page and click **Archive**

![BKLog Archive List (English)](media/en_18_manage_archive_list.png)

## Complete the Archive configuration

![Configure Log Archiving](media/en_18_manage_archive_list.png)

# Archive Restoration

## Create a Restoration Task to Query Archived Data

Go to the **Restore** page and click **Restore**:

![BKLog Archive Restore (English)](media/en_19_manage_archive_restore.png)

**Archive Item**: The archived Collection Item.

**Time Range**: The time window to restore. For example, restoring logs from `2021-10-01` to `2021-10-31` decompresses all archived data within that period.

**Retention Period**: Restored logs are written back into ES for querying. For example, if set to 2 days, the restored logs are automatically deleted 2 days after restoration.

**Notification Recipients**: Users who receive an email notification once restoration completes.

An example is shown below:

![BKLog Archive Restore (English)](media/en_19_manage_archive_restore.png)
