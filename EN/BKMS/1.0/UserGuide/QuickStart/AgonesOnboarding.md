# Onboard an Agones Application

An Agones application is a specialized Helm application. The Chart defines Fleet, GameServerSet, and GameServer. Shared Chart, Values, artifact, and deployment steps are in [Onboard a Helm Application](HelmOnboarding.md). This page covers only what is different for Agones.

## Prerequisites

1. [Create a workspace](CreateWorkspace.md).
2. The target environment has **agones** and **bcs-ingress-controller** installed.
3. A port pool is configured for bcs-ingress-controller.

Installation is described in [Agones Component Setup](../Guide/AgonesSetup.md). Do not continue the deployment if a required component is missing. Install it first and confirm that its status is healthy.

## Create the Application

Open the workspace and click **Create Application**, then select the **Agones** template.

![Create an Agones application](../assets/45601001.png)

An Agones Chart must include a Fleet resource. Sources:

- **Source repository**: Produce Chart versions from a Git repository.
- **Helm repo**: Use a Chart already published in an external repository.

The game-server image supports an **image registry** source only. Do not include a tag in the registry address. Keep private-registry credentials in the platform credential store. Do not write them into the Chart or Values.

## Artifacts and Orchestration

1. Sync the game-server image under **Artifact Management → Container Images**.
2. For a source-repository Chart, create a version on the **Helm Chart** page.
3. Maintain Fleet Values, such as replica count and scheduling, in **Application Orchestration**.
4. Before deploying to a production environment, promote the target image.

Shared rules are in [Build and Artifacts](../Guide/BuildAndArtifacts.md) and [Application Orchestration](../Guide/AppOrchestration.md).

## Deploy

At deploy time, choose the Chart version, Values file, and image tag. After a successful deploy, resource topology shows the hierarchy and status of Fleet, GameServerSet, and GameServer.

Deployment history can show the Values that were actually used, and can roll back. The full flow is in [Deployment Management](../Guide/DeploymentManagement.md).

## Differences from a Helm Application

| Item | Agones |
| --- | --- |
| Primary resources | Fleet, GameServerSet, GameServer |
| Required cluster components | agones, bcs-ingress-controller |
| Image source | Image registry only |
| Networking | A port pool assigns node ports to GameServers |
| Topology | A dedicated view of Agones resources |
