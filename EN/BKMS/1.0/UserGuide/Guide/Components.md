# Components

Components let you change application configuration in a flexible way, for example by adding an annotation to a workload or creating a custom resource. A component is a template. It affects deployed resources only after you create a **component instance** and an application uses it.

**Note:** A component in this page patches an application's workload or creates extra resources. Operators and Ingress controllers installed on the cluster bound to an environment are cluster components. See [Cluster Components](ClusterComponents.md).

## Component Definition

Path: Component Management → Component Configuration → Workspace Components.

A component definition declares the component's input parameters and how it affects the deployment result, including workload changes and extra custom resources.

![Component definition](../assets/39742828.png)

For example, this template defines the input parameters and their types. Later output can render those parameters:

```yaml
# Input template
- name: port
  type: INT
  defaultValue: 8080
  description: service port
- name: protocol
  type: STRING
  defaultValue: TCP
  description: protocol
- name: targetPort
  type: INT
  defaultValue: 80
  description: target port
```

In the output, the `patcher` section is patched onto the workload, and the `spec` section defines custom resources to create in addition.

In the example below, the component adds a `containerPort` to the workload and also creates a NodePort Service at deploy time:

```yaml
type: ComponentOutput
name: NodePortService
patcher:
  spec.template.spec:
    containers:
      - name: '{{ .containerName }}'
        ports:
          - containerPort: '{{ .targetPort }}'
            protocol: '{{ .protocol }}'
            name: port-{{ .targetPort }}
spec:
  - apiVersion: v1
    kind: Service
    metadata:
      name: '{{ .name }}'
    spec:
      type: NodePort
      selector:
        app.kubernetes.io/name: '{{ .appName }}'
      ports:
        - port: '{{ .port }}'
          targetPort: port-{{ .targetPort }}
```

Extra system parameters:

| Parameter | Meaning | Notes |
| --- | --- | --- |
| `name` | Component instance name | These fields are overwritten with the default value. If you define the same field name in `properties`, the custom value does not take effect |
| `bkmsAppName` | Application name | — |
| `bkmsContainerName` | Container name | — |
| `bkmsEnvName` | Environment name | — |
| `bkmsEnvNamespace` | Kubernetes namespace linked to the environment | — |
| `bkmsEnvCluster` | BCS cluster ID linked to the environment | — |

### Built-in Components

The platform ships these components, ready to use:

| Component | Purpose |
| --- | --- |
| NodePortService | Expose the application as a NodePort Service |
| VolumeConfigMap | Mount a piece of content into the application as a ConfigMap |
| VolumeSecret | Mount a Secret that already exists in the cluster into the application |
| VolumeHostPath | Mount a path on the node into the application |

> **Security:** `VolumeSecret` and `VolumeHostPath` directly affect what the container can read. Mount only the Secrets and directories the application needs. Do not mount the host root, `/etc`, the container-runtime socket, or other sensitive paths. Have an SRE review them before production use, and prefer a read-only mount.

YAML and input-template syntax are in [Component Input Template Guide](ComponentInputSchema.md).

## Workspace Components

Open **Component Configuration** on the left side of the workspace.

A component configured on the workspace can be shared by every application in the workspace. Available environments limit it to applications in the selected environments.

**Note:** Creating a workspace component instance does not take effect by itself. An application still has to **reference** the workspace instance.

![Workspace components](../assets/39743431.png)

A workspace component is designed as a template. Applications reference that template so behavior stays consistent across environments. For example, production applications bind a given path on the host, and test environments do not.

Besides parameters, creating an instance sets **Environments where this component is available**:

- **All environments**: Available in every environment in the workspace.
- **Selected environments**: Available only in the environments you check.

**Note:** This environment list is the workspace's standard environments. It does not include feature environments of each application. To use the same configuration on a feature environment, set the workspace instance to **All environments**, or create a custom instance on the application.

Workspace instances can be edited, cloned, and deleted, with two locks:

- After an application references it, the **name is locked**. Remove the reference in each application's component configuration before you rename it.
- An instance that is still referenced must have those references removed before it can be deleted. The **Applications using this** column shows which applications use it.

## Application Components

Open the application details → **Configuration** on the left → **Component Configuration**.

An application can configure a component instance directly, or reference a component instance defined on the workspace.

The difference: a directly configured instance can set any parameters, and it applies to every environment. A referenced instance cannot set parameters (they stay the same as the workspace configuration), and it applies only to the configured environments.

The configuration below exposes port `8088` in every environment, and exposes port `8080` only in the `production` environment:

![Application component configuration](../assets/39743647.png)

### When It Takes Effect

Saving a component instance only writes configuration. Redeploy the matching environment before the component is applied to resources in that environment. Deleting an instance works the same way: redeploy before the change it introduced is removed from the cluster.
