# Drill down by dimension

## When to use dimension drill-down

A single-metric alert can show an anomaly even when its rule does not group by every dimension. Drill down to find which dimension values differ most from their usual behavior.
Compare the distribution of anomaly scores for each dimension. A wide spread can help identify the dimension that separates unusual values from the rest.

<!-- FIGURE-PENDING EN-0084 -->

This analysis requires one time series metric with detailed dimensions in the underlying data. It does not support calculations that combine multiple metrics.

## Investigate an alert

Open the alert details and select the dimension drill-down tab. Choose a dimension, compare the scores of its values, and inspect their curves over the alert interval. Check the timing against the original metric before drawing conclusions.

<!-- FIGURE-PENDING EN-0085 -->
