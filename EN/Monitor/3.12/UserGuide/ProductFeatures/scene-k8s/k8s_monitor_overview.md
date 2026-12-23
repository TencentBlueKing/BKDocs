# Monitoring Kubernetes Clusters

## 1. Components and terminology

- **Kubernetes** schedules and manages containers. This guide covers clusters managed by Kubernetes.
- **BlueKing Container Service (BCS)** manages clusters and provides access to cluster components.
- **`gse_agent`** is the BlueKing Agent on the host. It provides the reporting channel for monitoring data.
- **`bkmonitorbeat`** collects metrics. In this deployment, it depends on `gse_agent`. If the Agent is missing, the collector pod may remain in the initialization phase.
- **`bkmonitor-operator`** watches resources such as ServiceMonitor, PodMonitor, and Probe and updates collection settings.
- **Data ID (`dataid`)** identifies the data being reported.

## 2. What to monitor

Pods are created, replaced, and rescheduled. Their addresses and ports can change. Use cluster, namespace, and workload identities to follow resources over time. As the number of containers grows, also track the number of distinct metric and label combinations.

1. **Cluster health and capacity.** Check etcd, the API server, the scheduler, kube-proxy, and kubelet. Monitor node CPU, memory, and networking. Review namespace, node, and pod counts and the status of workloads, services, and containers.
2. **Logs and events.** Collect container logs and Kubernetes events and configure alerts as needed.
3. **Service metrics.** Track successful and failed requests, saturation, and error rates to assess application health.
4. **Horizontal Pod Autoscaling (HPA).** Use relevant metrics to guide changes to the number of pod replicas.

## 3. How collection works

Large numbers of metric and label combinations can increase memory pressure, slow queries, and extend restart times for a centralized scraper. BlueKing Monitor distributes the collection of node-local targets across nodes and uses a shared pipeline for reporting, storage, and queries. Multiple clusters can share the same platform for host, container, and application alerts.

<!-- FIGURE-PENDING EN-0411 -->

### Collection workflow

1. The system creates a `dataid` resource when you connect the cluster.
2. After detecting the data ID, the operator watches resources such as ServiceMonitor, PodMonitor, and Probe.
3. The operator generates collection tasks for the selected targets and stores each node's configuration in a Kubernetes Secret.
4. When `bkmonitorbeat-reloader` detects a configuration change on a node, it signals `bkmonitorbeat` to reload the configuration.
5. The collector reads the tasks and reports data. The DaemonSet on each node can scrape metrics from local pods. Common metric sources include kube-state-metrics, node_exporter, and kubelet.

This setup can reuse Prometheus collection definitions without deploying a dedicated Prometheus server and Prometheus Operator in every cluster. See [Container monitoring components](./k8s_monitor_operator.md) for component roles and resource usage.

## 4. Connect a cluster

Open **Observations → Container Monitor**. If no cluster has been connected, review the prerequisites on the setup page.

![Cluster setup prerequisites and the connection action](../../assets/monitor-312/cluster-setup.png)

- For a cluster already managed by BCS, install `bkmonitor-operator` from the cluster components in BCS.
- For an unmanaged cluster, follow [Cluster management (Chinese)](../../../../../../ZH/BCS/1.28/UserGuide/Function/cluster_management.md) to bring the cluster under BCS management, then install the monitoring components.

Follow [Install container monitoring (Chinese)](../../../../../../ZH/BCS/1.28/UserGuide/Function/container_monitor.md) to check `bcs-k8s-watch` and `bkmonitor-operator`. After installation, verify that the monitoring platform displays both cluster resources and collected measurements.

## 5. Inspect cluster data

Open container monitoring. Verify the business, cluster, and time range. Check node and workload health, then select a namespace, pod, or container to inspect CPU, memory, and other metrics. When investigating an application issue, check the service's own metrics as well.

![Kubernetes views, aggregation and the limit on displayed series](../../assets/monitor-312/k8s.png)

## 6. Configure alerts

Review the [default Kubernetes alert rules](./k8s_default_rules.md) for the resource types, conditions, and scope they cover. To configure a separate rule, select the cluster and resources, then check the condition and recipients. Use [Kubernetes events](./k8s_events.md) to verify which resources were affected and when.

![Enabled rules filtered by the Kubernetes monitoring layer](../../assets/monitor-312/figures/kubernetes-rules.png)

## 7. Configure and verify ServiceMonitor and PodMonitor

A ServiceMonitor discovers scrape endpoints through a Service. A PodMonitor selects pods directly. Use the [scrape target definitions](https://prometheus-operator.dev/docs/developer/getting-started/) to configure selectors, ports, and the metrics path.

### Check the collection components

The commands below use example namespace and DaemonSet names. Check your Kubernetes context, namespace, and resource names before running them.

```sh
kubectl get pods -n bkmonitor-operator -o wide
```

Identify the collector pods belonging to the `bkmonitorbeat` DaemonSet. Other components in the namespace, such as the operator, can have different placement rules.

| Column | What to verify |
| --- | --- |
| `READY` | A value such as `2/2` means both containers are ready. A pod at `1/2` still has a container that is not ready. |
| `STATUS` and `RESTARTS` | Expect the collector to be running. Investigate repeated restarts, a persistent `Pending` state or a container that keeps failing. |
| `NODE` | Compare the eligible node list with this column. Look for missing nodes and nodes without a ready collector. |

Check the [DaemonSet](https://kubernetes.io/docs/concepts/workloads/controllers/daemonset/) after the rollout settles. Compare `DESIRED` with `READY` and `AVAILABLE`. For example, if three nodes are eligible but only two collectors are ready, compare the eligible nodes with the pod list to identify the gap. Check placement rules and pod events before changing resource settings.

```sh
kubectl get ds -n bkmonitor-operator bkmonitor-operator-stack-bkmonitorbeat-daemonset
kubectl get ds -n bkmonitor-operator bkmonitor-operator-stack-bkmonitorbeat-daemonset -o yaml
```

In the YAML, find the `bkmonitorbeat` container under `spec.template.spec.containers`. The following excerpt shows example [resource requests and limits](https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/) for that container.

```yaml
name: bkmonitorbeat
resources:
  requests:
    cpu: 250m
    memory: 256Mi
  limits:
    cpu: "1"
    memory: 1Gi
```

The scheduler uses the requests when placing the pod. In this example, the collector requests a quarter of a CPU and 256 MiB of memory. Its limits are one CPU and 1 GiB of memory. Size the collector for the targets on each node. A ready pod still needs to discover and scrape its targets, so verify a reported metric next.

### Verify a ServiceMonitor

1. After creating the ServiceMonitor, find it under **Metric** in the target cluster. Verify its name and namespace.
2. Confirm that the selector matches the labels on the target Service. Check the port and metrics path against the endpoint exposed by the service.
3. Return to BlueKing Monitor and query a metric exposed by that service. Select the same business, cluster, and time range. Check the source labels and timestamps to confirm that new samples have arrived.

If the ServiceMonitor appears but no new measurements arrive, check the endpoint, collector status, and query scope. For a PodMonitor, verify the labels and ports on the selected pods.

## 8. Compare metrics on a dashboard

Add cluster, workload, and service metrics to one dashboard. Use the same time range across panels to compare changes in resource usage with changes in request traffic.

![Dashboard filters for cluster, namespace, workload type, workload and pod](../../assets/monitor-312/figures/cluster-dashboard.png)
