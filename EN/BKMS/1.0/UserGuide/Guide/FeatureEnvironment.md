# Feature Environments

A feature environment is an environment opened for the current application only. It can be deployed and configured. It belongs to this application. Other applications cannot see it, and it does not appear in the workspace environment list.

**Note:** Helm and Agones are not supported yet. tRPC and TAF can use feature environments on the application deployment page.

## Workspace Environment or Feature Environment

Environments created in workspace Environment Management are ordinary environments. They can be categorized as development, test, staging, production, and so on, and every application can deploy to them.

A feature environment is created on the application's deployment page and can be used only by the current application. It fits these cases:

- A requirement or a bug fix needs its own validation, and you do not want to occupy the shared test or staging environment.
- During joint debugging with upstream and downstream services, this application needs an isolated instance.
- You destroy it after validation, so environments do not pile up.

| | Ordinary environment | Feature environment |
| --- | --- | --- |
| Ownership | The whole workspace. Every application can use it | The current application only |
| Where you see it | Workspace Environment Management, and each application's environment selector | Only on this application's deployment, configuration, and similar pages |
| How it is created | Created in the workspace. You choose the name and namespace | Created on the application deployment page from an existing environment |
| Cluster and category | Chosen at creation | Inherited from the source environment |
| Application configuration | Maintained by each application | Configuration from the source environment is not copied. The application default is used |
| Namespace | Chosen at creation | Assigned automatically, and not shared with the source environment |

Creating a feature environment takes only basic information from the source environment, such as the cluster and the environment category. Later configuration changes or a cluster change on the source environment are not synced to a feature environment that already exists.

## Where to Operate

Open the application → **Deployment Management**:

- **List**: **Feature environments linked to this application**. View the list, and deploy, configure, or destroy.
- **Create**: **New Environment**. Create a feature environment from an existing environment.

![Feature environment list](../assets/64351832.png)

Creation does not deploy automatically. Deploy once more. When you are done, remove the deployment first, then destroy the environment.

### Configure Environment Variables

Each feature environment has its own custom variables. Both entries open that environment's **Environment Configuration** page:

- **Environment Variables** in the action column of the feature-environment list
- **Configure Environment Variables** in the side panel after creation succeeds

![Configure feature-environment variables](../assets/67166541.png)

**When they take effect:** Changing a variable only changes configuration. **Redeploy** that feature environment once for the new value to be written into the running instance.

**Note:** Creating a feature environment does not copy custom variables from the source environment, and later variable changes on the source are not synced. Shared variables always apply to feature environments. You do not need to repeat them on every feature environment.

### Easy to Miss When Configuring

A feature environment appears in these places, and it is **not** selected automatically after creation:

- **Available environments** of a Polaris configuration (grouped by environment category; feature environments are marked **Feature**)
- **Environments where this component is available** on a component instance
- Environments where an alert policy applies

To register the feature environment with Polaris, or to attach a component, select it in that configuration, then follow that configuration's own rule (take effect immediately, or redeploy). Polaris setup is in [Polaris Configuration](Polaris/Overview.md).

Environment variables work the same way: shared variables apply automatically, custom variables from the source environment are not carried over, and variables that belong only to this environment are described in **Configure Environment Variables** above.

## FAQ

**Q: Should I create an ordinary environment or a feature environment?**

A: Several applications will use it and it should be kept → ordinary environment. Only this application needs a one-off validation → feature environment. You are only shipping a version → deploy directly.

**Q: Why are there no instances after I create it?**

A: Creation only opens the environment and the namespace. It does not deploy. Run a deployment.

**Q: Why is the configuration different from the source environment?**

A: Application configuration is not copied from the source environment. The new environment uses the application default. Open **Configure**, then deploy, if you need something else.

**Q: If the source environment changes later, does the feature environment follow?**

A: No. The source environment is only a snapshot at creation time. After that, the two sides do not affect each other.

**Q: Why can some environments not be selected as the source?**

A: An environment that is not ready, an environment bound to a federated cluster, and an environment that is already a feature environment cannot be a source.

**Q: Why is Destroy unavailable?**

A: The environment still has deployed instances, or a deploy or uninstall is in progress. Wait for the task to finish, remove the deployment, then destroy.
