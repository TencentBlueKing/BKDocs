# Agones 组件安装指引

## 概述

Agones 应用部署前，需要在目标环境上安装 Agones 相关集群组件。Agones 应用依赖以下两个必选组件：

| 组件 | 类型 | 说明 |
| --- | --- | --- |
| agones | 必选 | Kubernetes 上的游戏服务器管理器，用于管理游戏服务器实例的部署、伸缩和调度 |
| bcs-ingress-controller | 必选 | 容器服务扩展 Ingress，多云环境下为 GameServer 提供灵活的流量接入 |

## 安装步骤

### 1. 进入环境管理

在顶部导航栏点击「环境管理」，选择需要安装组件的目标环境，在「基本信息」页签中找到「集群组件」区域。

![集群组件入口](../assets/45600671.png)

### 2. 安装 agones 组件

点击「Agones 应用」展开组件列表，点击 agones 组件的「安装」按钮，进入组件配置页面。

![安装 agones 组件](../assets/45600682.png)

#### 组件配置

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| 命名空间 | 是 | 组件安装的 Kubernetes 命名空间，默认 `bcs-system` |
| Chart 版本 | 是 | 选择要安装的 Agones Chart 版本 |
| Controller 副本数 | 是 | Agones Controller 的副本数量，建议生产环境至少设为 2 |
| Allocator 副本数 | 是 | Agones Allocator 的副本数量，根据游戏服务器分配请求量调整 |
| 镜像仓库地址 | 是 | Agones 组件的镜像仓库地址，如 `registry.example.com/bkms` |

#### Agones 性能参数优化

开启优化后可配置以下参数以提升大规模场景下的性能：

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| 开启优化 | 否 | 是否开启性能参数优化，默认关闭 |
| Workers 数量 | 是（开启优化后） | Controller 的 worker 并发数，影响 GameServer 状态同步速度 |
| API 并发数 | 是（开启优化后） | API Server 请求并发限制，影响大量 GameServer 同时操作时的吞吐 |

> **建议：** 生产环境建议开启性能优化。Workers 数量和 API 并发数可根据集群内 GameServer 数量和分配频率适当调大。

配置完成后，点击「确认更新」完成安装。

### 3. 安装 bcs-ingress-controller 组件

`bcs-ingress-controller` 负责为 GameServer 配置网络流量接入，支持通过负载均衡器（CLB）将外部流量转发到游戏服务器端口。

安装流程与 agones 组件类似，点击「安装」按钮后按页面提示填写配置参数即可。

### 4. 配置端口池

`bcs-ingress-controller` 安装完成后，需要配置端口池来管理 GameServer 的外部端口分配。点击 `bcs-ingress-controller` 组件旁的「配置端口池」按钮。

![配置端口池](../assets/45600689.png)

#### 端口池配置

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| 端口池名称 | 是 | 由小写字母、数字、`-` 组成，以字母开头且字母数字结尾，最多 63 字符 |
| 协议 | 是 | 支持 TCP / UDP，根据游戏服务器通信协议选择 |
| 起始端口 | 是 | 端口范围的起始值（1–65535） |
| 结束端口 | 是 | 端口范围的结束值（1–65535） |
| 端口段长度 | 是 | 每个 GameServer 分配的连续端口数量 |

#### 负载均衡配置

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| 负载均衡 ID | 是 | 关联的负载均衡实例 ID，用于将外部流量转发到 GameServer |
| 附加信息（external） | 否 | 负载均衡实例的附加属性信息 |

可点击「添加」按钮配置多个负载均衡实例。配置完成后点击「确定」保存端口池。

## 后续步骤

组件安装完成后，即可创建 Agones 应用并进行部署。请参考 [Agones 应用接入](../QuickStart/AgonesOnboarding.md) 文档。
