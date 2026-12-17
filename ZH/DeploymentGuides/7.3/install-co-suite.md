# 部署 基础计算平台

单租户部署蓝鲸监控日志套餐。

## 依赖信息

### 开源组件依赖

- MySQL: >=8.0
- HDFS: 2.9.2 (chart version)
- Doris: 3.1.4 (chart version)
- Kafka: 21.4.6 (chart version)
- VictoriaMetrics: 1.115.0 (app version)

## 前置配置

### 生成自定义配置

> **提示**
>
> 请根据自身环境信息修改生成后的配置文件

脚本生成 `custom.yaml`
```bash
# 生成 custom.yaml
cd $INSTALL_DIR/blueking  # 进入工作目录
install -dv ../bkbase-helmfile/environments/custom
./scripts/generate_bkbasev4_custom_yaml.sh -f ../bkbase-helmfile/environments/custom/values.yaml
```

### 确认 storageClass

VictoriaMetrics、Doris、HDFS 的数据卷都使用 `bkbase-helmfile` 中暴露的配置项，默认留空，即使用集群的默认 StorageClass，一般情况下无需额外配置。

先确认当前集群的默认 StorageClass：

```bash
kubectl get sc
```

输出中带 `(default)` 标记的那一行即为默认 StorageClass，例如：

```bash
NAME                PROVISIONER                    RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
standard (default)  kubernetes.io/no-provisioner   Delete          WaitForFirstConsumer   false                  3d21h
local-storage       kubernetes.io/no-provisioner   Delete          WaitForFirstConsumer   false                  3d21h
```

如果集群没有默认 StorageClass，或希望这几类数据卷使用非默认的 StorageClass，在 `environments/custom/values.yaml` 中覆盖：

```bash
storageClassName="<填写上面查询到的 StorageClass 名称>"

cd $INSTALL_DIR/bkbase-helmfile
yq -i ".vm.storageClass=\"$storageClassName\"" ./environments/custom/values.yaml
yq -i ".doris.storageClass=\"$storageClassName\"" ./environments/custom/values.yaml
yq -i ".hdfs.storageClass=\"$storageClassName\"" ./environments/custom/values.yaml
```

| 配置项 | 影响的数据卷 |
|---|---|
| `vm.storageClass` | VictoriaMetrics vmstorage |
| `doris.storageClass` | Doris be / fe |
| `hdfs.storageClass` | HDFS datanode / journalnode / namenode |

> **提示**
>
> 「生成自定义配置」会覆盖 `environments/custom/values.yaml`。如果之后重新执行生成脚本，需要重新设置这里的 StorageClass 配置。

> **注意**
>
> StorageClass 只在 PVC 创建时生效。如果 PVC 已经生成（例如之前因 StorageClass 不存在一直 Pending），修改配置后需要先删除对应的 PVC 再重新部署：
>
> ```bash
> kubectl -n bkbase get pvc
> ```

> **提示**
>
> 配置留空且集群没有默认 StorageClass 时，PVC 会一直处于 Pending，`helmfile sync` 会因等待超时而失败。

### 配置蓝鲸 app code 对应的 secret

检查是否已生成蓝鲸 app code 对应的 secret
```bash
kubectl -n blueking get cm bkauth-config -ojsonpath='{.data.config\.yaml}' | yq .accessKeys.bk_bkdata
```
>如果输出为null，则需要执行以下 `【可选】生成蓝鲸 app code 对应的 secret` 部分

>**【可选】**生成蓝鲸 app code 对应的 secret

```bash
cd $INSTALL_DIR/blueking  # 进入工作目录
./scripts/generate_app_secret.sh environments/default/app_secret.yaml bk_bkdata
# 重新部署bkauth
helmfile -f base-blueking.yaml.gotmpl -l name=bk-auth sync
```
配置 appSecret
```bash
cd $INSTALL_DIR/bkbase-helmfile  # 进入工作目录
touch ./environments/custom/keys.yaml
bkbase_token=$(yq '.appSecret.bk_bkdata' $INSTALL_DIR/blueking/environments/default/app_secret.yaml)
yq -i ".appToken=\"$bkbase_token\"" $INSTALL_DIR/bkbase-helmfile/environments/custom/keys.yaml
# 验证
yq ".appToken" $INSTALL_DIR/bkbase-helmfile/environments/custom/keys.yaml
```
### 配置 apigw 所需的 keypair

