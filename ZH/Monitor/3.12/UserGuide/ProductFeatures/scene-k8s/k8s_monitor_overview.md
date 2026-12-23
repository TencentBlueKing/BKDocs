# 开启 Kubernetes 监控

## 一、相关名词

- **Kubernetes** 管理和调度容器。本文介绍由 Kubernetes 管理的集群。
- **蓝鲸容器服务（BCS）** 纳管集群，提供集群组件管理入口。
- **`gse_agent`** 是运行在主机上的蓝鲸 Agent，提供监控数据上报通道。
- **`bkmonitorbeat`** 负责采集指标。本文介绍的部署方式依赖 `gse_agent`。主机未安装 Agent 时，采集器 Pod 可能停留在初始化阶段。
- **`bkmonitor-operator`** 监听 ServiceMonitor、PodMonitor、Probe 等资源的变化，更新采集配置。
- **数据 ID（`dataid`）** 用于标识上报的数据。

## 二、容器监控的范围

Pod 会创建、销毁或迁移，IP 地址和端口随之变化。使用集群、命名空间和工作负载识别对象，便于跟踪变化。容器数量增加时，应同时关注指标和维度组合的数量。

1. **集群和资源状态**。检查 etcd、API Server、Scheduler、kube-proxy、kubelet 等组件，以及节点 CPU、内存和网络。结合命名空间、节点、Pod 数量和工作负载、服务及容器的运行状态评估容量。
2. **日志和事件**。采集容器日志和 Kubernetes 事件，按需要配置告警。
3. **服务指标**。采集接口成功次数、失败次数、饱和度和错误率等指标，判断应用是否正常处理请求。
4. **水平自动扩缩容（HPA）**。使用关键指标作为调整 Pod 副本数量的依据。

## 三、数据采集方案

当指标与维度的组合很多时，集中抓取数据可能增加内存压力，影响查询速度和重启恢复时间。蓝鲸监控将集群内本地目标的采集分摊到节点，通过统一通道上报，集中存储和查询。多个集群可以共用一套监控平台，同时查看主机、容器和业务告警。

![](media/16618488813136.jpg)

### 采集流程

1. 集群接入后，系统在集群中创建 `dataid` 资源。
2. Operator 检测到数据 ID 后，监听 ServiceMonitor、PodMonitor 和 Probe 等资源。
3. Operator 根据目标生成采集任务，使用 Kubernetes Secret 保存节点对应的采集配置。
4. 节点上的 `bkmonitorbeat-reloader` 检测到配置变化后，通知 `bkmonitorbeat` 重新加载。
5. 采集器读取任务并上报数据。节点上的 DaemonSet 可以采集本机 Pod 暴露的指标。常见的指标来源包括 kube-state-metrics、node_exporter 和 kubelet。

该方案可复用 Prometheus 生态的采集定义，无需为每个集群单独部署 Prometheus Server 和 Prometheus Operator。了解各组件的分工和资源占用，参见[容器监控组件](./k8s_monitor_operator.md)。

## 四、接入集群

- 已纳入 BCS 管理的集群，可在 BCS 的集群组件中安装 `bkmonitor-operator`。
- 尚未纳管的集群，先参考[集群管理](../../../../../BCS/1.28/UserGuide/Function/cluster_management.md)完成纳管，再安装监控组件。

按[蓝鲸容器监控安装](../../../../../BCS/1.28/UserGuide/Function/container_monitor.md)检查 `bcs-k8s-watch` 和 `bkmonitor-operator`。安装完成后，确认集群资源和采集数据都能在监控平台查看。

## 五、查看容器监控数据

进入「观测场景 → 容器监控」，核对当前业务、集群和时间范围。先查看节点和工作负载的状态，再选择目标命名空间、Pod 或容器，检查对应的 CPU、内存等指标。排查应用问题时，请同时检查服务自身上报的指标。

![](media/16618490905946.jpg)


![容器对象列表、指标视图和集群数据详情](../../assets/monitor-312/cluster-views.png)

## 六、配置容器告警

先查看[容器默认策略说明](./k8s_default_rules.md)，核对资源类型、触发条件和监控范围。需要单独配置告警时，选定相应的集群和资源，检查条件及通知对象。异常发生后，可结合[容器事件](./k8s_events.md)核实受影响对象和时间。

![](media/16618491268965.jpg)

## 七、接入并验证 ServiceMonitor 和 PodMonitor

ServiceMonitor 通过 Service 发现采集端点，PodMonitor 直接选择 Pod。按[采集目标定义](https://prometheus-operator.dev/docs/developer/getting-started/)配置选择器、端口和指标路径。

### 检查采集组件

以下命令使用示例命名空间和 DaemonSet 名称。实际执行前，先核对 Kubernetes 上下文、命名空间和资源名称。

```sh
kubectl get pods -n bkmonitor-operator -o wide
```

![](media/16618492474662.jpg)

检查 DaemonSet 的资源配置。示例中的限制为 1 核 CPU、1 GB 内存。评估资源时，应结合节点上的采集目标数和实际用量。

```sh
kubectl get ds -n bkmonitor-operator bkmonitor-operator-stack-bkmonitorbeat-daemonset -o yaml
```

![](media/16618492531658.jpg)

### 验证 ServiceMonitor

1. 创建 ServiceMonitor 后，在目标集群的「Metric」中检查对应的 ServiceMonitor，确认名称和命名空间。
2. 核对选择器是否匹配目标 Service 的标签，确认采集端口与指标路径对应服务实际暴露的端点。
3. 返回监控平台，以相同的业务、集群和时间范围查询服务暴露的指标。核对返回数据的来源和时间，确认已经收到新样本。

如果能看到 ServiceMonitor 但没有新样本，依次核对目标端点、采集器运行状态和查询范围。验证 PodMonitor 时，应核对目标 Pod 的标签和端口。

## 八、在仪表盘中查看指标

将关注的集群、工作负载和服务指标放到同一仪表盘，统一时间范围，便于对照资源变化与业务请求波动。

![](media/16618492623861.jpg)
