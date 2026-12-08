# Concepts

## Workspace

A workspace is the top-level container for onboarding. It maps to one BCS container project. Creating it also links a BK-CI project and a BK Monitor space.

- **Artifact repository**: Create a new one (a Docker registry named `repo` under BK-CI), or use an existing image registry.
- After the workspace is created, **the container project and the image registry cannot be changed**.

```mermaid
graph TB
    subgraph "Workspace"
        BCS[BCS container project]
        BKCI[BK-CI project]
        Monitor[BK Monitor]

        subgraph BCS
            Env[Environment]
            Apps[Applications]
        end

        subgraph BKCI
            Pipeline[Build pipeline]
            Registry[Artifact repository]
        end

        subgraph Monitor
            APM[APM application]
        end
    end

    Pipeline --> Registry
    Registry --> Env
    Apps --> Env
    APM --> Env

    style BCS fill:#e1f5fe
    style BKCI fill:#f3e5f5
    style Monitor fill:#e8f5e8
    style Env fill:#fff3e0
    style Apps fill:#e3f2fd
```

## Environment

An environment is a deployment target. It corresponds to a cluster plus a namespace.

### Environment Categories

| Category | Typical use | Notes |
| --- | --- | --- |
| Development | Joint debugging, development mode, package publish | Development mode can be enabled; images can be deployed directly |
| Test | Functional and integration testing | Development mode can be enabled; images can be deployed directly |
| Staging | Validation close to production | Development mode can be enabled; images can be deployed directly (promotion is not required) |
| Production | Live traffic | **The image must be promoted first**; development mode cannot be enabled |

The category is chosen when the environment is created. It controls which shared environment variables apply, and whether an artifact can be deployed directly.

Environments created in Environment Management can be used by every application in the workspace. To open a separate environment for one application only, use a [feature environment](../Guide/FeatureEnvironment.md).

### Federated Clusters

Some environments are bound to a federated cluster. For these environments:

- They cannot be the source of a feature environment.
- tRPC and TAF applications that must be reached from outside the cluster need [HostPort mapping](../Guide/HostPortMapping.md).

### APM

When you create an environment, you can create an APM application with the same name, or bind an existing one so several environments share one collector. The application receives the collector address and token through built-in environment variables.

## Application

An application is a service unit that can be deployed on its own. The same application can be deployed to multiple environments, including its feature environments.

- tRPC / TAF: maps to workloads such as GameDeployment
- Helm / Agones: maps to the resources released by the Chart, including Fleet

## Build, Artifact, and Deployment

1. **Build**: Produce an image from code or a pipeline. You can also use an image that already exists.
2. **Artifact**: The image (and the Helm Chart) shows up in the application's artifact list. Production environments require **promotion** first.
3. **Deploy**: Roll the chosen image (and configuration) out to an environment.

Most configuration changes — environment variables, components, development mode, HostPort, and deployment specs — **are not pushed to the running workload when you save**. Deploy the target environment again. Polaris configuration changes can take effect immediately, so you do not need a separate release just to change Polaris.

## Component

A component patches a workload or creates extra resources, such as a ServiceMonitor or a NodePort Service. A workspace component is a template. It affects the selected environments only after an application references it.
