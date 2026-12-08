# Deployment Management

Open the application details → **Deployment Management**. The CLI is described in [CLI Deployment Management](../CLI/DeployManagement.md).

![Deployment management](../assets/66908495.png)

The page has five tabs:

- **Deployment Overview**: Across environments. See how the application is deployed in each environment, and start a deployment.
- **Instance List**: Instance operations for one environment or several, including grayscale, logs, monitoring, shell access, and weight changes.
- **Resource Topology**: For a single environment, the relationship between workloads and instances, plus details and YAML.
- **Events**: Kubernetes events of that environment, used to troubleshoot a failed deployment.
- **Deployment History**: Past deployments of that environment.

**Feature environments linked to this application: N** on the right of the page title opens the feature-environment list, where you can create, deploy, or destroy them. See [Feature Environments](FeatureEnvironment.md).

**Note:**

- Application configuration, environment variables, component configuration, development mode, HostPort, and similar settings are not pushed to the cluster when you save. Redeploy the target environment for them to take effect. Polaris settings marked as taking effect immediately are the exception.
- Helm and Agones applications have a simpler page. The differences are at the end of this page.

## Choosing an Environment

The environment selector at the top supports single and multiple selection:

- Multiple selection is available only on **Deployment Overview** and **Instance List**, to compare environments side by side.
- Resource topology, events, and deployment history are for a single environment. The environment selector for events and deployment history is on the filter row of that page.
- A feature environment is marked **Feature** and indented under its source environment.
- In multi-environment mode, deploy, scaling, and similar actions are hidden at the top. Those actions run only from a single-environment view.

If the workspace has no usable environment, the page says there is no available environment, and that an environment must have cluster resources configured before an application can be deployed. **Go configure** opens Environment Management.

## Deploy and Update

### First Deployment

If the environment has no deployment record, the instance list says the application has not been deployed to this environment. Click **Deploy now** and fill in:

| Field | Description |
| --- | --- |
| Instance count | Desired replicas. Minimum 1 |
| Image source | **Built image**: choose a tag from the artifact repository. **Build from source**: choose a branch, and the platform builds and deploys automatically |
| Code branch | Filled in when the image source is a source build. After the branch is selected, the platform recommends an image tag |
| Image tag | Choose an existing tag, or set the tag for this source build |

A production environment can deploy only a promoted image, so **Build from source** is not available. Image promotion is in [Build and Artifacts](BuildAndArtifacts.md).

### Update an Existing Deployment

For an environment that is already deployed, click **Deploy** at the top and choose **What to update** first:

- **Image and configuration**: Update the image and the current configuration together. Use this when both code and configuration changed.
- **Configuration only**: Keep the image tag, and deliver the latest configuration to the environment. Use this after changing environment variables, resource specs, probes, components, and similar settings.
- **Image only (in-place restart)**: Replace the container image without recreating the Pod. The update is faster and the instance IP stays the same. Use this for a hotfix. Federated-cluster environments do not support this option.

If every instance was deleted and the replica count became 0, the form says the replica count is 0 after the instances were deleted, and asks you to enter the desired instance count and deploy again.

### Release Mode

Both the first deployment and an update choose a release mode. Release strategies are maintained under **Workspace Settings → Release Strategies**, and are shared by tRPC and TAF applications in this workspace. The deploy drawer can also create a strategy, or show the strategy that is selected.

- **Single-batch**: Update every instance at once, with no pause. Suitable for everyday releases.
- **Batched**: Split instances into batches according to the selected strategy. After each batch you can pause and confirm. A batched release must name a strategy.

Batched release applies only to tRPC and TAF applications whose primary workload is a GameDeployment. These cases can use only a single batch:

- The environment has never been deployed.
- It is a federated cluster.
- **What to update** is **Image only (in-place restart)**, or the image source is **Build from source**.
- This change also modifies the instance count. Batches use the current instance count and cannot scale at the same time. Switch back to a single batch to change the replica count, or wait until this release finishes and then change it under **Scaling**.
- The strategy used by the previous batched release was deleted, or its batches were modified.

If the previous batched release is still in progress, or it was rolled back but has not finished, you can only keep the strategy from that time. You cannot switch to another one.