```bash
cd $INSTALL_DIR/blueking  # 进入工作目录
./scripts/generate_rsa_keypair.sh ./environments/default/bkapigateway_builtin_keypair.yaml
```
重新部署 API 网关
```bash
# 先删掉 job
kubectl -n blueking delete job bk-apigateway-wait-storages

cd $INSTALL_DIR/blueking  # 进入工作目录
# 部署
helmfile -f base-blueking.yaml.gotmpl -l name=bk-apigateway sync
```
配置公钥
```bash
jwtPubKeyB64=$(yq '.builtinGateway.bk-base.publicKeyBase64' $INSTALL_DIR/blueking/environments/default/bkapigateway_builtin_keypair.yaml)
yq -i ".jwtPubKeyB64=\"$jwtPubKeyB64\"" $INSTALL_DIR/bkbase-helmfile/environments/custom/keys.yaml
# 验证
yq ".jwtPubKeyB64" $INSTALL_DIR/bkbase-helmfile/environments/custom/keys.yaml
```

### 配置 cryptRootKey

```bash
cd $INSTALL_DIR/bkbase-helmfile

# 执行脚本并保存输出
BKBASE_CRYPT_KEYS_OUTPUT=$($INSTALL_DIR/bkbase-helmfile/scripts/generate_keys.sh -o yaml)

# 提取值到变量（去掉引号）
CRYPT_INSTANCE_KEY=$(echo "$BKBASE_CRYPT_KEYS_OUTPUT" | yq '.cryptInstanceKey' | tr -d '"')
CRYPT_ROOT_KEY=$(echo "$BKBASE_CRYPT_KEYS_OUTPUT" | yq '.cryptRootKey' | tr -d '"')
CRYPT_ROOT_IV=$(echo "$BKBASE_CRYPT_KEYS_OUTPUT" | yq '.cryptRootIV' | tr -d '"')

# 用 yq 写入
yq -i "
  .appCode = \"bk_bkdata\" |
  .cryptInstanceKey = \"$CRYPT_INSTANCE_KEY\" |
  .cryptRootKey = \"$CRYPT_ROOT_KEY\" |
  .cryptRootIV = \"$CRYPT_ROOT_IV\"
" environments/custom/keys.yaml
```

## 部署所需开源组件

### Mysql

```bash
cd $INSTALL_DIR/bkbase-helmfile  # 进入 工作目录
helmfile -f 00-mysql.yaml sync
```

### Kafka
```bash
cd $INSTALL_DIR/blueking  # 进入 工作目录
helmfile -f monitor-storage.yaml.gotmpl -l name=bk-kafka sync
```

### VictoriaMetrics

```bash
cd $INSTALL_DIR/bkbase-helmfile  # 进入 工作目录
helmfile -f 00-vm.yaml sync
```

### HDFS

前置条件

- 命名空间必须是 **`bkbase`**。NameNode FQDN 写死在 `values.yaml`：
    - `bkbase-hdfs-namenode-0.hdfs-nm-headless.bkbase.svc.cluster.local`
  - `bkbase-hdfs-namenode-1.hdfs-nm-headless.bkbase.svc.cluster.local`
- ZooKeeper 已存在：`bk-zookeeper.blueking.svc.cluster.local:2181`

拓扑（`architecture: cluster`）：NN ×2 + DN ×3 + JN ×3，`dfs.replication: 3`。

> **提示**
>
> 部署需要10-20分钟

```bash
cd $INSTALL_DIR/bkbase-helmfile  # 进入 工作目录
helmfile -f 00-hdfs.yaml sync
```

### Doris

> **提示**
>
> Doris 的 be / fe 数据卷默认使用集群默认 StorageClass，如需指定其它 StorageClass，参见下文「确认 storageClass」。

调整节点内核参数（也可指定部署节点标签，只调整部分节点）
```bash
for node in $(kubectl get nodes -o=yaml | yq .items[].status.addresses[0].address); do
  echo "Setting vm.max_map_count on $node..."
  ssh "$node" "sysctl -w vm.max_map_count=2000000" || true
  ssh "$node" "sed -i '/^vm.max_map_count/d' /etc/sysctl.conf && echo 'vm.max_map_count = 2000000' >> /etc/sysctl.conf" || true
done
```

部署：
```bash
cd $INSTALL_DIR/bkbase-helmfile  # 进入 工作目录
helmfile -f 00-doris.yaml sync
```

## 配置 coredns

