# CLI 部署管理

## 介绍

通过 `bkms-cli` 可以管理应用的首次发布、更新以及部署记录查询。

使用前提：

- 已完成登录
- 已设置默认工作空间
- 已确认目标应用的 `appID`

## 部署

`bkms-cli app deploy create` 命令用于将应用部署到指定环境：

- `--app`：应用 ID，必填。
- `--env`：环境名称，必填（多个环境以英文逗号分隔）。
- `-f`：部署描述文件，必填。

```shell
$ bkms-cli app deploy create -h
Create a new deploy for an application.

Supported application types: helm, trpc, taf.

Deploy file fields by type:

  [helm]
    imageTag:      Image tag (required)
    chartVersion:  Chart version
    valuesFile:    Values file ID
    trafficLane:   Traffic lane name

  [trpc]
    imageTag:      Image tag (required)
    replicas:      Number of replicas, >= 1 (required)

  [taf]
    imageTag:      Image tag (required)
    replicas:      Number of replicas, >= 1 (required)

Usage:
  bkms-cli app deploy create [flags]
```

tRPC / TAF 部署文件 `create.yaml` 格式如下：

```yaml
# 实例副本数
replicas: 2

# 应用镜像 Tag（填写 Tag 即可，无需完整镜像地址）
imageTag: v1.0.5
```

执行部署：

```shell
$ bkms-cli app deploy create \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self \
  -f create.yaml
✓ Deploy created successfully
```

执行后可在平台「部署管理 → 实例列表」查看新建的实例状态。

## 部署查询

`bkms-cli app deploy list` 命令用于查询应用最近的部署记录：

- `--app`：应用 ID，必填。
- `--env`：环境名称，必填（多个环境以英文逗号分隔）。
- `--keyword`：关键字搜索，选填。

1. 查询部署记录：

```shell
bkms-cli app deploy list \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self
```

结果包含部署 ID、集群、命名空间、镜像 Tag、副本数、状态、操作人和时间。

2. 按关键字过滤：

```shell
$ bkms-cli app deploy list --app demo-trpc-helloworld-app-3tjjed --env self --keyword v1.0.5
```

## 更新模式

tRPC / TAF 应用支持 4 种更新模式，与页面上的更新能力一一对应：

| 序号 | 名称 | 作用 | 影响 | 适用场景 |
| --- | --- | --- | --- | --- |
| 1 | 全量更新（`Full`） | 同时更新应用的镜像版本和配置 | 重建 Workload 和 Pod；新 Pod 就绪后接收流量 | 代码与配置同时变更、完整版本迭代 |
| 2 | 仅配置更新（`Config`） | 仅更新应用配置，镜像版本保持不变 | 重建 Workload 和 Pod | 调整环境变量、资源规格、挂载卷或配置文件内容 |
| 3 | 仅镜像更新（`Image`） | 仅更新镜像，可选原地更新（`InplaceUpdate`）或滚动更新（`RollingUpdate`） | `InplaceUpdate` 重启容器但保留 Pod IP；`RollingUpdate` 重建 Pod | 只修改代码、热修复、希望保持 Pod IP 不变 |
| 4 | 灰度更新（`Grayscale`） | 仅对指定的 Pod 实例进行镜像更新（默认原地更新） | 仅重启指定实例并使用新镜像 Tag | 生产环境金丝雀验证、小流量灰度 |

### 更新命令参数

```shell
bkms-cli app deploy update --app <app-id> --env <env-name> -f <update-spec-file>
```

### 1. 全量更新

`update-full.yaml`：

```yaml
updateMode: Full
imageTag: v1.0.6
```

执行命令：

```shell
$ bkms-cli app deploy update \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self \
  -f ./update-full.yaml
✓ Deploy updated successfully
```

### 2. 仅配置更新

`update-config.yaml`：

```yaml
updateMode: Config
```

执行命令：

```shell
$ bkms-cli app deploy update \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self \
  -f ./update-config.yaml
✓ Deploy updated successfully
```

### 3. 仅镜像更新

原地更新配置文件：

```yaml
updateMode: Image
imageTag: v1.0.7
strategy: InplaceUpdate
```

滚动更新配置文件：

```yaml
updateMode: Image
imageTag: v1.0.7
strategy: RollingUpdate
```

执行命令：

```shell
$ bkms-cli app deploy update \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self \
  -f ./update-image.yaml
✓ Deploy updated successfully
```

### 4. 灰度更新

`update-grayscale.yaml`：

```yaml
updateMode: Grayscale
imageTag: v1.0.8
instanceIDs: "my-app-pod-abc12;my-app-pod-def34"
```

执行命令：

```shell
$ bkms-cli app deploy update \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self \
  -f ./update-grayscale.yaml
✓ Deploy updated successfully
```
