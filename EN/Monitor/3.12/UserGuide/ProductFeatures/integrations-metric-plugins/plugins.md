# Plug-in production

All collection configurations need to define plug-ins first (except built-in plug-ins, such as logs). Plug-ins include built-in plug-ins and custom plug-ins, business private plug-ins and public plug-ins, local collection and remote collection modes of plug-ins, and support different operating systems.

## Preliminary steps

> Note: Linux and Windows only support 64-bit operating systems by default. If you need to support 32-bit operating systems, you need to customize it.

Plug-in output format description:
Review the [data model](../../ProductArchitecture/datamodule.md) for the Prometheus text format used for metric samples.

**How collection works**

The collector runs the configured plugin against the selected targets. The plugin returns measurements and labels, which the collector reports as metrics and dimensions. Verify the returned fields during debugging before creating a collection task.

<!-- FIGURE-PENDING EN-0335 -->

**Explanation of terms**:

* **Collector**: Monitor Collector monitors the built-in collector, like bkmonitorbeat manages the collection plug-in.
* **Collection plug-in**: User-defined collection plug-in, which can be infinitely expanded based on standard requirements.

> The difference between the two, please see [Explanation of Terms](../../Term/glossary.md) for more information

## List of main functions

* Supported operating systems: Linux, Windows, AIX6, AIX7
* Supported plug-in types: Exporter, DataDog, Script (Linux: Shell, Python, Perl, custom, Windows: PowerShell, VBS, Python, custom), BK-Pull, JMX
* Supported operating modes: public plug-in, remote plug-in, official plug-in
* Parameter definition: command line parameters, environment variables, positional parameters
* Plug-in import and export
* Plug-in debugging
* Plug-in definition: LOGO, description, indicator dimension unit, etc.

## Choose how to create a plugin

Open the metric plugin list under **Integrations**. Search by name or category before creating a plugin. If a suitable plugin is available, use it in a collection task.

<!-- FIGURE-PENDING EN-0336 -->

The production of plug-ins is divided into several situations:

1. Online definition, defined directly in the web interface, for example: [How to use open source Exporter](../integrations-metric-plugins/import_exporter.md)
2. Define offline. Make the plug-in package offline and import it directly, for example: [How to define DataDog plug-in offline](../../Dev/import_datadog_offline.md)
3. Development of the collection program itself, such as:
     * [Exporter plug-in development](../../Dev/plugin_exporter_dev.md)
     * [Datadog plugin development](../../Dev/plugin_datadog_dev.md)

### Plug-in import and export

Plug-in import supports the import and export of a single custom plug-in

Certified plug-ins can be imported in batches

> **NOTE**:
> 1) Because the official plug-in is a public plug-in by default, only administrators can import it.
> 2) You can also export related plug-ins in the configuration import and export of the menu

### Online production plug-in

**Basic process of plug-in definition**:

* **Step one: Plug-in definition**
     * Enter the plugin ID, alias, and category. Select the visibility and whether the plugin runs remotely.
     * Main content of the plug-in:
         * Script/binary program/configuration content
         * Parameter definition
     * Auxiliary information of the plug-in: description, LOGO

<!-- FIGURE-PENDING EN-0337 -->


> Note: Public plug-ins can only be set with platform permissions. Once set up, the entire platform and all services are available.

* **Step 2: Plug-in debugging**

    Choose a test host with access to the monitored service. Verify that the plugin returns the expected measurements and labels before saving.

    * Steps:
         * Fill in parameters
         * Select debugging machine
         * Debugging process
         * Set indicators and dimensions
         * save

<!-- FIGURE-PENDING EN-0338 -->

<!-- FIGURE-PENDING EN-0339 -->

#### Parameter definition description

Three methods are provided for parameter definition: command line parameters, positional parameters, and environment variables.

##### Command line parameters

The most common way to define parameters.

Such as the startup parameters of redis_exporter

| Name | Environment Variable Name | Description |
| -------------- | ------------------------- | ---------------------------------------------------------- ---------- |
| redis.addr | REDIS_ADDR | Address of the Redis instance, defaults to `redis://localhost:6379`. |
| redis.password | REDIS_PASSWORD | Password of the Redis instance, defaults to `""` (no password). |

As defined `--redis.addr redis://localhost:6379`

It can be set like this: Select command line parameters

* Parameter name: `--redis.addr`
* Default value: text `redis://localhost:6379`
* Parameter description: Address of the Redis instance, defaults to `redis://localhost:6379`

For more complete plug-in production of redis_exporter, view [Making Exporter plug-in (reusing Prometheus plug-in)](../integrations-metric-plugins/import_exporter.md)