Helm and Agones have no release mode. They are still released once through the Chart. The **Grayscale** action on selected instances is a different operation, described below. Do not mix it up with a batched release.

### Deployment Precheck

After you click **Deploy**, the platform checks the target environment first. If it finds issues, a dialog says the precheck found N kinds of problems, in three groups:

- **Federated-cluster resource specs do not match** (blocks): A federated cluster requires CPU and memory Requests to equal Limits. The dialog lists the resources that do not match. Adjust them under **Application Configuration / Deployment Configuration**, then deploy.
- **A required cluster component is missing** (blocks): Lists required components that are not installed on the cluster of the target environment. Install them under **Environment Management / Cluster Components**, then deploy. See [Cluster Components](ClusterComponents.md).
- **An environment variable is undefined** (warning): Lists variables referenced in configuration but not defined in the target environment, and whether they come from the framework configuration file, component configuration, or Polaris. After deployment these variables render as empty.

If a blocking issue exists, you can only close the dialog, fix it, and deploy again. If there are only warnings, you can **Go fix**, **Deploy anyway**, or **Cancel**.

## Instance List

These columns are shown by default: instance, status, ready, image tag, resource specs, network, Restart, and Age. If development mode is enabled for the environment, hot update is also shown by default. Other columns are selected in the column settings at the upper right of the table.

Columns that need a closer look:

- **Status**: The left side is the instance run status. The right side is Polaris registration. Hover to see health, ServiceName, IP and port, and traffic weight. If dynamic weight is configured, an extra dynamic-weight column appears. The data lags by about 15 seconds.
- **Hot update**: Shown, and shown by default, only when development mode is on. It summarizes the latest hot update of that instance through `bkms-cli`: binary, digest, operator, time, and status. A failure also shows the reason.
- **Resource specs**: Shown by default. CPU and memory of the main container. Hover for the full Requests and Limits.
- **Network**: Pod IP and node IP in the same column.

### Actions on One Instance

| Action | Description | Unavailable when |
| --- | --- | --- |
| Grayscale | Update the image of this instance only | Federated-cluster environment; instance status is not Running or Pending |
| Logs | View container logs | The instance was not created successfully, or the host is unhealthy |
| Monitoring | Open the monitoring panel for this instance | — |
| Shell | Enter the container through WebConsole | The instance is not running |
| Adjust weight | Set this instance's weight in Polaris | Polaris information for this instance was not found |

> **Security:** WebConsole is the same as entering a running business container. Grant it only to people who need to troubleshoot. Production use should be approved and audited. Do not view, print, or copy tokens, passwords, or other secrets in the terminal.

In **Adjust weight**, a larger number means a higher weight. `0` means the instance no longer receives traffic. The change is synced to every ServiceName under that instance.

### Bulk Actions

After you select instances, the toolbar at the upper left can run monitoring, grayscale, and delete. The checkbox supports select-all on this page and select-all across pages.

- A federated-cluster environment does not support grayscale.
- After select-all across pages, delete is unavailable.
- When every instance is selected, **Delete** is unavailable. The hover tip offers **Remove deployment**.
- **Deploy** and **Scaling** at the top are environment-level actions. Instance selection does not affect them.

### Grayscale

Grayscale updates the image of the selected instances only. Choose an image tag in the dialog. The platform delivers it to those instances with an in-place restart. Use it in production to verify a new version on a few instances, then update the whole environment after it looks correct.

## Scaling

**Scaling** at the top opens a configuration side panel. The label on the button shows whether autoscaling is already on for this environment. The panel title shows the current instance count.

![Scaling configuration](../assets/66922571.png)

**Manual**: Enter the instance count directly.

**Automatic**: Enter the minimum instance count, the maximum instance count, and the trigger. The trigger can be calculated against Requests (the default; utilization = actual usage ÷ Requests) or against Limits. Metrics are CPU utilization and memory utilization, from 1 to 100.

Under automatic scaling, **Advanced** can also enable **Scheduled scaling**. Configure a daily or weekly time window and the desired instance count. Each policy can be enabled or disabled on its own. The desired count must fall between the minimum and the maximum. When a schedule and a trigger are both in effect, the larger desired count wins. When several schedules overlap, the larger value wins as well.

