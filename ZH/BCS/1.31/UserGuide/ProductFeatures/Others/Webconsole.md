# WebConsole 说明

## WebConsole 简介

WebConsole 是容器服务提供的在线命令行服务，有两种使用方式：

- **集群 WebConsole**：进入一个预置了 kubectl 的终端，可使用 kubectl 查看和操作集群资源。
- **容器 WebConsole**：直接进入指定 Pod 的容器，在容器内执行命令，用于调试和排查问题。

## 使用集群 WebConsole

进入容器服务，在页面右下角点击 WebConsole 图标，选择对应集群进入。

平台会在集群中启动一个 WebConsole Pod，终端打开后即可使用 kubectl 命令操作集群。在共享集群中，WebConsole 的操作范围限定在当前项目的命名空间内。

## 使用容器 WebConsole

在资源视图的 Pod 列表或 Pod 详情中，点击对应容器的 **WebConsole** 进入容器。

1.31 版本起支持进入 **initContainer**：当 Pod 卡在初始化阶段时，可以选择 initContainer 进入，排查初始化失败的原因。

## 终端功能

### 复制与粘贴

- 1.31 版本适配了 Windows 下的快捷键：
    - `Ctrl + C`：有文本选中时复制选中内容；没有选中时作为中断信号发送给终端。
    - `Ctrl + V`：粘贴。
    - `Ctrl + Shift + C`：复制选中文本（不会再打开浏览器开发者工具）。

### 文件上传与下载

容器 WebConsole 支持在浏览器与容器之间传输文件：

- **上传**：先输入上传路径，再选择文件。上传文件有大小限制（以页面提示为准），暂不支持文件夹上传。
- **下载**：输入容器内的文件路径后下载，暂不支持文件夹下载。

> 说明：文件传输依赖容器内的 `tar` 命令，容器镜像中没有 `tar` 时无法使用，页面会给出提示。

## 权限说明

- 使用 WebConsole 需要在权限中心拥有对应集群或命名空间的权限。
- WebConsole 的使用会记录在项目的 **操作记录** 中（对象类型为 WebConsole）。

## kubectl 常用命令介绍

### 查询集群信息

```bash
kubectl cluster-info
```

### Kubectl Get

**获取 K8S 集群资源列表**，包含 Nodes、Namespaces、Pods、Deployment、Services 等。

- 查询 Node 节点信息

```bash
kubectl get nodes
```

- 获取 Namespace 信息

```bash
kubectl get namespace
```

- 查询 Pods 列表

```bash
kubectl get pods
```

- 以 JSON 格式输出 Pod 的详细信息

```bash
kubectl get pod <podname> -o json
```

- 查询并打印 DEBUG 信息

```bash
kubectl get pods -v=11
```

### Kubectl Describe

获取**集群资源的详情**，在排查故障时非常有用，例如某一个 Pod 无法启动。

```bash
kubectl describe pod <podname>
```

### Help 查看帮助

```bash
kubectl --help
```

kubectl 的帮助信息、示例相当详细，而且简单易懂。

更多 kubectl 使用说明请参照 [Kubectl 操作手册](https://kubernetes.io/docs/reference/generated/kubectl/kubectl-commands)。
