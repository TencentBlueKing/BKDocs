# Detection algorithms

An algorithm evaluates each data point against a condition. A matching point is anomalous. The alert rule determines when anomalous points trigger an alert. Each algorithm can appear only once at a given severity level.

## Choose a comparison

Use a fixed threshold when you know the acceptable range, for example the maximum disk usage.

<!-- FIGURE-PENDING EN-0107 -->

For gradual drift in a daily pattern, compare the value with historical values at the same time of day.

<!-- FIGURE-PENDING EN-0108 -->

To detect a spike or drop over a few minutes, compare consecutive samples. If you expect a jump at the same time every day, compare the size of the jump with previous days.

<!-- FIGURE-PENDING EN-0109 -->

If a value must stay within a fixed range, set explicit upper or lower bounds.

<!-- FIGURE-PENDING EN-0110 -->

| Algorithm | Reference point |
|---|---|
| Static threshold | A fixed value or combination of conditions |
| Same time, simple | Same time one week ago |
| Same time, advanced | Mean of the absolute values at the same time over the preceding `n` days |
| Previous sample, simple | Immediately preceding sample |
| Previous samples, advanced | Mean of the preceding `n` samples |
| Same-time change | Size of the change at the same time on earlier days |
| Same-time range | Historical absolute values at the same time on earlier days |
| Consecutive change | Previous value, a multiplier, and a fixed offset |

Depending on your data source and deployment, you can also choose [single-metric anomaly detection](../aiops/aiops_metrics_intelligent_detect.md), [metric forecasting](../aiops/aiops_metrics_forecast.md), [outlier detection](../aiops/aiops_metrics_outline.md), or **New Dimension Value Detection**.

## Configure a detection algorithm

### Static threshold

Use this for metrics such as disk usage or load when the limit is known.

<!-- FIGURE-PENDING EN-0111 -->

Choose a comparison operator (`=`, `>`, `>=`, `<`, `<=`, or `!=`) and a threshold. Combine conditions with `and` or `or`. Each `or` starts a new group.

<!-- FIGURE-PENDING EN-0112 -->

For example, the condition below matches values from 10 through 100, exactly 0, or from 120 through 200.

```text
(value >= 10 and value <= 100) or (value = 0) or (value >= 120 and value <= 200)
```

### Percentage change at the same time

For a metric with a weekly or daily pattern, such as page views or the number of people online, choose the appropriate reference period. Set the percentage increase (`ceil`) or decrease (`floor`) to detect. These comparison formulas also apply to previous-sample comparisons.

```text
Increase: value >= history_value × (100 + ceil) / 100
Decrease: value <= history_value × (100 - floor) / 100
```

**Simple.** Use the value at the same time last week. If that value was 40 and the increase threshold is 100%, a value of 90 exceeds the limit of 80.

**Advanced.** Choose the number of days to average. Take the absolute value of each historical sample before computing the mean. For example, at noon on August 26, the seven preceding daily readings at noon were 12, −22, 32, 42, 52, 62, and 72. Their mean after taking absolute values is 42. With a 100% increase threshold, 90 exceeds the limit of 84.

### Percentage change from previous samples

Use this comparison to detect sudden changes in a transaction or API success rate.

**Simple.** Use the immediately preceding value. With a previous value of 40 and an increase threshold of 100%, 90 exceeds the limit of 80.

**Advanced.** Set the number of preceding samples to average. For example, at 12:00 with a one-minute interval, use the five readings immediately before noon.

|Sample|Time|Value|
|---|---|---|
|1 |2019-8-26 11:59:00 | 12 |
|2 |2019-8-26 11:58:00 | 22 |
|3 |2019-8-26 11:57:00 | 32 |
|4 |2019-8-26 11:56:00 | 42 |
|5 |2019-8-26 11:55:00 | 52 |

The mean is `(12 + 22 + 32 + 42 + 52) / 5 = 32`. A 100% increase sets the limit at 64, so a reading of 90 qualifies.

### Same-time change

For a sale that starts every day at 10:00, traffic normally rises between 09:59 and 10:00. Compare the size of today's increase with that of previous days to detect an unusually large jump.

Choose a lookback period, comparison operator, multiplier (`ratio`), and fixed offset (`shock`).

<!-- FIGURE-PENDING EN-0113 -->

The following example compares the current change with changes at the same time over the preceding five days. The multiplier is 2 and the offset is 3.

