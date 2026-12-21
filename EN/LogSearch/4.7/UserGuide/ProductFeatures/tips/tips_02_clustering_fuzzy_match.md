# [Tips #02] Fuzzy Matching in Log Clustering Filter Rules

### Introduction

BlueKing Log Platform (BKLog) has added fuzzy matching operators—`LIKE` and `NOT LIKE`—to Log Clustering filter rules. This allows businesses that already collect full logs under an existing Collection Item to filter out only core logs and enable Log Clustering exclusively on that subset, without creating a separate Collection Item.

This makes filtering during Log Clustering onboarding much more flexible and worry-free. Moreover, the filtering logic runs on BKBase rather than on business hosts, imposing zero extra resource overhead on application servers.

### Background

In earlier Log Clustering guides, from a business ROI perspective, we recommended enabling Log Clustering only on high-value core logs (such as error logs) for two main reasons:

1. Focusing on core logs keeps Log Clustering results much cleaner and easier to read.
2. Reducing the volume of logs fed into clustering avoids unnecessary storage growth.

> Note: Enabling Log Clustering adds several Data Fingerprint fields to the original table, resulting in a modest storage increase (around 10%).

### Pain Points

In practice, many businesses faced a dilemma during adoption:

Some teams had long been collecting full application logs into BKLog. Enabling Log Clustering directly on the entire full-log Collection Item diluted the clustering results with noise and drove up storage costs due to the large log volume.

On the other hand, creating a second Collection Item solely for error logs meant running two collection tasks on every application server (one for full logs and one for error logs), adding unnecessary agent resource consumption on business hosts.

### Solution

Previously, Log Clustering filter rules only supported exact-match operators: `=` (equals) and `!=` (does not equal). Because real-world log formats vary widely, exact matching could not satisfy fuzzy filtering needs.

To address this pain point, BKLog enhanced Log Clustering filter rules with fuzzy matching operators: `LIKE` and `NOT LIKE`. The UI is shown below:

**User Interface**

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

**Filter Rule Example**

The screenshot below shows a rule that filters for logs whose `log` field contains `ERROR`, `FATAL`, `Failed`, or `error`. Simply configure the conditions and save:

![BKLog Log Clustering (English)](media/en_07_retrieve_clustering.png)

With this rule, you can isolate core logs directly from an existing full-log Collection Item and apply Log Clustering only to the matched subset—reducing clustered log volume while executing all filtering in BKBase with zero extra load on business servers.

This cleanly resolves log-filtering challenges during Log Clustering onboarding and makes adoption far smoother.
