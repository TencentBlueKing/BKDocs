# 业务接入指引

在接入蓝鲸服务治理（BKMS）之前，建议由 SRE 确认以下集群与组件准备项，避免后续初始化或部署阶段遇到阻断问题。

## 集群版本与资源要求

- Kubernetes 集群版本：`v1.22` 及以上
- 使用虚拟集群（vCluster）时，建议内存配额不低于 `80Gi`

## 组件安装

### 必装组件

平台托管部署（tRPC / TAF）场景下必装组件共 4 个，**请严格按以下顺序安装**：

1. **GameWorkload**：`Hook-Operator`、`GameDeployment-Operator`（在服务治理的环境「集群组件」页面安装）
2. **监控与日志采集**：`bk-log-collector`、`bkmonitor-operator-stack`（在 BCS「插件管理」页面安装）

**注意：** 必须先装好 GameWorkload 的两个组件，再安装 `bk-log-collector` 和 `bkmonitor-operator-stack`；顺序相反会导致采集不到监控数据。如果集群已安装旧版 `Hook-Operator` 或 `GameDeployment-Operator`，建议先升级到较新版本。

![GameWorkload 组件](../assets/39998660.png)

### 选装组件

- **Agones**：如果业务使用 Agones 应用，请确认目标环境已安装 `agones` 和 `bcs-ingress-controller` 两个组件，并为 `bcs-ingress-controller` 配置端口池，安装方式见 [Agones 组件安装指引](../Guide/AgonesSetup.md)。
- **北极星**：如果业务需要使用北极星自动注册能力，请安装 `bcs-polaris-operator`，详见 [集群组件](../Guide/ClusterComponents.md)。
- **BCS-Ingress**：如果业务有 Pod 绑定负载均衡（CLB）需求，请安装 `bcs-ingress-controller`（Agones 应用必选）。
- **自动扩缩容**：如果业务需要按指标或定时自动扩缩容，请安装 `general-pod-autoscaler`。

## 命名空间规划

在服务治理中，同一集群下的一个命名空间只能绑定一个环境。规划命名空间时，请按「一个环境一个命名空间」准备。

创建环境时若提示命名空间已被占用，说明它已经绑定了同集群下的其它环境，更换一个未被占用的命名空间即可；如需腾出该命名空间，可前往原环境的「基本信息」页修改绑定（已有应用部署时需先移除部署）。

应用在创建 [特性环境](../Guide/FeatureEnvironment.md) 时，平台会自动分配独立的命名空间，无需提前准备。

## 权限分配

若开发人员需要使用 `bkms-cli` 的包发布（热更新）或容器交互能力，请在权限中心（IAM）中为对应人员授予目标 BCS 集群的项目查看、集群查看及命名空间域资源操作权限。
