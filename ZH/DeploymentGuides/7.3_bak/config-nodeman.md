# 配置节点管理及安装 Agent

完成[基础套餐后台](manual-install-bkce.md)与[SaaS 部署](manual-install-saas.md)后操作。全新部署使用节点管理 3.0（`bk-nodemgr`）安装 Agent、配置 Proxy 和管理插件，不使用旧版节点管理页面。

## 部署监控平台依赖的节点管理后端（`bk-nodeman`）

监控平台仍依赖 `bk-nodeman` 的后端接口，使用默认配置部署，不开启旧版前端或 SaaS，也不往旧版后端上传 Agent、Proxy 或整套插件包。

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
helmfile -f base-blueking.yaml.gotmpl -l name=bk-nodeman sync &&
  kubectl -n blueking rollout status deployment/bk-nodeman-backend-api
```

<a id="upload-nodeman-bkmonitorbeat"></a>

### 单独上传 `bkmonitorbeat`

确认 `bk-nodeman` 后端就绪后，在中控机下载与本次部署配套的 `bkmonitorbeat` 插件包。若 `$INSTALL_DIR/gse2/plugins/bkmonitorbeat.tgz` 已有配套版本，可跳过下载。然后在 `$INSTALL_DIR/blueking` 单独执行上传：

```bash
bkdl-7-devel.sh -r latest bkmonitorbeat
```

```bash
./scripts/setup_bkce7.sh -u plugin bkmonitorbeat
```

确认脚本输出 `uploaded new gse_plugin: bkmonitorbeat.tgz`。若提示找不到后端 Pod 或上传失败，先排查后端就绪状态和插件包，再重试。这条命令只向 `bk-nodeman` 上传指定包，不会将它安装到主机，也不替代下文[节点管理 3.0 的组件包上传](#download-nodemgr-packages)。两处使用同一份下载包，不必重复下载。

<a id="deploy-nodemgr"></a>

## 部署节点管理 3.0

<a id="register-gse-slot" name="register-gse-slot"></a>

### 注册 GSE 消息槽

仅在确认 `bk-nodemgr-relay` 尚未注册消息槽时，才在中控机执行以下命令。返回结果包含槽位 token，请在同一个受控终端完成后续配置，不要复制完整响应到共享日志。如果已注册、注册结果不确定，或退出终端后丢失了变量，请先[找回已有消息槽](#recover-gse-slot)，不要直接重跑注册命令。

```bash
NODEMGR_SLOT=$(kubectl -n blueking exec deploy/bk-apigateway-dashboard -c bk-apigateway-dashboard -- \
  curl -fsS http://bk-gse-cluster:28808/api/v2/cluster/service/register/slot \
  -H 'Content-Type: application/json' \
  -d '{"bk_plugin_name":"bk-nodemgr-relay","http_callback":"http://bk-nodemgr-backend:28104/api/v3/proxy","remark":"bknodemgr relay slot"}')