需要在 coredns 注册新的域名，方便其他服务调用。
在中控机执行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
IP1=$(kubectl get svc -A -l app.kubernetes.io/instance=ingress-nginx -o jsonpath='{.items[0].spec.clusterIP}')
./scripts/control_coredns.sh update "$IP1" bkbase.$BK_DOMAIN
./scripts/control_coredns.sh list  # 检查添加的记录。
```

## 部署

> **提示**
>
> 可根据环境性能调整 default.yaml 超时时长。默认已调整至 1800 s

部署 bkbase-v4
```bash
cd $INSTALL_DIR/bkbase-helmfile  # 进入 bkbase 部署目录
touch ./environments/custom/version.yaml
helmfile -f helmfile.yaml sync # 部署

cd $INSTALL_DIR/blueking/  # 进入工作目录
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/add_user_desktop_app.sh -u $BK_DEFAULT_SUPERUSER_BK_USERNAME -a 'bk_bkdata'  # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_bkdata' # 添加默认图标
```

## 验证数据流

部署完 bkbase 后，执行以下命令验证 `核心的指标链路`

```bash
# 本质上就是构造了一个数据，模拟蓝鲸监控调用的流程，然后模拟他们通过 apigw 访问 bkbase 的接口能查到数据
kubectl -n bkbase exec deploy/bkbase-v4-api-deployment -c bkbase-v4-api-container -- ./bkbase_cli install-test vmraw
```

参考输出如下：
```
Creating resources...
2025-09-15T08:34:52.880172Z  INFO clients::api::client: 214: Resp url=http://bkapi.bkce7.bktencent.com/api/bk-base/prod/v4/apply/ status=200 OK text={"result":true,"code":"00","data":null,"message":null,"errors":null,"trace_id":"485fb3fccaeda957dad9ff83815bd041","span_id":""}
Done
Waiting resources to be ready...
2025-09-15T08:34:52.883061Z  INFO controller_client::resource: 138: Wait for kind: DataId ObjectMeta { tenant: "system", namespace: "bkmonitor", name: "bkbase_test_env_vmraw", labels: {}, annotations: {"dataId": "524288", "index0": "524288"} } to be ready
2025-09-15T08:34:54.885977Z  INFO controller_client::resource: 138: Wait for kind: DataId ObjectMeta { tenant: "system", namespace: "bkmonitor", name: "bkbase_test_env_vmraw", labels: {}, annotations: {"dataId": "524288", "index0": "524288"} } to be ready
2025-09-15T08:34:56.888992Z  INFO controller_client::resource: 138: Wait for kind: DataId ObjectMeta { tenant: "system", namespace: "bkmonitor", name: "bkbase_test_env_vmraw", labels: {}, annotations: {"dataId": "524288", "index0": "524288"} } to be ready
2025-09-15T08:34:58.891641Z  INFO controller_client::resource: 138: Wait for kind: DataId ObjectMeta { tenant: "system", namespace: "bkmonitor", name: "bkbase_test_env_vmraw", labels: {}, annotations: {"dataId": "524288", "index0": "524288"} } to be ready
2025-09-15T08:34:58.892349Z  INFO controller_client::resource: 138: Wait for kind: ResultTable ObjectMeta { tenant: "system", namespace: "bkmonitor", name: "bkbase_test_env_vmraw", labels: {}, annotations: {"ResultTableId": "591_bkbase_test_env_vmraw", "index0": "591_bkbase_test_env_vmraw"} } to be ready
2025-09-15T08:34:58.893071Z  INFO controller_client::resource: 138: Wait for kind: VmStorageBinding ObjectMeta { tenant: "system", namespace: "bkmonitor", name: "bkbase_test_env_vmraw", labels: {}, annotations: {"index0": "ResultTable/bkmonitor/bkbase_test_env_vmraw", "index1": "VmStorage/bkmonitor/vm_default"} } to be ready
2025-09-15T08:34:58.893748Z  INFO controller_client::resource: 138: Wait for kind: Databus ObjectMeta { tenant: "system", namespace: "bkmonitor", name: "bkbase_test_env_vmraw", labels: {}, annotations: {"Cluster": "DatabusCluster/bkmonitor/vmraw-1"} } to be ready
Done
Sending test data to Kafka...
Done
Waiting for 5 seconds...
2025-09-15T08:35:04.035265Z  INFO clients::api::client: 214: Resp url=http://bkapi.bkce7.bktencent.com/api/bk-base/prod/v3/queryengine/query_sync/ status=200 OK text={"result":true,"code":"00","data":{"total_records":1,"totalRecords":1,"result_table_scan_range":null,"total_record_size":0,"select_fields_order":[],"device":"vm","cluster":"vm_default","sql":"{result_table_id='591_bkbase_test_env_vmraw'}","result_table_ids":["591_bkbase_test_env_vmraw"],"resource_use_summary":null,"source":null,"list":[{"stats":{"seriesFetched":"1","executionTimeMsec":1},"data":{"resultType":"matrix","result":[{"metric":{"__name__":"test_metric_value","bcs_cluster_id":"BCS-K8S-11111","db":"default","result_table_id":"591_bkbase_test_env_vmraw","src":"127.0.0.1"},"values":[[1757924704,"1"],[1757925304,"1"]]}]},"isPartial":false,"status":"success"}],"bksql_call_elapsed_time":0,"result_schema":[],"timetaken":0.006,"stage_elapsed_time_mills":{"check_forbidden":0,"check_permission":0,"execute_task":2,"check_syntax":0,"match_connector":0,"check_semantic":0,"match_route_rule":0,"match_storage":4},"external_api_call_time_mills":{"bkbase_meta_api":4.38194},"trino_cluster_host":"","bk_biz_ids":[]},"message":null,"errors":null,"trace_id":"80cfbb9d062f7a3b3c9f1eff7e4daa30","span_id":""}
Query result: {"total_records":1,"totalRecords":1,"result_table_scan_range":null,"total_record_size":0,"select_fields_order":[],"device":"vm","cluster":"vm_default","sql":"{result_table_id='591_bkbase_test_env_vmraw'}","result_table_ids":["591_bkbase_test_env_vmraw"],"resource_use_summary":null,"source":null,"list":[{"stats":{"seriesFetched":"1","executionTimeMsec":1},"data":{"resultType":"matrix","result":[{"metric":{"__name__":"test_metric_value","bcs_cluster_id":"BCS-K8S-11111","db":"default","result_table_id":"591_bkbase_test_env_vmraw","src":"127.0.0.1"},"values":[[1757924704,"1"],[1757925304,"1"]]}]},"isPartial":false,"status":"success"}],"bksql_call_elapsed_time":0,"result_schema":[],"timetaken":0.006,"stage_elapsed_time_mills":{"check_forbidden":0,"check_permission":0,"execute_task":2,"check_syntax":0,"match_connector":0,"check_semantic":0,"match_route_rule":0,"match_storage":4},"external_api_call_time_mills":{"bkbase_meta_api":4.38194},"trino_cluster_host":"","bk_biz_ids":[]}
Done
Querying for DD...
2025-09-15T08:35:04.053994Z  INFO clients::api::client: 214: Resp url=http://bkapi.bkce7.bktencent.com/api/bk-base/prod/v4/dd/?bk_app_code=bk_bkdata&bk_app_secret=f6a03dc5-626d-4837-bebe-627b97d37060&bk_username=admin&bkdata_authentication_method=inner&storage=vm&result_table_id=591_bkbase_test_env_vmraw&no_value=true status=200 OK text={"result":true,"code":"00","data":{"metrics":[{"name":"test_metric","update_time":1757924293771,"dimensions":[{"name":"src","update_time":1757924293771,"values":[]},{"name":"bcs_cluster_id","update_time":1757924293771,"values":[]},{"name":"result_table_id","update_time":1757924293771,"values":[]}]}]},"message":null,"errors":null,"trace_id":"51bafb8224faa2fbfcdce80d3d594d21","span_id":""}
DD result: {"metrics":[{"name":"test_metric","update_time":1757924293771,"dimensions":[{"name":"src","update_time":1757924293771,"values":[]},{"name":"bcs_cluster_id","update_time":1757924293771,"values":[]},{"name":"result_table_id","update_time":1757924293771,"values":[]}]}]}
Done
```

## 授权网关权限

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/bk-admin.sh grant $BK_DEFAULT_SUPERUSER_BK_USERNAME gw bk-base
```

