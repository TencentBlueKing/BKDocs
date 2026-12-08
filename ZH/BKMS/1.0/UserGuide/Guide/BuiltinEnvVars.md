# 内置环境变量

平台会在部署时向容器注入一批内置变量，取值来自环境配置、该环境绑定的 APM 实例、Pod 运行时信息和北极星配置，业务不需要自己填写。这些变量与 [环境变量管理](EnvironmentVariables.md) 里自行配置的变量一起生效，同名时按本文末尾的优先级覆盖；在环境变量列表里只读展示，不能编辑或删除。

## ENV 相关环境变量

环境类变量在部署时按当前环境注入，取值来自「环境管理」里的环境名称与环境分类配置。

| Key | Value |
| --- | --- |
| `BKMS_ENV_NAME` | 环境名称，例如 `production`、`test` |
| `BKMS_ENV_TYPE` | 环境分类，取值为 `development`、`test`、`staging`、`production` |
| `BKMS_ENV_NAMESPACE` | 环境绑定的 Kubernetes 命名空间 |
| `BKMS_ENV_CLUSTER` | 环境绑定的 BCS 集群 ID |

环境分类在创建环境时选定；环境名称由创建者自定义，同一个空间里可以有多个同分类的环境。

**说明：** `BKMS_ENV_NAMESPACE` 和 `BKMS_ENV_CLUSTER` 只有在环境已绑定集群时才会注入。

特性环境有自己的 `BKMS_ENV_NAME` 和独立命名空间，环境分类沿用来源环境。特性环境的名称由平台生成，不建议在业务逻辑里对它做字符串解析。

## APM 相关环境变量

创建环境时可以选择自动创建一个独立的 APM 实例，也可以关联同一环境分类下已有的 APM 实例，多个环境共用一套采集。无论哪种方式，平台都会把采集信息写入该环境的环境变量。

| Key | Value |
| --- | --- |
| `BKMS_BKAPM_API` | APM gRPC 采集地址，例如 `apm-collector.example.com:4317` |
| `BKMS_BKAPM_HTTP_API` | APM HTTP 采集地址，例如 `http://apm-collector.example.com:4318` |
| `BKMS_BKAPM_TOKEN` | APM 采集 Token |

**注意：** 换绑 APM 后需要重新部署，进程才能读到新的地址和 Token。

## 应用与实例相关环境变量

| Key | Value | 注入范围 |
| --- | --- | --- |
| `BKMS_APP_NAME` | 应用名称 | 全部应用 |
| `BKMS_CONTAINER_NAME` | 主容器名称 | 仅平台托管部署的应用 |
| `BKMS_POD_IP` | Pod IP（`status.podIP`） | 全部应用 |
| `BKMS_POD_NAME` | Pod 名称（`metadata.name`） | 全部应用 |
| `BKMS_NODE_IP` | 节点 IP（`status.hostIP`） | 全部应用 |
| `BKMS_CPU_LIMIT` | 主容器 CPU Limit（Kubernetes Quantity 字符串，例如 `0.2` 或 `200m`） | 仅平台托管部署的应用 |
| `BKMS_MEMORY_LIMIT` | 主容器内存 Limit（Kubernetes Quantity 字符串，例如 `2Gi` 或 `2048Mi`） | 仅平台托管部署的应用 |

`BKMS_POD_IP`、`BKMS_POD_NAME`、`BKMS_NODE_IP` 的值在 Pod 启动时才确定。在框架配置文件里引用它们时，平台会先写入占位符，Pod 启动后由初始化容器替换成真实值，所以配置文件里能直接读到实际 IP。

## HostPort 相关环境变量

在「配置 → 网络访问 → HostPort 端口映射」声明容器端口，并部署到绑定联邦集群的环境后，平台会额外注入节点端口变量：

```text
BCS_RANDHOSTPORT_FOR_CONTAINER_PORT_<容器端口>
```

例如声明容器端口 `8000`，则变量名为 `BCS_RANDHOSTPORT_FOR_CONTAINER_PORT_8000`，值为平台在部署时分配的节点端口。对外地址用 `BKMS_NODE_IP` 加该变量拼接。详见 [HostPort 端口映射使用说明](HostPortMapping.md)。

## 北极星相关环境变量

北极星配置的生效方式选择「下次部署生效」时，平台会把凭证写入应用环境变量：

| Key | Value |
| --- | --- |
| `<实例名称>_polarisToken` | 北极星 Token，敏感变量 |
| `<实例名称>_serviceport` | 该配置填写的服务端口 |

`<实例名称>` 是添加北极星配置时填写的实例名称，平台在部署时按该名称拼出变量名并注入。只有生效方式选「下次部署生效」时才注入这两个变量；选「立即生效」时凭证由平台直接下发。详见 [北极星配置管理操作指南](Polaris/Overview.md)。

## 变量优先级

应用变量、服务依赖变量、环境变量和公共变量都可以覆盖同名内置变量。完整优先级见[环境变量管理](EnvironmentVariables.md)。

## 注意事项

- 覆盖内置变量会影响框架配置文件渲染和平台功能，请确认影响范围后再操作。
- 修改环境变量、换绑 APM 后都需要重新部署才会生效。
- tRPC 配置文件里的 `${BKMS_ENV_NAME}` 由 tRPC 框架在进程内读取环境变量展开，平台不会在下发前替换配置文件内容。