```

确认注册成功后，在同一个终端更新自定义配置。配置成功后，槽位 ID 和 token 已保存在 `environments/default/bknodemgr-custom-values.yaml.gotmpl`，后续不依赖这些临时变量：

```bash
(
  set -e
  NODEMGR_SLOT_ID=$(jq -er 'select(.code == 0) | .data.slot_id | select(type == "number")' <<< "$NODEMGR_SLOT")
  NODEMGR_SLOT_TOKEN=$(jq -er 'select(.code == 0) | .data.token | select(type == "string" and length > 0)' <<< "$NODEMGR_SLOT")
  export NODEMGR_SLOT_ID NODEMGR_SLOT_TOKEN
  umask 077
  touch environments/default/bknodemgr-custom-values.yaml.gotmpl
  chmod 600 environments/default/bknodemgr-custom-values.yaml.gotmpl
  yq -i '.backend.config.gse.pluginSlotID = env(NODEMGR_SLOT_ID) |
    .backend.config.gse.pluginSlotToken = strenv(NODEMGR_SLOT_TOKEN)' environments/default/bknodemgr-custom-values.yaml.gotmpl
)
unset NODEMGR_SLOT
```

<a id="recover-gse-slot"></a>

#### 找回已有消息槽

1. **先检查已有配置。** 如果 `environments/default/bknodemgr-custom-values.yaml.gotmpl` 已保存 `backend.config.gse.pluginSlotID` 和 `backend.config.gse.pluginSlotToken`，沿用这组值即可，不需要恢复 Shell 变量。
2. **未保存配置时，从 GSE 使用的 ZooKeeper 查找。** 以下是内置 ZooKeeper 的客户端入口；使用外部 ZooKeeper 时，连接 GSE 实际配置的实例。`/gse` 受 ACL 保护，请由有读取权限的管理员使用获授权的 GSE ZooKeeper 凭据登录；ZooKeeper 认证凭据不是消息槽 token。

   ```bash
   kubectl -n blueking exec -it bk-zookeeper-0 -- zkCli.sh
   ```

3. 在已认证的 ZooKeeper 客户端执行 `ls /gse/v2/resource/slot`，列出槽位 ID。如果已知原 ID，可直接查询该记录。将以下命令中的 `<槽位 ID>` 换成实际数字：

   ```text
   get /gse/v2/resource/slot/<槽位 ID>
   ```

   根据插件名 `bk-nodemgr-relay` 和该环境的回调地址确认是原槽位；默认回调为 `http://bk-nodemgr-backend:28104/api/v3/proxy`。使用该节点名对应的数字 ID 与同一条记录里的 token，不要从不同记录拼接。如果有多条匹配或无权读取，先请管理员核对，不要选最新 ID 或重新注册。

4. 将找回的 ID 和 token 分别写回 `backend.config.gse.pluginSlotID`（数字）和 `backend.config.gse.pluginSlotToken`（字符串），保留文件中的其他配置，并将文件权限设为 `0600`。只在受控终端查看或录入 token，不要将记录原文或 token 写到共享日志、命令历史或 Git。ZooKeeper 只用于只读查询，不要修改槽位记录。

### 配置默认直连网络单元