# 部署监控日志套餐

## 监控平台

**监控跟 BKBase 相关的场景：**主机性能数据、进程数据、Agent失联告警、进程托管告警。

### 依赖

- bkmonitorbeat：>= 3.71.3653
- 节点管理：>= 2.4.8-pre-alpha.1950

### 启动监控存储服务

请在 **中控机** 执行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
helmfile -f monitor-storage.yaml.gotmpl -l name=bk-consul sync  # 部署监控依赖的存储
```

### 推荐：对接容器管理平台

容器监控功能依赖 **容器管理平台** （BCS），请先完成 [部署容器管理平台](#部署容器管理套餐) 。
```bash
./scripts/config_monitor_bcs_token.sh  # 获取bcs token，写入监控和日志的 custom-values 文件。
```

### 部署前配置

获取 gse slot
```bash
kubectl -n blueking exec deploy/bk-apigateway-dashboard -- curl -s http://bk-gse-cluster:28808/api/v2/cluster/service/register/slot -d '{"bk_plugin_name":"bkmonitorbeat","http_callback":"http://bk-monitor-api/api/v4/bk_gse_slot/","remark":"bkmonitorbeat http callback slot"}'
```

输出结果参考如下：
```
{"code":0,"message":"success","data":{"slot_id":**,"token":"TOKEN-***"}}
```

> **提示**
>
> 命令执行后，也可以到 zk 里面获取对应 token，路径为： `/gse/v2/resource/slot/<slot_id>` 。

配置 gse slot

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
touch environments/default/bkmonitor-custom-values.yaml.gotmpl

gseSlotId=""
gseSlotToken=""

yq -i "
  .monitor.config.gseSlotId=\"$gseSlotId\" |
  .monitor.config.gseSlotToken=\"$gseSlotToken\"
" environments/default/bkmonitor-custom-values.yaml.gotmpl

# 检查结果
yq ".monitor.config.gseSlotId,.monitor.config.gseSlotToken" environments/default/bkmonitor-custom-values.yaml.gotmpl
```

