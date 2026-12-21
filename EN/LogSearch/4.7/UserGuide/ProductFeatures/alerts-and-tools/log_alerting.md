# Log Alerting

BlueKing Log Platform (BKLog) integrates natively with BlueKing Monitor (BKMonitor) to support real-time alerting on log data stored in Elasticsearch through two primary approaches:

1. **Log-to-Metric Alerting**: Use [Field Extraction & Log Parsing](../log-analysis/log_simple_format.md) to extract structured fields and convert them into time-series metrics, then configure threshold or anomaly-detection alert policies in BKMonitor.
2. **Log Keyword Alerting**: Count log entries matching specific keywords and Lucene query filters (with optional dimension grouping) in real time. See the [Query Syntax Guide](../data-visualization/query_string.md) for supported filter syntax.

## How to Configure

- Go to BKLog, verify your filter criteria on the [Standard Log Search (Overview)](../data-visualization/query_log.md) page, and click to create an alert policy directly.
- Or Go to BKMonitor (**Configuration → Alert Policies → New**), select **BKLog** as the data source, choose the target index set, and configure detection rules and notification channels.

## Related Documentation

- [Alerts, Subscriptions & Extraction](README.md)
- [Log Extraction](log_extraction.md)
- [Log Clustering Features](../log-clustering/features.md)