参考文档：[新环境配置默认直连网络单元（defaultDirectUnit）](https://github.com/TencentBlueKing/bk-nodemgr/blob/master/docs/operation/installation/default_direct_unit.md#%E6%96%B0%E7%8E%AF%E5%A2%83%E9%85%8D%E7%BD%AE%E9%BB%98%E8%AE%A4%E7%9B%B4%E8%BF%9E%E7%BD%91%E7%BB%9C%E5%8D%95%E5%85%83defaultdirectunit)

新环境安装时，如果**默认管控区域（id=0）内存在可直接访问管控面的节点**（即节点与 GSE 接入层之间没有网络隔离），需要在默认管控区域下提供一个**直连网络单元**（`is_direct=true`），否则默认管控区域内的 Agent 安装与管控通道建立会失败。

在中控机执行以下命令，自动读取 GSE 三种服务 Pod 所在节点的 IP，写入 `environments/default/bknodemgr-custom-values.yaml.gotmpl`：

```bash
cd "$INSTALL_DIR/blueking"
touch environments/default/bknodemgr-custom-values.yaml.gotmpl
export BK_GSE_TASK_IP=$(kubectl -n blueking get pod -l app=gse-cluster -o jsonpath='{.items[0].status.hostIP}')
export BK_GSE_FILE_IP=$(kubectl -n blueking get pod -l app=gse-file    -o jsonpath='{.items[0].status.hostIP}')
export BK_GSE_DATA_IP=$(kubectl -n blueking get pod -l app=gse-data    -o jsonpath='{.items[0].status.hostIP}')
yq e -i '
  .backend.config.networkUnit.defaultDirectUnit.enabled = true |
  .backend.config.networkUnit.defaultDirectUnit.name = "default" |
  .backend.config.networkUnit.defaultDirectUnit.clusterEndpoints = [ strenv(BK_GSE_TASK_IP) + ":28668" ] |
  .backend.config.networkUnit.defaultDirectUnit.fileEndpoints    = [ strenv(BK_GSE_FILE_IP) + ":28925" ] |
  .backend.config.networkUnit.defaultDirectUnit.dataEndpoints    = [ strenv(BK_GSE_DATA_IP) + ":28625" ]
' environments/default/bknodemgr-custom-values.yaml.gotmpl

# 检查输出
yq '.backend.config.networkUnit.defaultDirectUnit' environments/default/bknodemgr-custom-values.yaml.gotmpl
```

预期输出：

```yaml
enabled: true
name: "default"
clusterEndpoints:
  - 10.0.0.x:28668
fileEndpoints:
  - 10.0.0.x:28925
dataEndpoints:
  - 10.0.0.x:28625
```

上述命令对每种服务只取第一个 Pod 所在节点的 IP。如果 GSE 服务前有负载均衡，或同类 Pod 分布在多个节点上，应将端点调整为为该服务规划的可达地址和端口。

### 首次部署

先部署 `bk-nodemgr`，让 Kubernetes 调度文件服务，无需预先指定节点。

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-nodemgr sync
kubectl -n blueking rollout status deployment/bk-nodemgr-file
```

部署成功后，将「节点管理 3.0」设为蓝鲸默认桌面应用，并为平台管理员添加图标：

```bash
./scripts/set_desktop_default_app.sh -a 'bk_nodemgr'
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_nodemgr'
```

### 固定文件服务所在节点

文件服务默认使用宿主机网络；Pod 换节点时，默认下载地址也会变化。首次部署完成后，确认 `bk-nodemgr-file` 只有一个 Pod 且已就绪，再将其绑定到当前节点。无需手动输入节点名。

```bash
(
  set -e
  node_nodemgr_file=$(kubectl -n blueking get pods -l app=nodemgr-file -o jsonpath='{.items[0].spec.nodeName}')
  test -n "$node_nodemgr_file"
  hostname_nodemgr_file=$(kubectl get node "$node_nodemgr_file" -o jsonpath='{.metadata.labels.kubernetes\.io/hostname}')
  test -n "$hostname_nodemgr_file"
  yq -i ".file.nodeSelector.\"kubernetes.io/hostname\" = \"$hostname_nodemgr_file\"" environments/default/bknodemgr-custom-values.yaml.gotmpl
  helmfile -f base-blueking.yaml.gotmpl -l name=bk-nodemgr sync
)
kubectl -n blueking rollout status deployment/bk-nodemgr-file
kubectl -n blueking get pods -l app=nodemgr-file -o wide
```

确认同步成功，且 Pod 已就绪、`NODE` 仍为原节点，再上传组件包。安装 Agent 前，确认目标主机能访问文件服务的下载地址和端口（默认 `28203`）。

### 授予节点管理系统管理员

节点管理 3.0 部署成功，且权限模型同步任务 `bk-nodemgr-bkiamv4-sync` 已完成后，确认权限中心 4.0 已注册系统 `bk_nodemgr`，再为平台管理员授予该系统的管理员权限。仅部署 `bk-nodeman` 后端不需要给旧版另行授予系统管理员。

```bash
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bk_nodemgr
```

### 配置网关授权

网关管理员用于维护 API 网关，不等同于权限中心的系统管理员。`gw ALL` 会授予脚本在当前环境中匹配到的全部网关的管理员权限，**不只限于节点管理相关网关**。如果只需维护节点管理网关，请将 `ALL` 替换为在 API 网关中查到的实际网关名；所需网关均已授权时，无需重复执行。

```bash
source "$HOME/.config/blueking/env.sh"
./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" gw ALL
```

<a id="download-nodemgr-packages"></a>

### 上传各类组件包

上传前先确认所需物料。`gse_agent` 是纳管主机必需的 GSE Agent 安装包，用于作业执行、文件分发和数据上报。`gse_proxy` 是 GSE Proxy 安装包，仅在需要跨网纳管时，与 `bk-nodemgr-relay` 一起准备。

| 插件包名 | 用途 | 何时准备 |
| --- | --- | --- |
| `bkmonitorbeat` | 采集主机等监控指标，支持多协议采集和可用性拨测。 | 使用蓝鲸监控采集主机指标或进行拨测时。 |
| `bkunifylogbeat` | 采集主机上的日志文件并上报。 | 使用蓝鲸日志平台采集主机日志时。 |
| `bk-collector` | 接收应用上报的调用链（Trace）、指标和日志，支持 OpenTelemetry（OTLP）、Jaeger、Zipkin 等协议。 | 应用接入 APM 或需要通过该采集器接收遥测数据时。 |
| `bk-nodemgr-relay` | 运行在 Proxy 节点上，提供跨网安装跳板、HTTP 下载和回调转发。 | 跨网纳管时，与 `gse_proxy` 一起准备；纯直连不需要。 |

在中控机下载与基础后台发行版配套的组件包。以下示例包含 Agent 和三个采集插件，可去掉不需要的采集插件；若前面已下载配套的 `bkmonitorbeat`，也可从下载命令中去掉它，上传时仍会使用已有包。节点管理 3.0 需逐个指定独立插件包，不使用 7.2 的 `gse_plugins_freq` 等旧版合集。

<!-- TODO(发布前): 将节点管理 3.0 物料的下载命令切换为正式的 bkdl-7.3-stable.sh，并核对制品别名。 -->

```bash
bkdl-7-devel.sh -r latest gse_agent bkmonitorbeat bkunifylogbeat bk-collector
# 需跨网纳管时执行：
# bkdl-7-devel.sh -r latest gse_proxy bk-nodemgr-relay
```

核对 Agent 位于 `$INSTALL_DIR/gse2/agents/`，Proxy 位于 `gse2/proxy/`，独立插件位于 `gse2/plugins/`。配套证书见[准备 GSE 证书](custom-values.md#prepare-gse-cert)。若本环境的证书包包含 `cert_encrypt.key`，将它与配套证书一同保存在 `environments/default/cert/`。上传脚本会把它打入 `gse-cert.tgz`，请限制原文件和证书包的读取权限。

在中控机上传组件包到节点管理 3.0：

```bash
cd "$INSTALL_DIR/blueking"
./scripts/setup_bkce7.sh -u nodemgr_packages
```

上传成功时，输出类似如下。示例包含跨网纳管所需的 Proxy 和 Relay；仅直连时不会列出这两项。成功数量取决于本次导入的组件包。

```text
============================================================
summary: 7 success, 0 failed
successful files:
  - /bk-nodemgr/file/packages/cert/gse-cert.tgz
  - /bk-nodemgr/file/packages/agent/gse_clients.tgz
  - /bk-nodemgr/file/packages/server/gse_proxy.tgz
  - /bk-nodemgr/file/packages/plugin-v2/bkmonitorbeat.tgz
  - /bk-nodemgr/file/packages/plugin-v2/bkunifylogbeat.tgz
  - /bk-nodemgr/file/packages/plugin-v3/bk-collector.tgz
  - /bk-nodemgr/file/packages/plugin-v3/bk-nodemgr-relay.tgz
failed files:
============================================================
[INFO] uploaded new gse packages
```

确认导入统计为 `0 failed`，且本次需要的包都在 `successful files` 中。在节点管理中核对已上传的 Agent、Proxy 和插件版本及可用状态。若提示找不到文件服务 Pod、跳过必需制品或导入失败，不要仅凭脚本退出码判定成功。上传成功只表示包可用，插件仍需按实际需求下发到目标主机。

## 按需配置跨网 Proxy

跨网纳管时，先确认 Proxy 所在网段可达 GSE、节点管理回调地址和物料下载入口，目标主机只需访问规划给该区域的 Proxy 和安装入口。不要把容器内部 DNS 名称作为跨网地址，也不要为了安装扩大到全网放行。

1. 按[节点管理 3.0 物料说明](#download-nodemgr-packages)准备目标架构的 Proxy、Agent 和 Relay。在对应网络单元中配置 Proxy。
2. 在控制台先安装一台 Proxy，核对任务日志、Proxy 在线及其到上游的连接。下载失败时从 Proxy 所在网络检查实际 URL、端口和证书。
3. 再在同一区域安装一台 Agent，验证主机在线、上报及一个实际采集插件。两端都通过后再扩大范围。3.0 网络单元和 Relay 字段以本发行版界面提供的配置为准。

## 安装和验收 Agent

**蓝鲸 Kubernetes 集群的所有节点都必须安装并运行 GSE Agent，包括控制平面节点（control-plane）和全部工作节点（worker）。** 即使某台控制平面节点有污点、不运行普通业务 Pod，也不能跳过。新增或替换节点时同样要补装并验收。

安装可任选一种方式：**推荐在节点管理 3.0 页面安装**；如需从中控机批量提交，也可以使用脚本。

安装前，用 `kubectl get nodes -o wide` 核对集群节点及内网 IP，用 `kubectl -n blueking get pods -l app=nodemgr-file -o wide` 确认文件服务所在节点。确认节点管理能通过 SSH 登录目标主机，目标主机能访问安装包下载地址、回调地址和 GSE 端点。

**全新环境建议分两批：** 先安装文件服务所在节点的 Agent，确认其在直连管控单元内在线，且登记 IP 与文件服务公布的 IP 一致，再安装其余节点。通过 GSE 下发插件依赖该节点的 Agent 已在线；首批如有插件未装好，待发包条件满足后再补装。

### 方式一：在页面安装（推荐）

1. 按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)将 `nodemgr.<主域名>` 解析到平台入口，从蓝鲸桌面打开节点管理 3.0，进入左侧「节点 → Agent」，点击「安装 Agent」。
2. 选择「远程安装」，填写归属业务、管控区域、管控单元和主机信息。直连节点选择默认管控区域下的直连管控单元；主机信息按实际情况填写内网 IP、操作系统、SSH 登录 IP、端口、账号和认证信息。批量添加主机时可使用「导入」。

   ![节点管理 3.0 的 Agent 远程安装表单](../../NodeMgr/3.0/UserGuide/Feature/assets/feat-agent-install.png)

3. 点击「去安装」，在安装预览中确认目标主机后提交。到任务页面查看每台主机的安装结果；失败时先查看该主机的安装日志。

详细操作见[安装 Agent（直连管控单元）](../../NodeMgr/3.0/UserGuide/QuickStart/DirectUnitInstallAgent.md)。

### 方式二：在中控机用脚本安装

> **脚本不支持使用 SSH 私钥登录目标主机**（`-k` / `--key-file` 已移除）。如果目标主机只允许私钥登录，请使用上面的页面方式，选择「远程安装」，将认证方式设为「密钥」。

在中控机的 `$INSTALL_DIR/blueking` 目录运行 `./scripts/bk-install-nodemgr-agent.sh -h` 查看完整帮助，按实际环境填写参数后执行脚本。常用参数如下：

- **目标主机（二选一）**：`-H` 指定内网 IP，多个 IP 用逗号分隔；`-f` 指定主机清单文件，每行一个内网 IP。
- **安装位置**：`-b` 指定业务 ID（使用安装前检查时必须指定），`--networkunit-id` 指定管控单元 ID，建议显式指定目标单元。
- **SSH 登录**：`-u` 指定登录用户（默认 `root`），`-p` 指定端口（默认 `22`）。密码登录时，建议通过 `--password-file` 指定权限为 `0600` 的密码文件，脚本使用首行，不在命令行写密码。登录参数不同的主机分开提交。
- **安装前检查**：建议加 `--precheck`；如只检查、不发起安装，用 `--check-only`。首批只安装 Agent 时加 `--no-pre-plugins`。
- **任务详情入口**：脚本默认从部署配置获取节点管理页面的协议和域名。使用自定义入口时，用 `--nodemgr-url` 指定节点管理页面根地址，不要填写 API 网关地址。

单台主机安装成功时的参考输出（仅展示关键行，域名和工作流 ID 为示例）：

```text
待安装主机数: 1
已发起安装，workflow_id=wf:0123456789abcdef0123456789abcdef
wf:0123456789abcdef0123456789abcdef
任务流 wf:0123456789abcdef0123456789abcdef 状态: success
任务详情地址: https://nodemgr.bkce7.bktencent.com/#/node-manager/history/detail/wf%3A0123456789abcdef0123456789abcdef?active=node
```

`已发起安装` 仅表示平台接受了请求，不代表安装完成。拿到工作流 ID 后，脚本在结束前输出任务详情地址，安装失败、轮询超时或使用 `--no-wait` 时也会输出。可打开该地址查看每台主机的任务结果和日志；如果部署包中的脚本尚不支持输出地址，或无法生成地址，可在节点管理的「任务历史」中按工作流 ID 查找。

### 逐台验收

1. 在节点管理查看逐台主机的任务结果；脚本方式可按输出的工作流 ID 回查。请求受理或轮询超时都不代表安装成功。任务失败或未完成时，先查看任务详情，不要直接重提整批。
2. 用 `kubectl get nodes -o wide` 的节点与内网 IP 对照节点管理，逐台确认 **Agent 在线**，没有遗漏控制平面或工作节点。若部署监控或日志采集，再按其要求检查每个采集节点上的 GSE 数据上报 socket（默认 `/var/run/gse/ipc.state.report`）。
3. 安装并确认所需插件运行，最后通过监控或日志平台查询实际数据。Agent 在线不等于插件已运行，也不等于采集数据已入库。

## 安装后查看目标主机上的 Agent 和插件

以下以 Linux 默认 GSE 环境 `gse` 为例，路径均指**目标主机**而非中控机。若修改过 GSE 环境标识或安装路径，以节点管理的 `gseDeployConfs`、Agent 配置和插件进程信息为准。

### Agent 目录

```text
/usr/local/gse/agent/
├── bin/
│   └── gse_agent          # Agent 可执行文件
├── etc/
│   ├── gse_agent.conf     # Agent 主配置
│   ├── .proc              # 运行时文件，不要手动编辑
│   └── .task              # 运行时文件，不要手动编辑
├── cert/                  # 通信证书
└── lib/                   # 库文件、插件通信 socket 等
```

常见 Agent 日志目录为 `/var/log/gse/`，可查看 `bk-gse-agent-system.*` 和 `bk-gse-agent-business.*`。安装工作目录默认为 `/tmp/bknm/`。若自定义了 `gse.env`，请按实际环境标识核对数据上报 socket `/var/run/<环境标识>/ipc.state.report` 和主机标识文件 `/var/lib/<环境标识>/host/hostid`。默认标识为 `gse`。

### V2 与 V3 插件目录及运行限制

两代插件的安装目录和 GSE 托管命名空间不同。查看插件进程或切换 `bk-collector` 前，请先阅读 [7.3 特性：V2 与 V3 插件目录](features.md#nodemgr-plugin-v2-v3)，确认对应的目录和同机运行限制。

### 查看运行中的进程

在目标主机上执行以下只读命令，查看 Agent 和常见插件的进程，以及每个进程实际运行的可执行文件：

```bash
ps -eo pid,ppid,user,comm | awk 'NR == 1 || $4 ~ /^(gse_agent|bkmonitorbeat|bkunifylogbeat|bk-collector)$/'
for name in gse_agent bkmonitorbeat bkunifylogbeat bk-collector; do
  for pid in $(pgrep -x "$name"); do
    exe=$(readlink "/proc/$pid/exe") || continue
    printf '%s (PID %s): %s\n' "$name" "$pid" "$exe"
  done
done
```

`gse_agent` 是主机管控进程，其余是按需安装、由 GSE 托管的插件进程。支持同机共存的插件（如 `bkmonitorbeat`）可能出现同名的 V2 和 V3 进程。此时按 PID 和可执行文件路径区分正在运行的实例，再到节点管理核对插件类型、版本和运行状态。目录或 PID 文件存在不代表插件正在运行或正常上报。插件启停、重装和配置变更请在[插件管理](../../NodeMgr/3.0/UserGuide/Feature/Plugin.md)中操作，不要直接修改下发的配置。
