# 配置 SaaS 专用节点（可选）

需要把 SaaS 运行负载放到指定工作节点时，在首个应用发布前配置。请先确认节点容量以及[镜像仓库访问](saas-node-pull-images.md)正常。

1. 给计划接纳 SaaS 的节点添加统一标签，例如 `kubectl label node <节点名> blueking-saas=true`；用 `kubectl get nodes -L blueking-saas` 确认结果。
2. 在开发者中心「平台管理 → 应用集群」中编辑应用使用的集群，在「集群特性 → 高级设置」将 NodeSelector 设置为 JSON 对象 `{"blueking-saas": "true"}`。这会影响使用该集群的应用，并非只对某个应用生效。
3. 如果节点带有污点，核对应用 Pod 的容忍度和可用节点。没有配置匹配的容忍度，不要先给所有目标节点加污点。
4. 发布一个 SaaS 后，用 `kubectl get pods -n <应用命名空间> -o wide` 检查 Pod 实际调度到带有指定标签的节点，并在浏览器验证应用。

对已经创建的 PaaS 应用集群，使用页面检查或修改其实际调度配置，不修改安装时生成的 `paas3_initial_cluster.yaml` 来代替这一步。该文件包含连接凭据，不要打印或共享。配置变更后已在运行的 Pod 不一定立即重新调度；先在测试环境发布一个模块，再按业务窗口逐个发布生产模块并验收。

## 按需启用污点隔离

只用标签和 NodeSelector 就能让 SaaS 选中专用节点。若还需阻止其他业务的 Pod 调度到这些节点，先确认相关基础 DaemonSet、运维任务及应用能够容忍，再在开发者中心的污点容忍度编辑框中保存，例如：

```json
[{"key":"blueking-saas","operator":"Equal","value":"true","effect":"NoSchedule"}]
```

用测试应用验证该容忍度已写入实际 Pod 规格后，再对选定节点设置相同的 `blueking-saas=true:NoSchedule` 污点。容忍度只表示允许调度，仍须保留 NodeSelector；`NoSchedule` 不会驱逐已经在节点上的 Pod。检查 `kubectl get nodes -L blueking-saas` 和应用 Pod 的调度事件，避免把标签不符或资源不足误判为应用发布失败。

下一步：[部署基础套餐 SaaS](manual-install-saas.md)。
