# Secret

Secret 用于存储密码、Token、证书等敏感数据，使用方式与 ConfigMap 类似。

入口：资源视图 **配置 > Secrets**。

## 列表与详情

列表展示所选视图范围内的 Secret。点击名称可以查看详情，包含类型、数据、标签、注解和 YAML。

## 创建

点击 **创建资源**，支持表单模式和 YAML 模式。常用的 Secret 类型包括：

| 类型 | 用途 |
| --- | --- |
| Opaque | 通用的任意 key / value 数据 |
| kubernetes.io/dockerconfigjson | 镜像仓库拉取凭证 |
| kubernetes.io/tls | TLS 证书与私钥 |

## 更新与删除

- **更新**：修改数据后提交。与 ConfigMap 相同，以环境变量方式引用的 Pod 需要重启后才能生效。
- **删除**：删除前请确认没有工作负载或 Ingress 仍在引用该 Secret。

> 注意：Secret 中的数据仅做 Base64 编码而非加密，请通过权限中心严格控制 Secret 的查看权限。
