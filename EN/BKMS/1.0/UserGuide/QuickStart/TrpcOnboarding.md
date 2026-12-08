# Onboard a tRPC Application

A tRPC application supports image builds, configuration management, deployment, Polaris service discovery, and hot updates in non-production environments.

## Prerequisites

1. You have [created a workspace](CreateWorkspace.md), and the target environment has a cluster and a namespace.
2. The cluster has the components required for tRPC. If you need Polaris, the matching Operator is installed. See the [Onboarding Checklist](../FAQ/OnboardingChecklist.md).
3. If you build from a code repository, OAuth authorization for the repository is done.

## Onboarding Flow

1. Create a tRPC application.
2. Build or sync an image.
3. Configure the framework file, environment variables, and deployment parameters.
4. Configure Polaris and network access as needed.
5. Deploy to the chosen environment and check instance status.

## Create the Application

Open the workspace and click **Create Application**. Under **Framework Applications**, select **tRPC**, and on the same card choose the language: Go or C++.

Build sources are a code repository or an existing pipeline. Go can use the platform build or a Dockerfile in the repository. C++ can use only a Dockerfile in the repository. Field details are in [Image Build](../Guide/ImageBuild.md).

The last step of creation edits the framework configuration. **Configuration Templates** next to the editor title lists the tRPC templates in this workspace. This step starts with the template marked as the default. Switching to another template replaces the file in the editor with that template. Templates are maintained under **Workspace Settings → Framework Configuration Templates**. They apply only to applications created later, and do not rewrite applications that already exist.

## Configure the Application

### Framework Configuration

In a tRPC configuration file, prefer `${Key}`. The framework reads the environment variable when the process starts. Use `${{ env.Key }}` only when the platform must substitute the value before the file is delivered.

```yaml
server:
  app: ${BKMS_ENV_NAME}
  server: ${BKMS_APP_NAME}
```

Per-environment overrides, merge behavior, and versioning are in [Configuration Files](../Guide/ConfigFiles.md). Do not render sensitive variables into the file.

### Environment Variables and Deployment Configuration

- Maintain application variables under **Application Configuration → Environment Variables**.
- Maintain the start command, resource specs, probes, update strategy, and similar settings under **Application Configuration → Deployment Configuration**.
- After you save, redeploy the target environment for the change to take effect.
- Development mode cannot be enabled on a production environment.

See [Application Configuration](../Guide/AppConfig.md), [Environment Variables](../Guide/EnvironmentVariables.md), and [Built-in Environment Variables](../Guide/BuiltinEnvVars.md).

### Polaris and Networking

Polaris supports **Take effect immediately** and **Take effect on next deployment**. The choice cannot be changed after creation. Credential delivery, health checks, and weight rules are in [Polaris Configuration](../Guide/Polaris/Overview.md).

On a federated cluster, follow [HostPort Mapping](../Guide/HostPortMapping.md) when the container must be reached from outside the cluster.

## Build and Deploy

1. Run a build in **Build Management**, or sync an existing image in **Artifact Management**.
2. An image used by a production environment must be promoted first.
3. In **Deployment Management**, choose the target environment, image, and instance count. An existing deployment also needs an update scope. The default release mode is single-batch. Choose a release strategy only when you need batches. See [Deployment Management](../Guide/DeploymentManagement.md).
4. After deployment, check instance status, events, and logs.

![Run a deployment](../assets/67208732.png)

Build and artifact rules are in [Build and Artifacts](../Guide/BuildAndArtifacts.md). Deployment, grayscale, and scaling are in [Deployment Management](../Guide/DeploymentManagement.md).

For a hot update in a non-production environment, enable [tRPC Development Mode](../Guide/TrpcDevMode.md), then use [CLI Package Publish](../CLI/PackagePublish.md).

## FAQ

### Use an Image Built Outside the Platform

Yes. Push the image to the workspace image registry, then run one-click sync under **Artifact Management → Container Images**. Promotion is still required before a production deployment.

### No Instances After the Application Is Created

Creating an application does not deploy it. Prepare an image, then deploy it to an environment from Deployment Management.

### Multi-set Deployment

One set corresponds to one environment. For a temporary branch or a single requirement, use a [feature environment](../Guide/FeatureEnvironment.md). You do not need another workspace environment.
