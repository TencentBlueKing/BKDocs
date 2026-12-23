# Find metrics related to an alert

## When to use related metrics

A single-metric alert identifies a change in one metric. To investigate the cause, compare other metrics that became anomalous at the same time or followed a similar pattern.
Recommendations cover component, process, operating system, and host device metrics in the current business. They also include metrics with configured alert rules.

<!-- FIGURE-PENDING EN-0086 -->

Use the monitoring object category to narrow the list of candidate metrics.

## Review recommendations

Open the alert details and select the related metrics tab. Results are grouped by monitoring object.

<!-- FIGURE-PENDING EN-0087 -->

- Choose a category on the left to jump to the relevant group.
- Review the curves and recommendation reasons on the right. Mark a recommendation as helpful or unhelpful to provide feedback.

<!-- FIGURE-PENDING EN-0088 -->

For example, a disk usage alert can coincide with seven other operating system metrics that have a similar shape or show anomalies at the same time. Compare their timestamps and targets to investigate a shared cause. Similarity alone cannot establish causation.

<!-- FIGURE-PENDING EN-0089 -->