获取基础计算平台 redis 信息
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录

# 提取配置
HOST=$(yq '.ddRedis.host' ../bkbase-helmfile/environments/custom/values.yaml)
PORT=$(yq '.ddRedis.port' ../bkbase-helmfile/environments/custom/values.yaml)
PASSWORD=$(yq '.ddRedis.password' ../bkbase-helmfile/environments/custom/values.yaml)

# 监控 values 配置
yq -i ".config.bkBaseRedisHost = \"$HOST\"" environments/default/bkmonitor-custom-values.yaml.gotmpl
yq -i ".config.bkBaseRedisPort = $PORT" environments/default/bkmonitor-custom-values.yaml.gotmpl
yq -i ".config.bkBaseRedisPassword = \"$PASSWORD\"" environments/default/bkmonitor-custom-values.yaml.gotmpl
```

### 部署监控

部署监控后台和 saas 以及监控数据链路组件：
```bash
helmfile -f 04-bkmonitor.yaml.gotmpl sync
```

### 授权网关权限

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/bk-admin.sh grant $BK_DEFAULT_SUPERUSER_BK_USERNAME gw bk-monitor
```

### 添加桌面图标

在  桌面添加应用，也可以登录后自行添加。同时设置为默认应用，所有新登录的用户都会自动添加此应用到桌面。
```bash
./scripts/add_user_desktop_app.sh -u $BK_DEFAULT_SUPERUSER_BK_USERNAME -a 'bk_monitorv3,bk_fta_solution' # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_monitorv3,bk_fta_solution' # 默认应用
```
### 推荐：容器监控数据上报

容器监控数据由 `bkmonitor-operator` release 采集，它提供了 daemonset 工作负载，在所有 k8s node （包括 master ）运行。数据上报由这些主机的 gse-agent 完成，故请先在 “节点管理” 中完成 agent 安装并确保状态正常。
```bash
helmfile -f 04-bkmonitor-operator.yaml.gotmpl sync  # 部署 k8s operator 提供容器监控数据
```

## 日志平台

注：新版本日志强依赖 elasticsearch 的状态为 `green`。否则会导致索引轮转失败。

### 配置 ElasticSearch

>**提示**
为了快速部署，我们默认使用了蓝鲸共享的 `bk-elasticsearch` 单副本集群。 建议你自备多副本集群，并根据采集的原始日志量配置充足的存储。

目前由监控统一定时创建 ElasticSearch 索引，每 10 分钟执行一次。如果 es 自动创建了 `write_` 开头的索引，则会导致搜索时找不到预期的索引，因此需要禁止此行为。
可以在 **中控机** 执行如下命令配置蓝鲸预置 es 服务：
```bash
# elastic 密码已随机化，从凭据文件中读取
cd $INSTALL_DIR/blueking/  # 进入工作目录
elastic_password=$(yq .elasticsearch.password environments/default/credentials-values.yaml)

kubectl exec -it -n blueking bk-elastic-elasticsearch-master-0 -- curl -X PUT -u elastic:$elastic_password http://127.0.0.1:9200/_cluster/settings -H 'Content-Type: application/json' -d '{"persistent":{"action":{"auto_create_index":"-write_*,*"}}}'
```
>**提示**
如果已经自动创建了 write_ 开头的索引，可以使用如下命令删除（密码请替换为上一步读取的 `$elastic_password`）：
```bash
kubectl exec -it -n blueking bk-elastic-elasticsearch-master-0 -- curl -u elastic:$elastic_password -X DELETE 'http://localhost:9200/write_*'
```

