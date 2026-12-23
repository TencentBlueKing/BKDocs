# Outlier detection

## How peer comparison works

Outlier detection compares nodes in a group at the same time. A fixed CPU usage threshold can miss a node that has begun to drift away from its peers, especially when the group experiences large variations between peak and off-peak hours.

Choose peers with comparable workloads. If most nodes rise or fall together, that movement may be expected. A node moving in a different direction from the rest of its group warrants investigation.

<!-- FIGURE-PENDING EN-0074 -->

For example, CPU usage on a host can fluctuate by a similar amount during two intervals. During the first interval, its peers move in the same direction. In the second, its trend diverges from the group. The second interval is the one to investigate.

## Applicable data

1. Data type: indicator data, supports multi-dimensional indicator data
2. Data source: Monitoring collection, reported by default, data that can be viewed in monitoring by the computing platform tspider. Data for custom reporting and logging is not included.

### Recurring fluctuations

Compare the host with peers during the same phase of the cycle. A peak shared by the group can be normal for that interval.

<!-- FIGURE-PENDING EN-0075 -->

### Gradual growth or decline

Look for one host whose trend diverges from those of the other hosts in the group.

<!-- FIGURE-PENDING EN-0076 -->

For abrupt changes across the entire group, consider a [change-based detection algorithm](../alarm-configurations/algorithms.md) instead.
<!-- FIGURE-PENDING EN-0077 -->

## Configure outlier detection

Select the metric in the alert rule and add the dimensions that distinguish the series.

For example, select CPU usage with target IP and cloud area ID as dimensions.

<!-- FIGURE-PENDING EN-0078 -->
<!-- FIGURE-PENDING EN-0079 -->

Choose outlier detection as the detection algorithm.

<!-- FIGURE-PENDING EN-0080 -->

Configure the following options.

- **Grouping fields**

  Choose a subset of the selected dimensions. Leave at least one dimension available for comparing peers.

  With no grouping fields, the detector compares all dimension combinations together. To compare target IPs within each cloud area, group by cloud area ID only.

- **Sensitivity**

  Adjust sensitivity to control how readily a deviation triggers an alert.

Open alert events and inspect the target IP and time window. Compare its CPU usage with the other hosts in the same cloud area to see why the deviation exceeded the configured sensitivity range.

<!-- FIGURE-PENDING EN-0081 -->
