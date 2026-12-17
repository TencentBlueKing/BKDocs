# 介绍

蓝鲸数据库管理平台（DBM）面向数据库管理员、运维与开发人员，把多种数据库组件的集群部署、变更、扩缩容、监控与审批集中到一个平台管理，避免在各组件自带工具之间来回切换。

**支持的数据库组件**：MySQL、Redis、Elasticsearch、Kafka、HDFS、InfluxDB、Pulsar。

| 能力 | 说明 |
| --- | --- |
| 组件服务 | 按需接入指定的数据库组件，为该组件提供全生命周期管理 |
| 集群工具箱 | 集群部署、集群管理、扩缩容、变更、监控，支持海量集群的批量管理 |
| 公共管理 | 数据库个性化配置、高可用切换、域名解析、数据库监控 |
| 服务申请与审批 | 用户提交所需的数据库服务任务，管理员审批后执行，任务流程可追踪 |
| 权限管理 | 可按接入业务配置管理员角色，同时提供平台级管理角色配置 |

DBM 与蓝鲸体系内的其他系统配合工作：业务与主机资源来自配置平台（CMDB）和节点管理（Nodeman），任务执行依赖作业平台（Job），服务申请与审批走 ITSM，容器化部署对接容器管理平台（BCS），集群与实例的监控告警接入监控平台与日志平台。

本指南面向多租户场景：每个租户在独立的命名空间中部署一套 DBM，由 system 租户的 tenant-router 统一声明和路由，具体操作见下文「租户初始化」。

> **提示**
>
> * DBM 强依赖 cmdb、job、itsm v4、iam v4、nodeman、bcs、kafka、bkrepo，请先完成蓝鲸底座与监控日志平台的部署，否则平台无法部署或核心功能不可用，详见下文「前置依赖」。
> * 部署前请确认所需管理的数据库组件已经明确，未接入的组件不会出现在平台中。

# 部署

部署前，请先确保蓝鲸底座以及监控日志平台正常可用。

## 前置依赖

[强依赖] cmdb，job，itsm v4, iam v4，nodeman, bcs，kafka，bkrepo
[弱依赖] bkmonitor, bklog
(强依赖缺少，DBM功能/部署完全不可用；弱依赖缺少，DBM部分功能丢失)

## 前置操作

### 调整 IAM 动作限制

修改 bk-iam-v4 的 values，把 bk_dbm 的 max_actions_limit 设置为 1000，并重新部署 iam

```yaml
systemOverrides:
  bk_dbm:
    maxActionCount: 500
    maxResourceTypeCount: 300
```

### 对接容器管理平台

之前在部署监控时（`./scripts/config_monitor_bcs_token.sh`）已经写过配置文件了。可以检查下：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
yq e '.bk.bkBcsToken' environments/default/bkdbm-custom-values.yaml.gotmpl
```
如果显示 `null`，请先 **部署监控日志平台** 

### 对接日志平台

该步骤已脚本化。`bk-dbm-init.sh` 会依次完成「创建业务 → 同步业务 → 创建日志采集项 → 写入 values」，且可重复执行：业务和采集项已存在时复用，不会重复创建。

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
source ~/.config/blueking/env.sh  # 读入 BK_SYSTEM_SUPERUSER_BK_USERNAME

./scripts/bk-dbm-init.sh --dry-run log  # 先检查前置条件，打印将要执行的操作，不改动任何资源
./scripts/bk-dbm-init.sh log            # 正式执行
```

执行完成后脚本会打印 `.dbm` 配置，可再次确认：

```bash
yq '.dbm' environments/default/bkdbm-custom-values.yaml.gotmpl
```

**脚本做了什么**

1. 在配置平台创建业务（默认名 `BKDBM`），已存在则复用；
2. 让监控平台与日志平台同步该业务；
3. 在日志平台创建日志采集项（默认英文名 `dbm_log`），已存在则复用；
4. 把业务 ID 写入 `.dbm.envs.dbaAppBkBizId`，把采集项的 `bk_data_id` 写入 `.dbm.bkLogConfig.dataId`，写入 `environments/default/bkdbm-custom-values.yaml.gotmpl`。

**可用选项**

| 选项 | 说明 | 默认值 |
| --- | --- | --- |
| `-n, --biz-name` | 配置平台业务名称 | `BKDBM` |
| `-c, --collector-name` | 采集项英文名，只允许字母、数字、下划线，长度 5~50 | `dbm_log` |
| `--collector-name-cn` | 采集项中文名，长度不超过 50 | 与英文名相同 |
| `-s, --storage-cluster` | 采集项的 ES 存储集群 ID | `3` |
| `-r, --retention` | 日志保留天数 | `3` |
| `-t, --tenant` | 租户 ID | 开启多租户时为 `system` |
| `-u, --userid` | 超管 `bk_username` | 读取环境变量 `BK_SYSTEM_SUPERUSER_BK_USERNAME` |
| `--dry-run` | 只检查并打印计划，不调用接口、不写文件 | — |
| `-f, --force` | 允许覆盖 values 中已有的不同值 | 默认拒绝覆盖 |

