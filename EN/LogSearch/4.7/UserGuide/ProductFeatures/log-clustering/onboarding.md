# Log Clustering Onboarding

### Business Pain Points

Massive log volumes flood search results, burying critical logs and causing important errors to go unnoticed.  
Traditional log alerting depends on known keywords, resulting in incomplete coverage that misses newly emerging error types.

### Solution

**Log Clustering** on BlueKing Log Platform (BKLog) provides an efficient solution for analyzing massive volumes of logs.

**Log Clustering** computes text similarity across log entries, groups highly similar logs into the same cluster, and extracts their shared log pattern.  
By condensing massive log volumes into a small number of readable patterns, Log Clustering dramatically improves operational analysis efficiency—and when combined with BKLog's integrated alerting capabilities, it provides comprehensive coverage for both new-pattern alerts and volume-anomaly clustering alerts.

**Clustering Impact Overview**

As shown below, a business that generated **1.2 billion** error logs over 24 hours saw them reduced to just **18** distinct patterns—making 18 patterns vastly easier to inspect than 1.2 billion raw lines:

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

### Onboarding Log Clustering

**AI Clustering** (corresponding to **Data Fingerprint / Pattern** in BKLog's Log Clustering) leverages AI algorithms to address complex, large-scale business clustering scenarios:

- AI-powered pattern extraction tailored for massive, complex log streams
- Configurable filter rules so teams can scope clustering to specific target logs
- Built-in common clustering regular expressions, plus support for user-defined clustering rules
- Advanced capabilities including alert notifications, drill-down group analysis, period-over-period comparison, and clustering sensitivity adjustment

### AI Clustering Onboarding Workflow

> Note: During the initial rollout phase, to ensure platform stability and prevent resource contention from concurrent onboarding, enabling Log Clustering via self-service includes a platform-side manual review and capacity evaluation step. Once approved, the platform enables clustering for your business.

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

User-side steps to onboard Log Clustering: **Enable Log Clustering** → **Select Clustering Field (defaults to `log`)** → **Configure Filter Rules (Optional)** → **Configure Clustering Rules (Optional)** → **Debug Clustering Rules (Optional)** → **Save & Submit**

#### Step 1: Open the Log Clustering Configuration Page

Entry Point 1:

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

Entry Point 2 (available after Log Clustering is enabled):

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

#### Step 2: Enable the Log Clustering Toggle

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

#### Step 3: Configure Filter Rules and Clustering Rules (Optional)

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

#### Step 4: Debug Clustering Rules (Optional)

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

#### Step 5: Save and Submit

> Note: After enabling Log Clustering, it takes approximately **1 hour** to take effect. This includes data ingestion, preprocessing, sample preparation, cold-start model training, and model deployment. Actual activation time depends on the data volume of the Collection Item—smaller volumes typically become active much faster.

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

Once activation is complete, the **Data Fingerprint** tag appears to the right of the Collection Item, indicating that Log Clustering is active and all clustering features are ready to use.

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

### Clustering Feature Overview

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

Go to BKLog

## Related Documentation

- [Log Clustering Overview](overview.md)
- [Log Clustering Features](features.md)
