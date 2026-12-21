# Data Fingerprint

Using clustering algorithms, **Data Fingerprint** groups logs within the selected time range to quickly summarize distinct log patterns and their volumes.

Data Fingerprint analysis also offers multiple filtering and grouping capabilities to help you uncover trends across aggregated logs—especially in large-scale production workloads where thousands of patterns may still remain after clustering.

The two capabilities below are similar in appearance, with one key difference: **Dimensions** modify the underlying backend aggregation schema to create a persistent view suitable for assigning owners, whereas **Grouping** is a display-time capability intended for ad-hoc, real-time analysis.

By default, the view displays **Data Fingerprint ID**, **Count**, **Percentage**, **Pattern**, and **Owner**.

### Dimensions — Persistent Schema (Avoid Frequent Changes)

Log Clustering allows you to split existing Data Fingerprints by dimensions to meet different operational needs. For example, splitting by function name (`func`) causes identical log patterns originating from different `func` values to be tracked as separate Data Fingerprints.

**Dimensions are drawn from fields extracted during log parsing—select fields that align with your business semantics.**

> Note: Assigned owners and remarks are not shared across different dimension configurations. Minimize how often you modify dimension settings.

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

### Grouping Display

Allows you to specify grouping fields to further break down existing results dynamically. Grouping is a one-time, session-level view setting—when you revisit the page, results revert to loading according to the configured **Dimensions**.

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

### Remarks and Owner Assignment

Supports assigning responsible owners and adding remarks to individual log clusters. Multi-level remarks are supported.

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

### Period-over-Period Comparison

After selecting a comparison time offset, the system compares the current time range against the corresponding historical window, showing both the absolute increase/decrease in log count and the percentage change so shifts in log generation volume are immediately visible.

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

### Clustering Alerts

> Note: Clustering alerts are evaluated based on your configured **Dimensions**. Modifying dimensions may cause missing alerts—avoid changing dimension settings casually.

You can configure monitoring alerts directly on clustering results. Alerts fall into two categories—**New Pattern Alerts** and **Volume Spike Alerts**—monitoring newly emerging log types and sudden surges in log volume, respectively.

#### New Pattern Alerts

Configure a new-pattern detection window; whenever a brand-new Data Fingerprint appears within that window, an alert is triggered.

#### Volume Spike Alerts

Volume spike alert policies use intelligent anomaly detection algorithms to track historical fluctuation offsets for each Data Fingerprint. When the deviation during a time window exceeds the configured sensitivity threshold, an alert is triggered.

## Related Documentation

- [Log Clustering Overview](overview.md)
- [Log Clustering Onboarding](onboarding.md)
