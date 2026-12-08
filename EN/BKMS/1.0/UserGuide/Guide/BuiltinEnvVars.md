# Built-in Environment Variables

At deploy time the platform injects a set of built-in variables into the container. Values come from the environment configuration, the APM instance bound to that environment, Pod runtime information, and Polaris configuration. The business does not fill them in. They take effect together with the variables you configure in [Environment Variables](EnvironmentVariables.md). When names collide, the priority at the end of this page applies. In the environment-variable list they are read-only and cannot be edited or deleted.

## Environment Variables

Environment variables are injected for the current environment at deploy time. Values come from the environment name and category in **Environment Management**.

| Key | Value |
| --- | --- |
| `BKMS_ENV_NAME` | Environment name, for example `production` or `test` |
| `BKMS_ENV_TYPE` | Environment category: `development`, `test`, `staging`, or `production` |
| `BKMS_ENV_NAMESPACE` | Kubernetes namespace bound to the environment |
| `BKMS_ENV_CLUSTER` | BCS cluster ID bound to the environment |

The category is chosen when the environment is created. The name is chosen by the creator. One workspace can have several environments in the same category.

**Note:** `BKMS_ENV_NAMESPACE` and `BKMS_ENV_CLUSTER` are injected only after the environment is bound to a cluster.

A feature environment has its own `BKMS_ENV_NAME` and a dedicated namespace. Its category is inherited from the source environment. The platform generates the feature-environment name. Do not parse that string in business logic.

## APM Variables

When you create an environment, you can create a dedicated APM instance automatically, or link an existing APM instance in the same environment category so several environments share one collector. Either way, the platform writes the collector information into that environment's variables.

| Key | Value |
| --- | --- |
| `BKMS_BKAPM_API` | APM gRPC collector address, for example `apm-collector.example.com:4317` |
| `BKMS_BKAPM_HTTP_API` | APM HTTP collector address, for example `http://apm-collector.example.com:4318` |
| `BKMS_BKAPM_TOKEN` | APM collector token |

**Note:** After you rebind APM, redeploy so the process reads the new address and token.

## Application and Instance Variables

| Key | Value | Injected for |
| --- | --- | --- |
| `BKMS_APP_NAME` | Application name | All applications |
| `BKMS_CONTAINER_NAME` | Main container name | Platform-managed applications only |
| `BKMS_POD_IP` | Pod IP (`status.podIP`) | All applications |
| `BKMS_POD_NAME` | Pod name (`metadata.name`) | All applications |
| `BKMS_NODE_IP` | Node IP (`status.hostIP`) | All applications |
| `BKMS_CPU_LIMIT` | Main-container CPU limit (a Kubernetes quantity string, for example `0.2` or `200m`) | Platform-managed applications only |
| `BKMS_MEMORY_LIMIT` | Main-container memory limit (a Kubernetes quantity string, for example `2Gi` or `2048Mi`) | Platform-managed applications only |

`BKMS_POD_IP`, `BKMS_POD_NAME`, and `BKMS_NODE_IP` are known only when the Pod starts. If a framework configuration file references them, the platform first writes a placeholder. An init container replaces it with the real value after the Pod starts, so the configuration file can read the actual IP.

## HostPort Variables

After you declare a container port under **Configuration → Network Access → HostPort Mapping** and deploy to an environment bound to a federated cluster, the platform also injects a node-port variable:

```text
BCS_RANDHOSTPORT_FOR_CONTAINER_PORT_<container port>
```

If the declared container port is `8000`, the variable name is `BCS_RANDHOSTPORT_FOR_CONTAINER_PORT_8000`, and the value is the node port allocated at deploy time. The external address is `BKMS_NODE_IP` plus that variable. See [HostPort Mapping](HostPortMapping.md).

## Polaris Variables

When a Polaris configuration is set to **Take effect on next deployment**, the platform writes credentials into the application environment variables:

| Key | Value |
| --- | --- |
| `<instance name>_polarisToken` | Polaris token. This is a sensitive variable |
| `<instance name>_serviceport` | The service port filled in for that configuration |

`<instance name>` is the instance name entered when the Polaris configuration was added. At deploy time the platform builds the variable names from that name and injects them. These two variables are injected only when the effective mode is **Take effect on next deployment**. If you choose **Take effect immediately**, the platform delivers the credentials directly. See [Polaris Configuration](Polaris/Overview.md).

## Variable Priority

Application variables, service-dependency variables, environment variables, and shared variables can all override a built-in variable with the same name. The full priority is in [Environment Variables](EnvironmentVariables.md).

## Notes

- Overriding a built-in variable affects framework-configuration rendering and platform features. Confirm the impact before you do it.
- Changes to environment variables, and rebinding APM, take effect only after a redeploy.
- `${BKMS_ENV_NAME}` in a tRPC configuration file is expanded by the tRPC framework inside the process. The platform does not substitute the configuration file before delivery.
