# Quick access

Quick Access uses a simple website as a reference example to demonstrate how to achieve comprehensive monitoring coverage. This will also give you a basic understanding of the use of the monitoring platform.

Rough steps:

* step 1 Understand the website structure and determine monitoring points
* step 2 CMDB configuration and preparation
* step 3 Configure host-operating system and host-process monitoring
* step 4 Configure service-component monitoring
* step 5 Configure service-log monitoring of service module
* step 6 Configure application-service dialing test monitoring
* step 7 Supplement business monitoring through customized reporting
* step 8 Share configuration

## step 1 Understand the website structure and determine monitoring points

<!-- FIGURE-PENDING EN-0776 -->

| Purpose | IP | Process | Description |
| ------------ | ----------- | ------------------ | ----------------- |
| web1 | 10.0.0.1 | nginx php-fpm | typecho blog program |
| web2 | 10.0.0.1 | nginx php-fpm | typecho blog program |
| mysql master | 10.0.0.1 | mysql mysqld_safe | database master |
| mysql slave | 10.0.0.1 | mysql mysqld_safe | database slave |

In order to ensure the stability of this BLOG website, a comprehensive monitoring needs to meet at least the following monitoring requirements:

1. Operating system data of 4 hosts -- monitoring the stability of the hosts
2. Process data on 4 hosts -- monitor the running data and survival of the process
3. Component operation data of nginx, php-fpm, mysql -- Monitor the operation data of components
4. Log data of the blog program -- collecting log positioning and log keyword alerts
5. Website dial-up test data -- remote monitoring of website availability

> The blog program chose Typecho, a lightweight program, as an example.

## step 2 CMDB configuration and preparation

* [Create Business](../../../Configuration Platform/Product White Paper/Product Functions/BusinessManagement.md)
* [Create a cluster](../../../Configuration Platform/Product White Paper/Product Functions/SetTemp.md)
* [Create module](../../../Configuration Platform/Product White Paper/Product Functions/Model.md)

     > If the process configuration is the same on each machine, it is recommended to use the functions of cluster template and service template.
     > If the process configuration is different on each machine, it is recommended to check [How to implement multi-instance monitoring](../Other/guide/multi_instance_monitor.md)

For more information, please see [Preparation](./prepare.md)

For each web host, register the nginx and PHP-FPM processes. Verify the process names and ports against the running service.

<!-- FIGURE-PENDING EN-0777 -->

<!-- FIGURE-PENDING EN-0778 -->

For the primary and replica database hosts, check the MySQL process definitions and the listening ports separately.

<!-- FIGURE-PENDING EN-0779 -->

For more process configuration methods, see [Process Configuration Types](../Other/guide/process_cases.md)

## step 3 Configure host-operating system and host-process monitoring

After configuring the process information, you will see the corresponding collected data in "Host Monitoring".

<!-- FIGURE-PENDING EN-0780 -->

The platform comes with default policies. Please view [built-in policies](../Other/functions/addenda/builtin-rules.md) for details. When the built-in policies do not meet the needs, you can add monitoring policies.

In **Management → Alert Rules**, create a process port rule for the services registered in the CMDB. Verify the monitored hosts and recipients.

<!-- FIGURE-PENDING EN-0781 -->

Open **Alarms** and check whether the reported process and target match the rule.

<!-- FIGURE-PENDING EN-0782 -->

For more information, please view scenario cases:

* [Host Monitor](../Other/functions/scene/host-monitor.md)
* [How to monitor the process](../Other/guide/process_monitor.md)
* [How to monitor the operating system](../Other/guide/os_monitor.md)

## step 4 Configure service-component monitoring

For MySQL and Nginx, you can quickly realize component monitoring needs by using the official built-in components of the monitoring platform. For more built-in components, view "Navigation → Monitoring Configuration → Plugins"

* [Built-in plug-ins](../Other/functions/addenda/builtin-plugins.md)
* [Plugin Management](../Other/functions/conf/plugins.md)

When using it, just use the plug-in capability directly in "Navigation → Monitoring Configuration → Collection". Set according to the plug-in configuration method.

<!-- FIGURE-PENDING EN-0783 -->

The collected data can be viewed in "Inspection View" and "Dashboard". For more usage methods, see [Collection Configuration](../Other/functions/conf/collect-tasks.md)

<!-- FIGURE-PENDING EN-0784 -->

For details on policy configuration, see [Policy Configuration](../Other/functions/conf/rules.md)

For example, PHP-FPM does not have a built-in official plug-in that can be used directly. You can check [How to monitor open source components](../Other/guide/component_monitor.md).

## step 5 Configure service-log monitoring of service module

Collect program access logs

Create a log collection task for the application access logs. Select the web hosts and the log path used by the application.

<!-- FIGURE-PENDING EN-0785 -->



- Parse the access log fields and check that the request path is available for keyword matching.

<!-- FIGURE-PENDING EN-0786 -->

Data retrieval - View the data collected by the log. For more usage methods, see [Data retrieval](../Other/functions/analyze/data-search.md).

<!-- FIGURE-PENDING EN-0787 -->

Configure log alarms - the log keyword contains the admin path, and an alarm will be issued if the number of accesses per minute is greater than 50.

<!-- FIGURE-PENDING EN-0788 -->

For more log monitoring configuration, see [How to monitor through log data](../Other/guide/log_monitor.md)

## step 6 Configure Application-Service Dial Test Monitoring

Add remote home page detection and determine the stability of the website through service dial testing.

- Create a synthetic task for the home page. Select the probe nodes and define the expected response time.

<!-- FIGURE-PENDING EN-0789 -->

- Open the task results and compare availability and response times across probe nodes.

<!-- FIGURE-PENDING EN-0790 -->

You can also set monitoring strategies for availability and response time. Please check out more.

* [Service Dial Test](../Other/functions/scene/dial.md)

## step 7 Supplement business monitoring through customized reporting

If you want to report monitoring data directly in the business code, there are methods such as SDK, command line tools, and HTTP.

For details, please view [custom reporting function](../Other/functions/conf/custom-report.md)

## step 8 Share configuration

If the website architecture of each business is similar, would it be very cumbersome to configure step3-step6 every time? Then make them into a template and export and import them directly.

Export the selected configurations from **Integrations → Import / Export**. Import them into the destination business and verify its monitoring targets separately.

<!-- FIGURE-PENDING EN-0791 -->

For more information, please see [Introduction to Import and Export Functions](../Other/functions/conf/import-export.md)
