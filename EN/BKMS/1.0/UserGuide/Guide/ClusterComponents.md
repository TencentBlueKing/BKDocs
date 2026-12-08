# Cluster Components

Cluster components are the Operators, Ingress controllers, and autoscaling controllers the platform installs in the business cluster. Whether an application can deploy, whether it can autoscale, and whether instances register with Polaris automatically all depend on these components being installed.

**Note:** This page manages cluster-level components. To add a ServiceMonitor, extra YAML, or similar resources for one application, use **Component Configuration** on the application details page. Installing, updating, and uninstalling cluster components requires permission to edit the environment, which is the SRE or Administrator role. The Developer role can only view.

![Cluster components](../assets/67150071.png)

## Groups and Status

Components are grouped by **application type**. Built-in components cover tRPC, TAF, and Agones. Applications deployed from a Chart have no cluster component that the platform must install, so they do not get a group.

## Built-in Components

| Component | Required for | Optional for | Purpose |
| --- | --- | --- | --- |
| GameDeployment-Operator | tRPC, TAF | — | Graceful delete and update, in-place update, and step-by-step grayscale release |
| Hook-Operator | tRPC, TAF | — | Hook checks for graceful delete and update |
| agones | Agones | — | Game-server manager on Kubernetes. Deploys, scales, and schedules GameServers |
| bcs-ingress-controller | Agones | tRPC, TAF | Extends Ingress and provides traffic entry for GameServers in a multi-cloud environment |
| bcs-polaris-operator | — | tRPC, TAF | Automatic instance discovery, registration, and deregistration on top of Polaris |
| general-pod-autoscaler | — | tRPC, TAF | Replica autoscaling with more modes |

**Note:** GameDeployment-Operator and Hook-Operator do not apply to federated clusters. An environment bound to a federated cluster does not list these two components, and they cannot be installed there.

## Install and Update

**Install** or **Update** opens a side panel for parameters. Every component requires:

- **Namespace**: Fixed as `bcs-system`. It cannot be changed, and it is not the application's own namespace.
- **Chart version**: Choose from the available versions.

Some components have extra parameters:

- **bcs-ingress-controller**: Load-balancer region
- **agones**: Controller replica count, Allocator replica count, and image registry address. An optional **Agones performance tuning** section can adjust the worker count and API concurrency.

**Note:** One environment is bound to one cluster. When several environments share the same cluster, install the component once in the cluster. Each environment page then shows **Installed**. Whether a given environment can deploy is decided by the status on that environment's page.

## Relationship to Deployment Precheck

When you deploy an application, the platform checks whether the cluster of the target environment is missing a **required** component. If a required component is missing, deployment is blocked. Install it under **Environment Management / Cluster Components**, then come back and deploy. The precheck result lists the missing component names.

Precheck can also report two other kinds of issues:

| Check | Blocks deployment | What to do |
| --- | --- | --- |
| A required cluster component is missing | Yes | Install the component on this page |
| On a federated cluster, CPU or memory Requests do not equal Limits | Yes | Make them equal under **Application Configuration / Deployment Configuration** |
| An environment variable is undefined | Warning | You can **Deploy anyway**, or fill in the variable first |

## Agones: Port Pool

In the Agones group, **bcs-ingress-controller** also provides port-pool configuration, which reserves a range of node ports for GameServers.

Port pools can be created, edited, and deleted. Deleted data cannot be restored.

The overall Agones onboarding flow is in [Agones Component Setup](AgonesSetup.md).

## Where to Look

| What you see | Where to act |
| --- | --- |
| Deployment precheck says GameWorkload is missing | Install GameDeployment-Operator and Hook-Operator on this page |
| You want autoscaling for an application | Install general-pod-autoscaler on this page, then turn on automatic scaling in Deployment Management. Federated-cluster environments do not support autoscaling |
| You want instances to register with Polaris automatically | Install bcs-polaris-operator on this page, then select the available environments in the application's Polaris configuration |
| An Agones application needs to be deployed | Install agones and bcs-ingress-controller on this page, then configure a port pool |
| You want a ServiceMonitor or extra YAML for one application | Use **Component Configuration** on the application details page, not this page |

## FAQ

**Q: Deployment precheck keeps reporting a missing component, but the environment page says it is installed.**

A: Confirm that you are looking at the cluster bound to the same environment. Installing it on another environment or another cluster does not count. Also confirm that the component status is **Installed**, not **Install failed**.

**Q: Does an application deployed from a Chart need GameWorkload?**

A: No. The Chart brings its own controller and does not use GameDeployment. If the Chart depends on an Operator, an SRE prepares it in the cluster separately. The cluster-components page does not manage that kind of dependency.

**Q: Why is GameDeployment-Operator missing on a federated-cluster environment?**

A: These two components do not apply to federated clusters. The platform filters them out of the component list for a federated environment.

**Q: I uninstalled Hook-Operator. What happens to tRPC applications that are already running?**

A: Existing workloads may keep running for a while, but updates, grayscale release, and graceful delete are affected, and the next deployment precheck is blocked. Do not uninstall a required component in an environment that is serving traffic.

**Q: Which namespace are components installed into?**

A: `bcs-system`, not the application's own namespace. It cannot be changed at install time.
