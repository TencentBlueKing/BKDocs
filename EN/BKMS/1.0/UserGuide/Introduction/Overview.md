# Overview

## Product Overview

BlueKing Service Governance Platform (BKMS) is a one-stop application lifecycle service for game developers and SRE teams. It covers development, build, deployment, and operations.

## When to Use It

- The business already runs on BCS clusters, and you want build, deployment, service discovery, and monitoring in one workspace instead of switching among BK-CI, BCS, Polaris, and BK Monitor.
- Services are written with tRPC or TAF, and you need per-environment deployment, grayscale release, and hot updates through development mode.
- Workloads are managed with Helm or Agones, and you want the Chart, images, and per-environment Values kept in one place.

## Supported Application Types

| Type | Status | Notes |
| --- | --- | --- |
| tRPC | Supported | Polaris, development mode, feature environments, and more |
| TAF | Supported | The same application model as tRPC; feature environments are supported |
| Helm | Supported | Chart source or a Helm repo; layered Values; resource topology |
| Agones | Supported | A specialized Helm type whose Chart includes a Fleet; the environment must have the Agones components installed first |
| InGame | Planned | Coming soon |

BKMS supports tRPC, Helm, TAF, InGame, Agones, and other application types. It provides traffic coloring, traffic lanes, and end-to-end grayscale release for both platform and game workloads.

![Product overview](../assets/39688304.png)

## Core Capabilities

### Workspaces and Environments

- **Environment management**: Create environments and bind a cluster and namespace. Categories are development, test, staging, and production. Both standard clusters and federated clusters are supported.
- **Feature environments**: Create an isolated environment and namespace for a single application, deploy and configure it independently, then destroy it when you are done.
- **Cluster components**: Install GameWorkload, GPA, the Polaris Operator, Agones, Ingress, and other components on an environment. Agones can be configured with a port pool.
- **Shared environment variables**: Deliver variables to all environments or to a selected category, with import and export.
- **Workspace settings**: Link BCS, BK-CI, and BK Monitor projects; set default application specs; view the operation log.
- **Members and permissions**: Four roles — Administrator, Developer, SRE, and Operator — control what can be done on the workspace, applications, and environments.

### Build and Artifacts

- **Multiple build sources**: A code repository, a custom BK-CI pipeline, or an existing image registry.
- **Platform build**: No Dockerfile required. Specify a build image and a runtime image, with optional pre-build commands and extra files to pack.
- **Dockerfile build**: Use the Dockerfile in the code repository.
- **Image management**: Sync images that already exist in the registry in one step.
- **Image promotion**: After a test passes, promote the image so it can be deployed to production environments.
- **Helm Chart versions**: Build Chart versions from a source repository, or sync them from a Helm repo.

### Deployment and Instance Operations

- **Multi-environment deployment**: Deploy and update per environment, and view the deployment overview, deployment history, and Kubernetes events.
- **Multiple update modes**: Full update, configuration-only update, and image-only update. Image-only update can restart in place so the instance IP is kept.
- **Grayscale release**: Update only the selected instances, then roll out to the whole environment after verification.
- **Deployment precheck**: Before deployment, check cluster components, federated-cluster resource specs, and undefined environment variables.
- **Scaling**: Change the instance count manually, autoscale on CPU or memory, or scale on a schedule.
- **Instance operations**: View logs and metrics, open a container shell, adjust Polaris weight, and delete instances.
- **Resource topology**: View how workloads and instances relate, plus details and YAML.
- **Deployment preview and rollback**: Preview resource diffs before a Helm or Agones update, and roll back to a previous version.

### Application Configuration

- **Deployment configuration**: Start command, lifecycle, health probes, resource specs, update strategy, labels and annotations, VPC networking, and development mode.
- **Per-environment overrides**: Use the default configuration as the baseline. A single environment can override it and restore the default at any time.
- **Configuration files**: Maintain tRPC, TAF, and custom configuration files, with per-environment overrides, version comparison, and rollback.
- **Application orchestration**: For Helm and Agones, maintain multiple Values files, with overlay merge, versioning, and BSCP (the service configuration center).
- **Environment variables**: Four layers — built-in, shared, environment, and application — with a view of the final effective result.
- **Development mode**: When enabled, push a binary from the CLI in development and test environments without rebuilding the image.

### Service Discovery and Networking

- **Polaris service management**: Create services, register and deregister instances, choose available environments, and apply configuration changes immediately.
- **Health checks and lifecycle**: Configure health checks, warm-up, and graceful stop. Instances are removed from traffic automatically during an update.
- **Dynamic weight**: Adjust instance traffic weight automatically from factors such as machine type, or set it by hand.
- **HostPort mapping**: On a federated cluster, map a container port to a node port so it can be reached from outside the cluster.
- **VPC networking**: Assign a VPC IP to the container so it can reach the data-center network.

### Observability

- **Observability data**: View APM per environment. An environment can create a new APM application or share one with other environments.
- **Dashboards**: After custom metrics are collected, embed a BK Monitor dashboard in the application page.
- **Monitoring alerts**: Configure alert policies and alert groups, and view alert records for the application.

### Components and Extensions

- **Component templates**: Define components in the workspace and generate Kubernetes resources from templates.
- **Component instances**: Add a component on an application, or reference a workspace component, and choose the environments where it applies. Typical uses are metric collection and network policy.
- **CLI**: `bkms-cli` covers applications, environments, feature environments, builds, deployments, and package publish, so it can be wired into a pipeline.
