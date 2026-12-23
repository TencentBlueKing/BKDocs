# How to make Exporter plug-in online

The monitoring platform is compatible with the import capability of [Prometheus Exporter](https://prometheus.io/docs/instrumenting/exporters/). Obtain the source code from Github to compile the binary or directly obtain the release. According to the plug-in specifications of the monitoring platform, monitoring collection can be transformed. It's very simple.

## Environment preparation

1. Golang compilation environment
2. Find the open source Exporter [Exporter list](https://prometheus.io/docs/instrumenting/exporters/)

> The following content takes redis_exporter as an example, [redis_exporter](https://github.com/oliver006/redis_exporter)

## Edit Exporter

3. Compile according to the readme.

```bash
$ go get github.com/oliver006/redis_exporter
$ cd $GOPATH/src/github.com/oliver006/redis_exporter
$ go build
$ ./redis_exporter <flags>
```

## Define monitoring platform plug-in

4. Add the new plug-in, fill in the relevant information and upload the compiled binary program.

<!-- FIGURE-PENDING EN-0643 -->

5. View the command line parameters, select commonly used parameters and set them

     * View parameter content `redis-exporter -h`

<!-- FIGURE-PENDING EN-0644 -->

     * Setting parameters

<!-- FIGURE-PENDING EN-0645 -->

     * 1) Binding port: refers to the default port for the plug-in to run. If the default port is occupied, an available port will be automatically added.
     * 2) Bind host: The default is 10.0.0.1. Others are not supported yet and are mainly provided to

     > Note: This is not the port of the redis service, but the port where the Exporter runs. The bound host is also the host where Exporter runs.

     > `${port}` and `${host}` are two built-in variables to let `bkmonitorbeat` know the listening port and location.

     * 3) Define the required parameters

         * Required parameters: In order for `bkmonitorbeat` to discover the Exporter, `${port}` and `${host}` need to be used

<!-- FIGURE-PENDING EN-0646 -->

         * Common parameters: specify the address of the service such as redis

<!-- FIGURE-PENDING EN-0647 -->

         * Commonly used parameters: when the redis service connection method requires a password

<!-- FIGURE-PENDING EN-0648 -->

6. View the collected indicators and make settings

How to view indicators:

1\) readme file

2\) Start the Exporter command line locally `curl http://10.0.0.1:9121/metrics`

<!-- FIGURE-PENDING EN-0649 -->

7. Add a logo and a description that identifies the service being monitored.

<!-- FIGURE-PENDING EN-0650 -->

### Plug-in debugging and verification

8. Run the plugin test with the configured connection parameters. Check that the exporter starts and returns the expected metrics.

<!-- FIGURE-PENDING EN-0651 -->

### Plug-in to collect data

9. Create a collection task from the tested plugin. Supply the Redis connection parameters for the target hosts and deploy the task.

<!-- FIGURE-PENDING EN-0652 -->

> **Note**: Because redis is bound to the intranet IP, you need to use CMDB variable parameters to solve the collection. `redis://{{target.host.bk_host_innerip}}:6379`

10. View **Check View** to confirm whether the data has been reported.

<!-- FIGURE-PENDING EN-0653 -->

<!-- FIGURE-PENDING EN-0654 -->

> **Note**: Because data collection has a certain periodicity, wait at least two minutes before you can see the corresponding data points.

### Policy configuration and view configuration

11. Select a reported Redis metric, specify the target, and define the rule’s trigger conditions.

<!-- FIGURE-PENDING EN-0655 -->

12. In **Alarms**, check the target and the alert time against the rule you configured.

<!-- FIGURE-PENDING EN-0656 -->

13. Add views to the dashboard

### Plug-in export and share

The produced plug-ins can also be exported to other people or other businesses for use. If you are an administrator, you can also share the plug-in for use by the entire platform.
