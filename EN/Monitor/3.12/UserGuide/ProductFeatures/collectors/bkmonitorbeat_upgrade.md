#bkmonitorbeat 4-in-1 upgrade

## background

Currently, there are four monitoring collectors: basereport, exceptionbeat, processbeat, and bkmonitorbeat. It is troublesome to install and deploy the collectors. Now the collectors have been merged, and the business only needs to deploy bkmonitorbeat.

Depends on bkmonitorbeat version: 0.24.0.189 or above

## Steps

Node management operations

1. Stop the old version of the collector basereport, exceptionbeat, processbeat #During the stop process, data reporting is interrupted

2. Reinstall the new version of the collector bkmonitorbeat #The new collector reports the previous data of basereport, exceptionbeat, and processbeat

### Method 1. Installation through standard operation and maintenance common operations (recommended)

Find the new version of the monitoring collector in standard operation and maintenance - grayscale update
<!-- FIGURE-PENDING EN-0734 -->

Create a task for the collector upgrade.

<!-- FIGURE-PENDING EN-0735 -->


Review the selected upgrade workflow and proceed to target selection.

<!-- FIGURE-PENDING EN-0736 -->


Choose the target node or specify the host addresses. Check that the list contains only the hosts scheduled for the upgrade.

<!-- FIGURE-PENDING EN-0737 -->


Review the target list and the collector version before starting the task.

<!-- FIGURE-PENDING EN-0738 -->


Monitor the task until it finishes. Check the execution result for each target before verifying the new collector’s data.

<!-- FIGURE-PENDING EN-0739 -->


If you have used standard operation and maintenance installation, please ignore the following method.

## Method 2. Node management (use this method when standard operation and maintenance cannot be performed)

Node management address

### Step 1. Determine the switching IP

First determine the IP list that needs to be switched

### Step 2. Stop the old version of the collector

Copy the IP list to and stop basereport, exceptionbeat, and processbeat in sequence.

<!-- FIGURE-PENDING EN-0740 -->



### Step 3. Update bkmonitorbeat

Update bkmonitorbeat, select version 0.24.0.189


<!-- FIGURE-PENDING EN-0741 -->

<!-- FIGURE-PENDING EN-0742 -->


### Step 4. Verify data

Verify host monitoring data

Verification plug-in collects data
