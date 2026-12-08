# 组件

组件用于支持用户灵活修改应用的各项配置，例如在 workload 中添加注解，新增某个自定义资源等。组件本身是一份模板，只有创建出**组件实例**并被应用使用，才会作用到部署出来的资源上。

**说明：** 本文中的组件给应用的工作负载打补丁，或额外生成资源；装在环境绑定集群上的 Operator、Ingress Controller 属于集群组件，见 [集群组件](ClusterComponents.md)。

## 组件定义

操作路径：组件管理 → 组件配置 → 空间组件

组件定义声明了组件的输入参数，以及对部署结果的影响（包括修改 workload 配置和新增自定义资源）。

![组件定义](../assets/39742828.png)

例如，以下模板定义了组件的输入参数及类型，在后续的输出中可以使用参数渲染：

```yaml
# 输入模板
- name: port
  type: INT
  defaultValue: 8080
  description: service 端口
- name: protocol
  type: STRING
  defaultValue: TCP
  description: 协议
- name: targetPort
  type: INT
  defaultValue: 80
  description: 目标端口
```

在输出中，`patcher` 的部分会被 patch 到 workload 的配置中，`spec` 部分定义了需要额外创建的自定义资源。

在下例中，组件会往 workload 上添加一个 `containerPort` 定义，同时在部署时额外创建一个 NodePort Service：

```yaml
type: ComponentOutput
name: NodePortService
patcher:
  spec.template.spec:
    containers:
      - name: '{{ .containerName }}'
        ports:
          - containerPort: '{{ .targetPort }}'
            protocol: '{{ .protocol }}'
            name: port-{{ .targetPort }}
spec:
  - apiVersion: v1
    kind: Service
    metadata:
      name: '{{ .name }}'
    spec:
      type: NodePort
      selector:
        app.kubernetes.io/name: '{{ .appName }}'
      ports:
        - port: '{{ .port }}'
          targetPort: port-{{ .targetPort }}
```

额外提供的系统参数包括：

| 参数 | 注释 | 说明 |
| --- | --- | --- |
| `name` | 组件实例名称 | 这部分字段会用默认的值覆盖；用户如果在 `properties` 里定义同样的字段名，自定义值不生效 |
| `bkmsAppName` | 应用名称 | — |
| `bkmsContainerName` | 容器名称 | — |
| `bkmsEnvName` | 环境名称 | — |
| `bkmsEnvNamespace` | 环境关联的 Kubernetes 命名空间名称 | — |
| `bkmsEnvCluster` | 环境关联的 BCS 集群 ID | — |

### 内置组件

平台内置了下面这些组件，开箱可用：

| 组件 | 作用 |
| --- | --- |
| NodePortService | 以 NodePort 的形式暴露应用服务 |
| VolumeConfigMap | 把一段内容以 ConfigMap 的形式挂载到应用中 |
| VolumeSecret | 把集群中已有的 Secret 挂载到应用中 |
| VolumeHostPath | 把节点本地路径挂载到应用中 |

> **安全提示：** `VolumeSecret` 和 `VolumeHostPath` 会直接影响容器可读取的数据。只挂载应用必需的 Secret 和目录，不要挂载宿主机根目录、`/etc`、容器运行时 Socket 等敏感路径；生产环境使用前应由 SRE 审核，并优先使用只读挂载。

组件的 YAML 与输入模板写法见 [组件输入模板编写指南](ComponentInputSchema.md)。

## 空间组件

操作入口：工作空间左侧「组件配置」。

空间上配置的组件可以由空间下的所有应用共享，通过设置可用环境可以让组件只对指定环境的应用生效。

**注意：** 创建空间组件实例后不会直接生效，还需要在应用上「引用」空间实例。

![空间组件](../assets/39743431.png)

设计上，空间组件类似于一份「模板」，应用通过引用这份「模板」来统一不同环境下的表现。例如，希望生产环境的应用绑定主机的指定路径，而测试环境无需绑定。

创建实例时除了参数，还要设置「组件可用环境」：

- **所有环境**：空间内所有环境都可用
- **可用环境**：只勾选的环境可用

**说明：** 这里的环境列表是空间的标准环境，不含各应用的特性环境。需要让特性环境也用上同一份配置时，把空间实例设为「所有环境」，或在应用上自定义一个实例。

空间实例支持编辑、克隆、删除，但有两个锁定关系：

- 被应用引用后**名称锁定**，要改名先在各应用的组件配置里解除引用
- 被引用中的实例同样要先解除引用才能删除，列表的「已使用的应用」列可以看到是哪些应用在用

## 应用组件

操作入口：应用详情 → 左侧「配置」→「组件配置」。

应用上可以直接配置组件实例，也可以引用空间上定义的组件实例。

区别在于：直接配置的组件实例可以任意配置参数，会对所有环境生效；引用的组件实例无法配置参数（和空间上的配置一致），且只对配置的环境生效。

例如下面这个配置，会在所有环境暴露应用的 `8088` 端口，同时只在 `production` 环境暴露 `8080` 端口：

![应用组件配置](../assets/39743647.png)

### 生效说明

保存组件实例只写配置，需要对相应环境重新部署，组件才会作用到该环境的资源上。删除实例同理，要重新部署才会从集群中移除它带来的改动。