##### Positional parameters

It is often used in shell scripts, such as `$1,$2`.

For example, script execution `./script1.sh localhost 6379`

Then there must be a place to receive it in the script.

```bash
#!/bin/bash
redis-cli -h $1 -p $2
```

Then you can set it like this (taking $1 as an example): Select the position parameter

* Parameter name: `redis address` # The parameter name is a display name in the positional parameter. This will be displayed in the parameter filling part when the plug-in is used.
*Default value: text `localhost` # You can set the default value or not set it
* Parameter description: `Fill in the redis address, the default is localhost`

> Note: `$1 $2` is determined by the order of setting.

##### Environment variables

Environment variables are used in the program to obtain the content. Just use environment variable parameters to define.

For example, if you directly obtain a variable in the environment variable in the program, you want this variable to be set by the user of the plug-in `os.getenv('PYTHONPATH')`

Then you can set it like this: Select environment variables

* Parameter name: `PYTHONPATH`
* Default: text `/usr/bin/python`
* Parameter description: `Python path defaults to /usr/bin/python`

#### Script plug-in definition

Script is a user-defined script for Metrics collection. As long as it conforms to the standard format of monitoring, the data can be collected. Supported scripts are:

*Linux: Shell, Python, custom

* Windows: Shell, Python, VBS, PowerShell, Custom

> INFO: Customization is executed directly without an interpreter. Such as ./script

<!-- FIGURE-PENDING EN-0340 -->


* [Create Script plug-ins (multiple plug-in types)](../integrations-metric-plugins/script_collect.md)



#### Exporter plug-in definition

Exporter is used to expose metrics of third-party services to Prometheus. It is an important component in Prometheus.

According to the specifications of the monitoring platform plug-in, the open source Exporter plug-in can be turned into the collection capability of the monitoring platform.

The running Exporter is a go binary program that needs to define the startup process and occupied ports.

<!-- FIGURE-PENDING EN-0341 -->

* [Make Exporter plug-in (reuse Prometheus plug-in)](../integrations-metric-plugins/import_exporter.md)

#### Datadog plugin definition

Prepare the integration package for the target operating system. Select the Datadog plugin type, provide the package and configuration, then run a test against the intended component. Verify that the returned metric names and dimensions match the integration.

<!-- FIGURE-PENDING EN-0342 -->

* [Make DataDog plug-in](../integrations-metric-plugins/import_datadog_online.md)

#### JMX plug-in definition

JMX can collect the service status of any java process with the JMX service port enabled, and collect the jvm information of the java process through JMX.

Including information such as gc time consumption, gc times, gc throughput, old generation usage, new generation promotion size, number of active threads, etc.

<!-- FIGURE-PENDING EN-0343 -->

* [Make JMX plug-in](../integrations-metric-plugins/plugin_jmx.md)

#### BK-Pull plug-in definition

Use BK-Pull when an existing service already exposes metrics. Specify the endpoint and test whether the collector can read and parse its output.

<!-- FIGURE-PENDING EN-0344 -->

* [How to directly obtain Prometheus data](../integrations-metric-plugins/howto_bk-pull.md)

#### Remote plugin definition

Use remote collection when a separate collector host can reach the target service. Enable remote collection in the plugin definition, specify how the plugin receives the target address and port, and test it from the collector host. Verify that the reported target identifies the monitored service.

<!-- FIGURE-PENDING EN-0345 -->

  * [How to implement monitoring without installing BlueKing Agent](../integrations-metrics/noagent_monitor.md)


#### Public plug-in definition

Only administrators can set the public plug-in. After it is set as a public plug-in, all users of the monitoring platform can use the plug-in.

<!-- FIGURE-PENDING EN-0346 -->

> Note: Once it is set as a public plug-in and has collection configuration, it cannot be canceled unless there is no collection dependency.

### Offline production plug-in

Plug-ins can also be imported directly through offline production. Offline plug-in production mainly understands the configuration content and relationships of various plug-ins.

* [How to make DataDog plug-in offline](../../Dev/import_datadog_offline.md)
* [Plug-in package configuration file description](../../Dev/plugins_explain.md)

### Upgrade plugin

Every time a plug-in is modified, the version will be recorded, and the version records are divided into two categories. Such as: x.y. The action of upgrading the plug-in will have a corresponding upgrade reminder in the collection configuration after editing the plug-in.

> Note: x and y change independently and are not affected.

Large version x

- Binary/script modifications
- Configuration template modification
- Parameter modification
- Whether it is remote collection

small version y

- Plugin indicators
- Plugin description
- Plugin alias
-LOG
