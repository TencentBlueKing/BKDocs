# Log Clustering Feature Overview

BlueKing Log Platform (BKLog) introduces **Log Clustering**, directly addressing core operational pain points and making automated alerting and analysis over massive log volumes effortless.

**1. Pain Points of Traditional Log Analysis**

**1. Low efficiency when analyzing massive log volumes**: High volumes of low-severity logs drown out critical high-priority logs, burying genuine anomalies in a flood of irrelevant noise and delaying incident detection.

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

**2. Static alert rules with insufficient coverage**: Traditional log alerting relies on predefined keywords, resulting in rigid rules that cannot cover all log types—leaving brand-new error types introduced by newly deployed services undetected.

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

Log Clustering on BlueKing Log Platform (BKLog) automatically aggregates massive quantities of logs into a small number of distinct log patterns, greatly improving log readability and accelerating operational analysis.

**Log Clustering Impact at a Glance**

In one production business generating **1.2 billion** error logs over 24 hours, Log Clustering condensed them into just **18** distinct patterns—turning 1.2 billion lines into 18 actionable items for dramatically faster analysis.

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

**Key Features of Log Clustering**

- **AI-Powered Efficiency and Intelligence**: Leverages AI algorithms to automatically extract shared log patterns and group massive log streams into a concise set of clusters.
- **One-Click Monitoring Integration**: Integrates seamlessly with BlueKing Monitor (BKMonitor) with default alerting for newly emerging log patterns and one-click clustering alert setup.
- **Rich Analytical Capabilities**: Supports drill-down grouping, period-over-period comparison, and sensitivity tuning, paired with Dashboards for visual operational insights.
- **Low, Controllable Resource Overhead**: Requires no duplicate collection task deployment, and log filtering introduces zero additional resource consumption on business hosts.
- **Dual Modes — Simple Clustering & AI Clustering**: Use Simple Clustering for fast hands-on evaluation, or AI Clustering to handle complex, high-volume production scenarios intelligently.

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

**Selected Adopted Businesses**:

League of Legends, Dungeon & Fighter, CrossFire HD, Assault Fire, Blade & Soul

Dungeon & Fighter Mobile, Arena Breakout, Assault Fire Mobile, JX Online

Console entry: Go to BKLog

## Next Steps

- [Log Clustering Onboarding](onboarding.md)
- [Log Clustering Features](features.md)
