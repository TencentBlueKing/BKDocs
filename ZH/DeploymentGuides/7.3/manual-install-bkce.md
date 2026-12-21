# 部署步骤详解 —— 后台

请先完成[自定义配置](custom-values.md)和[存储服务](storage-services.md)。以下命令均从 `$INSTALL_DIR/blueking` 执行。

## <a id="deploy-base"></a>部署基础套餐后台

基础后台按依赖关系分成 4 层，依次部署 `seq=first`、`seq=second`、`seq=third`、`seq=fourth`。**完成每一层的检查后再进入下一层**；如果某个 release 或初始化 Job 失败，先处理当前层，不要继续执行后续命令。节点管理和 SaaS 在基础后台完成后分别部署。

> **部署前确认**：API 网关的 `useLoginV3Url` 应保持 `true`（发布模板默认值），否则登录请求可能返回 404。另检查网关的 `bkItsmUrl` 是否指向本次部署的 IT 服务管理中心：若默认模板仍指向 `/bk--itsm`，请在 `environments/default/bkapigateway-custom-values.yaml.gotmpl` 合并下面这项，不要覆盖其余配置。前两层部署完成前，请保持 `bkapigateway.iamV4Enabled: false`（默认值），待服务虚拟用户创建后再按后文「创建服务虚拟用户并配置网关」开启。

```yaml
bkItsmUrl: "{{ .Values.bkDomainScheme }}://apps.{{ .Values.domain.bkDomain }}/cw--aitsm"
```

| 部署层 | 主要组件 | 进入下一层前确认 |
| --- | --- | --- |
| 第 1 层 `seq=first` | 制品库、认证服务、API 网关 | 网关 Dashboard 就绪，内置网关同步 Job 完成。 |
| 第 2 层 `seq=second` | 用户管理、权限中心 4.0、应用凭据管理、蓝鲸桌面 | 初始化任务完成，服务虚拟用户已创建，网关已启用权限中心 4.0。 |
| 第 3 层 `seq=third` | 管控平台（GSE）、配置平台后台、开发者中心及其配套组件 | 配置平台初始化完成，开发者中心初始化 Job 成功，API 服务就绪。 |
| 第 4 层 `seq=fourth` | 作业平台 | 作业平台工作负载就绪，再配置用户侧 DNS 和初始化管理员。 |

可先执行 `helmfile -f base-blueking.yaml.gotmpl list` 查看本次部署包中的 release 和分层。失败后从出错的步骤接续，不要重新生成已生效的凭据。

