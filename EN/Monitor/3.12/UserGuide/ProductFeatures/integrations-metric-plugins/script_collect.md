# How to monitor via script

Scripting is a flexible and fast monitoring and collection method. Monitoring objects at different levels can be completed using scripts. Scripts are a very efficient solution when the default out-of-the-box functionality does not meet individual needs.



## Step one: Script plug-in definition

**Navigation location**: Navigation → Integration → Plug-in Production → New

The script collection plug-in can be used to write and debug various scripts directly online, which can quickly meet the needs of monitoring and collection.

**How script collection works**

The collector runs the script with the configured arguments on the selected host. The script prints a metric name, labels, and a numeric value. The collector reports one sample for each valid output line.

<!-- FIGURE-PENDING EN-0347 -->

**Script plug-in definition steps**:

* (1) Plug-in definition
     * [Required] Plug-in basic information
     * [Required] Select the system and write script content
     * [Optional] Configuration parameters
     * [Optional] Supplement logo and description information
* (2) Plug-in debugging
     * Fill in parameters
     * Debugging machine selection
     * Debugging process
     * save

The disk usage example takes a disk identifier as its first argument and reports `disk_usage` with the disk name as a label.

<!-- FIGURE-PENDING EN-0348 -->

Script content:

```bash
#!/bin/bash

#Get disk usage
disk_name="$1"
diskUsage=`df -h | grep ${disk_name} | awk -F '[ %]+' '{print $5}'`

echo "disk_usage{disk_name=\"${disk_name}\"} ${diskUsage}"
```

Setting parameters:

Define the disk identifier as the first positional parameter. The shell script reads it as `$1`. During the test, use a disk identifier that matches a single entry in the selected host’s `df` output.

<!-- FIGURE-PENDING EN-0349 -->


### Plug-in debugging: select the server and fill in the parameters

> Choose a test host, enter the disk identifier, and start debugging. Check that the script returns one numeric usage value for the expected disk. Use the same parameter order when configuring collection.

<!-- FIGURE-PENDING EN-0350 -->

### Confirm joint debugging results and set indicators and dimensions

Check the returned `disk_usage` metric and `disk_name` dimension. Set the unit to percent and compare the preview with the output of `df` on the test host.

<!-- FIGURE-PENDING EN-0351 -->

* **Indicator Grouping**: When there are many indicators, they can be grouped to facilitate subsequent use.
* **Unit setting**: You can set the unit. The unit is the base unit of the reported value. Subsequent display will be dynamically displayed according to the unit system.
* **Data Preview**: It is very convenient to see whether the data values obtained during debugging are in line with expectations.

> You can return to the metric and dimension settings from the debugging window after saving.
> <!-- FIGURE-PENDING EN-0352 -->
> Note: The timeout of the entire debugging process is 600 seconds. If the debugging process is not saved within 600 seconds, the debugging process will be closed to ensure that there will be no residual debugging process on the server.

### Save the plugin

After a successful test, save the plugin and check that it appears in the plugin list. If you change the script or its parameters, rerun the test before saving the revised version.

<!-- FIGURE-PENDING EN-0353 -->



## Step 2: Add collection configuration

After creating a new plug-in normally, you can directly click "Add Collection Configuration" to automatically create some content. If you return to the list page, you can also enter from the following navigation.

**Navigation location**: Navigation → Integration → Data Collection → New

Collection steps:

*1) Plug-in selection and parameter filling
*2) Select target
*3) Collection and distribution
*4) Completed
