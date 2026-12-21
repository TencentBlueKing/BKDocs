# 部署或对接存储服务

<a id="prepare-storageclass" name="prepare-storageclass"></a>

## 准备 StorageClass

```bash
kubectl get storageclass
kubectl get pv
```

优先使用已开通且可动态供应的存储类。`kubectl get storageclass` 中应只有一个带 `(default)` 的条目；没有默认类时，先按所选存储方案配置，已有可用默认类时可跳过本地卷安装。还要检查存储的可用区、容量、访问模式和回收策略。

<a id="bkrepo-rwo"></a>

### 制品库共享单节点读写卷

在首次快装或分步部署第 1 层前，核对制品库的存储方式。多个组件共享同一块 `ReadWriteOnce` 云盘时，所有挂载它的 Pod 必须位于同一节点。卷已处于 `Bound` 仍可能出现 `Multi-Attach` 事件。软亲和性无法保证这些 Pod 一定调度到一起。

以下示例适用于 `bkrepo 4.1.2-beta.4` 的内置文件存储。快装时，提前把下方的调度配置合入已解压的部署目录，凭据由快装脚本准备。分步部署时，在配置和凭据就绪后从 `blueking/` 目录执行以下命令，核对挂载 PVC 的 Deployment 和声明名。

```bash
(
  set -eo pipefail
  BKCE_TEMPLATE_PREFLIGHT=true helmfile -f base-blueking.yaml.gotmpl -l name=bk-repo template --skip-deps |
    yq eval -N -r 'select(.kind == "Deployment") | .metadata.name as $name |
      .spec.template.spec.volumes[]? | select(.persistentVolumeClaim.claimName != null) |
      [$name, .persistentVolumeClaim.claimName] | @tsv' - | sed '/^$/d'
)
```

若同一声明对应多个组件且存储只支持单节点挂载，请先确认一个符合卷可用区和资源要求的业务节点。将下面的示例合入 `environments/default/bkrepo-custom-values.yaml.gotmpl`，把 `WORKER_HOSTNAME` 替换为节点的 `kubernetes.io/hostname` 标签值。每个使用该卷的组件都要设置相同的选择条件。已有其他自定义参数时，请保留原参数。

```yaml
repository: &storageNode
  nodeSelector:
    kubernetes.io/hostname: "WORKER_HOSTNAME"
docker: *storageNode
generic: *storageNode
helm: *storageNode
job: *storageNode
maven: *storageNode
npm: *storageNode
opdata: *storageNode
preview: *storageNode
pypi: *storageNode
replication: *storageNode
```

固定单节点会限制故障迁移。使用跨节点共享存储或外部对象存储的环境按实际存储方案配置。已有实例遇到挂载冲突时，先核对当前挂载节点和使用方，保留原卷，待原 Helm 操作结束后单独同步 `bk-repo`。用 `kubectl -n blueking get pods -l app.kubernetes.io/instance=bk-repo -o wide` 核对挂载同一云盘的 Pod 均已在目标节点就绪，再检查制品上传和读回。

### 使用本地卷

先在各节点核对承载本地卷的文件系统与空闲空间（例如 `df -h /data`），再确认目标目录与默认 values 一致。发布包提供的本地卷是节点绑定卷，Pod 不能依靠该卷跨节点恢复。

若用发布包提供的本地存储，并通过 `bcs-ops` 创建集群，可在每个用来承载本地卷的节点执行：

```bash
cd /root/bcs-ops
export LOCALPV_DIR=/data/bcs/localpv LOCALPV_DST_DIR=/mnt/blueking LOCALPV_COUNT=20
./system/mount_localpv
```

`LOCALPV_DST_DIR` 应与 `localpv.hostDir` 保持一致；目录应位于有足够可用空间的磁盘，且作为独立挂载点被发现。