### 推荐：对接容器管理平台

之前在部署监控时已经写过配置文件了。可以检查下：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
yq e '.configs.bcsApiGatewayToken' environments/default/bklog-search-custom-values.yaml.gotmpl
```
如果显示 `null`，请先 **部署监控平台** 并 **启用容器监控**。
### 部署日志采集器

`bklog-collector` release 定义了 CR： `bklogconfigs.bk.tencent.com`，并提供了 daemonset 工作负载，在所有 k8s node （包括 master ）运行。日志上报经由这些主机的 gse-agent 传递，故请先在 “节点管理” 中完成 agent 安装并确保状态正常。
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
helmfile -f 04-bklog-collector.yaml.gotmpl sync
```
如果启动失败，请在节点管理中检查 k8s 各 node 上的 GSE Agent 状态是否正常。

### 部署前配置

请根据自己环境 ES 副本数来修改采集项默认分片数和副本分片数（可选）

如果使用的是蓝鲸部署自带的 Elasticsearch 则可以忽略以下配置：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
touch environments/default/bklog-search-custom-values.yaml.gotmpl

BKAPP_ES_SHARDS=1 # 分片数
BKAPP_ES_REPLICAS=0 # 副本分片数

yq e '.extraEnvVars = [
  {"name": "BKAPP_ES_REPLICAS", "value": "'${BKAPP_ES_REPLICAS}'"},
  {"name": "BKAPP_ES_SHARDS", "value": "'${BKAPP_ES_SHARDS}'"}
]' -i environments/default/bklog-search-custom-values.yaml.gotmpl
```

注意：上面 extraEnvVars 列表会覆盖默认的 values 配置，需要将其他的环境变量同时加进去。

### 部署日志平台

>**提示**
请先确保 **监控平台** 正常运行，才能继续部署日志平台。

请在 **中控机** 执行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
helmfile -f 04-bklog-search.yaml.gotmpl sync  # 部署
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/add_user_desktop_app.sh -u $BK_DEFAULT_SUPERUSER_BK_USERNAME -a 'bk_log_search' # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_log_search' # 默认应用
```

### 授权网关权限

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
./scripts/bk-admin.sh grant $BK_DEFAULT_SUPERUSER_BK_USERNAME gw bk-log-search
```

### 访问日志平台

需要配置域名 `bklog.$BK_DOMAIN`，操作步骤已经并入《部署步骤详解 —— 后台》 文档 的 “[配置用户侧的 DNS](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/manual-install-bkce.md#hosts-in-user-pc)” 章节。
配置成功后，即可在桌面打开 “日志平台” 应用了。
此时位于 “检索” 界面，如果左上角 “索引集” 下拉列表为空。可以：
- 启用蓝鲸各平台预置的日志采集项1. 完成下文的 “蓝鲸各平台容器日志上报” 章节。
- 采集主机日志1. 在节点管理中，为待采集主机安装 `bkunifylogbeat` 插件。
	2. 在日志平台的 “管理” —— “日志采集” 界面添加采集项。
- 采集容器环境日志 （需要完成 “对接容器管理平台” 章节）- 蓝鲸集群（BCS-K8S-00000）1. 完成 “部署容器日志采集器” 章节。
		2. 在日志平台的 “管理” —— “日志采集” 界面添加采集项。
	- 其他集群1. TODO 其他集群容器日志采集步骤。


### 日志提取链路

开启步骤：
1. 通过脚本授权为 `django admin`。
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/bk-admin.sh su $BK_DEFAULT_SUPERUSER_BK_USERNAME log
```
2. 访问日志平台主页 `bklog.${BK_DOMAIN}/`，点击管理即可看到 `提取链路管理` 选项。
3. 新增提取链路。

### 日志归档

参考文档 [日志归档](https://bk.tencent.com/docs/markdown/ZH/LogSearch/4.7/UserGuide/ProductFeatures/tools/log_archive.md)

### 更多功能

参考文档 https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/install-co-suite.md
