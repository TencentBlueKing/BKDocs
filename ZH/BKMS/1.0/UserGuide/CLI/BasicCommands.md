# 基础命令

本文列出 `bkms-cli` 常用查询和管理命令。使用前请先完成[登录](QuickStart.md)。

## 工作空间

查看有权限的工作空间：

```shell
bkms-cli workspace list
```

设置或取消默认工作空间：

```shell
bkms-cli workspace set <workspace-id>
bkms-cli workspace unset
```

多数命令默认作用于当前工作空间；未设置时通过 `--workspace <workspace-id>` 指定。

## 环境

查看当前工作空间的环境：

```shell
bkms-cli env list
```

结果包含环境名称、分类以及绑定的集群和命名空间。环境只支持查询，创建和编辑请在平台页面完成。

## 应用

### 创建应用

通过 YAML 文件创建应用：

```shell
bkms-cli app create -f <spec-file> [--workspace <workspace-id>]
```

最小 tRPC 应用示例：

```yaml
name: my-trpc-app
type: trpc
buildConfig:
  sourceType: imageRegistry
  imageBuildConfig:
    name: registry.example.com/my-team/my-trpc-app:v1.0.0
appModelSpec:
  command:
    - /app/bin/server
  trpcSpec:
    language: go
    fileName: trpc_go.yaml
    filePath: /app/conf
```

支持的应用类型为 `trpc`、`taf`、`helm` 和 `agones`；构建来源包括镜像仓库、代码仓库和流水线。复杂配置建议先在平台页面创建应用，再参照已有配置维护。

> **安全提示：** 不要把仓库密码、Token 或私钥写入 YAML 并提交到代码仓库。私有仓库凭据应在平台凭据管理中配置。

### 查询应用

```shell
bkms-cli app list
bkms-cli app list -o json
```

按名称筛选时可配合 `jq`：

```shell
bkms-cli app list -o json | jq '.[] | select(.name == "demo-app")'
```

## 实例

查看指定环境的应用实例：

```shell
bkms-cli app instance list --app <app-id> --env <env-name>
```

结果包含实例名称、IP、镜像、状态和健康状态。应用部署、更新和灰度命令见 [CLI 部署管理](DeployManagement.md)。

## 构建

触发镜像构建：

```shell
bkms-cli app build create \
  --app <app-id> \
  --branch <branch> \
  --image-tag <tag>
```

查询构建记录：

```shell
bkms-cli app build list --app <app-id>
bkms-cli app build list --app <app-id> --keyword <keyword>
```

## 镜像

查询应用镜像：

```shell
bkms-cli app image list --app <app-id>
bkms-cli app image list --app <app-id> --keyword <tag>
```

部署到生产类型环境前，需要先在平台的「制品管理」中晋级对应镜像。

## 配置与版本

查看 CLI 版本：

```shell
bkms-cli version
```

查看当前配置：

```shell
bkms-cli config view
```

输出会显示配置文件路径、平台地址、当前用户和默认工作空间，Token 应始终以脱敏形式展示。

> **安全提示：** CLI 配置通常位于 `~/.bkms/config.yaml`。确保文件仅当前用户可读写，不要把配置内容复制到日志、截图、工单或代码仓库。

## 输出格式

查询命令可通过 `-o json` 输出 JSON，再使用 `jq` 处理：

```shell
bkms-cli app list -o json | jq
```

## 常见问题

### 获取应用 ID

执行 `bkms-cli app list`，复制对应应用的 `ID`；也可以在平台应用详情的「基本信息」页面查看。

![页面查看应用 ID](../assets/39896068.png)

### 提示 `required flag(s) "workspace" not set`

先执行 `bkms-cli workspace set <workspace-id>`，或在命令中通过 `--workspace` 指定工作空间。
