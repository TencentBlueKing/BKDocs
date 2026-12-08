# 集群组件

集群组件是平台在业务集群里安装的 Operator、Ingress 控制器和扩缩容控制器。应用能不能正常部署、能不能自动扩缩容、实例能不能自动注册到北极星，都取决于这些组件是否装好。

**说明：** 这里管的是集群级别的组件；为某个应用追加 ServiceMonitor、额外 YAML 等，在应用详情的「组件配置」里做。安装、更新、卸载集群组件需要「编辑环境」权限，即 SRE 或管理员角色；开发者角色只能查看。

![集群组件](../assets/67150071.png)

## 组件分组与状态

组件按**应用类型**分组。内置组件覆盖 tRPC、TAF、Agones 三类应用；使用 Chart 部署的应用没有必须由平台安装的集群组件，因此不会出现对应分组。

## 内置组件清单

| 组件 | 对谁必选 | 对谁可选 | 作用 |
| --- | --- | --- | --- |
| GameDeployment-Operator | tRPC、TAF | — | 支持优雅删除 / 更新、原地更新和分步骤灰度发布 |
| Hook-Operator | tRPC、TAF | — | 为优雅删除 / 更新提供 hook 检查 |
| agones | Agones | — | Kubernetes 上的游戏服务器管理器，负责 GameServer 的部署、伸缩和调度 |
| bcs-ingress-controller | Agones | tRPC、TAF | 扩展 Ingress，在多云环境下为 GameServer 提供流量接入 |
| bcs-polaris-operator | — | tRPC、TAF | 基于北极星名字服务提供实例自动发现、注册与卸载 |
| general-pod-autoscaler | — | tRPC、TAF | 支持更多模式的副本数自动扩缩 |

**注意：** GameDeployment-Operator 和 Hook-Operator 不适用于联邦集群。绑定联邦集群的环境，集群组件里不会列出这两个组件，也无法安装。

## 安装和更新

点「安装」或「更新」打开侧栏填写参数。所有组件都需要填：

- **命名空间**：固定为 `bcs-system`，不可修改，不是应用自己的命名空间
- **Chart 版本**：从可用版本里选择

部分组件还有专属参数：

- **bcs-ingress-controller**：负载均衡区域
- **agones**：Controller 副本数、Allocator 副本数、镜像仓库地址；另有可选的「Agones 性能参数优化」，可调整 Workers 数量和 API 并发数

**说明：** 一个环境绑定一个集群。同一个集群被多个环境共用时，组件在集群里装一次即可，各个环境页都会读到「已安装」。判断某个环境能不能部署，以该环境页面上的状态为准。

## 和部署预检的关系

应用点部署时，平台会检查目标环境所在集群是否缺少**必选**组件。缺少必选组件时部署被阻断，只能先到「环境管理 / 集群组件」把组件装好，再回来部署；预检结果会列出缺失的组件名。

预检还可能报出另外两类问题：

| 检查项 | 是否阻断 | 处理方式 |
| --- | --- | --- |
| 缺少必选集群组件 | 阻断 | 到本页安装组件 |
| 联邦集群 CPU / 内存的 Requests 与 Limits 不一致 | 阻断 | 到「应用配置 / 部署配置」改成一致 |
| 环境变量未定义 | 警告 | 可以「仍然部署」，也可以先去补齐变量 |

## Agones：端口池

Agones 分组里，**bcs-ingress-controller** 额外提供端口池配置，为 GameServer 划分可用的节点端口范围。

端口池支持新建、编辑、删除，删除后数据不可恢复。

Agones 的整体接入流程见 [Agones 组件安装指引](AgonesSetup.md)。

## 常见问题定位

| 现象 | 处理位置 |
| --- | --- |
| 部署预检提示缺少 GameWorkload | 本页安装 GameDeployment-Operator 和 Hook-Operator |
| 想给应用开自动扩缩容 | 本页安装 general-pod-autoscaler，再到部署管理开启自动调节。联邦集群环境不支持自动扩缩容 |
| 希望实例自动注册到北极星 | 本页安装 bcs-polaris-operator，再到应用的北极星配置里勾上可用环境 |
| Agones 应用要部署 | 本页安装 agones 和 bcs-ingress-controller，再配置端口池 |
| 想给某个应用加 ServiceMonitor 或额外 YAML | 到应用详情的「组件配置」，不在本页 |

## 常见问题

**Q：部署预检一直报缺组件，环境页却显示已安装？**

A：先确认看的是同一个环境绑定的集群，装到别的环境或别的集群不算。再确认该组件的状态是「已安装」而不是「安装失败」。

**Q：使用 Chart 部署的应用要不要装 GameWorkload？**

A：不需要。Chart 自带控制器，不走 GameDeployment。如果 Chart 依赖某个 Operator，需要 SRE 在集群里另行准备，平台的集群组件页不负责这类依赖。

**Q：联邦集群环境为什么看不到 GameDeployment-Operator？**

A：这两个组件不适用于联邦集群，平台会把它们从联邦环境的组件列表里过滤掉。

**Q：卸载了 Hook-Operator，已经在运行的 tRPC 应用会怎样？**

A：已有工作负载可能还能继续运行一段时间，但更新、灰度发布、优雅删除会受影响，下次部署预检也会被阻断。不要在承载业务的环境上卸载必选组件。

**Q：组件装在哪个命名空间？**

A：`bcs-system`，不是应用自己的命名空间，安装时不可修改。
