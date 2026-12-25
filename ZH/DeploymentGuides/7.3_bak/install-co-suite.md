# 部署监控日志套餐

监控日志套餐包含运维基础计算平台（BKBase）、监控平台和日志平台，按 **BKBase → 监控平台 → 日志平台** 的顺序部署。

## 特性

监控日志套餐的版本组合、存储和默认行为见 [7.3 特性](features.md)；其中 7.2 与 7.3 的监控和日志数据链路差异见[监控与日志数据链路](features.md#monitoring-datalink)。

部署前，先完成[基础套餐](install-bkce.md)，确认 [GSE Agent](config-nodeman.md) 已在采集节点正常运行，并部署[容器管理平台](install-bcs.md)、纳管当前集群。生成 BKBase 配置时需要读取 BCS 网关凭据。

<a id="deploy-bkbase"></a>

## 部署运维基础计算平台（BKBase）

### 目录结构

BKBase 使用独立的 `$INSTALL_DIR/bkbase-helmfile` 工作目录；生成配置、域名解析和监控存储模板在 `$INSTALL_DIR/blueking` 中，执行命令前先确认所在目录：

```text
$INSTALL_DIR/
├── blueking/                                  # 基础套餐工作目录
│   ├── monitor-storage.yaml.gotmpl            # Kafka、Consul、InfluxDB 的 release 定义
│   └── scripts/
│       ├── generate_bkbasev4_custom_yaml.sh   # 生成 BKBase 自定义 values
│       └── control_coredns.sh                 # 注册 bkbase、bkbase-api、queryengine 域名
└── bkbase-helmfile/                           # BKBase 独立 Helmfile 工作目录
    ├── 00-mysql.yaml                          # 存储组件，均部署到 bkbase 命名空间
    ├── 00-vm.yaml
    ├── 00-hdfs.yaml
    ├── 00-doris.yaml
    ├── 01-migration-apigw.yaml.gotmpl         # 01–21：BKBase 各组件
    ├── ...
    ├── 21-hive.yaml.gotmpl
    ├── helmfile.yaml                          # BKBase 部署入口，串联 01–21
    ├── env.yaml、defaults.yaml                # values 加载顺序与 Helm 默认参数
    ├── charts/                                # 包内 chart：MySQL、HDFS、Doris
    ├── scripts/generate_keys.sh               # 生成 BKBase 加密凭据
    └── environments/
        ├── default/                           # 默认 values、version.yaml、keys.yaml
        └── custom/                            # 本环境生成的配置和凭据
```

`bkbase-helmfile/environments/custom/` 中需要生成的是 `values.yaml` 和 `keys.yaml`；按需覆盖 VictoriaMetrics 时另建 `vm-values.yaml.gotmpl`。不要修改 `environments/default/` 下的发布包文件。

### 使用的存储

BKBase 部署 MySQL、VictoriaMetrics、HDFS、Doris，并复用基础套餐的 Redis、ZooKeeper 和 Elasticsearch；Kafka 由监控存储模板部署，BKBase 和监控平台共用。7.3 的监控存储模板包含 Kafka `3.9.2`、Consul `1.22.0` 和 InfluxDB `1.8.6` 的 release 定义，下文只部署实际用到的组件。

| 组件 | 工作目录与部署入口 | 命名空间 / release | 用途 | 存储类 |
| --- | --- | --- | --- | --- |
| MySQL | `bkbase-helmfile`，`00-mysql.yaml` | `bkbase` / `bkbase-mysql` | BKBase 配置库，默认 50Gi | 集群默认 |
| VictoriaMetrics | `bkbase-helmfile`，`00-vm.yaml` | `bkbase` / `bkbase-vm` | 监控指标时序存储（vminsert / vmselect / vmstorage） | `vm.storageClass` |
| HDFS | `bkbase-helmfile`，`00-hdfs.yaml` | `bkbase` / `bkbase-hdfs` | 离线数据与 Flink 检查点 | `hdfs.storageClass` |
| Doris | `bkbase-helmfile`，`00-doris.yaml` | `bkbase` / `bkbase-doris` | 查询加速与结果存储 | `doris.storageClass` |
| Kafka | `blueking`，`monitor-storage.yaml.gotmpl -l name=bk-kafka` | `blueking` / `bk-kafka` | 数据接入、监控与日志数据流 | 集群默认 |
| Consul | `blueking`，`monitor-storage.yaml.gotmpl -l name=bk-consul` | `blueking` / `bk-consul` | 监控平台配置存储，在部署监控平台时安装 | 集群默认 |

以下组件随基础套餐部署，BKBase 只连接、不重复安装：

| 组件 | release | BKBase 中的配置项 |
| --- | --- | --- |
| Redis | `bk-redis` | `ddRedis`、`redis`、`cmdbRedis`、`jdbcPullerRedis`、`httpPullerRedis` |
| ZooKeeper | `bk-zookeeper` | `hdfs.zkHost`、`hdfs.zkPort`、`beaconZkHost` |
| Elasticsearch | `bk-elastic` | `bklogDefaultEs` |

`vm.storageClass`、`doris.storageClass`、`hdfs.storageClass` 留空时使用集群默认 StorageClass；集群没有默认类或需要指定其他类时，在生成 `bkbase-helmfile/environments/custom/values.yaml` 后按[设置存储类](#configure-storage-class)覆盖。存储类只在 PVC 创建时生效，已经创建的 PVC 不会随配置自动变更。

### 配置 BKBase

#### 生成自定义配置

在中控机生成 BKBase 自定义 values。脚本会读取基础套餐的内网地址、镜像仓库、Redis 和服务虚拟用户配置；产物含凭据，应限制访问。若文件已存在，先保留已有配置并审阅差异，不要直接覆盖。

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
test -n "$BK_ADMIN_VIRTUAL_USER_BK_USERNAME"
(
  umask 077
  install -d -m 700 ../bkbase-helmfile/environments/custom
  test ! -e ../bkbase-helmfile/environments/custom/values.yaml && \
    ./scripts/generate_bkbasev4_custom_yaml.sh -f ../bkbase-helmfile/environments/custom/values.yaml
)
```

<a id="configure-storage-class"></a>

#### 设置存储类

`vm.storageClass`、`doris.storageClass`、`hdfs.storageClass` 留空时使用集群默认 StorageClass。集群没有默认类或需要指定其他类时，在上一步生成的 `bkbase-helmfile/environments/custom/values.yaml` 中覆盖（将 `local-storage` 换成实际 StorageClass 名称）：

```bash
cd "$INSTALL_DIR/bkbase-helmfile"
yq -i '.vm.storageClass = "local-storage" |
       .doris.storageClass = "local-storage" |
       .hdfs.storageClass = "local-storage"' environments/custom/values.yaml
```

存储类只在 PVC 创建时生效，已经创建的 PVC 不会随配置自动变更。

#### 核对配置

生成文件包含凭据，不要打印全文或提交。按类别核对以下内容，其余保持生成值：

| 类别 | 配置项 | 核对内容 |
| --- | --- | --- |
| 数据库 | `configDb.host`、`configDb.port`、`configDb.user`、`configDb.password` | MySQL 连接，与同文件 `mysql` 段一致；`mysql` 段取自 `bkbase-helmfile/environments/default/values.yaml`，`00-mysql.yaml` 也按该段部署 |
| 数据库 | `ddRedis.host`、`ddRedis.port`、`ddRedis.password`，以及 `redis`、`cmdbRedis`、`jdbcPullerRedis`、`httpPullerRedis` | 基础套餐的 Redis 地址、端口和密码 |
| 数据库 | `hdfs.hostName1`、`hdfs.hostName2`、`hdfs.zkHost`、`hdfs.zkPort` | `bkbase` 命名空间的 HDFS NameNode，以及 `blueking` 命名空间的 ZooKeeper |
| 数据库 | `kafka.host`、`kafka.port` | `blueking` 命名空间的 Kafka 服务，默认 `bk-kafka`、`9092` |
| 数据库 | `bklogDefaultEs.host`、`bklogDefaultEs.port`、`bklogDefaultEs.user`、`bklogDefaultEs.password` | 基础套餐内置 Elasticsearch，供日志平台使用 |
| 域名 | `bkDomain`、`bkDomainScheme` | 基础套餐的主域名和访问协议 |
| 域名 | `bkbaseApiDomain`、`v3BkbaseApiDomain` | 应为 `bkbase.<主域名>`、`bkbase-api.<主域名>` |
| 域名 | `paasUrl`、`queryengine_web_fqdn` | 应为 `bkapi.<主域名>`、`queryengine.<主域名>/v4` |
| 镜像地址 | `registry` | 顶层镜像仓库，取自基础套餐的 `imageRegistry` |
| 镜像地址 | `resManage.flinkOperatorImage.registry`、`resManage.flinkHadoopImage`、`dataflow.stream.flinkImage`、`dataflow.stream.flinkCodeImage`、`dataflow.stream.hadoopClientImage`、`dataflow.batchSqlTaskClientImage`、`cdc.image` | 这些字段写死完整镜像地址，脚本只替换仓库域名；逐项确认前缀是实际镜像仓库，路径和 tag 未变 |

生成脚本还会从 BCS 读取网关凭据并写入 `resManage`；确认 `resManage.computeBcsToken` 等凭据不为空，为空时先检查 BCS 网关凭据。

#### 准备凭据（生成加密配置）

BKBase 独立 Helmfile 使用 `environments/custom/keys.yaml`。应用密钥和网关公钥直接复用基础套餐生成的材料；BKBase 自身的加密材料使用该部署包的 `generate_keys.sh`。本步骤只用于全新环境；不打印密钥、不覆盖现有文件。

```bash
cd "$INSTALL_DIR/bkbase-helmfile"
(
  set -e
  umask 077
  set -o pipefail
  BKBASE_APP_TOKEN=$(yq -er '.appSecret.bk_bkdata' ../blueking/environments/default/app_secret.yaml)
  BKBASE_GW_PUB_KEY=$(yq -er '.builtinGateway."bk-base".publicKeyBase64' ../blueking/environments/default/bkapigateway_builtin_keypair.yaml)
  export BKBASE_APP_TOKEN BKBASE_GW_PUB_KEY
  BKBASE_KEYS=$(./scripts/generate_keys.sh -o yaml | \
    yq '.appCode = "bk_bkdata" | .appToken = strenv(BKBASE_APP_TOKEN) |
        .jwtPubKeyB64 = strenv(BKBASE_GW_PUB_KEY)' -)
  set -o noclobber
  printf '%s\n' "$BKBASE_KEYS" > environments/custom/keys.yaml
)
```

### 部署存储组件

先创建 `bkbase` 命名空间并确认集群默认 StorageClass：

```bash
kubectl get namespace bkbase || kubectl create namespace bkbase
kubectl get storageclass
```

#### MySQL

```bash
cd "$INSTALL_DIR/bkbase-helmfile"
helmfile -f 00-mysql.yaml sync
```

#### Kafka

Kafka 的 Helmfile 模板在 `blueking/` 下，不在 `bkbase-helmfile/`。

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f monitor-storage.yaml.gotmpl -l name=bk-kafka sync
```

#### VictoriaMetrics

VictoriaMetrics 是 7.3 监控指标链路的时序数据库。监控指标经 BKBase v4 接入后写入 VictoriaMetrics；该链路只处理指标，事件和日志不写入 VictoriaMetrics，日志检索仍依赖 Elasticsearch。

`00-vm.yaml` 部署的 `bkbase-vm` 包含三个角色：

- `vminsert`：指标写入入口，接收 BKBase v4 指标链路写入的数据。
- `vmselect`：指标查询入口，提供查询 API。
- `vmstorage`：持久化存储时序数据，数据卷由 `vm.storageClass` 指定。它的内存、CPU 和磁盘容量直接影响指标写入、查询性能和保留时长。

参考[资源及环境要求](prepare.md#bkbase-storage-sizing)规划 VictoriaMetrics。`00-vm.yaml` 默认使用 `environments/default/vm-values.yaml.gotmpl`；如果要按环境覆盖，请在 `bkbase-helmfile/environments/custom/vm-values.yaml.gotmpl` 合并对应的组件键，不要写到 BKBase 的通用 `environments/custom/values.yaml`。后者的 `vm.storageClass` 用于存储类，不会自动传递容器资源字段。

例如，单独覆盖 `vmstorage` 内存而保留默认 CPU、PVC 和副本数：

```yaml
vmstorage:
  resources:
    requests:
      memory: 2Gi
    limits:
      memory: 6Gi
```

部署前可在 `bkbase-helmfile/` 运行以下只渲染命令，无需同步到集群。输出应包含 StatefulSet `bkbase-vm-vmstorage` 的主容器的 `requests.memory: 2Gi` 和 `limits.memory: 6Gi`；不要把 PVC 的 `requests.storage` 当成容器内存：

```bash
cd "$INSTALL_DIR/bkbase-helmfile"
helmfile -f 00-vm.yaml -l name=bkbase-vm template
```

确认后部署：

```bash
cd "$INSTALL_DIR/bkbase-helmfile"
helmfile -f 00-vm.yaml sync
```

#### HDFS

- 命名空间必须是 `bkbase`；NameNode 地址写在默认配置中：`bkbase-hdfs-namenode-0.hdfs-nm-headless.bkbase.svc.cluster.local`、`bkbase-hdfs-namenode-1.hdfs-nm-headless.bkbase.svc.cluster.local`。
- 依赖 `blueking` 命名空间的 `bk-zookeeper.blueking.svc.cluster.local:2181`。
- 默认拓扑为 NN ×2、DN ×3、JN ×3，`dfs.replication` 为 3，首次部署约需 10–20 分钟。

```bash
cd "$INSTALL_DIR/bkbase-helmfile"
helmfile -f 00-hdfs.yaml sync
```

#### Doris

部署 Doris 前，在所有可能承载 BE 的节点按配套版本要求配置并持久化 `vm.max_map_count`（例如 `vm.max_map_count = 2000000`）。以下参考命令从中控机遍历集群全部节点，写入 `/etc/sysctl.d/99-doris.conf` 并通过 `sysctl --system` 生效，再逐节点读取核对；无法从中控机直接 SSH 节点时，在对应节点上执行同样的持久化与生效操作：

```bash
for node in $(kubectl get nodes -o=yaml | yq -r '.items[].status.addresses[] | select(.type=="InternalIP") | .address' | sort -u); do
  echo "Setting vm.max_map_count on $node..."
  ssh "$node" "printf 'vm.max_map_count = 2000000\n' > /etc/sysctl.d/99-doris.conf &&
    sysctl --system >/dev/null &&
    sysctl -n vm.max_map_count"
done
```

如果 BE 仍提示此值过低，查看 `sysctl` 初始化容器的输出及节点实值；初始化容器为 `Completed` 并不保证内核参数写入成功。

```bash
cd "$INSTALL_DIR/bkbase-helmfile"
helmfile -f 00-doris.yaml sync
```

<a id="configure-bkbase-dns"></a>

### 配置集群内 DNS

先在 CoreDNS 中将 BKBase 的 Web、API 和查询引擎域名指向入口 Service 的 ClusterIP，供集群内服务访问。在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
BK_DOMAIN=$(yq -r '.domain.bkDomain' environments/default/custom.yaml)
INGRESS_SVC_IP=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')
./scripts/control_coredns.sh update "$INGRESS_SVC_IP" "bkbase.$BK_DOMAIN" "bkbase-api.$BK_DOMAIN" "queryengine.$BK_DOMAIN"
./scripts/control_coredns.sh list
```

### 部署 BKBase

在中控机执行：

```bash
cd "$INSTALL_DIR/bkbase-helmfile"
helmfile -f helmfile.yaml sync
kubectl -n bkbase get pods,pvc,jobs
```

### 添加桌面图标

确认 BKBase 组件和初始化任务就绪，且权限中心已注册 `bkbase`。先授予系统管理员，再将「运维基础计算平台」设为蓝鲸默认桌面应用并为平台管理员添加图标：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bkbase
./scripts/set_desktop_default_app.sh -a 'bk_bkdata'
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_bkdata'
```

### 访问 BKBase

按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)将 `bkbase.<主域名>` 解析到浏览器可达的蓝鲸入口地址，从蓝鲸桌面打开「运维基础计算平台」（应用 ID `bk_bkdata`）。API 域名 `bkbase-api.<主域名>` 和查询引擎下载域名 `queryengine.<主域名>` 已在[配置集群内 DNS](#configure-bkbase-dns)中注册。

首次打开时若页面报错或数据为空，先检查 `kubectl -n bkbase get pods,jobs` 中各组件与初始化任务是否正常，再刷新页面。能正常打开页面且无明显报错，即表示 BKBase 部署完成。

### 可选：访问 VictoriaMetrics

VictoriaMetrics 默认只在集群内提供 `bkbase-vm-vmselect.bkbase.svc.cluster.local:8481`（查询）和 `bkbase-vm-vminsert.bkbase.svc.cluster.local:8480`（写入），监控平台和 BKBase 无需对外暴露即可使用。需要在集群外查询或写入指标时，可按需为 `vmselect`、`vminsert` 创建 Ingress。VictoriaMetrics 默认不提供用户鉴权，暴露前应限制访问来源或增加鉴权，不要直接对公网开放。

在 `bkbase-helmfile/environments/custom/vm-values.yaml.gotmpl` 中为 `vmselect`、`vminsert` 开启 Ingress（按需只暴露其中一个服务；`BK_DOMAIN` 读取基础套餐主域名，`ingressClassName` 与实际入口控制器一致），应用配置并检查 Ingress：

```bash
cd "$INSTALL_DIR/bkbase-helmfile"
BK_DOMAIN=$(yq -r '.domain.bkDomain' "$INSTALL_DIR/blueking/environments/default/custom.yaml")
touch environments/custom/vm-values.yaml.gotmpl
BK_DOMAIN="$BK_DOMAIN" yq -i '
  .vmselect.ingress.enabled = true |
  .vmselect.ingress.ingressClassName = "nginx" |
  .vmselect.ingress.hosts = [ {"name": "vmselect." + strenv(BK_DOMAIN), "path": "/", "port": "http"} ] |
  .vminsert.ingress.enabled = true |
  .vminsert.ingress.ingressClassName = "nginx" |
  .vminsert.ingress.hosts = [ {"name": "vminsert." + strenv(BK_DOMAIN), "path": "/", "port": "http"} ]
' environments/custom/vm-values.yaml.gotmpl
helmfile -f 00-vm.yaml -l name=bkbase-vm sync
kubectl -n bkbase get ingress
```

按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)将 `vmselect.<主域名>`、`vminsert.<主域名>` 解析到浏览器可达的蓝鲸入口地址；如集群内其他服务也需要通过域名访问，可按[配置集群内 DNS](#configure-bkbase-dns)的方式将域名指向入口 Service 的 ClusterIP。使用 HTTPS 时，需在 Ingress 中配置实际证书对应的 `tls` Secret。

访问示例（以下路径以默认租户 `0` 为例，实际路径以 VictoriaMetrics 配置为准）：

```bash
BK_DOMAIN=$(yq -r '.domain.bkDomain' "$INSTALL_DIR/blueking/environments/default/custom.yaml")
BK_SCHEME=$(yq -r '.bkDomainScheme // "http"' "$INSTALL_DIR/blueking/environments/default/custom.yaml")
# 查询
curl -fsS "$BK_SCHEME://vmselect.$BK_DOMAIN/select/0/prometheus/api/v1/query?query=up"
# 写入
curl -fsS -X POST "$BK_SCHEME://vminsert.$BK_DOMAIN/insert/0/prometheus/api/v1/import/prometheus" \
  -d 'vm_access_test{source="manual"} 1'
```

浏览器可打开 `$BK_SCHEME://vmselect.$BK_DOMAIN/select/0/vmui/` 使用 VictoriaMetrics 自带的查询界面。也可以只暴露 `vmselect`，不开放外部写入。

<a id="deploy-monitor"></a>

## 部署监控平台

监控平台部署依赖已完成的 BKBase、Kafka、Consul 等基础组件，以及节点管理 3.0 与 GSE Agent。部署前还要确认 `bk-nodeman` 后端已就绪，并已按[节点管理指南单独上传 `bkmonitorbeat`](config-nodeman.md#upload-nodeman-bkmonitorbeat)；节点管理 3.0 的组件包上传不能替代这一步。前置部署 BKBase 时已要求部署容器管理平台（BCS）；如需启用容器监控或容器日志，还需先在 BCS 纳管当前集群并完成对接（见下文「推荐：对接容器管理平台」）。早期的“故障自愈”已整合到监控平台，桌面图标一并添加。

> **CoreDNS 提示**：`bkmonitor.<主域名>` 默认已在基础套餐阶段[配置集群内 DNS](custom-values.md#cluster-dns)时注册。如果基础阶段精简过域名列表、尚未包含该域名，请在部署前先执行 `./scripts/control_coredns.sh update "$INGRESS_SVC_IP" "bkmonitor.$BK_DOMAIN"` 补齐。

### 启动监控存储服务

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
helmfile -f monitor-storage.yaml.gotmpl -l name=bk-consul sync
```

### 推荐：对接容器管理平台

容器监控和容器日志依赖容器管理平台。先完成[部署容器管理平台](install-bcs.md)并纳管当前集群。需要容器监控或容器日志时，在 `blueking/` 下执行：

```bash
cd "$INSTALL_DIR/blueking"
(umask 077; ./scripts/config_monitor_bcs_token.sh)
```

脚本从 BCS 读取网关凭据，只在对应文件不存在时生成配置，不会修改已有文件。若已创建自定义 values，请在受控终端将同一凭据合并到 `bkmonitor-custom-values.yaml.gotmpl` 的 `monitor.config.bcsApiGatewayToken` 和 `bklog-search-custom-values.yaml.gotmpl` 的 `configs.bcsApiGatewayToken`，并限制文件访问权限。

### 部署前配置

#### 注册并配置 GSE 消息槽

监控平台依赖 `bkmonitorbeat` 对应的 GSE 消息槽。仅在确认监控平台尚未注册消息槽时，才在中控机执行以下命令。返回结果包含槽位 token，请在同一个受控终端完成后续配置，不要复制完整响应到共享日志。如果已注册、注册结果不确定，或退出终端后丢失了变量，请先[找回已有监控消息槽](#recover-monitor-gse-slot)，不要直接重跑注册命令。

```bash
cd "$INSTALL_DIR/blueking"
BKMONITOR_SLOT=$(kubectl -n blueking exec deploy/bk-apigateway-dashboard -c bk-apigateway-dashboard -- \
  curl -fsS http://bk-gse-cluster:28808/api/v2/cluster/service/register/slot \
  -H 'Content-Type: application/json' \
  -d '{"bk_plugin_name":"bkmonitorbeat","http_callback":"http://bk-monitor-api/api/v4/bk_gse_slot/","remark":"bkmonitorbeat http callback slot"}')
```

确认注册成功后，在同一个终端将槽位 ID 和 token 写入自定义配置。配置成功后，槽位 ID 和 token 已保存在 `environments/default/bkmonitor-custom-values.yaml.gotmpl`，后续不依赖这些临时变量：

```bash
(
  set -e
  BKMONITOR_SLOT_ID=$(jq -er 'select(.code == 0) | .data.slot_id | select(type == "number")' <<< "$BKMONITOR_SLOT")
  BKMONITOR_SLOT_TOKEN=$(jq -er 'select(.code == 0) | .data.token | select(type == "string" and length > 0)' <<< "$BKMONITOR_SLOT")
  export BKMONITOR_SLOT_ID BKMONITOR_SLOT_TOKEN
  umask 077
  touch environments/default/bkmonitor-custom-values.yaml.gotmpl
  chmod 600 environments/default/bkmonitor-custom-values.yaml.gotmpl
  yq -i '.monitor.config.gseSlotId = strenv(BKMONITOR_SLOT_ID) |
    .monitor.config.gseSlotToken = strenv(BKMONITOR_SLOT_TOKEN)' environments/default/bkmonitor-custom-values.yaml.gotmpl
)
unset BKMONITOR_SLOT
```

确认文件权限为 `0600`。`monitor.config.gseSlotId` 在监控 Chart 中需按**字符串**写入（使用 `strenv`，与节点管理 3.0 中数字类型的 `pluginSlotID` 不同，请勿改为 `env`）。不要把节点管理的 `bk-nodemgr-relay` 槽位填给监控平台，也不要将 token 输出到日志或写入命令行历史。节点管理 3.0 自身的消息槽需在部署节点管理时按[节点管理配置](config-nodeman.md)另行注册。

<a id="recover-monitor-gse-slot"></a>

##### 找回已有监控消息槽

1. **先检查已有配置。** 如果 `environments/default/bkmonitor-custom-values.yaml.gotmpl` 已保存非空的 `monitor.config.gseSlotId` 和 `monitor.config.gseSlotToken`，沿用这组值即可，不需要恢复 Shell 变量。可只检查槽位 ID 和 token 是否已填写，不在共享终端打印 token：

   ```bash
   cd "$INSTALL_DIR/blueking"
   yq '.monitor.config.gseSlotId' environments/default/bkmonitor-custom-values.yaml.gotmpl
   test -n "$(yq -r '.monitor.config.gseSlotToken // ""' environments/default/bkmonitor-custom-values.yaml.gotmpl)" && echo "token 已配置"
   ```

2. **未保存配置时，从 GSE 使用的 ZooKeeper 查找。** 以下是内置 ZooKeeper 的客户端入口；使用外部 ZooKeeper 时，连接 GSE 实际配置的实例。`/gse` 受 ACL 保护，请由有读取权限的管理员使用获授权的 GSE ZooKeeper 凭据登录；ZooKeeper 认证凭据不是消息槽 token。

   ```bash
   kubectl -n blueking exec -it bk-zookeeper-0 -- zkCli.sh
   ```

3. 在已认证的 ZooKeeper 客户端执行 `ls /gse/v2/resource/slot`，列出槽位 ID。如果已知原 ID，可直接查询该记录。将以下命令中的 `<槽位 ID>` 换成实际数字：

   ```text
   get /gse/v2/resource/slot/<槽位 ID>
   ```

   根据插件名 `bkmonitorbeat` 和该环境的回调地址确认是监控平台的槽位；默认回调为 `http://bk-monitor-api/api/v4/bk_gse_slot/`。使用该条记录对应的数字 ID 与同一条记录里的 token，不要从不同记录拼接。如果有多条匹配或无权读取，先请管理员核对，不要选最新 ID 或重新注册。

4. 在受控终端将找回的 ID 和 token 写回 `monitor.config.gseSlotId` 和 `monitor.config.gseSlotToken`，保留文件中的其他配置，并将文件权限设为 `0600`。以下命令使用交互输入，避免将 token 写入命令行历史；只在受控终端查看或录入 token，不要将记录原文或 token 写到共享日志或 Git。ZooKeeper 只用于只读查询，不要修改槽位记录。

   ```bash
   cd "$INSTALL_DIR/blueking"
   umask 077
   touch environments/default/bkmonitor-custom-values.yaml.gotmpl
   chmod 600 environments/default/bkmonitor-custom-values.yaml.gotmpl
   read -r -p "槽位 ID: " BKMONITOR_SLOT_ID
   read -r -s -p "槽位 token: " BKMONITOR_SLOT_TOKEN; echo
   export BKMONITOR_SLOT_ID BKMONITOR_SLOT_TOKEN
   yq -i '.monitor.config.gseSlotId = strenv(BKMONITOR_SLOT_ID) |
     .monitor.config.gseSlotToken = strenv(BKMONITOR_SLOT_TOKEN)' environments/default/bkmonitor-custom-values.yaml.gotmpl
   unset BKMONITOR_SLOT_ID BKMONITOR_SLOT_TOKEN
   ```

#### 配置 BKBase Redis

若 BKBase 使用独立 Redis，确保 `monitor.config` 下的 `bkBaseRedisHost`、`bkBaseRedisPort`、`bkBaseRedisPassword` 与 `bkbase-helmfile/environments/custom/values.yaml` 的 `ddRedis` 一致；共用基础套餐 Redis 时核对实际配置即可。

### 部署监控

部署监控后台、SaaS 以及监控数据链路组件：

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f 04-bkmonitor.yaml.gotmpl sync
```

### 授予监控平台系统管理员

确认迁移任务成功、权限中心 4.0 已注册系统 `bk_monitorv3` 后，为平台管理员授予该系统的管理员权限：

```bash
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bk_monitorv3
```

### 授权网关权限

确认 `bk-monitor` 网关已注册后，为平台管理员授予该网关的管理员权限，用于维护网关：

```bash
source "$HOME/.config/blueking/env.sh"
./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" gw bk-monitor
```

### 添加桌面图标

将监控平台和故障自愈设为默认桌面应用，并为现有管理员添加图标：

```bash
./scripts/set_desktop_default_app.sh -a 'bk_monitorv3,bk_fta_solution'
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_monitorv3,bk_fta_solution'
```

<a id="container-metrics" name="container-metrics"></a>

### 推荐：容器监控数据上报

容器监控数据由 `bkmonitor-operator` release 采集，它以 DaemonSet 形式在所有 Kubernetes 节点（包括 master）运行，数据上报由这些节点上的 GSE Agent 完成。部署前请先在[节点管理](config-nodeman.md)中完成 Agent 安装并确认状态正常。

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f 04-bkmonitor-operator.yaml.gotmpl sync
kubectl get crd podmonitors.monitoring.coreos.com
kubectl -n bkmonitor-operator get daemonsets
```

检查采集 DaemonSet 在预期节点就绪，并在监控平台验证集群指标有数据。只看到 CRD 不代表采集链路已经正常。

### 访问监控平台

按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)将 `bkmonitor.<主域名>` 解析到浏览器可达的蓝鲸入口地址，从桌面打开监控平台。刚部署完成时若出现 HTTP 503 或首页报错，等待后台初始化完成。

主机基础监控由节点管理中的 `bkmonitorbeat` 插件采集，在[节点管理](config-nodeman.md)中安装并验证所需采集插件；插件安装后，主机采集状态和图表可能需要数分钟才更新。首次查看“观测场景 → Kubernetes”时可能仍提示开启 Kubernetes 监控，等待片刻后刷新页面。

### 扩展能力

按需开启以下扩展能力，具体步骤见[按需开启扩展能力](#extend-capabilities)：

- [通知渠道](#expand-notice)：部署消息通知中心并开启监控告警通知。
- [自定义上报服务器](#expand-custom-report)：安装 `bk-collector`，接收 OTel、Prometheus 和蓝鲸自定义指标、事件。
- [应用监控（APM）](#expand-apm)：接入 OpenTelemetry 应用并查询 Trace。
- [蓝鲸服务 SLI 看板](#expand-sli)：上报平台自身 SLI 指标并导入看板。

## 部署日志平台

日志平台依赖监控平台和 Elasticsearch。新版本日志强依赖 Elasticsearch 状态为 `green`，否则会导致索引轮转失败。

> **CoreDNS 提示**：`bklog.<主域名>` 默认已在基础套餐阶段[配置集群内 DNS](custom-values.md#cluster-dns)时注册。如果基础阶段未包含该域名，请在部署前先执行 `./scripts/control_coredns.sh update "$INGRESS_SVC_IP" "bklog.$BK_DOMAIN"` 补齐。

### 配置 Elasticsearch

7.3 默认使用基础套餐内置的 Elasticsearch。为快速部署，默认是单副本实例；建议按采集的原始日志量准备多副本集群和充足存储。

先确认 Elasticsearch 集群健康状态为 `green`，再检查 `action.auto_create_index` 设置。如果状态为 `yellow`，先查看分片分配原因。不要为使状态变绿而删除索引或降低已有索引的副本数。

使用 7.3 默认的内置 Elasticsearch 时，管理员 `elastic` 的密码由[凭据脚本](custom-values.md#prepare-credentials)随机生成，对应 `environments/default/credentials-values.yaml` 中的 `elasticsearch.password`，并已注入 Pod 的环境变量 `ELASTICSEARCH_PASSWORD`。以下命令直接使用该环境变量，不要把密码写入命令或共享日志；外部或自定义 HTTPS 实例请使用实际管理地址、证书和授权账号。

```bash
kubectl exec -n blueking bk-elastic-elasticsearch-master-0 -c elasticsearch -- \
  sh -c 'curl -fsS -u "elastic:$ELASTICSEARCH_PASSWORD" "http://127.0.0.1:9200/_cluster/health"'
kubectl exec -n blueking bk-elastic-elasticsearch-master-0 -c elasticsearch -- \
  sh -c 'curl -fsS -u "elastic:$ELASTICSEARCH_PASSWORD" "http://127.0.0.1:9200/_cluster/settings?include_defaults=true"'
```

监控平台定时创建 Elasticsearch 索引（每 10 分钟执行一次）。如果 Elasticsearch 自动创建 `write_` 开头的索引，搜索时会找不到预期索引，因此需要禁止自动创建 `write_*` 索引，以免干扰监控平台轮转索引；若已有其他业务规则，请合并而不是覆盖。仅对新建且没有其他索引创建规则的实例，可执行以下命令设置策略；已存在的 `write_*` 索引应先核对用途和数据保留要求，确认不需要保留后再删除。

```bash
kubectl exec -n blueking bk-elastic-elasticsearch-master-0 -c elasticsearch -- \
  sh -c 'curl -fsS -u "elastic:$ELASTICSEARCH_PASSWORD" -X PUT "http://127.0.0.1:9200/_cluster/settings" \
  -H "Content-Type: application/json" \
  -d "{\"persistent\":{\"action\":{\"auto_create_index\":\"-write_*,*\"}}}"'
```

如果已经自动创建了 `write_*` 索引，确认不需要保留后，在中控机执行：

```bash
kubectl exec -n blueking bk-elastic-elasticsearch-master-0 -c elasticsearch -- \
  sh -c 'curl -fsS -u "elastic:$ELASTICSEARCH_PASSWORD" -X DELETE "http://127.0.0.1:9200/write_*"'
```

### 推荐：对接容器管理平台

部署监控平台时已通过 `config_monitor_bcs_token.sh` 生成凭据。检查日志平台的自定义配置：

```bash
cd "$INSTALL_DIR/blueking"
yq e '.configs.bcsApiGatewayToken' environments/default/bklog-search-custom-values.yaml.gotmpl
```

如果输出为空或仍是占位值，请先完成[监控平台](#deploy-monitor)的容器监控配置，再继续部署日志平台。

### 部署日志采集器

`bklog-collector` release 定义了 CR `bklogconfigs.bk.tencent.com`，并提供 DaemonSet，在所有 Kubernetes 节点（包括 master）运行；日志上报经由这些节点上的 GSE Agent 传递。部署前确认计划采集的节点已安装并运行 GSE Agent，且实际 socket 路径与采集器配置一致。如果只在部分节点试采，可在 `environments/default/bklog-collector-custom-values.yaml.gotmpl` 中通过 `affinity.nodeAffinity` 将采集器限定到这些节点。若 Pod 卡在 `gse-check`，先检查调度节点和实际 socket，不要通过延长部署超时来跳过检查。

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f 04-bklog-collector.yaml.gotmpl sync
kubectl -n blueking get daemonsets
kubectl get crd bklogconfigs.bk.tencent.com
```

确认日志采集 DaemonSet 的期望数与就绪数一致，且覆盖计划采集的节点。如果找不到 `bklogconfigs.bk.tencent.com`，先确保采集器启动成功。

### 部署前配置

按实际 Elasticsearch 副本数调整日志采集项的默认分片数和副本分片数（可选）。使用内置 Elasticsearch 时可跳过；需要调整时修改下列变量值后执行命令，脚本会读取 `bklog-search-values.yaml.gotmpl` 的默认 `extraEnvVars` 列表，与 `environments/default/bklog-search-custom-values.yaml.gotmpl` 中已有环境变量按名称合并，并写入变量指定的分片数和副本分片数：

```bash
cd "$INSTALL_DIR/blueking"
BKAPP_ES_REPLICAS=0   # 副本分片数
BKAPP_ES_SHARDS=1     # 分片数
export BKAPP_ES_REPLICAS BKAPP_ES_SHARDS

CUSTOM_VALUES=environments/default/bklog-search-custom-values.yaml.gotmpl
touch "$CUSTOM_VALUES"
[ -s "$CUSTOM_VALUES" ] || printf '{}\n' > "$CUSTOM_VALUES"
TMP_DIR=$(mktemp -d)

./scripts/parse_gotmpl.sh environments/default/bklog-search-values.yaml.gotmpl '.extraEnvVars' > "$TMP_DIR/default-env.yaml"
yq '.extraEnvVars // []' "$CUSTOM_VALUES" > "$TMP_DIR/custom-env.yaml"
yq eval-all '
  . as $item ireduce ([]; . + $item)
  | group_by(.name) | map(.[-1])
' "$TMP_DIR/default-env.yaml" "$TMP_DIR/custom-env.yaml" > "$TMP_DIR/merged-env.yaml"
MERGED_ENV="$TMP_DIR/merged-env.yaml" yq -i '
  .extraEnvVars = load(strenv(MERGED_ENV)) |
  (.extraEnvVars[] | select(.name == "BKAPP_ES_REPLICAS")).value = strenv(BKAPP_ES_REPLICAS) |
  (.extraEnvVars[] | select(.name == "BKAPP_ES_SHARDS")).value = strenv(BKAPP_ES_SHARDS)
' "$CUSTOM_VALUES"
rm -rf "$TMP_DIR"
```

### 部署日志平台

确认监控平台正常运行后再部署日志检索后台。若迁移 Job 未完成，先检查迁移容器日志，不要继续配置桌面入口。

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f 04-bklog-search.yaml.gotmpl sync
```

### 授予日志平台系统管理员

确认迁移任务成功、权限中心 4.0 已注册系统 `bk_log_search` 后，为平台管理员授予该系统的管理员权限：

```bash
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bk_log_search
```

### 授权网关权限

确认 `bk-log-search` 网关已注册后，为平台管理员授予该网关的管理员权限，用于维护网关：

```bash
source "$HOME/.config/blueking/env.sh"
./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" gw bk-log-search
```

### 添加桌面图标

```bash
./scripts/set_desktop_default_app.sh -a 'bk_log_search'
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_log_search'
```

### 访问日志平台

按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)将 `bklog.<主域名>` 解析到浏览器可达的蓝鲸入口地址，从桌面打开日志平台。首次进入位于“检索”界面，如果左上角“索引集”下拉列表为空，可以：

- 启用蓝鲸各平台预置的日志采集项：完成下文[按需开启扩展能力](#extend-capabilities)中的[蓝鲸各平台容器日志上报](#expand-container-log)。
- 采集主机日志：在节点管理中为待采集主机安装 `bkunifylogbeat` 插件，再在日志平台的“管理 → 日志采集”添加采集项。
- 采集容器日志：先完成“推荐：对接容器管理平台”和“部署日志采集器”，再在“管理 → 日志采集”添加采集项。

验收时新建一条测试采集任务，写入一条可识别的测试日志并确认可检索。仅 release 为 `deployed` 不代表日志采集链路正常。

### 日志提取链路

1. 将管理员授权为日志平台的 `django admin`：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
./scripts/bk-admin.sh su "$BK_DEFAULT_SUPERUSER_BK_USERNAME" log
```

2. 访问日志平台 `bklog.<主域名>/`，点击“管理”即可看到“提取链路管理”。
3. 新增提取链路。

### 日志归档

参考[日志归档](../../LogSearch/4.7/UserGuide/ProductFeatures/tools/log_archive.md)。

### 扩展能力

按需开启以下扩展能力，具体步骤见[按需开启扩展能力](#extend-capabilities)：

- [通知渠道](#expand-notice)：部署消息通知中心并开启日志告警通知。
- [蓝鲸各平台容器日志上报](#expand-container-log)：上报各平台执行日志，在日志平台检索。

<a id="extend-capabilities"></a>

## 按需开启扩展能力

<a id="expand-notice"></a>

### 通知渠道

先部署[消息通知中心](install-notice.md)和[消息通知渠道](install-notice-channel.md)，并按需为监控、日志平台[开启消息通知](install-notice.md#enable-notice)。监控或日志已配置策略时，用测试告警或订阅验证通知收件人与发送状态，不以页面可以保存为验收结果。

<a id="expand-custom-report"></a>

### 自定义上报服务器

在蓝鲸监控“观测场景”中，“综合拨测”、“APM”及“自定义场景”（数据采集、自定义事件、自定义指标）都需要通过“自定义上报服务器”完成。

“自定义上报服务器”由 `bk-collector` 提供，它是高性能的 Trace、指标、日志接收端，支持 OpenTelemetry、Jaeger、Zipkin 等多种数据协议，以 GSE Agent 插件的形式托管在节点管理中。

#### 安装 bk-collector

在[节点管理](config-nodeman.md)中确认已导入配套的 `bk-collector` 插件包，再选择至少 1 台与上报应用网络互通的已纳管主机安装 `bk-collector` 插件。插件安装并运行正常后，这些主机即可作为自定义上报服务器。V2 与 V3 插件的目录和同机运行限制见[特性：V2 与 V3 插件目录](features.md#nodemgr-plugin-v2-v3)。

#### 调整蓝鲸监控配置

在监控平台顶部导航右侧点击齿轮图标，选择“全局设置”。找到“自定义上报默认服务器”，逐个填写已部署 `bk-collector` 的主机 IP 并提交保存。

![监控平台全局设置中的自定义上报默认服务器](../7.0/assets/monitor-global-config-custom-report-proxy.png)

#### 使用自定义上报服务器

`bk-collector` 启动后监听以下端口：

| 端口 | 协议 | 用途 |
| --- | --- | --- |
| 4317 | gRPC | OTel 上报入口 |
| 4318 | HTTP | OTel 上报入口，同时提供 Prometheus pushgateway |
| 10205 | HTTP | 蓝鲸监控自定义指标和事件上报入口，接替早期的 `bkmonitorproxy` |

功能使用位置：

- **OTel 上报**：“观测场景” → “APM”。
- **Prometheus 上报**：“集成” → “自定义指标” → 创建上报协议为 `Prometheus` 的自定义指标。
- **蓝鲸自定义指标上报**：“集成” → “自定义指标” → 创建上报协议为 `JSON` 的自定义指标。
- **蓝鲸自定义事件上报**：“集成” → “自定义事件”。
- **Jaeger 平台**：将上报服务器指定为 OTel 上报入口（`4317` 或 `4318` 端口），平台会按 OTel 格式处理入库。

上报端点和鉴权以监控平台为该应用或数据源生成的配置为准。发送一条可识别的测试数据，在对应应用和时间范围内查询，确认从接收到检索的链路完整。

<a id="expand-apm"></a>

### 应用监控（APM）

应用监控支持 OpenTelemetry 标准，监控平台提供了集成方案。

#### 启动 OTel 服务

完成“自定义上报服务器”后，即可获得 OTel 服务端。

#### 接入应用监控

可参考[产品文档](../../Monitor/3.9/UserGuide/ProductFeatures/scene-apm/apm_monitor_overview.md)，或直接开始接入 SDK：

- [SDK FAQ](../../Monitor/3.9/UserGuide/ProductFeatures/integrations-traces/otel_sdk_faq.md)
- [Go](../../Monitor/3.9/UserGuide/ProductFeatures/integrations-traces/otel_sdk_golang.md)
- [Python3](../../Monitor/3.9/UserGuide/ProductFeatures/integrations-traces/otel_sdk_python.md)
- [C++](../../Monitor/3.9/UserGuide/ProductFeatures/integrations-traces/otel_sdk_cpp.md)
- [Java](../../Monitor/3.9/UserGuide/ProductFeatures/integrations-traces/otel_sdk_java.md)

以监控平台“应用监控”创建的接入配置为准，先在一个非生产应用中接入 OpenTelemetry SDK。确认采集器所在主机已安装并运行 `bk-collector`，SDK 的端点、鉴权、应用标识和协议与页面提供的配置一致；发起一次测试请求，再按服务名和时间范围查到 Trace 及其 Span。gRPC 端口和 HTTP 路径不能混用。

如果希望由开发者中心为支持 OTel 的 SaaS 分配增强服务，需要先部署并验证监控侧接收端，再在 `environments/default/bkpaas3-custom-values.yaml.gotmpl` 合并 `global.bkOtel.enabled: true` 和监控实际提供的 `global.bkOtel.bkOtelGrpcUrl`，保持 `svc-otel.enabled` 开启。用 `helmfile -f base-blueking.yaml.gotmpl -l name=bk-paas sync` 仅应用开发者中心；检查应用声明了相应增强服务、生产模块部署后已成功申请实例，再查询 Trace。PaaS 平台自身链路追踪与 SaaS 增强服务是两项配置，不要同时打开作为默认步骤。

<a id="expand-sli"></a>

### 蓝鲸服务 SLI 看板

蓝鲸预置了 SLI Metrics 上报逻辑和监控平台“仪表盘”，方便了解各组件的服务状态。

> **提示**
>
> 启用 SLI 会明显提高指标和日志的磁盘、内存开销。建议额外准备 300 GiB 磁盘及 4 GiB 内存余量，并关注磁盘 IO 压力，必要时使用 SSD 存储。

#### 检查 servicemonitor 资源

先完成[推荐：容器监控数据上报](#container-metrics)，并确认监控平台“观测场景 → Kubernetes”有监控数据。在中控机执行：

```bash
kubectl get servicemonitors.monitoring.coreos.com -A
```

预期看到 `bkmonitor-operator` 命名空间下的多个资源；如果为空，说明容器监控功能异常。

#### 配置指标上报

在 `environments/default/custom.yaml` 中启用 SLI Metrics 上报：

```bash
cd "$INSTALL_DIR/blueking"
yq -i '.serviceMonitor.enabled = true' environments/default/custom.yaml
```

#### 重启待上报指标的平台

启用指标上报后，按分层顺序重新同步**已部署**平台的 release（未部署的平台无需执行对应命令）：

```bash
(
  set -e
  cd "$INSTALL_DIR/blueking"
  helmfile -f base-blueking.yaml.gotmpl -l seq=first sync
  helmfile -f base-blueking.yaml.gotmpl -l seq=second sync
  helmfile -f base-blueking.yaml.gotmpl -l seq=third sync
  helmfile -f base-blueking.yaml.gotmpl -l seq=fourth sync
  # 如已部署节点管理，再同步第五层：
  # helmfile -f base-blueking.yaml.gotmpl -l seq=fifth sync
  helmfile -f 03-bcs.yaml.gotmpl sync
  helmfile -f 04-bkmonitor.yaml.gotmpl sync
  # 如已部署日志平台，再同步：
  # helmfile -f 04-bklog-search.yaml.gotmpl sync
)
```

如果出现如下报错，说明容器监控未正确配置，请先重新完成“推荐：容器监控数据上报”：

```text
Error: unable to build kubernetes objects from release manifest: unable to recognize "": no matches for kind "ServiceMonitor" in version "monitoring.coreos.com/v1"
```

#### 关闭指标上报

如果启用 SLI Metrics 后影响环境稳定性，可在 `environments/default/custom.yaml` 中将 `.serviceMonitor.enabled` 改为 `false` 或删除该配置，然后按“重启待上报指标的平台”重新同步各 release，即可停止上报。

#### 导入仪表盘

登录监控平台，切换到“仪表盘”界面，点击左侧导航栏的“批量导出和导入”，点击“点击导入”进入导入界面。

SLI 看板包：TODO 待提供。取得后在导入界面选择该看板包导入；导入成功后无需配置监控目标，点击完成结束整个导入流程。

回到“仪表盘”界面，找到并进入“[BlueKing] 各产品看板入口”仪表盘，可快速访问蓝鲸各平台的仪表盘。可收藏该仪表盘，刷新页面后即可在左侧导航栏看到。

#### 已知问题

目前部分 panel 加载时可能出现报错，等待后续优化：

```text
请求系统'unify-query'错误，返回消息: {"error":"expanding series: db: process, err:[get cluster failed]"}，请求URL: http://bk-monitor-unify-query-http:10205/query/ts
```

<a id="expand-container-log"></a>

### 蓝鲸各平台容器日志上报

> **提示**
>
> 上报蓝鲸各平台执行日志会明显提高 Elasticsearch 的磁盘及内存开销，并增加 BKBase 日志清洗链路的资源消耗。建议额外准备 300 GiB 磁盘及 4 GiB 内存余量，磁盘 IO 压力大时建议使用 SSD 存储。

#### 前置检查

容器日志采集功能需要在所有 Kubernetes 节点（包括 master）部署 GSE Agent，请先在[节点管理](config-nodeman.md)完成 Agent 安装。完成“部署日志采集器”章节后，在中控机检查：

```bash
kubectl get crd bklogconfigs.bk.tencent.com
```

预期看到一条记录。如果提示 `NotFound`，先确保日志采集器启动成功。

#### 启用日志上报

在 `environments/default/custom.yaml` 中全局启用日志上报：

```bash
cd "$INSTALL_DIR/blueking"
yq -i '.bkLogConfig.enabled = true' environments/default/custom.yaml
```

#### 重启日志平台

重启日志平台用于在“检索 → 数据查询”显示预置的蓝鲸各平台日志采集索引，并让日志平台上报数据至上述索引：

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f 04-bklog-search.yaml.gotmpl sync
```

#### 重启其他平台

蓝鲸各平台默认读取全局日志上报设置；如需覆盖，可自行新增或修改对应组件的 custom-values 文件。为启用采集项上报，按分层顺序重新同步**已部署**平台的 release（未部署的平台无需执行对应命令）：

```bash
(
  set -e
  cd "$INSTALL_DIR/blueking"
  helmfile -f base-blueking.yaml.gotmpl -l seq=first sync
  helmfile -f base-blueking.yaml.gotmpl -l seq=second sync
  helmfile -f base-blueking.yaml.gotmpl -l seq=third sync
  helmfile -f base-blueking.yaml.gotmpl -l seq=fourth sync
  # 如已部署节点管理，再同步第五层：
  # helmfile -f base-blueking.yaml.gotmpl -l seq=fifth sync
  helmfile -f 03-bcs.yaml.gotmpl sync
  helmfile -f 04-bkmonitor.yaml.gotmpl sync
)
```

说明：

1. 如需重启蓝鲸基础套餐的指定 release，使用 `helmfile -f base-blueking.yaml.gotmpl -l name=release名字 sync`。
2. 如需只为部分组件开启或覆盖采集设置，可在对应组件的 `custom-values.yaml.gotmpl` 中按该 Chart 的配置层级设置 `serviceMonitor.enabled` 或 `bkLogConfig.enabled`，仅同步该 release；启用组件日志前需先在日志平台创建对应采集项并取得数据 ID，不要使用示例数据 ID。其他组件可能使用不同层级，按对应 Chart 核对，不批量开启全局开关。

重启完成后等待约 10 分钟，回到日志平台“检索”，展开“索引集”下拉框，可以看到采集项右侧的“无数据”标签消失，此时可以搜索日志。如果超过 20 分钟仍无数据，检查步骤是否遗漏以及日志平台是否正常。