|Sample|Time|Value|Previous time|Previous value|Difference|
|---|---|---|---|---|---|
|0 |2019-8-26 12:00:00 | 26 |2019-8-26 11:59:00 | 10 |16|
|1 |2019-8-25 12:00:00 | 25 |2019-8-25 11:59:00 | 18 |7 |
|2 |2019-8-24 12:00:00 | 24 |2019-8-24 11:59:00 | 30 |6 |
|3 |2019-8-23 12:00:00 | 23 |2019-8-23 11:59:00 | 31 |8|
|4 |2019-8-22 12:00:00 | 22 |2019-8-22 11:59:00 | 32 |10|
|5 |2019-8-21 12:00:00 | 21 |2019-8-21 11:59:00 | 33 |12|

Today's change is `26 − 10 = 16`. The magnitude of the change two days earlier was 6. The comparison `16 >= 6 × 2 + 3` holds because the resulting threshold is 15.

### Same-time range

For a gradual rise or fall, individual steps may be small even as the metric moves away from its usual daily range.

<!-- FIGURE-PENDING EN-0114 -->

Choose a lookback period, comparator, multiplier, and offset. Compare the current value with the absolute value of a historical sample taken at the same time of day, multiplied by the factor and adjusted by the offset.

<!-- FIGURE-PENDING EN-0115 -->

|Sample|Time|Value|
|---|---|---|
|0 |2019-8-26 12:00:00 | 26 |
|1 |2019-8-25 12:00:00 | 16 |
|2 |2019-8-24 12:00:00 | 14 |
|3 |2019-8-23 12:00:00 | 13 |
|4 |2019-8-22 12:00:00 | 16 |
|5 |2019-8-21 12:00:00 | 15 |

For the August 23 reference value of 13, a multiplier of 2 and an offset of 3 give a threshold of `13 × 2 + 3 = 29`. The August 26 value is 26, so it does not meet the `>= 29` condition for that reference point.

### Consecutive change

This check detects the size of a change in either direction between consecutive samples. To detect only drops, use a percentage change from the previous sample and configure just the decrease threshold. A negative multiplier can cause even unchanged readings to qualify.

<!-- FIGURE-PENDING EN-0116 -->

Use the same units for both readings. If the current and previous values both meet the minimum (`threshold`), compare the absolute change with the limit calculated from the multiplier (`ratio`) and offset (`shock`).

```text
value >= threshold
AND prev_value >= threshold
AND abs(value - prev_value) >= prev_value * ratio + shock
```

|Sample|Time|Value|
|---|---|---|
| 0 |2019-8-26 12:00:00 | 46 |
| 1 |2019-8-26 11:59:00 | 12 |

With a minimum of 10, a multiplier of 2, and an offset of 3, both readings qualify. The absolute change is `abs(46 - 12) = 34` and the limit is `12 × 2 + 3 = 27`. Since `34 >= 27`, the current sample is anomalous.

## Built-in detection algorithms

These checks are bound to their metrics and require no additional algorithm configuration.

### System restart

<!-- FIGURE-PENDING EN-0117 -->

The restart check uses `system.env.uptime`. All three conditions must hold.

- The current uptime is greater than 0 seconds and at most 600 seconds.
- Uptime has decreased since the previous sample, or that sample is missing.
- An uptime reading is available from 10 minutes earlier, 25 minutes earlier, or both.

### Process port

<!-- FIGURE-PENDING EN-0118 -->

The port check uses `system.proc_port.exists` and the reported port lists.

- `exists != 1` indicates a missing process.
- A nonempty `nonlisten` list identifies ports that are not listening.
- A nonempty `not_accurate_listen` list means the process is listening on the port, but its IP address differs from the configured binding. Compare the actual listening address with `bind_ip` in CMDB.

## Log keyword detection

Log keyword checks support static thresholds. A [log platform query](./log_monitor.md) can also detect new combinations of dimension values. [Keyword events from a collector](./keywords_event.md) do not support this option.

## New dimension value detection

For example, group log entries by error code. If an error code has not appeared within the lookback window and its current count exceeds the alert threshold, the check flags a new dimension value.

1. Use one time series query or one log platform keyword query and select the grouping dimensions to track. Choose a dedicated severity for this check. Other algorithms in the same rule cannot use that severity. You can configure one check per severity, up to three. You cannot combine this check with single-metric anomaly detection, forecasting, or outlier detection.
2. Set the alert threshold and detection period. Only values above the threshold qualify. The detection period must be at least as long as the aggregation interval. The first 5 complete, nonempty batches establish the baseline. Detection starts with the 6th such batch. Empty or partial batches do not count.
3. Choose how long to keep an alert active. In one-time mode, the first match produces an anomalous point. In continuous mode, subsequent qualifying matches for the same dimension combination keep the alert active. The rule's notification settings still control how often recipients are notified.
