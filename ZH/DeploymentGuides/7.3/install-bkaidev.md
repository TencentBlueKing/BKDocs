# 部署 AI 开发助手（AIDev）

AIDev 提供智能体开发、调试和发布能力，是 [AIOps 套餐](index.md#aiops-suite)的组成产品，按需部署。基础后台安装命令不会安装 AIDev。

## 部署前准备

- 确认[基础后台](install-bkce.md)、开发者中心、制品库和权限中心 4.0 已可用，并完成 [SaaS 运行环境准备](saas-node-pull-images.md)。使用流程类智能体时，先部署并验证[流程引擎服务](install-flowengine.md)。
- [统一凭据](custom-values.md#prepare-credentials)已准备 `bk_aidev` 的应用密钥，以及 AIDev 使用的 RabbitMQ 和制品库账号。全新内置存储的模板包含 `bk_aidev` 库及 RabbitMQ 所需账号与 vhost；使用外部服务时，应先按发布模板准备等效资源和授权，不要另生成一套应用密钥。
- 如发布包未预授 AIDev 对下游网关的接口权限，请在 API 网关按实际启用的产品为 `bk_aidev` 补齐所需权限。使用流程类智能体时，确认 `bk_aidev` 已获得流程引擎生产网关所需的 API 调用权限。

## 下载应用模板和沙箱组件

<!-- TODO(发布前): 将 AIDev 应用模板和沙箱组件的下载命令切换为正式的 bkdl-7.3-stable.sh。 -->

在中控机执行，确认下载后的两个文件位于 `$INSTALL_DIR/aidev/`，文件名区分大小写：

```bash
bkdl-7-devel.sh -r latest aidev &&
  test -s "$INSTALL_DIR/aidev/bkAidevTemplate.zip" &&
  test -s "$INSTALL_DIR/aidev/bkAidevDaemon"
```

## 配置集群内 DNS

在 CoreDNS 中将 AIDev 的域名指向入口 Service 的 ClusterIP，供集群内服务访问。使用其他入口时，按[集群内 DNS](custom-values.md#cluster-dns)改用实际入口 Service 的 ClusterIP。

```bash
cd "$INSTALL_DIR/blueking"
BK_DOMAIN=$(yq -r '.domain.bkDomain' environments/default/custom.yaml)
INGRESS_SVC_IP=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')
./scripts/control_coredns.sh update "$INGRESS_SVC_IP" "bkaidev.$BK_DOMAIN"
./scripts/control_coredns.sh list
```

## 部署 AIDev

使用支持自动生成的部署包时，[统一凭据脚本](custom-values.md#prepare-credentials)会在新装缺值时生成 AIDev 的对称加密密钥，保存为 `credentials-values.yaml` 中的 `bkaidev.symmetricKey`。它与 `bk_aidev` 的应用密钥不同。已有 `bkaidev-custom-values.yaml.gotmpl` 中的非空 `symmetricKey` 会被复用。如果已部署 AIDev，但本地没有保存它正在使用的密钥，请先恢复原值，再准备升级凭据，不要生成新值替换。

确认已下载应用模板和沙箱组件，且中控机能按部署协议访问制品库，再执行安装。安装前置钩子创建所需项目和仓库，后置钩子上传应用模板和沙箱组件。`INSTALL_DIR` 必须导出，供钩子定位下载文件。

```bash
cd "$INSTALL_DIR/blueking"
export INSTALL_DIR
helmfile -f 05-bkaidev.yaml.gotmpl sync
```

## 检查工作负载和制品

```bash
helm -n bkaidev status bk-aidev
kubectl -n bkaidev get deploy,pods,jobs,pvc,ingress
```

确认 `bk-aidev-resource` 已就绪、相关 Job 成功、PVC 已绑定，再到制品库确认 AIDev 仓库中有 `bkAidevTemplate.zip`，且 `bkpaas/bkpaas3-platform-assets` 仓库中有 `sandbox/daemon`。使用 Skill 或沙箱时，按[产品开启 AI 特性](#enable-product-ai)准备并检查基础镜像。

## 初始化 AIDev

工作负载就绪后执行初始化：

```bash
kubectl -n bkaidev exec deploy/bk-aidev-resource -c resource -- \
  python manage.py sync_tenants --tenant-id default
```

若只用单智能体且尚未安装流程引擎，可为初始化命令追加 `--skip-bkflow`。后续启用流程功能时，先验证流程引擎及其网关权限，再不带该选项重新执行初始化。

## 授予 AIDev 系统管理员

完成 AIDev 初始化并确认权限中心 4.0 已注册系统 `bk_aidev` 后，为平台管理员授予该系统的管理员权限：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bk_aidev
```

## 授权网关权限

确认 `bk-aidev` 网关已发布，再为平台管理员授予该网关的管理员权限。网关管理员和权限中心系统管理员是两种角色，也都不替代部署前为 `bk_aidev` 应用授予的下游 API 调用权限。

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" gw bk-aidev
```

## 添加桌面图标

将「AI 开发助手」设为默认桌面应用，用户首次打开蓝鲸桌面时会自动获得该图标：

```bash
cd "$INSTALL_DIR/blueking"
./scripts/set_desktop_default_app.sh -a 'bk_aidev'
```

如果平台管理员已使用过蓝鲸桌面，已有桌面不会自动补图标，可为该管理员单独添加：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_aidev'
```

## 访问 AIDev

按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)，将 `bkaidev.<主域名>` 指向浏览器可达的蓝鲸入口地址，而不是集群内的 ClusterIP。从蓝鲸桌面打开「AI 开发助手」，确认可以通过蓝鲸统一登录访问。

## 配置模型并验证智能体

1. 为实际操作用户在权限中心授予所需权限。配置模型的用户需要 AIDev 的「平台管理」权限。
2. 在 AIDev 的「平台管理 → 模型接入」配置可用模型，再创建并调试一个测试智能体。
3. 如需验证发布，发布测试智能体并在开发者中心确认对应应用已上线。如已启用流程功能，再运行一次流程类智能体，验证 BKFlow 接入。

<a id="enable-product-ai"></a>

## 产品开启 AI 特性

AIDev 部署完成后，各产品的 AI 特性仍需分别开启。先确认 AIDev 已初始化、模型可用，目标产品已部署，且产品应用已获得所需的 AIDev 生产网关 API 调用权限。只接入实际使用的产品；SaaS 变量与后台的 Helm 开关相互独立。

### 按需同步 Skill 基础镜像

发布 Skill 或使用依赖这些镜像的沙箱前，检查制品库 `bkpaas` 项目下的 Skill Docker 仓库（默认 `docker-skills`）。应包含 `bkai-skill-image-base:0.0.1` 和 `python:3.11-tencentos4`。制品库项目和仓库由部署钩子准备（`05-bkaidev.yaml.gotmpl` 的 `presync` 钩子，分别调用 `add_bkrepo_project.sh` 和 `add_bkrepo_bucket.sh`）；应用模板和 `sandbox/daemon` 由 `postsync` 钩子上传，无需重复上传。

若镜像缺失，在中控机执行以下命令，从部署配置指定的镜像仓库复制到本环境制品库。若使用离线或独立镜像源，将 `IMAGE_REGISTRY` 改为实际源；已有同版本镜像时先核对摘要，不要直接覆盖。

```bash
cd "$INSTALL_DIR/blueking"
(
  set +x
  set -e
  source ./scripts/lib/env_values.sh
  VALUES_DIR=environments/default
  IMAGE_REGISTRY=$(bk_merge_env_values "$VALUES_DIR" '.imageRegistry // ""')
  SKILL_REPO=$(bk_merge_env_values "$VALUES_DIR" '.bkaidev.bkrepo.skillRepoName // ""')
  DEST_USER=$(bk_merge_env_values "$VALUES_DIR" '.paas.bkrepo.bkpaas3Username // ""')
  DEST_PASSWORD=$(bk_merge_env_values "$VALUES_DIR" '.paas.bkrepo.bkpaas3Password // ""')
  : "${IMAGE_REGISTRY:?缺少源镜像仓库}" "${SKILL_REPO:?缺少 Skill 目标仓库}"
  : "${DEST_USER:?缺少制品库账号}" "${DEST_PASSWORD:?缺少制品库密码}"
  export DEST_USER DEST_PASSWORD

  ./scripts/push_image_to_bkrepo.sh \
    -s "${IMAGE_REGISTRY%/}/blueking/bkai-skill-image-base:0.0.1" \
    -d "bkpaas/$SKILL_REPO/bkai-skill-image-base:0.0.1"
  ./scripts/push_image_to_bkrepo.sh \
    -s "${IMAGE_REGISTRY%/}/blueking/python:3.11-tencentos4" \
    -d "bkpaas/$SKILL_REPO/python:3.11-tencentos4"
)
```

脚本会在集群内临时启动 Pod 复制镜像。复制后，从实际承载 SaaS 或沙箱的节点确认目标镜像可拉取。不要把制品库密码写进命令参数或日志。

### 配置空间可用应用

AIDev 空间需要声明可用应用，发布智能体时才能选择对应应用。以下命令默认将全部 8 个应用加入空间。社区版默认空间 ID 为 `default-bkaidev`；如覆盖了 `bkaidev.spaceId`，请使用 AIDev 中实际存在的空间 ID，不要填写流程引擎的数字空间 ID。

```bash
SPACE_ID='default-bkaidev'
kubectl -n bkaidev exec deploy/bk-aidev-resource -c resource -- \
  python manage.py append_space_authorized_apps --space-id "$SPACE_ID" \
  bk_sops bk_job bk_aidev bk_cmdb bk_bscp bk_bcs_app bk_fara bk_vision --confirm
```

去掉 `--confirm` 可先预览待追加的应用。将应用加入空间不等于授予网关 API 调用权限，也不会自动启用产品的 AI 功能。

### 开启后台产品的 AI 特性

在中控机开启后台接入的共用开关：

```bash
cd "$INSTALL_DIR/blueking"
yq -i '.bkaidev.enabled = true' environments/default/custom.yaml
```

按下表只同步**已经部署且需要开启 AI 特性**的 release。开关是共用的，之后同步其他使用此开关的产品时也会读取它；不要为了开启一个产品的 AI 功能而同步整个基础套餐。

| 产品 | 在 `$INSTALL_DIR/blueking` 执行 |
| --- | --- |
| 配置平台后台 | `helmfile -f base-blueking.yaml.gotmpl -l name=bk-cmdb sync` |
| 作业平台 | `helmfile -f base-blueking.yaml.gotmpl -l name=bk-job sync` |
| 容器管理平台 | `helmfile -f 03-bcs.yaml.gotmpl -l name=bcs-services-stack sync` |
| 服务配置中心 | `helmfile -f 06-bkbscp.yaml.gotmpl -l name=bk-bscp sync` |

以作业平台为例，检查实际 release 的开关，仅输出这一项。使用自定义命名空间时将 `blueking` 换成实际值：

```bash
helm -n blueking get values bk-job | yq -r '.bkai.enabled'
# 预期：true
```

开关为 `true` 只说明配置已生效。在 AIDev 空间中核对产品智能体的同步、发布状态，再从产品页面发起测试。配置平台默认只同步、不发布。不要把 release 就绪视为智能体已经可用。

### 开启标准运维的 AI 分析通知

先完成[标准运维部署](manual-install-saas.md#install-sops)，确认 `bk_sops` 的 `default` 和 `pipeline` 模块已在目标环境成功发布。`default` 负责初始化和接入标准运维智能体，`pipeline` 负责发送 AI 分析通知。两个模块都使用 `bp-ai-sops` 的实际生产网关地址。以下以生产环境（`prod`）为例，请将示例地址和空间 ID 换成本环境的实际值。

#### 1. 查询当前版本和配置

在中控机执行以下命令，核对 `default`、`pipeline` 的[已部署版本](manual-install-saas.md#list-saas-versions)和 [PaaS 已保存的自定义变量](manual-install-saas.md#list-saas-env)，注意区分 `global` 与 `prod`。单模块重发使用 `$INSTALL_DIR/saas/bk_sops.tgz` 声明且已上传的版本；如果只想让配置生效，发布前要确认目标版本与该模块当前版本一致。

```bash
cd "$INSTALL_DIR/blueking"
bash ./scripts/setup_bkce7_saas.sh version list --app-code bk_sops --env prod
bash ./scripts/setup_bkce7_saas.sh env list --paas --app-code bk_sops --env prod
```

#### 2. 选择一种方式配置变量

**方式一：通过 values 配置（推荐用于留存变更记录）。** 将下列配置合并到 `environments/default/custom.yaml`，不要覆盖文件中已有的其他设置。两个模块都需要 `AI_SOPS_AGENT_URL`，但 `callback` 和 `api` 不需要，不要将它放到 `shared`。如果已在 `global` 配置了同名变量，先确认是否要保留其全局作用范围，不要无意中增设一条同名配置。

```yaml
saas:
  bk_sops:
    default:
      BKAI_SYNC_ENABLED: {env: prod, value: "1"}
      BKAI_SPACE_ID: {env: prod, value: "default-bkaidev"}
      AI_SOPS_AGENT_URL: {env: prod, value: "https://bkapi.example.com/api/bp-ai-sops/prod"}
    pipeline:
      AI_SOPS_AGENT_URL: {env: prod, value: "https://bkapi.example.com/api/bp-ai-sops/prod"}
      ENABLE_AI_NOTIFICATION: {env: prod, value: "1"}
      AI_ANALYSIS_FAIL_TASK_NOTIFY_TITLE: {env: prod, value: "标准运维AI错误分析报告"}
      AI_SUMMARY_TASK_NOTIFY_TITLE: {env: prod, value: "标准运维任务执行情况AI总结报告"}
```

用 `env list --values` 核对两个模块的最终渲染值。此时不会写入开发者中心。若应用或模块的专用覆盖文件已有同名配置，也要一起核对。

```bash
bash ./scripts/setup_bkce7_saas.sh env list --values --app-code bk_sops --module default --env prod
bash ./scripts/setup_bkce7_saas.sh env list --values --app-code bk_sops --module pipeline --env prod
```

**方式二：用命令或页面只修改 PaaS 中的指定变量。** 当本地 values 与线上配置不一致、不适合整批导入时，使用 [`env set`](manual-install-saas.md#set-saas-env) 逐项写入，或在开发者中心的「模块配置 → 环境变量」按上面的模块和取值配置。只新增时不加 `--overwrite`；已有值正确则跳过，确实要覆盖同一模块、同一作用范围的旧值时，才为对应命令加 `--overwrite`。写入后不会自动发布。

```bash
SOPS_AGENT_URL='https://bkapi.example.com/api/bp-ai-sops/prod'
SOPS_AI_SPACE_ID='default-bkaidev'

set_sops_ai_var() {
  bash ./scripts/setup_bkce7_saas.sh env set --app-code bk_sops --module "$1" --env prod \
    --key "$2" --value "$3" "${@:4}"
}

set_sops_ai_var default BKAI_SYNC_ENABLED '1'
set_sops_ai_var default BKAI_SPACE_ID "$SOPS_AI_SPACE_ID"
set_sops_ai_var default AI_SOPS_AGENT_URL "$SOPS_AGENT_URL"
set_sops_ai_var pipeline AI_SOPS_AGENT_URL "$SOPS_AGENT_URL"
set_sops_ai_var pipeline ENABLE_AI_NOTIFICATION '1'
set_sops_ai_var pipeline AI_ANALYSIS_FAIL_TASK_NOTIFY_TITLE '标准运维AI错误分析报告'
set_sops_ai_var pipeline AI_SUMMARY_TASK_NOTIFY_TITLE '标准运维任务执行情况AI总结报告'
```

写入后再用 `env list --paas` 核对实际保存的值。

#### 3. 先重发 `default`，再重发 `pipeline`

在同一个 Bash 终端中，按刚才选择的配置方式设置发布参数：**values 方式不加 `--skip-default-env`**，否则新值不会导入；**命令或页面保存配置的方式要加 `--skip-default-env`**，以免把刚保存的值或其他线上配置覆盖掉。

```bash
# 二选一：方式一用第一行，方式二用第二行
sops_deploy_args=()
# sops_deploy_args=(--skip-default-env)
```

先对 `default` 执行[发布预览](manual-install-saas.md#preview-saas-deploy)：

```bash
bash ./scripts/setup_bkce7_saas.sh deploy bk_sops --module default --env prod "${sops_deploy_args[@]}" --dry-run
```

确认当前版本与目标版本一致，且预览的动作是重发。如果用 values 配置，除计划新增或修改的变量外，其余待导入项应显示「相同」；出现意外覆盖或无法比对时先排查，不能确认就改用方式二。如果用命令或页面配置，预览应显示「跳过导入」。核对后，去掉 `--dry-run`，保持其余参数不变，重新发布 `default`。

确认 `default` 发布成功、AIDev 中的标准运维智能体已发布，且 `bp-ai-sops` 生产网关可以正常调用，再预览 `pipeline`：

```bash
bash ./scripts/setup_bkce7_saas.sh deploy bk_sops --module pipeline --env prod "${sops_deploy_args[@]}" --dry-run
```

按相同规则核对后，去掉 `--dry-run` 重新发布 `pipeline`。如果 `default` 的配置已生效且智能体、网关均已验证，可只重发 `pipeline`。这一步不需要整应用 `--force`，也不需要重发 `callback`、`api` 或调整已有 `BKAPP_CALLBACK_KEY`。

#### 4. 在流程模板中开启并验证通知

模块发布成功后，在标准运维测试流程模板的「基础信息」中开启所需的 AI 通知，配置接收人或群聊。按开启的类型，分别用失败任务和正常完成的任务验证报告生成及通知送达。报告已生成但未送达时，检查[消息通知渠道](install-notice-channel.md)和模板接收人配置。

### 开启蓝鲸图表平台的 AI 特性

按[图表平台接入 AIDev](install-bkvision.md#bkvision-connect-aidev)操作：只配置 `bk_vision` 的 `saas` 模块，第一次发布初始化四个智能体应用，在对应敏感变量中分别填入各应用的密钥后，再发布一次。不需要重新部署 `pageshot`。

下一步：按需[部署分析处置平台（BKFara）](install-bkfara.md)。