After you switch back to manual, the previous automatic configuration is kept and can be turned on again later.

Automatic scaling requires General-Pod-Autoscaler on the environment's cluster. If it is not installed, save tells you to install it under **Environment Management / Cluster Components**. Federated-cluster environments do not support automatic scaling.

## Remove Deployment

**More → Remove deployment** at the top takes the whole deployment of this application in that environment offline. Every Pod in the environment is deleted, the service stops immediately, and data that was not persisted may be lost. The action cannot be undone. Type the environment name to confirm before it is submitted.

Use **Remove deployment** when you want to take the environment offline as a whole. Do not delete instances one by one. Deleting an instance is for cleaning up a single unhealthy instance. Deleting all of them only sets the replica count to 0, and the deployment record remains. Destroying a feature environment also requires removing the deployment first.

## Events and Deployment History

The **Events** tab shows Kubernetes events of that environment, and can filter by event level.

The **Deployment History** tab shows past deployments of that environment, including image tag, image source, instance count, deployment status, operator, and time. **View details** shows the resource snapshot of that deployment.

## Troubleshoot a Deployment

1. Confirm that the environment is healthy and has a cluster and a namespace.
2. Check the deployment status at the top. On failure, hover to see the reason.
3. Open the **Events** tab for Kubernetes events, and the instance list for instance status and health.

Cluster preparation is in the [Onboarding Checklist](../FAQ/OnboardingChecklist.md).

---

## Helm and Agones Applications

A Helm or Agones deployment page has only **Resource Topology** and **Deployment History**. The top shows the environment selector and deployment status. There are no feature environments, release mode, grayscale, scaling configuration, or development mode. Other differences:

- **Deploy and update**: Choose a Chart version (from Helm Chart in Artifact Management), a Values file (from [Application Orchestration](AppOrchestration.md); an overlay file is allowed), and an image tag (a production environment can select only a promoted tag).
- **Rollback**: In **Deployment History**, click **Roll back to this version** on a historical version, preview the diff, then confirm. The current version, and early versions that did not keep Values, cannot be rolled back. Hover shows that only Values from recent deployment history can be viewed. Deployment history can also **View Values** for the Values actually used by that deployment.

Agones is a specialized Helm type. Resource topology shows Fleet, GameServerSet, and GameServer. Before deployment, the environment needs the agones and bcs-ingress-controller components, plus a port pool. See [Cluster Components](ClusterComponents.md).

---

## FAQ

**Q: I selected a few instances and clicked Deploy. Why did the whole environment update?**

A: **Deploy** at the top is an environment-level action. Instance selection does not affect it. To replace the image of only a few instances, use **Grayscale** on those instances. To update the whole environment in batches according to a strategy, set the release mode to **Batched** in the deploy drawer.

**Q: Why can't I choose a batched release?**

A: The first deployment, a federated cluster, a build from source, image-only (in-place restart), and a change that also modifies the instance count cannot be batched. A primary workload that is not a GameDeployment cannot be batched either. If the previous batched release has not finished, you can only keep the strategy from that time. If that strategy was deleted or its batches were changed, switch back to a single-batch release.

**Q: Can I select every instance and delete them to empty the environment?**

A: When every instance is selected, **Delete** is unavailable. Use **Remove deployment**. Deleting an instance is for cleaning up a single unhealthy instance.

**Q: The grayscale button cannot be clicked.**

A: A federated-cluster environment does not support grayscale. An instance whose status is not Running or Pending cannot be included either. After select-all across pages, delete is also unavailable.

**Q: Autoscaling cannot be selected.**

A: Confirm that General-Pod-Autoscaler is installed on the environment's cluster. Federated-cluster environments do not support automatic scaling.

**Q: The shell button says the instance is not running.**

A: Only a running instance can be opened in WebConsole. If the instance is Pending or failed, look at events and logs first.

**Q: I cannot select the image I just built in production.**

A: A production environment can deploy only a promoted tag. Promote it in Artifact Management first.

**Q: After a Helm rollback, why are the Values in Application Orchestration still the new ones?**

A: Rollback applies only to the Release in the cluster. To revert the file as well, roll it back in the version list of Application Orchestration.