> **提示**
>
> * 默认会拒绝覆盖 `bkdbm-custom-values.yaml.gotmpl` 中已有的不同值，避免覆盖其他流程写入的配置。确认要覆盖时加 `--force`。
> * 如果 DBM 部署在 system 以外的租户，需要显式指定 `-t <TENANT_ID>`。
> * 查看全部子命令与用法：`./scripts/bk-dbm-init.sh -h`。

#### 手动执行（脚本不可用时）

<details>
<summary>展开查看手动执行步骤</summary>

以下命令与脚本内部逻辑等价，脚本无法运行时可按顺序手动执行。

**创建业务**

调用配置平台接口创建业务
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
source ~/.config/blueking/env.sh
source scripts/bk-apigw-functions.sh

bkapi_set_endpoint "bk-cmdb"
bkapi_auth_f3 "bk_cmdb" "$(ops_get_app_secret bk_cmdb)" "$BK_SYSTEM_SUPERUSER_BK_USERNAME"
bkDbmCmdbResult=$(bkapi_curl "/api/v3/biz/0" -d '{
  "bk_biz_name": "BKDBM",
  "bk_biz_maintainer": "'"${BK_SYSTEM_SUPERUSER_BK_USERNAME}"'",
  "time_zone": "Asia/Shanghai",
  "language": "1"
}')
export bkDbmCmdbBizId=$(jq -r '.data.bk_biz_id' <<<"$bkDbmCmdbResult")
```

监控日志同步业务
```bash
# 监控平台同步新建业务
# kubectl -n blueking get pods -l process=api,app.kubernetes.io/instance=bk-monitor -o name | xargs -i kubectl -n blueking exec {} -c bk-monitor-api -- python manage.py sync_cmdb_space --bk_tenant_id system
kubectl -n blueking get pods -l process=api,app.kubernetes.io/instance=bk-monitor -o name | xargs -i kubectl -n blueking exec {} -c bk-monitor-api -- python manage.py shell -c '
from api.cmdb import client
client.search_business.request.refresh(bk_tenant_id="system")   # 先强制刷新缓存

from metadata.task.sync_space import sync_bkcc_space
sync_bkcc_space(bk_tenant_id="system", allow_deleted=False)     # 再同步
'

# 日志平台同步新建业务
kubectl -n blueking exec deployments/bk-log-search-api -- python manage.py shell -c 'from apps.log_search.tasks.space import sync_spaces;sync_spaces()'
```

创建日志平台采集项（storage_cluster_id 作为可选参数让用户自行配置，默认为3）
```bash
bkapi_set_endpoint "bk-log-search"
bkapi_auth_f3 "bk_log_search" "$(ops_get_app_secret bk_log_search)" "$BK_SYSTEM_SUPERUSER_BK_USERNAME"
bkDbmLogResult=$(bkapi_curl "/databus_custom_create/" -d '{
  "bk_biz_id": "'"${bkDbmCmdbBizId}"'",
  "collector_config_name": "dbm_log",
  "collector_config_name_en": "dbm_log",
  "custom_type": "log",
  "category_id": "application_check",
  "storage_cluster_id": 3,
  "retention": 3,
  "es_shards": 1,
  "storage_replies": 0,
  "allocation_min_days": 0,
  "description": ""
}')
export bkDbmLogDataId=$(jq -r '.data.bk_data_id' <<<"$bkDbmLogResult")
```

配置 values
```bash
yq -i '.dbm.envs.dbaAppBkBizId = strenv(bkDbmCmdbBizId)' ./environments/default/bkdbm-custom-values.yaml.gotmpl
yq -i '.dbm.bkLogConfig.dataId = strenv(bkDbmLogDataId)' ./environments/default/bkdbm-custom-values.yaml.gotmpl
```

检查输出
```bash
yq '.dbm' ./environments/default/bkdbm-custom-values.yaml.gotmpl
```

</details>

### 给 node 节点打上 dns 标签

在容器化模式下，需要手动给某一台集群内的 node 节点打上 dns 标签，则 dns 容器会调度到该节点执行，同时这个 node 也升级为 dns 服务器，可以在客户端配置
```bash
# 可以同时给多个node标记，dns 会以daemonset方式部署
kubectl label nodes node-11-11-11-11 cloud-component- && kubectl label nodes node-11-11-11-11 cloud-component=dns
kubectl label nodes node-22-22-22-22 cloud-component- && kubectl label nodes node-22-22-22-22 cloud-component=dns
```

## 配置 coredns

需要在 coredns 注册新的域名，方便其他服务调用。
在中控机执行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
IP1=$(kubectl get svc -A -l app.kubernetes.io/instance=ingress-nginx -o jsonpath='{.items[0].spec.clusterIP}')
./scripts/control_coredns.sh update "$IP1" bkdbm.$BK_DOMAIN
./scripts/control_coredns.sh list  # 检查添加的记录。
```

## 部署

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
helmfile -f 05-bkdbm.yaml.gotmpl sync
```

## 网关授权

## 租户初始化

如果新增普通租户，比如abc，则dbm需要进行以下步骤：

1. 新增namespace，比如：dbm-abc
2. 在 dbm-abc 部署整套dbm，其中 tenant-router 不开启
3. 在system租户的  tenant-router 下面的 tenants新增 id: abc  namespace: dbm-abc，表示新增一套租户声明

## 访问

