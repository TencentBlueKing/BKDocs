# Environment Management

Environment Management maintains workspace environments. They are shared by the whole workspace, and every application in the workspace can deploy to them. Feature environments created by an application are not listed here. See [Feature Environments](FeatureEnvironment.md).

![Environment management](../assets/67138887.png)

**Note:** Creating, editing, and deleting environments requires the SRE or Administrator role. The Developer role can only view environments and deploy to them.

## Environment Categories

How the categories differ:

| Category | Development mode | Images and deployment |
| --- | --- | --- |
| Development, test, staging | Allowed | Images can be deployed directly |
| Production | Not allowed | The image must be **promoted** in Artifact Management before it can be deployed |

Development mode means uploading a binary with `bkms-cli` to hot-update the service without restarting the container instance. See [tRPC Development Mode](TrpcDevMode.md).

## Cluster Resources

| Field | Description |
| --- | --- |
| Container project | Follows the workspace and cannot be changed here |
| Cluster | A standard cluster or a federated cluster |
| Namespace | One namespace in a cluster can be bound to only one environment. If it is taken, the conflicting environment is shown |

### Federated Clusters

An environment bound to a federated cluster has these limits or different behavior:

- The primary workload is delivered as a native Deployment. In-place update and grayscale release are unavailable.
- Autoscaling is not supported.
- Deployment precheck requires CPU and memory **Requests to equal Limits**. A mismatch is blocked. Make them equal in application configuration first.
- Reaching a container port from outside the cluster requires [HostPort mapping](HostPortMapping.md). HostPort is injected only on federated environments.
- It cannot be the source of a feature environment.
- It cannot be added to the available environments of a Polaris configuration.
- GameDeployment-Operator and Hook-Operator do not apply to federated clusters and are not shown in the component list.

## Environment Variables

The variables an application finally receives are the merge of built-in variables, shared variables, environment variables, component or service-dependency variables, and application variables. The full priority is in [Environment Variables](EnvironmentVariables.md) and [Built-in Environment Variables](BuiltinEnvVars.md).

**When they take effect:** Changing a variable at any layer only changes configuration. Values inside the process are refreshed when you **redeploy** that environment.

### Shared Environment Variables

These are workspace-level variables. Maintain them in the **Shared Environment Variables** panel on the list page, or under **Environment Configuration** on the environment details page.

- Scope is one of two choices: every environment in the workspace, or only one category.
- A variable can be marked sensitive. Its value is masked on the page. Only the application process receives the plaintext.
- Built-in variables are read-only in the list. They cannot be edited or deleted.
- Importing a `.env` file shows a preview before anything is written.

## APM and Observability Data

![APM and observability data](../assets/67148693.png)

- When created automatically, the APM instance name is the environment name. An instance with the same name is reused and is not created again.
- After binding, the platform injects `BKMS_BKAPM_API`, `BKMS_BKAPM_HTTP_API`, and `BKMS_BKAPM_TOKEN` into that environment. The application reports through them.
- Several environments can share one APM instance. Their data is mixed in that instance, so filter by environment or namespace when you view it.
- **Switching the APM instance unbinds and binds again.** The token variable of the current environment is replaced. Historical data stays on the old and new instances and is not migrated. A running service reports to the new instance only after it is redeployed.

## Delete an Environment

1. Have every application in that environment **remove its deployment** first. If applications remain, deletion is rejected and those applications are listed.
2. On the environment details **Basic Information** page, click **Delete Environment** and type the environment name to confirm.

Deletion also unbinds APM. The environment's configuration, variables, and operation log are deleted permanently and cannot be restored.

## FAQ

**Q: Why is the feature environment I just created missing from the list?**

A: A feature environment belongs only to the application that created it. It appears on that application's deployment and configuration pages, not in the workspace environment list, and other applications cannot deploy to it.

**Q: The environment exists. Why can I not select it in the application?**

A: Check whether the Cluster Resources column says **Not configured**. An unconfigured environment cannot be a deployment target. Also confirm that you have permission to deploy to that environment.

**Q: Can two environments share one namespace?**

A: No. One namespace in a cluster can be bound to only one environment.

**Q: I changed a shared variable. Why does the application still see the old value?**

A: Two reasons. The variable was only written into configuration, and the process environment is refreshed on the next deployment. Or the application defines an application-level variable with the same name, and the application level has higher priority.

**Q: After I switch APM, can I still see the old observability data?**

A: Historical data stays on the original APM instance and is not migrated. View it on the original instance.
