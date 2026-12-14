# API 密钥管理与使用

## 使用场景

API 密钥是调用 BCS API 的身份凭证，与个人账户绑定，使用蓝鲸权限中心做权限控制。主要有以下使用场景：

- 作为 kubectl 使用的 kubeconfig 文件中的 token
- K8S 原生 API 调用
- BCS API 调用

> 为了您的应用安全，请妥善保存 API 密钥，请勿通过任何方式上传或者分享您的 API 密钥信息。

## 创建 API 密钥

1. 点击页面右上角的用户名，选择 **个人密钥** 进入 API 密钥管理页面。
2. 点击 **新建 API 密钥**。
3. 选择 **申请期限**：长期使用选择“永久”，临时使用选择需要的时间期限，到期后密钥无法使用。
4. 创建成功后，在列表中可以查看和复制密钥。

密钥到期后状态显示为 **已过期**，可以点击 **续期** 延长有效期；不再使用的密钥可以删除。删除操作无法撤回，所有使用该 API 密钥的 API 接口与 kubeconfig 将无法使用。

## 申请权限

API 密钥本身不带任何权限，它的权限与密钥所属用户在蓝鲸权限中心拥有的权限一致。

1. 在 API 密钥页面点击 **权限中心** 链接。
2. 点击 **申请权限**，选择 **申请自定义权限**，系统选择“容器管理平台”。
3. 选择需要的操作权限：
    - 只需要查看集群内资源（只读）：推荐选择“集群资源查看”相关权限；
    - 需要操作集群内资源（读写）：推荐选择“集群资源管理”相关权限；
    - 需要更细粒度的权限：展开各分类按需选择。
4. 选择 **关联资源实例**：可以逐个编辑每个操作关联的集群或命名空间；实例较多时可以开启“批量编辑”，申请整个项目的权限。
5. 提交申请并等待审批通过。

## 通过 kubeconfig 使用

1.31 版本可以直接在集群详情中复制已填好 token 的 kubeconfig，参考 [复制集群 kubeconfig](../ClusterManager/ClusterOps.md#复制集群-kubeconfig)。也可以按以下步骤手工配置：

1. 准备 kubectl：如果服务器上没有 kubectl，可以从 [Kubernetes 官网](https://kubernetes.io/docs/tasks/tools/) 下载对应环境的二进制文件到 `/usr/bin/`，并添加可执行权限：`chmod +x /usr/bin/kubectl`。
2. 创建 kubeconfig 文件：把 API 密钥页面 **使用说明** 中给出的示例内容保存到文件，例如 `/root/.kube/demo_config`，并把其中的集群 ID 与 API 密钥替换为实际值。独立集群 / 托管集群 / vCluster 与共享集群的示例内容不同，请按集群类型选择。
3. 使用 kubectl 访问集群：

    ```bash
    kubectl --kubeconfig=/root/.kube/demo_config get node
    ```

kubeconfig 的更多说明请参考 [使用 kubeconfig 文件组织集群访问](https://kubernetes.io/zh-cn/docs/concepts/configuration/organize-cluster-access-kubeconfig/)。

## 通过 K8S 原生 API 使用

在无法使用 kubectl 的应用中，可以使用 API 密钥调用 Kubernetes API 完成对集群的管控。以下示例中，`${bcs_api_gateway}` 为 BCS API 网关地址，`${cluster_id}` 为集群 ID（例如 `BCS-K8S-40001`），`${token}` 为 API 密钥。

- 获取集群版本

    ```bash
    # kubectl version
    curl -X GET -H "Authorization: Bearer ${token}" -H "accept: application/json" "https://${bcs_api_gateway}/clusters/${cluster_id}/version"
    ```

- 获取命名空间列表

    ```bash
    # kubectl get ns
    curl -X GET -H "Authorization: Bearer ${token}" -H "accept: application/json" "https://${bcs_api_gateway}/clusters/${cluster_id}/api/v1/namespaces"
    ```

- 获取节点指标

    ```bash
    # kubectl top node
    curl -X GET -H "Authorization: Bearer ${token}" -H "accept: application/json" "https://${bcs_api_gateway}/clusters/${cluster_id}/apis/metrics.k8s.io/v1beta1/nodes"
    ```

更多 Kubernetes API 请参考 [Kubernetes API 文档](https://kubernetes.io/docs/reference/kubernetes-api/)。

## FAQ

1. 如何申请平台（非个人）使用的 API 密钥？

    目前 API 密钥与个人账户绑定，权限通过蓝鲸权限中心的个人实名权限控制。如果平台或系统需要使用 API 密钥，请先使用个人实名账户申请。

2. API 调用返回无权限怎么办？

    请确认密钥未过期，并在权限中心确认密钥所属用户已拥有对应集群、命名空间的资源权限。
