# Onboarding Checklist

Before onboarding to BlueKing Service Governance (BKMS), have an SRE confirm the cluster and component items below. This avoids blockers during initialization or deployment.

## Cluster Version and Resource Requirements

- Kubernetes version: `v1.22` or later
- When using a virtual cluster (vCluster), a memory quota of at least `80Gi` is recommended

## Component Installation

### Required Components

Platform-managed deployments (tRPC / TAF) require four components. **Install them in this order:**

1. **GameWorkload**: `Hook-Operator` and `GameDeployment-Operator` (install them on the environment's Cluster Components page in Service Governance)
2. **Monitoring and log collection**: `bk-log-collector` and `bkmonitor-operator-stack` (install them on the Add-ons page in BCS)

**Note:** Install both GameWorkload components before `bk-log-collector` and `bkmonitor-operator-stack`. The reverse order means metrics are not collected. If the cluster already has an older `Hook-Operator` or `GameDeployment-Operator`, upgrade to a newer version first.

![GameWorkload components](../assets/39998660.png)

### Optional Components

- **Agones**: If the business uses Agones applications, confirm that the target environment has both `agones` and `bcs-ingress-controller`, and that a port pool is configured for `bcs-ingress-controller`. See [Agones Component Setup](../Guide/AgonesSetup.md).
- **Polaris**: If the business needs automatic Polaris registration, install `bcs-polaris-operator`. See [Cluster Components](../Guide/ClusterComponents.md).
- **BCS Ingress**: If Pods need to bind a load balancer (CLB), install `bcs-ingress-controller`. This component is required for Agones applications.
- **Autoscaling**: If the business needs metric-based or scheduled autoscaling, install `general-pod-autoscaler`.

## Namespace Planning

In Service Governance, one namespace in a cluster can be bound to only one environment. Plan namespaces as one namespace per environment.

If creating an environment reports that the namespace is already in use, it is bound to another environment in the same cluster. Choose a free namespace. To free the namespace, change the binding on the original environment's Basic Information page. If applications are already deployed there, remove those deployments first.

When an application creates a [feature environment](../Guide/FeatureEnvironment.md), the platform assigns a dedicated namespace. You do not need to prepare one in advance.

## Permissions

If developers need package publish (hot update) or container shell access from `bkms-cli`, grant them project view, cluster view, and namespace-scoped resource permissions on the target BCS cluster in IAM.
