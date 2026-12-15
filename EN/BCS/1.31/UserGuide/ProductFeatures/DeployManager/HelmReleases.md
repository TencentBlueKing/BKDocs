# Deploy Applications with Helm

## Deploy a Helm Chart

Go to **Deploy > Helm > Charts**, find the chart, click **Deploy**, and enter the following settings:

- **Name**: The release name. It can contain only lowercase letters, digits, and `-`.
- **Version**: The chart version to deploy.
- **Cluster**: The target cluster.
- **Namespace**: A namespace in the target cluster. If a namespace is already configured in the chart, the namespace in the chart is used, which may cause mismatches. It is recommended not to configure a namespace in the chart.
- **Chart deployment option**: Select the **values file** required for the deployment and modify its keys and values as needed. Values files include two kinds:
    - Files ending with `values.yaml` or `values.yml`, for example `xxx-values.yaml`;
    - Files ending with `.yml` or `.yaml` in the `bcs-values` directory.
- **Helm deployment parameters**: Equivalent to the common parameters of the helm command line:

| Parameter | Description |
| --- | --- |
| Ignore the CRD | Equivalent to `--skip-crds` |
| Wait for all the Jobs to complete | Equivalent to `--wait-for-jobs` |
| Wait for all Pod and PVC to be ready | Equivalent to `--wait` |
| Native Helm | New in 1.31. See below |
| Timeout | Equivalent to `--timeout`. Takes effect after the wait-for-Pods option is selected. Examples: `30s`, `5m10s`, `10m` |
| Keep the maximum historical version | Equivalent to `--history-max`, the number of historical versions available for rollback |
| Custom parameter | Other flags. The parameter key must start with `--`, for example `--wait = true` |

Before the Helm release is actually created, click **Preview** to check whether the Kubernetes resources that will be generated are as expected. After you click **Deploy**, the page jumps to the release list, which shows the release being deployed until its status becomes normal or deployment failure.

### Native Helm Mode

By default, the platform injects BCS-related information when deploying a Helm release, for example annotations on resources that record the creator, updater, and version, and the `__BCS__` values (see [Helm Tips](./HelmTips.md)).

Version 1.31 adds **Native Helm** mode: when it is selected, no BCS-related information (annotations, values, and so on) is injected, and the rendered result is the same as deploying directly with the helm command line. It suits the following scenarios:

- The chart has strict requirements on the rendered result, for example when the same resources are also managed by GitOps or other tools and extra annotation differences are not wanted.
- The result of deploying on the platform must be exactly the same as a local `helm template` or `helm install`.

Notes:

- The option takes effect per operation: it applies only when it is selected for the current deployment or update, and injection is restored when it is cleared.
- In native mode, the `.Values.__BCS__` and `.Values.global.__BCS__` variables referenced in the chart are unavailable. Set default values for them.

## Update a Helm Release

Click **Update** in the **Releases** list:

- You can select a new chart version and modify the values. By default the values are locked to the content of the current release; after unlocking, the values of the selected chart version are loaded.
- You can enter **release notes**.
- Before submission, the platform shows a comparison of the changes in parameters and content. Confirm the changes and then update.

> Note: For a release that was not deployed by this platform, the chart repository information cannot be obtained, and operations such as update are not supported.

## Rollback and History

- **Rollback**: If the updated version has a problem, click **Rollback**, select the historical version to roll back to, compare the current version with the rollback version, and confirm.
- **Update record**: View the historical versions, deployment time, chart version, and release notes of the release. You can **view** the content of a version or **copy its values**.
- **Resources**: Click the release name to view the Kubernetes resources it contains and its manifest files. Supported resource types can be opened in the Dashboard.

## Release Status

| Status | Description |
| --- | --- |
| Normal | The deployment or update succeeded |
| Deploying / Updating / Rolling back / Deleting | The operation is in progress |
| Deployment failure / Update failed / Rollback failure / Delete failed | The operation failed. Check the cause and try again |
| Deleted / Abandon | Status of historical versions |

## Delete a Helm Release

Click **Delete** in the release list and confirm. Releases in the `kube-system` namespace that were not deployed by this platform cannot be deleted.
