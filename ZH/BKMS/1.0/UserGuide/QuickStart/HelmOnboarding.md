# Helm 应用接入

Helm 应用通过 Chart 定义 Kubernetes 资源，平台负责 Chart 版本、镜像制品、Values 编排和部署管理。

## 前置条件

请先完成[创建空间](CreateWorkspace.md)，并准备：

- 包含 Kubernetes 资源定义的 Helm Chart
- 应用容器镜像或可构建镜像的代码仓库

## 创建应用

进入空间后点击「创建应用」，选择 **Helm** 模板。

![创建 Helm 应用](../assets/45467315.png)

### Chart 来源

- **源码仓库**：填写 Chart 所在 Git 仓库、分支和路径，应用创建后可在制品管理中生成 Chart 版本。
- **Helm Repo**：使用外部仓库已经发布的 Chart 版本。

### 镜像来源

- **代码仓库**：平台根据 Dockerfile 构建镜像。
- **镜像仓库**：直接同步已经构建好的镜像，地址不需要包含 Tag。

构建字段和来源差异见[镜像构建](../Guide/ImageBuild.md)。

## 准备制品

1. 代码仓库来源：在「构建管理」执行构建。
2. 镜像仓库来源：在「制品管理 → 容器镜像」执行一键同步。
3. Chart 来源为源码仓库时，在「制品管理 → Helm Chart」创建版本。
4. 部署到生产类型环境前，先晋级目标镜像。

完整规则见[构建与制品](../Guide/BuildAndArtifacts.md)。

## 配置 Values

进入「配置 → 应用编排」，添加基础 Values 或环境覆盖层，并按需引用镜像和环境变量。

变量写法、覆盖层合并规则及 Secret 引用方式见[应用编排](../Guide/AppOrchestration.md)。

## 部署

在「部署管理」选择目标环境，并指定：

- Chart 版本
- Values 文件
- 镜像 Tag

预览变更后执行部署。部署完成后可在资源拓扑中查看 Deployment、ReplicaSet、Pod 等资源。

![资源拓扑](../assets/45467362.png)

实例日志、事件、YAML、WebConsole、回滚和部署历史见[部署管理](../Guide/DeploymentManagement.md)。

> **安全提示：** WebConsole 等同于进入业务容器。生产环境仅在必要时使用，并确保操作经过授权和审计。

## 常见问题

### 源码仓库和 Helm Repo 的区别

源码仓库适合 Chart 仍在开发迭代的场景；Helm Repo 适合 Chart 已由外部流程构建并发布的场景。

### 配置多环境差异

在应用编排中维护基础 Values 和环境覆盖层，部署时为目标环境选择对应文件。
