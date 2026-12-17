## Ingest, Standardize, and Search Game Logs in Elasticsearch

Game clients, servers, and supporting services continuously generate login, payment, combat, matchmaking, and error logs. Raw logs often arrive as JSON, key-value pairs, or delimited text. Inconsistent field names, time formats, and error handling make them difficult to search and maintain. Use BKBase data sources, cleaning, and loading to produce records with a stable schema and write them to Elasticsearch (ES).

### Goals

- Search by time, game, zone, player, event type, and outcome.
- Standardize field names and types across producers.
- Detect and monitor records that fail parsing.
- Limit access to sensitive fields.
- Provide stable input for Dataflow, analytics, and visualization.

### Recommended pipeline

> Game logs → Ingest through a data source → Sample records → Parse and extract fields → Normalize time and types → Define the output schema → Load to ES → Search with BKSQL

Choose the source type based on how logs are produced and delivered. Log collection, custom ingestion, Kafka, and REST API each have their own settings.

![Data source types](../Features/media/Data-source-types.png)

After ingestion starts, check the latest raw samples and ingestion trends in the source overview.

![Ingestion trends and raw samples](../Features/media/Data-source-detail-overview.png)

### Design the raw log format

If you control the format, use JSON with a stable structure:

- Use consistent English field identifiers.
- Specify whether timestamps use seconds or milliseconds, and standardize the time zone.
- Use stable enum values such as `success` and `failed`.
- Include game, zone, and event IDs to identify the source of each record.
- Omit passwords, tokens, and full credentials that processing does not need.

If you cannot change the source format, collect representative samples, including valid data, nulls, missing fields, format drift, and unexpected characters.

### Choose cleaning operators

The editor shows operators compatible with the current node's data type.

| Raw format | Recommended operator | Follow-up |
| --- | --- | --- |
| JSON string | JSON Deserialization | Select fields from the parsed object. Split the object if needed. |
| CSV or fixed delimiter | CSV Deserialization or Split | Map fields by position and handle varying column counts. |
| Key-value text | Key-Value Extraction | Check for duplicate or missing keys and delimiter conflicts. |
| Fixed-pattern text | Regex Extraction | Use named fields and define how to handle nonmatching input. |
| Base64 content | Base64 Decode | Parse the decoded data according to its format. |

If an operator is unavailable, check the input type and branch.

![Select, configure, and chain cleaning operators](../Features/media/Data-source-cleaning-help.png)

Connect operators on the canvas and inspect the inputs and outputs of each node in order.

![Cleaning rule chain](../Features/media/Data-source-cleaning-chain.png)

### Define a standard schema

For login logs, include at least these fields:

| Field | Type | Description | Search use |
| --- | --- | --- | --- |
| `event_time` | long | Time the event occurred | Time-range filtering |
| `event_type` | string | Event type | Exact-match filtering |
| `game_id` | string | Game ID | Exact-match filtering |
| `zone_id` | string | Game server or zone ID | Exact-match filtering |
| `player_id` | string | Player ID | Restrict to authorized users |
| `channel` | string | Channel | Filtering and aggregation |
| `client_version` | string | Client version | Troubleshoot version-specific issues |
| `result` | string | Processing outcome | Filtering and aggregation |
| `error_code` | string | Error code | Troubleshooting |
| `message` | string | Log summary | Index according to search requirements |

Keep names and types stable once downstream consumers use them. If semantics or types must change, prefer adding fields and allowing time for migration.

![Result table field configuration](../Features/media/Data-source-cleaning-walkthrough-08-output-config.png)

### Handle timestamps correctly

1. Identify whether the source value is in seconds, milliseconds, or a formatted string.
2. Determine whether the source uses UTC or a business time zone.
3. Mark the output time field in the form.
4. Compare the debug output against the original event time.

Confusing seconds with milliseconds can place records on the wrong date, making successful writes appear to be missing in search.

### Handle invalid records

Test more than one valid sample before publishing. Cover invalid JSON, missing fields, empty strings and `NULL`, invalid timestamps, delimiters embedded in values, extra or missing columns, and long strings or unexpected characters.

If you discard invalid records, monitor their count and configure notifications. A rising error rate can signal a source format change that needs investigation.

Run **Global Debug** to check the full rule chain, output fields, and platform-generated time fields. Verify that the status indicates success.

![End-to-end cleaning debug results](../Features/media/Data-source-cleaning-walkthrough-09-debug-result.png)

### Configure loading to ES

Consider identifiers for exact matching, text for full-text search, time fields and common filter combinations, whether sensitive fields need to be stored or indexed, average daily volume, record size, and retention. Index fields according to expected searches. Unnecessary indexes increase write and storage costs and complicate governance.

![ES loading task configuration](../Features/media/Data-source-es-storage.png)

### Verify the result

Start with a small, filtered query with a `LIMIT` in **Explore**. Verify that:

- New records keep arriving in the recent time range.
- Filters work for game, zone, event, and outcome.
- Parsed fields match the raw logs.
- Invalid record counts are within the expected range.
- The query uses the intended ES storage.
- Users without permission cannot see restricted fields or records.

![BKSQL result view](../Features/media/Explore-walkthrough-03-bksql-result.png)

### Maintain the pipeline

- Assign owners to sources, cleaning tasks, and result tables.
- Assess impact on rules and downstream tasks before changing the log format.
- Configure notifications for missing data, errors, volume fluctuations, and delays.
- Review ES retention and indexes regularly.
- Manage field renames, type changes, and sensitivity changes through versioning.
- Check loading, Dataflow, and query dependencies before deleting or disabling a source.

See [Data Sources](../Features/Data/Data-source.md) and [Data Query](../Features/Explore/Data-query.md).
