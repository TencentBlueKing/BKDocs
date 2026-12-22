# 部署步骤详解 —— 后台

请先完成[自定义配置](custom-values.md)和[存储服务](storage-services.md)。以下命令均从 `$INSTALL_DIR/blueking` 执行。

## <a id="deploy-base"></a>部署基础套餐后台

基础后台按依赖关系分成 4 层，依次部署 `seq=first`、`seq=second`、`seq=third`、`seq=fourth`。**完成每一层的检查后再进入下一层**；如果某个 release 或初始化 Job 失败，先处理当前层，不要继续执行后续命令。节点管理和 SaaS 在基础后台完成后分别部署。

> API 网关已接入 IT 服务管理中心（`cw_aitsm`）。

前两层部署完成前，请保持 `bkapigateway.iamV4Enabled: false`（默认值），待服务虚拟用户创建后再按后文「创建服务虚拟用户并配置网关」开启。

| 部署层 | 主要组件 | 进入下一层前确认 |
| --- | --- | --- |
| 第 1 层 `seq=first` | 制品库、认证服务、API 网关 | 网关 Dashboard 就绪，内置网关同步 Job 完成。 |
| 第 2 层 `seq=second` | 用户管理、权限中心 4.0、应用凭据管理、蓝鲸桌面 | 初始化任务完成，服务虚拟用户已创建，网关已启用权限中心 4.0。 |
| 第 3 层 `seq=third` | 管控平台（GSE）、配置平台后台、开发者中心及其配套组件 | 配置平台初始化完成，开发者中心初始化 Job 成功，API 服务就绪。 |
| 第 4 层 `seq=fourth` | 作业平台 | 作业平台工作负载就绪，再配置用户侧 DNS 和初始化管理员。 |

可先执行 `helmfile -f base-blueking.yaml.gotmpl list` 查看本次部署包中的 release 和分层。失败后从出错的步骤接续，不要重新生成已生效的凭据。

<a id="first-layer"></a>

