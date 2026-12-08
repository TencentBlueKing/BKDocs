# Create a Workspace

A workspace is the first step to onboard to BlueKing Service Governance. One workspace maps to one BCS container project, and is linked to one BK-CI project and one BK Monitor space. After the workspace exists, you can configure environments and create applications in it.

**Note:** Ask an SRE to confirm the cluster version and required components against the [Onboarding Checklist](../FAQ/OnboardingChecklist.md) first.

## Choose a Container Project

The container project comes from one of two sources. The default is **Create new**.

**Create new:** The platform creates a container project named `bkms-<workspace ID>`. You also choose the CMDB business to associate.

**Bind an existing project:** Use this when the team already has a project and clusters on BCS. Two limits apply:

- You can bind only a container project on which you have operations permission, and you must also be an administrator of the matching BK-CI project.
- A project already linked to another workspace cannot be selected. One container project can belong to only one workspace.

![Create a workspace](../assets/67194423.png)

## Configure the Image Registry

| Option | Description |
| --- | --- |
| Create new | The platform creates a Docker registry named `repo` under that container project's artifact repository |
| Bind an existing image registry | Enter the image namespace and the image account. The namespace stops at the namespace level, for example `registry.example.com/bksaas/`. The repository name is filled in when you create an application |

### Three Environments Created Automatically

When the workspace is created, the platform creates three environments:

| Environment | Category |
| --- | --- |
| Test | Test |
| Staging | Staging |
| Production | Production |

These three environments **do not have cluster information yet**. In the environment list, the Cluster Resources column shows **Not configured**. They cannot be deployment targets until a cluster and a namespace are bound. If you need more than these three, create more in Environment Management.

### Make an Environment Usable

1. Bind a cluster and a namespace under **Cluster Resources**.
2. Install the components for the application types you will deploy under **Cluster Components**.

One namespace in a cluster can be bound to only one environment. If it is already taken, the platform names the conflicting environment. After both steps are done, deployment precheck for that environment can pass.

| What you deploy | What the environment's cluster needs |
| --- | --- |
| An application deployed by the platform | GameWorkload, that is GameDeployment-Operator and Hook-Operator. A recent version is recommended |
| Automatic Polaris registration | bcs-polaris-operator |
| Autoscaling | general-pod-autoscaler (GPA) |
| An application whose Chart contains a Fleet | agones and bcs-ingress-controller, plus a port pool |

The component list and how to install them are in [Cluster Components](../Guide/ClusterComponents.md). Installation details for agones and bcs-ingress-controller are in [Agones Component Setup](../Guide/AgonesSetup.md).

**Note:** An environment bound to a federated cluster cannot be the source of a feature environment. To reach a container port from outside the cluster, configure [HostPort mapping](../Guide/HostPortMapping.md).

## Disable and Enable a Workspace

Disable a workspace you no longer use, so it is not changed by mistake.

- Disable it from the **Disable** button at the bottom of **Workspace Settings → Basic Information**. After you confirm, you return to the home page.
- A disabled workspace cannot be opened.
- To restore it, open **Enable Workspace** on the home page, find the workspace in the list, and turn the switch back on. All workspace features come back.

Disabling only blocks access on the platform. It does not clean up resources already deployed in the cluster. If you are sure the workspace is no longer needed, run **Remove Deployment** in each environment first.

## FAQ

**Q: Can I change the container project of a workspace that already exists?**

A: No. The container project and the image registry are fixed at creation and cannot be changed later. Create a new workspace if you need a different one.

**Q: The project I want is missing from the list when I bind an existing container project.**

A: Two possibilities. The current account does not have operations permission on that project, or is not an administrator of the matching BK-CI project. Or the project is already linked to another workspace. One container project can belong to only one workspace.

**Q: Can two environments share one namespace?**

A: No. One namespace in a cluster can be bound to only one environment. A second bind is rejected, so two deployments cannot overwrite each other.

**Q: What if the three default environments are not enough?**

A: Create more workspace environments in **Environment Management**. If only one application needs a temporary environment for validation, use a [feature environment](../Guide/FeatureEnvironment.md). It belongs to that application and does not add an environment for every application in the workspace.

**Q: The workspace exists. Why can I still not deploy an application?**

A: Confirm that the environment has a cluster and a namespace, then confirm that the cluster has the required components for that application type. Deployment precheck passes only after both are in place.
