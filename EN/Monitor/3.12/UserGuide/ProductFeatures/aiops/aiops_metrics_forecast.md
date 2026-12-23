# Forecast metric values

## Supported data

1. Use time series metrics, including metrics with multiple dimensions.
2. The sources covered here are monitoring collectors, default reporting, and TSpider data visible in BlueKing Monitor. Custom reporting and log data are excluded.

### Recurring fluctuations

For a recurring pattern, the forecasting model learns how values vary across earlier cycles.

<!-- FIGURE-PENDING EN-0062 -->

### Gradual growth or decline

For a metric with a sustained trend, the model can account for growth or decline while learning other patterns from the historical series.

<!-- FIGURE-PENDING EN-0063 -->

## Configure a forecast

1. Create an alert rule and select the metric to forecast. Confirm the source and dimensions.

<!-- FIGURE-PENDING EN-0064 -->
<!-- FIGURE-PENDING EN-0065 -->

2. In the model selector, choose the general hourly time series forecasting model.

<!-- FIGURE-PENDING EN-0066 -->
3. Choose whether to use a linear forecast and set the forecast horizon.
4. Set the alert threshold. A forecast that meets the condition can trigger the rule.
5. Review the resulting alerts. Use the feedback option in the alert details if a forecast was inaccurate. The model is retrained periodically.