如在准备凭据前启用了 KMS，请先[部署 OpenBao、ESO 和 BK-KMS](kms.md#install-kms)。确认依赖和服务检查通过后，再开始第 1 层。默认未启用 KMS 时跳过此步。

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

启用 KMS 时，按第 1 层的 Job 检查命令重新核对**本次**网关的两个 Job，再[同步 BK-KMS 网关](kms.md#sync-kms-apigw)。发布检查通过后再继续。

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

开发者中心的 Helmfile 模板超时为 900 秒。下面的命令只将 `bk-paas` 的 Helm 等待时间延长到 30 分钟，为首次初始化留出余量：

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-paas sync --args "--timeout=30m"
```

在中控机另开一个终端观察 Job：

```bash
kubectl -n blueking get jobs --watch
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

确认作业平台 release 为 `deployed`、工作负载就绪。启用 KMS 时还要[检查服务和业务凭据](kms.md#verify-kms)。然后配置用户侧 DNS、初始化平台管理员，登录后验证业务访问。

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

使用[凭据准备](custom-values.md#prepare-credentials)中生成的 `environments/default/credentials-values.yaml` 中的 `platformAdmin` 段创建平台管理员。不需要手动设置登录名或密码。该账号用于登录蓝鲸桌面，与服务虚拟用户、用户管理内置维护账号均不同。

首次创建时，在中控机的 `blueking/` 目录执行下方命令。脚本通过标准输入传递凭据，不会把密码放在 `kubectl` 命令参数中或打印到终端。续跑时，若已创建该账号，请跳到下方的 UID 查询和授权步骤。若创建结果不明确，先核对账号，避免重复创建。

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

查询管理员和服务虚拟用户的内部标识（UID），再按 UID 授权。用户管理所用的 Django 版本不同，`shell` 支持的选项也不同。下方命令会先检查帮助信息，仅在支持时使用 `--no-imports`。如果查询不到唯一 UID、两个 UID 相同或任一授权失败，立即停止。

授权完成才写入 `~/.config/blueking/env.sh`，只保存登录名和内部标识。若文件已存在，先核对它属于哪套环境，保留原文件并按实际情况合并配置，不要覆盖其他环境的账号。

```bash
(
  set +x
  set -euo pipefail
  umask 077
  source scripts/lib/env_values.sh
  credentials_file=environments/default/credentials-values.yaml
  admin_login=$(yq -er '.platformAdmin.loginName | select(test("^[a-z][a-zA-Z0-9_]{8,31}$"))' "$credentials_file")
  virtual_login=$(bk_merge_env_values environments/default '.bkAdminVirutalUser')
  [[ "$virtual_login" =~ ^[a-zA-Z][a-zA-Z0-9_]{8}$ ]] || exit 1

  user_shell=(kubectl -n blueking exec deploy/bkuser-web -c main -- python manage.py shell)
  options=$("${user_shell[@]}" --help)
  if [[ "$options" == *--no-imports* ]]; then user_shell+=(--no-imports); fi
  admin_uid=$("${user_shell[@]}" --no-startup --verbosity 0 -c "
from bkuser.apps.tenant.models import TenantUser
from bkuser.apps.data_source.constants import DataSourceTypeEnum
row = TenantUser.objects.get(tenant_id='default', data_source__type=DataSourceTypeEnum.REAL, data_source_user__username='$admin_login')
print(row.id if row.id is not None else '')")
  adminctl=(bash -o pipefail ./scripts/bk-admin.sh)
  virtual_uid=$("${adminctl[@]}" vuser uid "$virtual_login")
  [[ "$admin_uid" =~ ^[a-zA-Z0-9_-]+$ && "$virtual_uid" =~ ^[a-zA-Z0-9_-]+$ &&
     "$admin_uid" != "$virtual_uid" ]] || exit 1

  "${adminctl[@]}" flush user
  "${adminctl[@]}" grant "$virtual_uid" iam4 super
  "${adminctl[@]}" grant "$admin_uid" iam4 super
  "${adminctl[@]}" su "$admin_uid" paas
  "${adminctl[@]}" grant "$admin_uid" gw ALL

  # 通过标准输入传递制品库网关凭据，并检查 HTTP 和业务返回码。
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
  ./scripts/set_desktop_default_app.sh -a 'bk_usermgr,bk_job'
  install -d -m 700 "$HOME/.config/blueking"
  set -o noclobber
  printf 'export BK_DEFAULT_SUPERUSER_LOGIN_NAME=%q\nexport BK_DEFAULT_SUPERUSER_BK_USERNAME=%q\nexport BK_ADMIN_VIRTUAL_USER_LOGIN_NAME=%q\nexport BK_ADMIN_VIRTUAL_USER_BK_USERNAME=%q\n' \
    "$admin_login" "$admin_uid" "$virtual_login" "$virtual_uid" > "$HOME/.config/blueking/env.sh"
)
```

用新建管理员登录蓝鲸桌面（部署时配置的主域名），在权限中心确认管理员与服务虚拟用户均有超级管理员权限。确认平台管理员可管理开发者中心、制品库和已授权网关。服务虚拟用户只用于内部调用，不用于登录。打开新终端后，先执行 `source "$HOME/.config/blueking/env.sh"`，再运行依赖账号标识的部署命令。如果该中控机账号只用于管理这套蓝鲸环境，也可按本机约定在 Bash 初始化文件中加载该文件；同一账号管理多套环境时，应在执行命令前手动确认并加载对应文件。

检查桌面是否有「用户管理」和「作业平台」。设置默认应用只影响新建桌面。如果管理员的桌面已创建且缺少图标，登录一次桌面后，在中控机按需补齐缺失的应用。

```bash
source "$HOME/.config/blueking/env.sh"
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a bk_usermgr
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a bk_job
```

下一步：[准备 SaaS 运行环境](saas-node-pull-images.md)。
