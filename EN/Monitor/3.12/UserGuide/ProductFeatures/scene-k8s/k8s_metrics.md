# Kubernetes Monitoring Metrics

## Node metrics

Select the cluster and node before checking node-level measurements. See [Monitoring Kubernetes Clusters](k8s_monitor_overview.md).

## Container metrics

Select the relevant namespace and Pod, then check the container within that Pod. Keep the time range fixed when comparing containers.

## Kubernetes component metrics

Check the collection components and verify that the relevant metrics are being reported before investigating an empty chart. See [Kubernetes monitoring components](k8s_monitor_operator.md).

## Kubernetes events

To investigate state changes, compare the time of the metric anomaly with the events for the same cluster and object. See [Kubernetes events](k8s_events.md).

## etcd metrics

When etcd metrics are available, check the affected cluster and time range. Compare the readings with other control plane metrics for the same period.
