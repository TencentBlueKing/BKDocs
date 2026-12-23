# Detect host anomalies

## Automatic host scans

When host anomaly detection is enabled, the platform scans the relevant metrics automatically. You do not need to maintain a list of individual metrics. Check that AIOps is enabled for the business and that the host reported data during the selected time range.

## Choose the default detection plans

1. Open **Management → AI Settings → Anomaly Detection**. If the tab is missing, ask your administrator to check the AIOps integration and permissions for this business.
2. Choose the default plan for single-metric anomaly detection. Under **Intelligent Anomaly Detection in Scenarios**, select a default plan for **Host**. Both selections are required.
3. Select **Save Configuration**. After the settings reload, verify both selections.

These settings define the default detection plans. To specify targets, trigger conditions, and recipients, [create an alert rule](../alarm-configurations/rules.md) separately.

## Review the scan results

### Open the host summary

Expand the host anomaly count in the overview notification. Check the list of affected hosts and the number of abnormal metrics for each one.

<!-- FIGURE-PENDING EN-0082 -->

### Inspect a host

Open the host details and compare the affected metrics. Anomaly scores range from 0 to 1. A higher score indicates a larger deviation for that dimension value.

<!-- FIGURE-PENDING EN-0083 -->
