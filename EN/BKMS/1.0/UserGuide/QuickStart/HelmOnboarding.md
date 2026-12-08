# Onboard a Helm Application

A Helm application defines Kubernetes resources with a Chart. The platform manages Chart versions, image artifacts, Values orchestration, and deployment.

## Prerequisites

[Create a workspace](CreateWorkspace.md) first, and prepare:

- A Helm Chart that defines Kubernetes resources
- Application container images, or a code repository that can build them

## Create the Application

Open the workspace and click **Create Application**, then select the **Helm** template.

![Create a Helm application](../assets/45467315.png)

### Chart Source

- **Source repository**: Enter the Git repository, branch, and path of the Chart. After the application is created, Chart versions can be produced in Artifact Management.
- **Helm repo**: Use Chart versions already published in an external repository.

### Image Source

- **Code repository**: The platform builds the image from a Dockerfile.
- **Image registry**: Sync an image that is already built. The address does not include a tag.

Build fields and source differences are in [Image Build](../Guide/ImageBuild.md).

## Prepare Artifacts

1. Code-repository source: run a build in **Build Management**.
2. Image-registry source: run one-click sync under **Artifact Management → Container Images**.
3. If the Chart source is a source repository, create a version under **Artifact Management → Helm Chart**.
4. Before deploying to a production environment, promote the target image.

The full rules are in [Build and Artifacts](../Guide/BuildAndArtifacts.md).

## Configure Values

Open **Configuration → Application Orchestration**. Add base Values or an environment overlay, and reference images and environment variables as needed.

Variable syntax, overlay merge rules, and how to reference a Secret are in [Application Orchestration](../Guide/AppOrchestration.md).

## Deploy

In **Deployment Management**, select the target environment and specify:

- Chart version
- Values file
- Image tag

Preview the change, then deploy. After deployment, resource topology shows Deployment, ReplicaSet, Pod, and other resources.

![Resource topology](../assets/45467362.png)

Instance logs, events, YAML, WebConsole, rollback, and deployment history are in [Deployment Management](../Guide/DeploymentManagement.md).

> **Security:** WebConsole is the same as entering the business container. Use it in production only when necessary, and make sure the action is authorized and audited.

## FAQ

### Source Repository vs Helm Repo

A source repository fits a Chart that is still being developed. A Helm repo fits a Chart that an external process already builds and publishes.

### Differences Across Environments

Keep base Values and environment overlays in Application Orchestration, and select the matching file for the target environment at deploy time.
