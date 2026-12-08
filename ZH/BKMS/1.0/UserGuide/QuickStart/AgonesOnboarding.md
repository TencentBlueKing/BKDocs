# Agones 应用接入

Agones 应用是 Helm 应用的特化类型，通过 Chart 定义 Fleet、GameServerSet 和 GameServer。通用的 Chart、Values、制品和部署操作见 [Helm 应用接入](HelmOnboarding.md)，本文只说明 Agones 的差异。

## 前置条件

1. 完成[创建空间](CreateWorkspace.md)。
2. 目标环境已安装 **agones** 和 **bcs-ingress-controller**。
3. 已为 bcs-ingress-controller 配置端口池。

安装方式见 [Agones 组件安装指引](../Guide/AgonesSetup.md)。缺少必选组件时不要继续部署；先补齐组件并确认状态正常。

## 创建应用

进入空间后点击「创建应用」，选择 **Agones** 模板。

![创建 Agones 应用](../assets/45601001.png)

Agones Chart 必须包含 Fleet 资源定义，来源支持：

- **源码仓库**：从 Git 仓库生成 Chart 版本。
- **Helm Repo**：使用外部仓库已发布的 Chart。

游戏服务器镜像只支持**镜像仓库**来源。填写仓库地址时不要包含 Tag；私有仓库凭据应通过平台凭据配置管理，不要写入 Chart 或 Values。

## 制品和编排

1. 在「制品管理 → 容器镜像」同步游戏服务器镜像。
2. 源码仓库类型的 Chart 需要在「Helm Chart」页创建版本。
3. 在「应用编排」维护 Fleet 的 Values，例如副本数和调度策略。
4. 部署到生产类型环境前，先晋级目标镜像。

通用规则见[构建与制品](../Guide/BuildAndArtifacts.md)和[应用编排](../Guide/AppOrchestration.md)。

## 部署

部署时选择 Chart 版本、Values 文件和镜像 Tag。成功后，资源拓扑会展示 Fleet、GameServerSet 和 GameServer 的层级关系与状态。

部署历史支持查看实际 Values 和回滚。完整操作见[部署管理](../Guide/DeploymentManagement.md)。

## 与 Helm 应用的区别

| 项目 | Agones |
| --- | --- |
| 主要资源 | Fleet、GameServerSet、GameServer |
| 必选集群组件 | agones、bcs-ingress-controller |
| 镜像来源 | 仅镜像仓库 |
| 网络 | 依赖端口池为 GameServer 分配节点端口 |
| 拓扑 | 提供 Agones 资源专属展示 |
