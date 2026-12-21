# 可选：启用密钥管理服务（KMS）

本页适用于社区版全新部署。KMS 默认关闭。启用后，已接入的业务在部署时将凭据录入 BK-KMS，由 OpenBao 保存，External Secrets Operator（下文简称 ESO）同步为 Kubernetes Secret，供工作负载使用。中控机仍须保管原始凭据和初始化材料。

<a id="enable-kms"></a>

## 首次准备凭据前启用

- [快速部署](install-bkce.md)时，将下方配置合并到 `--base-config` 指定的 `~/blueking-base.yaml`。如果已经准备好 `environments/default/custom.yaml`，直接修改该文件，省略 `--base-config`。
- [分步部署](custom-values.md#prepare-credentials)时，将下方配置合并到 `environments/default/custom.yaml`，然后再运行 `prepare_credentials.sh --init`。脚本会按开关准备制品库等模块仅在启用 KMS 时才生成的密钥。
- 已有业务或已生成凭据的环境，请先核对原凭据、数据和迁移方案。不要直接切换开关、删除文件或更改已有 OpenBao 的 release 名称。

```yaml
kms:
  enabled: true
  debug: false
  bkKms:
    apigwSync: true
```

各开关使用 YAML 布尔值。保留默认的 `apigwSync: true`，首次安装暂缓网关同步由命令参数控制。`debug: true` 会输出含明文的凭据声明，且跳过字段清理。切回 `false` 后重新部署也不会清除历史日志或旧 Helm 修订中的明文。请限制部署目录、日志、Helm 历史及 Secret 的访问权限。

以 `7.3.0-tenant-alpha.106` 为例，基础后台接入了制品库、认证服务、API 网关、权限中心 4.0、用户管理、管控平台、配置平台和作业平台。密钥管理覆盖范围以各 release 的凭据声明为准。当前配置平台和作业平台的声明提供 `scrub` 字段清理规则。关闭调试后，其他配置、部署日志和数据库迁移参数仍可能含有敏感值。

### 检查集群和部署包

在中控机的 `$INSTALL_DIR/blueking` 目录执行。下文沿用默认命名空间 `blueking`。先确认集群和存储规划，再检查安装命令是否包含 `install-deps`、`install-app`、`sync-apigw`。

```bash
cd "$INSTALL_DIR/blueking"
kubectl config current-context
kubectl get storageclass
kubectl get crd -o name | awk '/external-secrets[.]io$/'
helm list -A
bash scripts/kms_ops.sh --help
```

- OpenBao 默认使用 3 个 Raft 副本，每个申请 10 GiB 的持久卷。`kms.openbao.storageClass` 留空时使用默认存储类。确保至少 3 个副本可调度并有足够的卷。保留默认 KV v2 挂载点 `secret`。
- ESO 默认安装集群级 CRD、webhook 和 RBAC。控制器可跨命名空间管理 Secret、请求服务账号令牌。已有 ESO 或相关 CRD 时，先核对归属、版本与共用情况，避免重复安装或接管其他应用的资源。
- 默认状态目录为 `$HOME/.bkhelmfile/kms/blueking/bk-openbao`，由 OpenBao 命名空间和 release 名决定，不区分集群。同一账号管理多套集群时，分别设置 `kms.stateDir`，使用仓库和部署包以外的独立绝对路径，不使用符号链接。

`base-kms.yaml.gotmpl` 读取本地的 `charts/openbao-版本.tgz`、`charts/external-secrets-版本.tgz` 和 `charts/bk-kms-版本.tgz`。安装脚本不会自动下载这三个包。按[仓库配置](custom-values.md#configure-repositories)添加配套的 `blueking` 仓库。以下命令核对版本清单和自定义配置，仅在缺少 BK-KMS 时下载指定版本。首次快装若使用其他配置文件，请将 `~/blueking-base.yaml` 换为实际路径。

```bash
(
  set -euo pipefail
  config=environments/default/custom.yaml
  if [[ ! -f "$config" ]]; then config=~/blueking-base.yaml; fi
  test -s "$config"
  versions=(environments/default/version.yaml)
  if [[ -f environments/default/version-tenant.yaml ]]; then
    versions+=(environments/default/version-tenant.yaml)
  fi
  versions+=("$config")
  for chart in openbao external-secrets bk-kms; do
    version=$(CHART="$chart" yq ea -er '. as $item ireduce ({}; . * $item) |
      .version[strenv(CHART)]' "${versions[@]}")
    file="charts/$chart-$version.tgz"
    if [[ "$chart" == bk-kms && ! -e "$file" ]]; then
      helm repo update blueking
      helm search repo blueking/bk-kms --versions --devel
      helm pull blueking/bk-kms --version "$version" --destination ./charts
    fi
    test -s "$file" || { printf '缺少配套 Chart：%s\n' "$file" >&2; exit 1; }
    actual=$(helm show chart "$file" | yq -r '[.name, .version] | @tsv' -)
    [[ "$actual" == "$chart"$'\t'"$version" ]] || { echo "Chart 版本不符，检查 $file" >&2; exit 1; }
    printf '%s\n' "$actual"
  done
)
```

确认输出中的名称和版本与清单一致。若未找到配套版本，先补齐发行包或向发布方确认兼容版本。不要将其他版本的文件改名使用。此时可返回[快速部署](install-bkce.md)或[分步准备凭据](custom-values.md#prepare-credentials)。

<a id="install-kms"></a>

## 安装顺序

**快装会自动执行以下阶段。** 使用 `setup_bkce7.sh -i base` 时，无需另行执行分步命令。完成后直接[验收](#verify-kms)。分步部署时，按下面两个时点穿插执行，不能在第 1 层前直接执行 `kms_ops.sh install` 或整份 Helmfile 的 `sync`。

### 分步部署，在第 1 层前安装

完成[存储服务部署或对接](storage-services.md)，确认 MongoDB 7 和 etcd 可用。默认使用共享 MongoDB 7 的 `kms` 数据库和 `bk-etcd-headless:2379`。使用外部服务时先核对 `kms.bkKms.mongodb`、`kms.bkKms.etcd` 和初始化账号的授权。执行以下命令，确认列出了 `bk-openbao`、`bk-external-secrets` 和 `bk-kms`。

```bash
helmfile -f base-kms.yaml.gotmpl list
```

先安装依赖。脚本会生成或校验 BK-KMS 业务密钥，准备并发布 TLS Secret，安装 OpenBao 和 ESO，初始化、解封并组建 Raft 集群，配置 KV v2 和 Kubernetes 认证，最后检查依赖。

```bash
bash scripts/kms_ops.sh install-deps
```

依赖检查通过后，先安装 BK-KMS 服务。部署钩子会同步 MongoDB 用户。首次安装临时跳过网关同步，不修改 `custom.yaml` 中的开关。

```bash
bash scripts/kms_ops.sh install-app --no-apigw-sync
```

等 manager、apiserver 就绪且健康检查通过，再[部署第 1、2 层后台](manual-install-bkce.md#first-layer)。第 1 层的内置网关同步完成后才能部署权限中心。

<a id="sync-kms-apigw"></a>

### 分步部署，在第 2 层后同步网关

创建服务虚拟用户、启用网关与权限中心 4.0 对接并重新部署 API 网关后，确认 Dashboard 已就绪，本次网关的后置迁移及内置网关同步 Job 均已成功。执行以下命令同步 BK-KMS 网关。

```bash
bash scripts/kms_ops.sh sync-apigw
```

脚本核对网关初始化状态和 `bk-kms` 的 JWT 公钥，重新同步 BK-KMS，检查本次网关同步 Job 及 `prod` 环境中的发布版本和资源。成功后继续[第 3、4 层部署](manual-install-bkce.md#third-layer)。

<a id="verify-kms"></a>

## 检查服务和业务凭据

先核对触发条件。`kms.enabled` 为 `false` 时脚本会跳过操作，`kms.bkKms.apigwSync` 为 `false` 时跳过网关同步及检查。看到 `skipped` 时应先核对配置，不要只凭命令返回成功判断已经安装。

```bash
helmfile -f base-kms.yaml.gotmpl list
bash scripts/kms_ops.sh check --scope all
```

排查时把 `all` 换成下表的范围，可单独复查对应阶段。

| 范围 | 通过条件 |
| --- | --- |
| `deps` | OpenBao 各节点已解封、就绪并属于同一集群，Raft 投票成员符合配置且只有一个主节点。ESO 的 CRD、控制器、证书控制器、webhook 和服务端模拟创建检查通过。 |
| `app` | BK-KMS 的 manager 和 apiserver 完成滚动部署，容器内 `http://127.0.0.1:9100/healthz` 均返回 HTTP 200。 |
| `apigw` | BK-KMS 网关同步和 Dashboard 发布检查通过。若 Job 已按保留策略清理，仍需确认 `prod` 发布及资源。 |

**业务侧还要单独验收。** 以 API 网关为例，部署前的 `presync` 钩子根据 `environments/default/kms-cred/bk_apigateway.yaml` 校验凭据声明、Chart 和服务账号绑定，录入凭据。业务 Chart 创建 `SecretStore` 和 `ExternalSecret`，ESO 负责同步目标 Secret。其他模块以发布包内的声明和对应 release 钩子为准。

```bash
kubectl -n blueking get secretstores.external-secrets.io,externalsecrets.external-secrets.io
kubectl -n blueking get externalsecrets.external-secrets.io -o json |
  jq -r '.items[] | select(.metadata.annotations["meta.helm.sh/release-name"] == "bk-apigateway") |
         [.metadata.name, .spec.secretStoreRef.name, (.spec.target.name // .metadata.name), .status.refreshTime] | @tsv'
```

第二条命令依次列出网关的 ExternalSecret、SecretStore、目标 Secret 名称和上次刷新时间。确认有输出、前两个对象均为 `Ready=True` 且同步时间符合预期。将下方的 `TARGET_SECRET` 替换为查到的目标名，逐个核对 Secret 是否存在、运行中的 Pod 是否实际引用它。命令只输出对象名称。

```bash
target=TARGET_SECRET
kubectl -n blueking get secret "$target" -o name
kubectl -n blueking get pods -o json |
  jq -L scripts/kms -r --arg target "$target" 'include "credentials-consumers";
    .items[] | select(.status.phase == "Running" and (.spec | secret_keys($target) | length > 0)) |
    .metadata.name'
```

确认有预期的业务 Pod 且已就绪，登录 API 网关验证能查询已发布资源。其他接入模块同样核对凭据同步及业务读写。已有业务重新同步时，若有使用该 Secret 的 Job 尚未结束，钩子会在写入前停止。写入后会触发 ESO 刷新并校验目标数据。若同步失败，先检查服务账号绑定、ESO 状态和模块事件。录入超时或结果不明时先核实写入结果，避免直接重做、删 Secret 或换钥。不要输出完整 values、Secret 或凭据声明的渲染结果。

<a id="kms-backup"></a>

## 保管材料与恢复解封

- `kms.stateDir` 按 `0700` 保护。`init.json` 包含 root token 和全部 5 份解封材料，解封阈值为 3 份。`tls/` 包含 CA、服务端和客户端的证书与私钥。出现 `.init.pending` 表示初始化结果待核实，请保留现场并核对原集群和备份，不能删除后重新初始化。
- `environments/default/bk-kms-custom-values.yaml.gotmpl` 按 `0600` 保护。业务 RSA 密钥对和 manager 密钥都为空时才生成，已有完整材料会校验复用。部分缺失或配对异常时先恢复原材料。初始化时 `externalOpenbao.token` 为空会从 `init.json` 补入 **root token**，已有值会复用。当前默认方式没有为 BK-KMS 单独签发最小权限令牌。
- 加密备份整个状态目录、KMS 自定义配置、业务密钥、平台凭据和证书，配套保存 OpenBao Raft 快照及 BK-KMS 使用的 MongoDB、etcd 数据，并记录各组件对应的恢复点。仅备份中控机目录无法恢复 OpenBao 中的数据。

OpenBao 重启后，若原 PVC 和初始化材料均完好、节点已初始化但处于密封状态，在原中控机核对集群、命名空间、release 和状态目录后执行：

```bash
bash scripts/kms_ops.sh recover &&
  bash scripts/kms_ops.sh check --scope all
```

`recover` 用原材料解封并检查 Raft。卷丢失、材料不匹配或节点尚未初始化时应停止，按备份恢复数据。解封后再次[检查业务凭据和业务访问](#verify-kms)。

<a id="retire-kms"></a>

## 退役 KMS

先完成[备份](#kms-backup)，并在隔离环境确认可恢复。先停止并卸载依赖 KMS 的业务，保留 ESO 和 CRD，核对各命名空间的 `ExternalSecret`、`SecretStore` 及目标 Secret。确认没有其他使用者后，再依次卸载 BK-KMS、专用于本环境的 ESO 和 OpenBao。

核对遗留的 TLS Secret、`bk-openbao-kms-auth-reviewer` 集群角色绑定、CRD、PVC 及外部存储。共享资源予以保留。按数据保留计划单独处理持久卷、备份和中控机密钥材料，不要在卸载 release 时一并删除。
