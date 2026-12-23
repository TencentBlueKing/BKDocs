# Detect anomalies in a single metric

AIOps-related capabilities rely on the BlueKing AIOps platform. BlueKing Monitoring is connected to the scene services of the AIOps platform. Adding a model to the AIOps platform can be used directly in BlueKing Monitoring.

### Applicable data

1. Data type: indicator data, supports multi-dimensional indicator data
2. Data source: Monitoring collection, reported by default, data that can be viewed in monitoring by the computing platform tspider. Data for custom reporting and logging is not included.

#### Scenario 1: Indicators show cyclical fluctuations

When indicators fluctuate cyclically, it is difficult to set reasonable static thresholds to detect obvious anomalies in the graph. Using intelligent anomaly detection in this scenario can not only ensure the accuracy of detection, but also avoid repeated alarms that harass users.

<!-- FIGURE-PENDING EN-0067 -->

#### Scenario 2: The indicator shows a trend of growth or decline

When the indicator shows a reasonable growth or downward trend, using a static threshold will detect it as an anomaly during the continuous decline/rise period of the indicator; in this scenario, intelligent anomaly detection is used to adapt to the downward/rising trend of the curve, if and only if the indicator An abnormality is detected only when the amplitude of change is obviously too large.

<!-- FIGURE-PENDING EN-0068 -->

#### Scenario 3: The indicator shows a sudden increase or decrease trend

When an indicator shows an unexpected sudden increase or decrease, it is difficult to set a reasonable static threshold to identify the sudden increase point of the curve. In this scenario, dynamic anomaly detection can be used to automatically capture different degrees of sudden increase or decrease. If the change range of the indicator is obviously too large, it will be detected as an anomaly.

<!-- FIGURE-PENDING EN-0069 -->

## Configure the detection model

1. Create or edit an alert rule. Select a metric and confirm its source and dimensions.

<!-- FIGURE-PENDING EN-0070 -->

2. Choose single-metric anomaly detection, then configure the severity and model.

   - **Manually specify** is the default. Choose one fixed severity.
   - For automatic severity selection, choose **Intelligent generation**. Click the settings icon and allow at least one output level from **Emergency**, **Critical**, and **Warning**.
   - If automatic selection is unavailable, check that the business uses SDK detection mode. The rule must have exactly one monitoring item and one query, with single-metric anomaly detection as its only algorithm.

   Select an available model, such as the general anomaly detection model.

<!-- FIGURE-PENDING EN-0071 -->

3. Select the direction to detect, upward or downward.
4. Choose the sensitivity. If you are unsure, start with the default and review the results.
   Allow time for the model to learn from the data before evaluating the results.

<!-- FIGURE-PENDING EN-0072 -->

5. Open an alert and review the detected interval. Provide feedback from the alert details if the detection was inaccurate. The model is retrained periodically.

<!-- FIGURE-PENDING EN-0073 -->
