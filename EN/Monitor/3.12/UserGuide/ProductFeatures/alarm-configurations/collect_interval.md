# Set monitoring intervals in seconds

## How collection and reporting intervals differ

A collector can take several samples within a reporting interval. Check both the sampling frequency and the values actually sent to the platform before selecting the evaluation period for an alert.

## When to use shorter intervals

- Core business data
- Load testing
- Performance monitoring scenarios
- Critical link monitoring
- Core device data

## Collection and reporting options

| Classification | Implementation | Reporting cycle | Collection cycle |
| :--------- | :---------------------------------- | :------------ | :------------------------------------------------------------------- |
| Operating system | Collect indicators through the collector | 1 minute | Collect 4 times in 1 minute, a cycle of 15 seconds, take the maximum value and report **max (a total of 4 times collected in 1 minute at intervals of 15 seconds)** |
| Customized reporting | Reported to HTTP data interface through HTTP data format | Can be less than 1 minute | Determined by reporting frequency |
| Plug-in collection | Obtain user-defined plug-in data through the collector | Minimum 10 seconds | 10 seconds |

    Can the collector period be 1 second? Here we have comprehensively considered the usage scenarios and temporarily set the operating system indicators to be reported once every minute, while the platform itself can support second-level collection capabilities.

    Currently, the minimum limit of plug-in collection period is 10 seconds. Because in some cases, the collection plug-in script itself takes several seconds to execute. If it is set to 1 second, data will not be collected. Therefore, the platform sets the minimum value period to 10 seconds. , which can meet the usage scenarios of most users. However, it does not rule out that in some scenarios, users may need to use a collection cycle of 1 second, 5 seconds, or milliseconds.

## Configure a ten-second interval

In this example, both the plugin and the alert rule use ten-second intervals.

### Set the collection interval

Set the collection interval to 10 seconds and the timeout to less than 10 seconds. Check that the plugin can finish collecting data within this period.

<!-- FIGURE-PENDING EN-0136 -->

### Configure the alert rule

Choose a ten-second evaluation period in the alert rule. The evaluation period must be at least as long as the collection interval.

<!-- FIGURE-PENDING EN-0137 -->
