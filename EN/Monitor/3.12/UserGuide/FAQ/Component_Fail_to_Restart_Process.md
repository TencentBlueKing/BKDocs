# Component monitoring failed to start Exporter, fail to restart process

## Problem Description

A component deployment fails while restarting the exporter process. Find the deployment job that ran on the affected host to identify the component and the arguments used to start it.

<!-- FIGURE-PENDING EN-0455 -->

## Troubleshooting method

1. Open **Execution History** on the job platform. Find the task for the affected host around the time the component was deployed, then open its details.

<!-- FIGURE-PENDING EN-0456 -->

2. After entering the task details, view the step details. Record component name and script parameters

<!-- FIGURE-PENDING EN-0457 -->

3. Use job or log in to the target machine and execute the script

Assume that the component name is `oracle_exporter` and the script parameters are `--port=1521 --host=10.0.0.1`

```bash
cd /usr/local/gse/external_collector/oracle_exporter
./oracle_exporter --port=1521 --host=10.0.0.1
```

Then solve the problem based on the specific error message

- The port is occupied: Exporter has been started, just kill the process and re-issue it.
- For oracle components, it is usually due to the lack of `libclntsh.so` library
