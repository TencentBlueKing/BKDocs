# Application Configuration

Open the application details → **Configuration** on the left → **Application Configuration**.

![Application configuration](../assets/67208892.png)

## Environment View

Configuration is organized by environment. The value that takes effect in one environment is the default configuration plus that environment's override:

- **Default configuration**: The baseline for every environment. Other environments inherit these values. Startup configuration can be changed only here.
- **A specific environment**: Inherits the default, and can override it. Overridden fields are marked. Later changes to the default are no longer synced to that environment.
- From a specific environment view, **Restore default configuration** makes a section follow the default again.

**Note:** Saving only writes configuration. Redeploy the target environment in Deployment Management (usually **Configuration only**) for it to take effect.

**Default application configuration** in Workspace Settings affects only applications created later. It does not change existing applications. See [Workspace Settings](WorkspaceSettings.md).

---

## Deployment Configuration

### Startup (global)

Set the start command and its arguments. Every environment shares them, and they can be changed only from the **Default configuration** view.

This is how the container process is started. At deploy time, this page overrides the `ENTRYPOINT` baked into the image.

### Lifecycle (can be overridden per environment)

- **Pre-stop command (preStop)**: Runs before the container terminates. Often used for a graceful exit. After the switch is on, choose **Stop wait time** (seconds, default 30) or **Custom command** (shell or exec).
- **Graceful shutdown time (terminationGracePeriodSeconds)**: The longest time to wait for `preStop`. The default is 30 seconds. If `preStop` has not finished when the timeout hits, the container is killed.

During `preStop`, the instance is removed from Polaris traffic first, and the process receives `SIGTERM` later. Leave 10–30 seconds. See [Polaris Lifecycle](Polaris/Lifecycle.md).

### Health Probes (can be overridden per environment)

The three probes are independent. Each can be edited, disabled, or restored to the default. Probe methods are HTTP, TCP, and command.

- **Liveness probe**: Checks whether the container is alive. On failure, kubelet kills the container and follows the restart policy. A probe that is too strict causes useless restarts.
- **Readiness probe**: Checks whether the container is ready for traffic. On failure, the Pod is removed from the Service endpoints. The container is not killed.
- **Startup probe**: Checks whether the application has finished starting. The other two probes stay inactive until it succeeds. On failure, the container is killed and restarted. The readiness probe must be enabled before you can configure a startup probe. Disabling the readiness probe also disables the startup probe.

Probes also decide when Polaris registration happens. With no readiness probe, the process is Ready and registered as soon as it starts. With a readiness probe, registration waits until the probe passes.

### Resource Specs (can be overridden per environment)

| Field | Description |
| --- | --- |
| Instance count | Desired replicas. Minimum 1 |
| CPU requests / CPU limits | Choose from the list or enter a custom value, from 0.1 core to 32 cores |
| Memory requests / Memory limits | Choose from the list or enter a custom value, from 256Mi to 64Gi |

Limits cannot be smaller than requests. Save fails validation if they are.

If autoscaling is enabled for this environment, the instance count is decided by the autoscaling minimum and maximum. Change the replica count under **Scaling** in Deployment Management.

**Note:** A federated cluster requires CPU and memory Requests to equal Limits. Otherwise deployment precheck blocks the deploy. Fix the values here first.

### Update Strategy (can be overridden per environment)

These apply during a rolling update. Both fields accept a non-negative integer or a percentage. The default for both is 25%:

| Field | Description |
| --- | --- |
| Max surge (maxSurge) | During a rolling update, the maximum number of extra Pods that may be created beyond the desired replica count |
| Max unavailable (maxUnavailable) | During a rolling update, the maximum number of Pods that may be unavailable at the same time |

If you only change the image and want the Pod IP to stay the same, choose **Image only (in-place restart)** at deploy time. These two fields do not affect that mode.

### Metadata (can be overridden per environment)

Add **Labels** and **Annotations** to the running instances. Common uses are metric collection, scheduling, and linking resources. What you enter is appended on top of the platform defaults and does not overwrite values the platform already set.

The two blocks are edited separately. Table mode and text mode are both supported. Text mode is one `key=value` per line and can be copied in one step. Reserved platform label keys cannot be used as custom keys.

### Network Access (can be overridden per environment)

**VPC network (underlay)** switch: when it is on, the container gets a VPC IP and can talk to the data-center network directly. Turning it on or off takes effect only after the target environment is redeployed.

### Development Mode

Development mode is configured per environment and is available only on non-production environments. See [tRPC Development Mode](TrpcDevMode.md).

---

## Configuration Files

The configuration-files tab manages files mounted into the container. There are two kinds:

- **Framework configuration file**: tRPC YAML or TAF XML. One per application. It cannot be deleted.
- **Other configuration files**: Extra files the business needs in the container, such as an Nginx config or business `properties`. Create them as needed, and choose which environments they are mounted into.

Both kinds support per-environment configuration, version comparison, and rollback, but the per-environment model differs. A framework file can use a diff merge or be maintained independently. Another file saved for an environment is the full content, and it no longer follows the default.

File-name and path rules, merge rules, environment-variable syntax, and versioning are in [Configuration Files](ConfigFiles.md).

---

## Environment Variables

Application-level variables apply only to the current application, and they override environment variables, shared variables, and built-in variables with the same name. Layers, priority, and reference syntax are in [Environment Variables](EnvironmentVariables.md) and [Built-in Environment Variables](BuiltinEnvVars.md).

**Note:** After any layer changes, redeploy the target environment before the process receives the new value.

---

## How This Page Relates to Other Configuration Pages

- Variables that apply to every application are edited in **Shared Environment Variables** in Environment Management, or in **Environment Configuration** of one environment.
- Variables that apply only to the current application use the **Environment Variables** tab on this page.
- Polaris, component configuration, and HostPort mapping each have their own menu under **Configuration** on the left. See [Polaris Configuration](Polaris/Overview.md) and [HostPort Mapping](HostPortMapping.md).
- To change the replica count of what is running right now, use **Scaling** in Deployment Management. That changes the replicas actually running in the cluster. It is not the same as the instance count in the resource specs on this page.

## Scope

This page covers platform-managed applications. Deployment parameters of an application deployed from a Chart live in the Chart Values files, maintained in **Application Orchestration**. See [Application Orchestration](AppOrchestration.md).

The framework configuration file name cannot be changed after creation. TAF is the exception: the file name can still be changed under **Framework Configuration File**.

---

## FAQ

**Q: What does the orange bar next to a field mean in an environment view?**

A: This environment has overridden the default. Later changes to the default are not synced here. **Restore default configuration** makes it follow the default again.

**Q: Save succeeded. Why did production not change?**

A: Saving only writes configuration. Redeploy that environment in Deployment Management for the change to take effect.
