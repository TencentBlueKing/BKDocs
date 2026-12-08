# Lifecycle

## Introduction

Polaris instance registration and deregistration in BKMS depend on the `bcs-polaris-operator` component provided by BCS. Under the hood, this stays aligned with the instance lifecycle in Kubernetes.

An instance usually goes through these stages:

`Creating` → `Running` → `Deleting` → `Deleted`

The platform registers the instance with the Polaris service only while the instance is `Running`. When the instance starts to be destroyed (a rolling update, removing a deployment, and similar cases), it is deregistered from the Polaris service.

> Deregistration does not interrupt connections that are already established.

By default, the instance is treated as `Running` (and registered with Polaris) as soon as the business process starts. If the business wants to control when binding and unbinding happen, customize **Application Configuration → Lifecycle / Health Probes**.

![Lifecycle and probe configuration](../../assets/58470865.png)

## Scenarios

### Graceful Shutdown

By default, shutdown works like this:

1. The main process receives `SIGTERM` (15). At the same time the platform notices that the service is exiting, and **the instance is deregistered from Polaris**.
2. If it has not exited after 30 seconds (the default graceful-shutdown time), it is force-terminated with `SIGKILL` (9).

To run a custom exit command, configure **Lifecycle → Pre-stop command**. The main process receives `SIGTERM` only after that command finishes.

For example, a pre-stop command that waits 30 seconds (equivalent to `sleep 30`):

![Pre-stop command](../../assets/58483271.png)

The flow is then:

1. The instance enters the pre-stop drain and runs `sleep 30`. It is deregistered from Polaris, but it does not receive `SIGTERM`. No new traffic arrives, and in-flight requests can still be handled.
2. After 30 seconds the pre-stop command finishes, and the process receives `SIGTERM`.
3. After the graceful-shutdown timeout, if the process is still running, it receives `SIGKILL` and is force-terminated.

> **Set `preStop` to 10–30 seconds so in-flight requests finish and the service is deregistered from Polaris before it exits.**

### Health Probes

Health probes decide, from business logic, whether the instance is running normally. If none are configured, the instance is treated as healthy as soon as the business process starts.

![Health probe configuration](../../assets/58483870.png)

The main difference: when the probe is not satisfied, **a liveness probe kills and restarts the container, while a readiness probe only marks the instance unhealthy**.

Suppose both probes check health with an HTTP request to local port 80.

Liveness probe:

1. The business is running, the instance is healthy, and the platform registers it with Polaris.
2. The liveness probe fails, and the container starts to exit and restart. If a **pre-stop command** is configured, it runs here (the same flow as graceful shutdown above).
3. After the container restarts and the probe succeeds, the instance is healthy again and is registered with Polaris again.

Readiness probe:

1. The business is running, the instance is healthy, and the platform registers it with Polaris.
2. The readiness probe fails, the instance is marked unhealthy, and it is deregistered from Polaris.