选择[快速部署](install-bkce.md)时，先查看 `--dry-run` 的存储检查结果。若配套脚本提示必须已有唯一默认类（如 `7.3.0-tenant-alpha.106`），请先按下文手动安装。若预览明确列出安装内置 provisioner，准备好节点挂载点后由快装脚本执行即可。

回到中控机。在安装 provisioner 前，确保[基础后台部署包](custom-values.md#download-backend)已就位，并按[准备凭据](custom-values.md#prepare-credentials)初始化并校验凭据。`00-localpv.yaml.gotmpl` 加载部署环境时会读取 `credentials-values.yaml`，缺少该文件时无法渲染。确认凭据校验通过后，再安装 provisioner：

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f 00-localpv.yaml.gotmpl sync
kubectl get storageclass,pv
```

安装包提供的本地卷 provisioner 版本为 `2.4.0`，会把 `local-storage` 标记为默认类，默认回收策略为 `Delete`。部署前确认不会与已有默认类冲突；如需保留卷数据，请先评估并配置 `localpv.reclaimPolicy`。本地卷绑定到节点，节点故障或重建不会自动迁移数据，不应将它当成生产高可用存储。已有合适的存储类时，无需为基础套餐再部署本地静态卷。

## 部署预置存储服务

完成[凭据准备](custom-values.md#prepare-credentials)后执行：

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f base-storage.yaml.gotmpl sync
helm -n blueking list
kubectl -n blueking get pods,pvc,svc
```

默认部署配置使用 MySQL 8、MongoDB 7、Redis（含 Redis Cluster）、RabbitMQ、Elasticsearch、ZooKeeper、etcd 等。使用新版存储服务时以发行版的 Chart 和版本清单为准。按需核对或接续某一内置 release 时，可从工作目录使用 `helmfile -f base-storage.yaml.gotmpl -l name=bk-mysql8 sync`，将 `bk-mysql8` 换成实际启用的 release 名。以下为常用对应关系：

| 组件 | Release 名 | 软件版本参考 |
| --- | --- | --- |
| MySQL 8 | `bk-mysql8` | 8.4.11 |
| MongoDB 7 | `bk-mongodb7` | 7.0 系列，以发行包的 Chart 和镜像配置为准 |
| Redis 单实例、Redis Cluster | `bk-redis`、`bk-redis-cluster` | 6.2.24 |
| RabbitMQ | `bk-rabbitmq` | 3.10.8 |
| Elasticsearch | `bk-elastic` | 7.17.29 |
| ZooKeeper | `bk-zookeeper` | 3.8.8 |
| etcd | `bk-etcd` | 3.5.36 |

配置平台、作业平台、管控平台、制品库和节点管理 3.0 默认使用 MongoDB 7。启用 [BK-KMS](kms.md) 时，还需要为 BK-KMS 准备 MongoDB 账号。外部实例的接入条件见[对接外部服务](#external-storage)。

<a id="module-db-users" name="module-db-users"></a>

### 什么时候创建业务库和账号

1. `prepare_credentials.sh --init` 在中控机准备各模块的账号和密码。此时数据库可以尚未启动。
2. 部署存储后，先检查数据库服务、卷和管理连接。业务库或业务账号此时可能还不存在。
3. 部署业务组件时，对应 release 的 `presync` 钩子在 Helm 安装或更新前调用 `scripts/sync_db_users.sh`。MySQL 按模块创建缺失的数据库、账号并授权。MongoDB 在目标业务库创建账号或补授该库的 `readWrite` 角色。随后才执行组件的迁移和初始化。

可先预览认证服务、API 网关和制品库的计划。这里的模块名与 Helm release 名不同。

```bash
cd "$INSTALL_DIR/blueking"
bash scripts/sync_db_users.sh --mysql --module bkauth,bkapigateway --dry-run
bash scripts/sync_db_users.sh --mongodb --module bkrepo --dry-run
```

核对连接目标、账号和授权库名。`--dry-run` 不连接数据库，也不验证密码。正常安装无需手工执行全量同步。若账号已存在，默认同步只补授权，不修改密码。遇到认证失败时，先核对目标库、账号和原凭据，不要用 `--update-password` 试错。

### 逐项验证存储服务

```bash
kubectl -n blueking get statefulsets,pods,pvc,svc
kubectl -n blueking get endpointslices
```

对每个已启用的组件，确认有 Ready 副本、必需的卷已绑定、Service 有可用端点。仅看到 release 为 `deployed` 不算验证完成：

| 组件 | 连接验证 |
| --- | --- |
| MySQL | 用受控客户端交互输入密码，验证 `SELECT 1`。业务组件同步后，再用对应模块的账号连接目标库，检查迁移结果。 |
| MongoDB | 用 `mongosh` 运行 `db.runCommand({ping: 1})`；若启用副本集，检查是否有主节点和健康成员。 |
| Redis | 执行 `PING` 检查单实例；Cluster 另查 `CLUSTER INFO` 中的 `cluster_state:ok`，确认客户端能访问集群返回的节点地址。 |
| RabbitMQ、ZooKeeper、etcd | 检查队列节点及集群成员健康；应用使用的 vhost、ACL 或 TLS 配置，应从实际客户端网络验证。 |
| Elasticsearch | 按[日志平台](install-co-suite.md)的方式检查集群健康和索引策略。 |

有本地卷时，`kubectl get pv` 可看到 `local-storage` 对应的卷，未使用的卷通常为 `Available`。若 PVC 为 `Pending`，先检查调度事件及 StorageClass；`WaitForFirstConsumer` 的卷可能要等到引用该卷的 Pod 可调度后才绑定。不要为解决个别 PVC 重复安装 provisioner。

<a id="external-storage" name="external-storage"></a>

## 可选：对接外部服务

逐项对照 `environments/default/values.yaml` 与 `base-storage.yaml.gotmpl`：先配置外部地址、端口、库名、账号及受信任的连接方式，再关闭对应内置 release（例如外部 MySQL 8 对应 `bitnamiMysql8.enabled`）。这些操作必须在部署基础套餐后台之前完成，不能只禁用内置 release 却继续使用其默认访问地址。

**中控机和业务 Pod 都需要访问数据库。** 关闭同类数据库的两个内置版本后，[建库和授权脚本](#module-db-users)自动改用中控机客户端直连。请在准备凭据前核对以下条件。

| 外部服务 | 置为 `false` 的开关 | 连接与权限要求 |
| --- | --- | --- |
| MySQL | `bitnamiMysql8.enabled`、`bitnamiMysql.enabled` | 安装 `mysql` 客户端。配置 `mysql.host`、`mysql.port` 和 `mysql.rootPassword`。脚本以 `root` 连接，执行建库、创建用户、按库授权和刷新权限。 |
| MongoDB | `bitnamiMongodb7.enabled`、`bitnamiMongodb.enabled` | 安装 `mongosh` 或 `mongo`。配置 `mongodb7.host_port`、`mongodb7.rsName`、`mongodb7.rootUsername` 和 `mongodb7.rootPassword`。脚本在 `admin` 库认证，在业务库管理账号及角色。 |

在受限文件中配置已有凭据，按[准备凭据](custom-values.md#prepare-credentials)检查。即使 DBA 已预建账号，部署时仍会执行钩子。若托管实例限制管理账号、授权范围或连接来源，先和 DBA 核对脚本能否执行，避免业务安装中途失败。同步完成后从 Pod 网络验证实际业务账号，特别注意 MongoDB 的认证库（`authSource`）和 Redis Cluster 返回的节点地址及 TLS 配置。

部署时核对禁用的内置 release 不再被选中，相关工作负载使用实际外部地址；其余内置服务仍按原计划部署。

下一步：[部署基础套餐后台](manual-install-bkce.md)。
