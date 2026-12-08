# Onboard a TAF Application

TAF uses the same application model, build, artifact, and deployment flow as tRPC. Shared steps are in [Onboard a tRPC Application](TrpcOnboarding.md). This page covers only what is different for TAF.

## Prerequisites

- A workspace exists, and the target environment has a cluster and a namespace.
- The cluster has the required GameWorkload components.
- The code repository has a usable Dockerfile, or an existing pipeline can push images to the workspace registry.

## Create the Application

Open the workspace and click **Create Application**. Under **Framework Applications**, select **TAF**. TAF is C++ only, and the card shows the language directly.

![Create a TAF application](../assets/67216119.png)

### Build

A TAF code-repository source always uses the Dockerfile in the repository. The platform build is not supported. An existing pipeline must live in the BK-CI project linked to the workspace, and must push the image to the workspace image registry.

### Configuration File

The TAF framework configuration is XML. The default path is `/usr/local/taf/conf/config.conf`. The file name can be changed. On the last step of creation, under **Configuration File Path**, choose **Configuration Template** to apply a TAF template from this workspace. The default is the template marked as the workspace default. Switching templates replaces the editor contents. Templates are maintained under **Workspace Settings → Framework Configuration Templates**, and apply only to applications created later.

![TAF framework configuration](../assets/67216196.png)

Reference variables as `${{ env.VARIABLE_NAME }}`. The platform substitutes them before delivery. Do not use this syntax to render passwords, tokens, or private keys. Read secrets at runtime from environment variables or a Secret.

## Build and Deploy

1. Build or sync an image.
2. In application configuration, confirm the start command, resource specs, and configuration files.
3. Configure Polaris as needed.
4. In Deployment Management, choose the environment, image, and instance count, then deploy. The default release mode is single-batch. Batched release is described in [Deployment Management](../Guide/DeploymentManagement.md).
5. An image used by a production environment must be promoted first.

Shared rules are in [Build and Artifacts](../Guide/BuildAndArtifacts.md), [Application Configuration](../Guide/AppConfig.md), and [Deployment Management](../Guide/DeploymentManagement.md).

## Development Mode

TAF development mode and package publish are allowed only in non-production environments. See [tRPC Development Mode](../Guide/TrpcDevMode.md) and [CLI Package Publish](../CLI/PackagePublish.md).

If `BKMS_DEVMODE_BINARY_PATH` is not set, the platform identifies the executable from the running business process, so a business process must already be running in the instance. If the application name and the binary name differ, set the path explicitly.

## Main Differences from tRPC

| Item | tRPC | TAF |
| --- | --- | --- |
| Code-repository build | Dockerfile or platform build | Dockerfile only |
| Configuration format | YAML | XML |
| Configuration file name | Cannot be changed after creation | Can be changed |
| Variable reference | Prefer `${VARIABLE_NAME}`, read at runtime | `${{ env.VARIABLE_NAME }}`, substituted before delivery |
| Package-publish lookup | Looks up a conventional path | Identifies the binary from the running process |
