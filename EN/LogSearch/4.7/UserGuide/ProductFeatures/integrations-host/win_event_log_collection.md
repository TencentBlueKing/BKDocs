# Windows Event Log Ingestion

BlueKing Log Platform (BKLog) now supports collecting Windows Event Logs!

This guide briefly explains how to onboard Windows Event Log collection and create event-based alert monitoring.

Both video tutorials and step-by-step written instructions are provided below.

- BlueKing Portal: Go to BlueKing Platform

- BlueKing Log Platform (BKLog): Go to BKLog

- Node Management (BK-Nodeman): Go to BKNodeMan

- ITSM Process Management: Go to BKITSM

## Step-by-Step Guide
Prerequisite:
① First, install the `bkunifylogbeat` collector on Node Management (BK-Nodeman).

Go to BKNodeMan:

![](media/90762630.jpg)

Click **Next**.

![](media/90762631.jpg)

Click **Next**.

![](media/90762628.jpg)

Click **Execute Now**.

![](media/90762619.jpg)

Plugin installation begins.

![](media/90762626.jpg)

Confirm the plugin installation result.

![](media/90762625.jpg)

Onboarding Log Collection:

Fill in the required information as shown below.

![](media/90762633.jpg)

Click **Next** to deploy the collection configuration.

![](media/90762613.jpg)

Once deployment succeeds and the collector is running, click **Next**.

![](media/90762632.jpg)

BKLog deploys the collection policy to the target hosts. Next, locate the incomplete collection item in the Log Collection list.

![](media/90762621.jpg)

Perform Log Parsing / Field Extraction according to the collected log format.

![](media/90762629.jpg)

Configure storage settings. If your business has a Dedicated ES Cluster, you can select it here as the storage cluster.

![](media/90762614.jpg)

Log Desensitization (optional—this step can be skipped).

![](media/90762615.jpg)

Onboarding complete.

![](media/90762616.jpg)

After a short while, you will be able to search and explore the collected logs.

![](media/90762623.jpg)

# Appendix: Common Windows Event IDs (For Reference)

![](media/90762634.png)

# You can also look up specific Event ID meanings on the following website:

[Microsoft Learn - Events to Monitor (Windows Event ID Reference)](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/appendix-l--events-to-monitor)

![](media/90762618.png)
