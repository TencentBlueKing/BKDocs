# Build and Artifacts

Under **Build** in the left navigation of the application details, there are two menus:

- **Build Management**: Trigger a build, view build records and logs, and change the build configuration.
- **Artifact Management**: The container-image list, sync, promote, and delete.

Field descriptions for the build source (source repository, pipeline, image registry, and the build image, runtime image, and extra files used by the platform build) are in [Image Build](ImageBuild.md).

## Build Management

Open the application details → **Build** on the left → **Build Management**.

![Build management](../assets/66932874.png)

**Build Configuration** in the upper right opens the **Edit Build Configuration** side panel. The available sources fall into two cases:

- **Source repository** or **Pipeline**: The platform builds an image from source.
- **Code repository** or **Image registry**: The image is provided from outside. For an application that supports only an image-registry source, the code-repository button is disabled.

**Note:** Saving the build configuration only changes the configuration. It does not produce a new image. Click **Run Build** when you need a new image, and select the new image tag again at deploy time.

### Run a Build

If the image source is already **Image registry**, push the image to the workspace image registry, then use **One-click sync** in **Artifact Management** to pull the tags into the list.

Otherwise, click **Run Build** and fill in **Run Configuration**:

| Field | Description |
| --- | --- |
| Code source | One of **Branch**, **Tag**, or **Commit ID**. Branch and tag can be chosen from refs that already exist in the repository. Commit ID is entered by hand |
| Code branch / code tag / Commit ID | The value selected above. It is passed to the pipeline as `BKMS_REPO_REVISION` |
| Version (image tag) | The image tag this build produces. It is passed to the pipeline as `BKMS_IMAGE_TAG` |

**Recommended version** under the version field is generated from the version rule in the build configuration (semantic version or a custom prefix). You can use it as-is or replace it.

**Note:** An application can run only one build at a time. Submitting again while the previous build is still running shows "Build failed. An application build is already in progress."

## Artifact Management

Open the application details → **Build** on the left → **Artifact Management**.

By default there is only **Container Images**. An application deployed from a Chart also has a **Helm Chart** tab, described below.

### Container Images

![Container images in artifact management](../assets/66935297.png)

- **One-click sync**: Sync images that already exist in the remote image source into Service Governance. Images that were not built on this platform enter the list this way.
- A promoted tag is marked **Promoted**.
- Expanding a row shows the environments where it is deployed, and a deployment-record timeline on the right (the latest 5 records).
- If some image metadata fails to sync, a banner appears above the list. Click **Sync again**.

#### Promote

A production environment can deploy only a promoted image tag. Before promotion, the page lists the environments where that tag is already deployed, and which production environments it can be deployed to after promotion.

- If the image has not been deployed to any test environment, you must confirm before it can be promoted.
- Promotion **cannot be undone**. The person and time are recorded on the **Promoted** label.

Recommended order: build or sync a tag → deploy and verify it in a non-production environment → promote → deploy in production.

#### Delete an Image Tag

**Delete** first looks up whether that tag is in use:

- If an environment is using it, those environments and their deployment status are listed, with a warning that deletion may affect scaling, restart, and rollback of deployed environments.
- If nothing is using it, the dialog says recent deployment records do not show it in use, but it cannot be recovered after deletion.
- In both cases, type the image tag by hand to confirm.

**Note:** If the current account does not have delete permission on the image registry, a separate dialog says so. Request artifact-repository permission first.

### Helm Chart

Only an application deployed from a Chart has this tab. If the Chart source is a code repository, you can create a Chart version on this page.

![Helm Chart in artifact management](../assets/66939530.png)

## How Build, Artifacts, and Deployment Fit Together

A Chart version and an image tag are two independent artifacts:

- A deployment selects an **image tag**.
- A Chart deployment also selects a **Chart version**, a **Values file**, and an **image tag**. All three are required.

The bottom of the image-tag dropdown has a shortcut. A production environment says "A production environment can deploy only a promoted tag" and offers **Go promote**. Other environments offer **Go build**.

## FAQ

**Q: I cannot select the tag I just built when deploying to production.**

A: Promote that tag under **Artifact Management → Container Images**. The limit follows the environment category. Any environment whose category is **Production** is restricted, including one named staging but categorized as production.

**Q: Why is Run Build disabled?**

A: The application's image source is **Image registry**, so there is no source build. Push the image to the workspace image registry, then use **One-click sync** to pull the tag into the list.

**Q: The code repository dropdown in the build configuration is empty.**

A: An **Authorize** link appears at the bottom of the dropdown. Complete BK-CI authorization for the code repository, then come back and select it. The workspace artifact-repository credential cannot be used to pull code.

**Q: It says an application build is already in progress.**

A: An application allows only one build at a time. Wait for the current build to finish, or check its status in the build records, then retry.

**Q: I cannot select a Chart version at deploy time.**

A: Create a version under **Artifact Management → Helm Chart** (code-repository source), or confirm that the repository already has a version (Helm-repo source). Values files are added in **Application Orchestration**, not on the artifact page.

**Q: I changed the build configuration. Why did the image in the cluster not change?**

A: Build configuration affects only the next build. **Run Build** to produce a new image tag, then redeploy the target environment.