### 部署第 1 层：制品库、认证服务和 API 网关（`seq=first`）

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f base-blueking.yaml.gotmpl -l seq=first sync
helm -n blueking status bk-apigateway
kubectl -n blueking rollout status deploy/bk-apigateway-dashboard --timeout=300s
```

> **进入第 2 层前**：务必等当前 API 网关 release 的 `bk-apigateway-sync-builtin-gateway` Job 完成。Dashboard 就绪或 `dashboard-post-migrate` 完成，不代表内置网关已同步。这个 Job 会为 `bkiam` 写入部署时准备的密钥；若提前部署权限中心，其初始化任务可能先发布 `bkiam`，使网关用错密钥，导致后续请求返回 `401`。

从当前 Helm 清单确认后置迁移和内置网关同步的 Job 名称（后缀随 release 修订号变化），分别等待它们完成。

```bash
(
  set -euo pipefail
  timeout=$(yq e -r '.helmDefaults.timeout' defaults.yaml)
  [[ "$timeout" =~ ^[1-9][0-9]*$ ]] || exit 1
  for suffix in dashboard-post-migrate sync-builtin-gateway; do
    pattern="^bk-apigateway-$suffix(-[a-z0-9-]+)?$"
    job=$(helm -n blueking get manifest bk-apigateway | PATTERN="$pattern" yq e -N -r '
      select(.kind == "Job" and ((.metadata.name // "") | test(strenv(PATTERN)))) | .metadata.name' -)
    if [[ ! "$job" =~ $pattern ]]; then
      printf '无法从当前 API 网关清单唯一识别 %s Job，请先核对。\n' "$suffix" >&2
      exit 1
    fi
    kubectl -n blueking wait --for=condition=Complete "job/$job" --timeout="${timeout}s"
  done
)
```

如果 Job 失败、未找到或等待超时，请先检查当前 release、Job 状态和事件，不要进入第 2 层，也不要重新生成凭据。Job 日志可能包含凭据，请勿直接分享。

### 部署第 2 层：用户管理、权限中心 4.0 和桌面（`seq=second`）

确认第 1 层的内置网关同步 Job 完成后，部署用户管理、权限中心 4.0、应用凭据管理和蓝鲸桌面：

```bash
helmfile -f base-blueking.yaml.gotmpl -l seq=second sync
helm -n blueking status bk-iam-v4
kubectl -n blueking rollout status deploy/bkuser-web --timeout=300s
kubectl -n blueking get deploy,pods,jobs
```

权限中心对接 IT 服务管理中心的系统令牌由[凭据脚本](custom-values.md#prepare-credentials)生成，部署时自动注入，无需手工生成或修改。确认 `bk-iam-v4` 的工作负载已就绪、初始化任务已完成，再创建服务虚拟用户。

<a id="grant-iam4-system-admin"></a>

#### 权限中心 4.0 的系统管理员授权

`bash -o pipefail ./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" iam4 system bk_job` 用于将平台管理员追加为作业平台的系统管理员。**此处先了解命令，不要立即执行**：先[初始化平台管理员](#init-admin)，再在对应产品部署成功、权限模型同步并注册后执行。可将 `bk_job` 换成相应产品文档中的系统 ID；它不一定等于网关名、应用 ID 或 Helm release 名。

`iam4 system` 不替代权限中心超管（`iam4 super`）、网关管理员（`gw`）或开发者中心应用管理员（`bkapp`）。命令使用 `BK_USERNAME`（内部用户标识），不是登录名。重复运行会保留已有管理员；若提示系统不存在，检查注册或同步是否成功，再只重试授权。部署时请显式指定所需系统，不使用 `system ALL`，因为它按脚本中的固定清单展开，可能包含尚未部署的产品。

#### 创建服务虚拟用户并配置网关

服务虚拟用户用于平台内部调用，不可用于登录。登录名由[凭据准备](custom-values.md#prepare-credentials)统一生成；授权时使用脚本返回的 `BK_USERNAME`，两者不可混用。

```bash
(
  set -euo pipefail
  source scripts/lib/env_values.sh
  login=$(bk_merge_env_values environments/default '.bkAdminVirutalUser')
  [[ "$login" =~ ^[a-zA-Z][a-zA-Z0-9_]{8}$ ]] || exit 1
  bash -o pipefail ./scripts/bk-admin.sh vuser set "$login" '蓝鲸内部系统专用'
  virtual_uid=$(bash -o pipefail ./scripts/bk-admin.sh vuser uid "$login")
  [[ "$virtual_uid" =~ ^[a-zA-Z0-9_-]+$ ]] || exit 1
)
```

用户管理和权限中心 4.0 就绪、服务虚拟用户已创建后，在 `environments/default/custom.yaml` 合并下面的配置（该开关默认关闭）。模板会将其渲染为环境变量 `BK_IAM_V4_ENABLED: "true"`，无需复制整组 `extraEnvVars`。

```yaml
bkapigateway:
  iamV4Enabled: true
```

也可以直接执行 `yq -i '.bkapigateway.iamV4Enabled = true' environments/default/custom.yaml` 写入。

如果已在网关自定义文件中覆盖 `dashboard.extraEnvVars`，该数组会整体替换模板值。请在自定义数组中将同名项设为字符串 `"true"`，并保留其余需要的条目。

保存后部署并检查网关：

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-apigateway sync
kubectl -n blueking rollout status deploy/bk-apigateway-dashboard --timeout=300s
```

按第 1 层的 Job 检查命令，重新核对**本次**网关 release 的后置迁移和内置网关同步 Job。两个 Job 均成功后再继续。

<a id="third-layer"></a>

### 部署第 3 层：管控平台、配置平台和开发者中心（`seq=third`）

确认第 2 层完成且 API 网关重新部署就绪。第 3 层按下面的小节分别执行，不要把所有命令一次性粘贴运行。

#### 部署管控平台（`bk-gse`）

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-gse sync
helm -n blueking status bk-gse
```

确认管控平台 release 为 `deployed` 后，再部署配置平台后台。

#### 部署配置平台后台（`bk-cmdb`）

```bash
BKCE_WAIT_FOR_CMDB=true helmfile -f base-blueking.yaml.gotmpl -l name=bk-cmdb sync
kubectl -n blueking get pods,jobs
```

确认配置平台工作负载已就绪、初始化 Job 已成功完成，并检查初始化日志确认权限注册成功，再部署开发者中心。

<a id="deploy-bkpaas"></a>

#### 部署开发者中心（PaaS，release `bk-paas`）

先部署应用入口，再部署应用控制器和应用日志采集组件，每条命令成功后再执行下一条：

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-ingress-nginx -l name=bk-ingress-rule sync
helmfile -f base-blueking.yaml.gotmpl -l name=bkpaas-app-operator -l name=bk-applog sync
```

> **重点关注 `bkpaas3-apiserver-init-data` Job。** 首次部署时，这个数据初始化任务预计需要 **10～20 分钟**。即使 API 服务 Pod 已就绪，也要等本次初始化成功后再进入第 4 层。

部署开发者中心：

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-paas sync --args "--timeout=30m"
```

Job 名称可能带修订号后缀。用本次部署的完整 Job 名替换下方的 `JOB_NAME`。同一个 Job 重试时会保留失败的 Pod，直接查看 Job 日志可能读到上一次尝试。先按创建时间列出 Pod，再核对最新一次尝试的初始化结果。下例匹配 `alpha.106` 的六项成功记录，其他版本以配套 Job 为准。

```bash
job=JOB_NAME
kubectl -n blueking get pods -l job-name="$job" --sort-by=.metadata.creationTimestamp
pod=$(kubectl -n blueking get pods -l job-name="$job" \
  --sort-by=.metadata.creationTimestamp -o name | tail -n 1)
if [ -n "$pod" ]; then
  kubectl -n blueking logs "$pod" --all-containers=true \
    | grep -Eo 'Job [1-6] with command: [a-z-]+ successfully completed'
fi
```

若 `ensure-smart-image` 尚未完成，先检查镜像源和制品库连通性。Job 仍在自动重试时等待本次结果，避免并发重复导入。完整日志可能含有凭据，只在受限终端排查。

在 Job 状态中确认 `STATUS` 为 `Complete`（旧版 `kubectl` 可查看 `COMPLETIONS` 是否为 `1/1`）。本次 Job 成功完成且部署命令正常结束后，再检查 API 服务：

```bash
kubectl -n blueking rollout status deploy/bkpaas3-apiserver-web --timeout=300s
```

如果 Job 失败或 Helm 等待超时，用 `kubectl -n blueking describe job/JOB_NAME` 查看事件，并结合 Job 日志排查。不要只凭 Pod 已就绪就继续部署作业平台，也不要直接重跑整层。

### 部署第 4 层：作业平台（`seq=fourth`）

确认第 3 层检查通过后，再部署作业平台。所需的加密配置已在[凭据准备](custom-values.md#prepare-credentials)时生成，无需单独生成：

```bash
helmfile -f base-blueking.yaml.gotmpl -l seq=fourth sync
helm -n blueking status bk-job
kubectl -n blueking get pods,jobs,ingress
```

确认作业平台 release 为 `deployed`、工作负载就绪、初始化任务成功。然后配置用户侧 DNS，并在[初始化平台管理员](#init-admin)时统一授予 API 网关（`bk_apigateway`）、配置平台（`bk_cmdb`）、开发者中心（`bk_paas3`）和作业平台（`bk_job`）的系统管理员。管控平台等未单独注册权限系统的基础组件无需执行这项授权。

## <a id="hosts-in-user-pc"></a>配置用户侧的 DNS

蓝鲸需要通过域名访问。有统一 DNS 时，优先在 DNS 服务器配置记录；只有少量电脑需要访问时，也可修改这些电脑的 hosts 文件。解析地址必须是使用者电脑可达的入口地址，不要使用入口 Service 的 ClusterIP。

### 在中控机生成 hosts 文件内容

如果尚未下载 `dns-helper.sh`，先在中控机执行：

```bash
bkdl-7-devel.sh -ur latest -i "$INSTALL_DIR" dns_helper_cmd
```

进入工作目录。脚本会从 `environments/default/custom.yaml` 读取蓝鲸主域名，并将生成的 hosts 记录输出到终端，不修改中控机的 `/etc/hosts`。

```bash
cd "$INSTALL_DIR/blueking"
```

根据使用者电脑的访问方式，选择以下一条命令：

- **同一内网，可直连入口节点**：`lan` 自动使用 `ingress-nginx` 所在节点的内网 IP。
  ```bash
  ./scripts/dns-helper.sh lan
  ```
  如果入口 Pod 重新调度到其他节点，需要重新生成并更新解析记录。
- **通过公网、负载均衡或代理访问**：从云控制台或网络管理员处确认使用者电脑可达的公网入口、负载均衡或代理 IPv4 地址，将下方示例 IP 替换为实际值。
  ```bash
  ./scripts/dns-helper.sh 192.0.2.10
  ```
  如果使用负载均衡，核对实际后端和 HTTP／HTTPS 转发端口；使用 NodePort 时，以入口 Service 中配置的端口为准。

若 `apps.<主域名>` 使用独立的 PaaS 应用入口，将生成记录中的 `apps` 地址改为该入口的 IP。

### 在使用者电脑配置解析

有统一 DNS 时，根据生成的记录在 DNS 服务器配置蓝鲸主域名及服务域名。使用本机 hosts 时，以管理员权限打开文件，加入所需的记录；如果已有同名记录，更新原记录，不要重复添加：

- Linux：`/etc/hosts`
- Windows：`%SystemRoot%\System32\drivers\etc\hosts`

保存后，从使用者电脑访问蓝鲸桌面（部署时配置的主域名）验证。如果浏览器仍提示域名无法解析，先核对解析记录，再刷新本机 DNS 缓存。使用 HTTPS 时，一并确认入口证书和访问协议。工作节点的镜像仓库解析需[单独验收](saas-node-pull-images.md)。

## <a id="init-admin"></a>初始化平台管理员

在中控机的 `$INSTALL_DIR/blueking` 目录按以下步骤操作。查询到的账号标识保存在当前 Shell 中，请在同一终端完成查询、授权和保存。**每一步成功后再继续**；失败时先排查当前步骤，不要从头重复创建账号。

### 1. 创建平台管理员账号

使用[凭据准备](custom-values.md#prepare-credentials)时生成的 `environments/default/credentials-values.yaml` 中的 `platformAdmin` 配置，无需手动设置登录名或密码。这个账号用于登录蓝鲸桌面，与服务虚拟用户、用户管理内置维护账号不同。

首次创建时执行下方命令。脚本通过标准输入传递凭据，不会把密码放在 `kubectl` 命令参数中或打印到终端。如果已确认该账号存在，直接进入下一步；若创建结果不明确，先核对账号是否存在。

```bash
(
  set +x
  set -euo pipefail
  credentials_file=environments/default/credentials-values.yaml
  test -f "$credentials_file" && test ! -L "$credentials_file" && test "$(stat -c %a "$credentials_file")" = 600 || exit 1
  { yq -o=json '.platformAdmin' "$credentials_file" | kubectl -n blueking exec -i deploy/bkuser-web -c main -- python -c '
import json, runpy, sys
credentials = json.load(sys.stdin)
sys.argv = ["manage.py", "init_real_local_identity", "--username=" + credentials["loginName"], "--password=" + credentials["password"]]
runpy.run_path("manage.py", run_name="__main__")
'; } >/dev/null 2>&1 || { printf '初始化平台管理员失败，请核对凭据文件和用户管理状态。\n' >&2; exit 1; }
)
```

### 2. 查询管理员和服务虚拟用户的 UID

授权需要的是用户管理的内部标识（`BK_USERNAME`），不是登录名。下方命令会检查 Django `shell` 的帮助信息，仅在支持时使用 `--no-imports`。如果查不到唯一 UID 或两个 UID 相同，不要继续授权。

```bash
unset admin_login admin_uid virtual_login virtual_uid
if admin_identity=$(
  set +x
  set -euo pipefail
  source scripts/lib/env_values.sh || exit 1
  credentials_file=environments/default/credentials-values.yaml
  admin_login=$(yq -er '.platformAdmin.loginName | select(test("^[a-z][a-zA-Z0-9_]{8,31}$"))' "$credentials_file") || exit 1
  virtual_login=$(bk_merge_env_values environments/default '.bkAdminVirutalUser') || exit 1
  [[ "$virtual_login" =~ ^[a-zA-Z][a-zA-Z0-9_]{8}$ ]] || exit 1

  user_shell=(kubectl -n blueking exec deploy/bkuser-web -c main -- python manage.py shell)
  options=$("${user_shell[@]}" --help) || exit 1
  if [[ "$options" == *--no-imports* ]]; then user_shell+=(--no-imports); fi
  admin_uid=$("${user_shell[@]}" --no-startup --verbosity 0 -c "
from bkuser.apps.tenant.models import TenantUser
from bkuser.apps.data_source.constants import DataSourceTypeEnum
row = TenantUser.objects.get(tenant_id='default', data_source__type=DataSourceTypeEnum.REAL, data_source_user__username='$admin_login')
print(row.id if row.id is not None else '')") || exit 1
  virtual_uid=$(bash -o pipefail ./scripts/bk-admin.sh vuser uid "$virtual_login") || exit 1
  [[ "$admin_uid" =~ ^[a-zA-Z0-9_-]+$ && "$virtual_uid" =~ ^[a-zA-Z0-9_-]+$ &&
     "$admin_uid" != "$virtual_uid" ]] || exit 1
  printf '%s %s %s %s\n' "$admin_login" "$admin_uid" "$virtual_login" "$virtual_uid"
); then
  read -r admin_login admin_uid virtual_login virtual_uid <<< "$admin_identity"
else
  printf '查询账号标识失败，请先核对凭据和用户管理状态。\n' >&2
fi
unset admin_identity
```

### 3. 授予权限中心权限

先刷新用户缓存，再授予平台管理员和服务虚拟用户权限中心超级管理员权限。最后，仅为平台管理员追加 API 网关、配置平台、开发者中心和作业平台的[系统管理员权限](#grant-iam4-system-admin)。

```bash
(
  set -euo pipefail
  : "${admin_uid:?请先查询平台管理员 UID}" "${virtual_uid:?请先查询服务虚拟用户 UID}"
  adminctl=(bash -o pipefail ./scripts/bk-admin.sh)
  "${adminctl[@]}" flush user
  "${adminctl[@]}" grant "$virtual_uid" iam4 super
  "${adminctl[@]}" grant "$admin_uid" iam4 super
  "${adminctl[@]}" grant "$admin_uid" iam4 system bk_apigateway bk_cmdb bk_paas3 bk_job
)
```

### 4. 授予开发者中心、网关和制品库权限

以下权限只授予平台管理员。制品库网关凭据通过标准输入传递，命令会检查 HTTP 和业务返回码。

```bash
(
  set +x
  set -euo pipefail
  : "${admin_uid:?请先查询平台管理员 UID}"
  adminctl=(bash -o pipefail ./scripts/bk-admin.sh)
  "${adminctl[@]}" su "$admin_uid" paas
  "${adminctl[@]}" grant "$admin_uid" gw ALL

  auth_header=$(helm -n blueking get values -a bk-repo |
    yq -o=json '.gateway.authorization' - |
    jq -er 'select(type == "string" and length > 0 and (test("[[:cntrl:]]") | not)) |
      "header = " + (("Authorization: " + .) | @json)')
  printf '%s\n' "$auth_header" |
    kubectl -n blueking exec -i deploy/bk-apigateway-dashboard -c bk-apigateway-dashboard -- \
      curl -q --config - --silent --fail -X PUT \
      -H 'Content-Type:application/json' -H 'Accept:application/json' -H 'X-BKREPO-UID: admin' \
      -d '{"admin":true}' "http://bk-repo-bkrepo-gateway/auth/api/user/update/info/$admin_uid" |
    jq -es 'length == 1 and .[0].code == 0' >/dev/null

  unset auth_header
)
```

### 5. 设置桌面默认应用并保存账号标识

前面的授权都成功后，再设置新建桌面的默认应用，并将登录名和 UID（不含密码）保存到 `~/.config/blueking/env.sh`。若文件已存在，先确认它属于哪套环境，保留原文件并按实际情况合并，不要覆盖其他环境的账号。

```bash
(
  set -euo pipefail
  umask 077
  : "${admin_login:?请先查询平台管理员登录名}" "${admin_uid:?请先查询平台管理员 UID}" \
    "${virtual_login:?请先查询服务虚拟用户登录名}" "${virtual_uid:?请先查询服务虚拟用户 UID}"
  ./scripts/set_desktop_default_app.sh -a 'bk_usermgr,bk_job'
  install -d -m 700 "$HOME/.config/blueking"
  set -o noclobber
  printf 'export BK_DEFAULT_SUPERUSER_LOGIN_NAME=%q\nexport BK_DEFAULT_SUPERUSER_BK_USERNAME=%q\nexport BK_ADMIN_VIRTUAL_USER_LOGIN_NAME=%q\nexport BK_ADMIN_VIRTUAL_USER_BK_USERNAME=%q\n' \
    "$admin_login" "$admin_uid" "$virtual_login" "$virtual_uid" > "$HOME/.config/blueking/env.sh"
)
```

打开新终端后，先执行 `source "$HOME/.config/blueking/env.sh"`，再运行依赖账号标识的部署命令。如果该中控机账号只用于管理这套蓝鲸环境，也可按本机约定在 Bash 初始化文件中加载该文件；同一账号管理多套环境时，应在执行命令前手动确认并加载对应文件。

### 6. 登录并验证

用新建管理员登录蓝鲸桌面（部署时配置的主域名）。在权限中心确认管理员与服务虚拟用户均有超级管理员权限，并核对平台管理员已获得上面四个系统的系统管理员权限。再确认平台管理员可管理开发者中心、制品库和已授权网关。服务虚拟用户只用于内部调用，不用于登录。

检查桌面是否有「用户管理」和「作业平台」。设置默认应用只影响新建桌面。如果管理员的桌面已创建且缺少图标，登录一次桌面后，在中控机按需补齐缺失的应用。

```bash
source "$HOME/.config/blueking/env.sh"
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a bk_usermgr
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a bk_job
```

下一步：[准备 SaaS 运行环境](saas-node-pull-images.md)。
