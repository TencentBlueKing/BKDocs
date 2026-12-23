# 部署步骤详解 —— SaaS

<a id="saas-deployment-flow"></a>

## 部署链路

### 基础 SaaS 的部署顺序

1. **准备后台和运行环境。** 先部署[基础套餐后台](manual-install-bkce.md)，确认开发者中心可用并完成[管理员初始化](manual-install-bkce.md#init-admin)。再检查[节点能否拉取 SaaS 镜像](saas-node-pull-images.md)，并[下载、上传全部 PaaS 运行时](paas-upload-runtimes.md)。
2. **下载安装包，按应用逐个发布。** [下载配套的 SaaS 安装包](#download-base-saas)，再依次部署[配置平台 SaaS](#install-cmdb-saas)（`web`）、[标准运维](#install-sops)（`default` → `callback` → `pipeline` → `api`）、[IT 服务管理中心](#install-aitsm)（`default`）。确认当前应用的目标模块发布成功并完成验收后，再部署下一个。若希望在开发者中心发布，可先自行[准备 Redis 资源池](#paas-svc-redis)、[上传安装包](#upload-bkce-saas)和[配置环境变量](#saas-environment-variables)。
3. **完成审批和桌面验收。** IT 服务管理中心发布成功后，按章节[初始化并验证审批](#init-aitsm-approval)。三个应用都验收通过后，再[授权并验证桌面入口](#verify-saas-desktop)。[消息通知中心](install-notice.md)和[消息通知渠道](install-notice-channel.md)按需分别部署，不是上述三个应用的部署前置。

在中控机加载管理员配置。以下命令均在同一终端、`$INSTALL_DIR/blueking` 目录下执行：

```bash
cd "$INSTALL_DIR/blueking"
source ~/.config/blueking/env.sh
```

也可运行 `bash ./scripts/setup_bkce7_saas.sh deploy base`，按上述顺序发布三个基础应用。它不安装消息通知中心，也不替代后续的审批初始化和业务验收。

<a id="saas-script-flow"></a>

### 一条命令如何发布一个 SaaS

> **先核对安装包的变量入口。** 下文的变量渲染和导入步骤按 `blueking/saas-env.yaml.gotmpl` 和配套的 `write-values` 渲染流程说明。若包内没有该模板，可用 `grep -n 'env-defaults.yaml' scripts/setup_bkce7_saas.sh` 核对旧入口。例如 `7.3.0-tenant-alpha.106` 从 `$INSTALL_DIR/saas/<应用 ID>-env-defaults.yaml` 选择对应访问模式的变量，替换占位符后经 `operate_saas.sh cfg_env` 导入。这个版本不读取下文的专用覆盖文件。需要修改单项变量时，参见[修改应用环境变量](#set-saas-env)。

以 `bash ./scripts/setup_bkce7_saas.sh deploy bk_cmdb_saas` 为例。默认发布到生产环境（`prod`）；加 `--env stag` 可发布到预发布环境。首次发布按以下顺序执行：

1. **加载部署配置，检查本地安装包。** 脚本读取基础套餐的 values，确定主域名、访问协议及开发者中心所在的命名空间；再从 `$INSTALL_DIR/saas/bk_cmdb_saas.tgz` 读取包类型、版本和模块列表。安装包必须已下载，脚本不会代为下载。配置平台 SaaS 的发布目标是 `web` 模块。
2. **准备共享 Redis 资源池。** 未记录共享 Redis 初始化时，脚本会登记默认的共享实例；如果已通过脚本或页面准备好资源池，可加 `--skip-redis-init` 跳过此步。
3. **导入安装包。** 脚本把本地安装包导入开发者中心（PaaS）。如果已有 SHA-256 相同的安装包，默认不重传。**导入安装包不会发布模块。**
4. **按模块从 values 渲染环境变量。** 对需要发布的模块，脚本用 `saas-env.yaml.gotmpl` 复用 `env.yaml` 的配置加载顺序，读取默认 `values.yaml`、部署时生成的凭据和全局 `custom.yaml`，再渲染该应用的模板。Helmfile 在这一步只通过 `write-values` 生成变量，不安装或更新 Helm release。下列配置从低到高依次覆盖：

   - **模板动态默认值。** `<应用 ID>-env-values.yaml.gotmpl` 从部署 values 和凭据取值。例如配置平台 SaaS 从 `mongodb7.*` 读取 MongoDB 连接地址和副本集，从 `cmdb.mainMongodb.*` 读取配置平台专用的数据库名和凭据，并生成 `BK_CMDB_MONGODB_*` 变量。Redis 和 API 网关地址也从本环境配置生成，不需要再抄一份连接信息。
   - **默认定义和全局自定义。** `environments/default/values.yaml` 的 `saas.<应用 ID>.shared` 定义应用共用变量，`saas.<应用 ID>.<模块>` 可覆盖共用定义。脚本同时读取全局 `custom.yaml` 中同路径的配置。同一变量没有显式填写 `value` 时，可使用模板计算的默认值；填写了则以合并后的 `value` 为准。
   - **应用专用覆盖，再到模块专用覆盖。** 如果存在[专用覆盖文件](#customize-saas-env)，先读取 `<应用 ID>-custom-values.yaml.gotmpl`，再读取 `<应用 ID>-<模块>-custom-values.yaml.gotmpl`。后者优先级最高。两种文件都只修改已定义变量的 `value`，不改变其作用范围（`env`）、说明（`description`）或敏感标记（`is_sensitive`）。例如，`bk_cmdb_saas-web-custom-values.yaml.gotmpl` 中的 `BK_CMDB_MONGODB_MAX_IDLE_CONNS: "200"` 只改 `web` 的连接池设置。

5. **导入变量，再发布模块。** 脚本校验变量并筛选出本次目标环境及 `global` 变量，通过开发者中心已有的接口导入；没有要导入的变量时，直接发布。渲染和导入使用临时文件，完成后清理，不把变量正文写入日志。随后脚本按安装包版本发起发布并等待结果。多模块应用逐个处理，当前模块失败且未恢复时，不继续发布后续模块。
6. **执行应用收尾，再做业务验收。** 所需模块发布完成后，脚本按应用执行收尾，例如为配置平台 SaaS 配置访问地址、设置默认业务。生产环境会为已接入权限中心 4.0 的内置 SaaS 补齐系统管理员，再配置桌面入口；预发布不自动授权。若只在授权步骤失败，确认系统已注册后，按对应章节补授权即可，不必用 `--force` 重新发布。脚本不代做用户侧 DNS、审批初始化或业务验收。

**续跑与重新发布：** 整应用发布时，不加 `--force` 可复用满足条件的已有模块，不为这些模块重复导入变量；加 `--force` 后即使安装包版本不变也重新发布，不会重传 SHA-256 相同的安装包。只需重发一个已部署的模块时，可用 `deploy <应用 ID> --module <模块> --env prod`，无需另加 `--force`。单模块发布使用本地安装包声明的已上传版本，不上传安装包、不登记 Redis，也不执行应用级收尾。首次安装仍使用整应用流程。修改 values 或专用覆盖文件后，按[覆盖 SaaS 的默认变量](#customize-saas-env)重新发布；若要保留开发者中心已手动修改的变量，加 `--skip-default-env` 跳过本次全部变量导入。BKFlow 单模块重发必须加此参数。

<a id="preview-saas-deploy"></a>

### 发布前预览（可选）

在计划执行的发布命令末尾加 `--dry-run`，保留实际发布使用的参数。已部署的应用如果只想重发一个模块，预览和发布都要带 `--module`；如果计划整应用重发，两次都带 `--force`。仅在普通 `deploy` 后加 `--dry-run`，已有模块可能被判定为复用，不会显示该模块重新导入变量时的差异。

例如，预览配置平台 SaaS 的 `web` 模块重发：

```bash
bash ./scripts/setup_bkce7_saas.sh deploy bk_cmdb_saas --module web --env prod --dry-run
```

预览按应用和模块分块，列出安装包、Redis 计划、当前版本与目标版本、发布动作和应用收尾。变量差异先汇总「新增」「相同」「将覆盖」「无法比对」的数量，再列出变量名、作用范围和比对结果，需要关注的差异排在相同项之前。预览不显示值或描述；确需核对具体值时，使用[环境变量查询](#list-saas-env)。若 `global` 和目标环境已有同名项，会额外提示；另一作用范围的值不会在本次导入中被直接覆盖，但可能影响实际生效的值。

预览不修改集群或 PaaS 配置，不登记 Redis，也不生成应用密钥。未注册的模块或无法读取的配置不视为一致；如发现「将覆盖」「无法比对」或版本变化，先核对再部署。如果要保留手工值，按[新增一个变量并保留已有配置](features.md#add-saas-env-keep-existing)单独写入，并加 `--skip-default-env` 重发。预览只是当前状态的检查，不能保证后续发布成功。

<a id="download-base-saas"></a>
<a id="saas-res-download"></a>

## 下载 SaaS 安装包

请使用与本次 7.3 部署配套的 S-Mart 安装包。用脚本部署时，在中控机按下方命令下载。若在开发者中心页面部署，可用浏览器按表中的链接下载，再[上传安装包](#upload-bkce-saas)；直链待提供期间，也可以把中控机已下载的原始包复制到浏览器所在电脑后上传。两种方式都不需要解压或重新打包。

| 应用 | 应用 ID／下载制品名 | 中控机文件（相对于 `$INSTALL_DIR`） | 浏览器下载链接 |
| --- | --- | --- | --- |
| 配置平台 SaaS | `bk_cmdb_saas` | `saas/bk_cmdb_saas.tgz` | TODO 待提供 |
| 标准运维 | `bk_sops` | `saas/bk_sops.tgz` | TODO 待提供 |
| IT 服务管理中心 | `cw_aitsm` | `saas/cw_aitsm.tgz` | TODO 待提供 |

<!-- TODO(发布前): 将 SaaS 下载命令切换为正式的 bkdl-7.3-stable.sh，并核对制品别名和发布清单。 -->

推荐使用 `saas` 下载分组（清单中的 `saas_pkgs`，即 S-Mart 安装包），一次下载 `cw_aitsm`、`bk_sops`、`bk_cmdb_saas`：

```bash
bkdl-7-devel.sh -r latest saas
```

也可以显式列出制品名；只需下载某个应用时，只保留对应的制品名：

```bash
bkdl-7-devel.sh -r latest bk_cmdb_saas bk_sops cw_aitsm
```

应用版本以所用 7.3 制品清单和安装包信息为准，不要混用 7.2 的安装包。[消息通知中心](install-notice.md)按需下载；[消息通知渠道](install-notice-channel.md)通过后台 Helmfile 单独部署，不在 SaaS 安装包内；[节点管理](config-nodeman.md)不在此处下载安装包。

<a id="paas-svc-redis"></a>

## 准备 Redis 资源池（可选）

Redis 资源池是开发者中心（PaaS）给应用模块分配 Redis 增强服务的库存。管理员先登记已有 Redis 的连接信息；声明或启用了 Redis 增强服务的模块发布时，PaaS 从对应方案分配可用记录，并把连接信息注入目标环境的运行容器。如果对应方案没有可用记录，绑定可能报 `4313022 资源池为空`。参见[增强服务简介](../../PaaS/1.8/BaseGuide/topics/paas/services/index.md)。

这批配套安装包中，**标准运维（`bk_sops`）的 `default`、`callback`、`pipeline`、`api` 四个模块，以及 IT 服务管理中心（`cw_aitsm`）在社区版发布的 `default` 模块**声明了 Redis 增强服务。配置平台 SaaS（`bk_cmdb_saas`）的 `web` 模块不从资源池分配 Redis，而是通过 `BK_CMDB_REDIS_*` 直接连接；IT 服务管理中心另外配置的 `BKAPP_REDIS_URL` 也来自部署 values。**登记实例不会安装 Redis，也不会改写应用在 values 中直接配置的 Redis 地址。**

`deploy` 默认会初始化共享资源池。已有可用记录，或希望登记自建 Redis 时，再按本节操作。

| 方案 | 何时使用 |
| --- | --- |
| `0shared`（共享） | 可用同一个 Redis 服务登记多条记录，供多个模块或环境分配；应用应隔离自己的键。登记条数不是新建 Redis 服务的数量。 |
| `1exclusive`（独占） | 给需要独立 Redis 的模块环境分配专用端点。同一个端点不要重复登记，也不要与共享方案混用。 |

### 使用脚本登记实例

如果继续使用基础套餐配置的 Redis，可用 `--count` 指定要补充的 `0shared` 记录数。例如登记 10 条：

```bash
bash ./scripts/setup_bkce7_saas.sh redis --count 10
```

在中控机执行 `bash ./scripts/setup_bkce7_saas.sh redis --help` 可查看完整参数，不会登记实例。

使用自建 Redis 时，将下方地址、端口换成应用 Pod 实际可达的主机名或 IP 及端口。推荐用 `--password-file` 从权限受限的文件读取密码；文件按原样读取，不要额外加换行。也可用 `--password-file -` 从标准输入读取：

```bash
bash ./scripts/setup_bkce7_saas.sh redis --count 3 \
  --host redis.example.com --port 6379 --password-file ./redis-password.txt \
  --plan 0shared --recyclable true
```

也可以把示例中的 `--password-file ./redis-password.txt` 换成 `--password '你的 Redis 密码'`。密码以 `--` 开头时，用 `--password='你的 Redis 密码'` 的等号写法。`--password`、`--password-file` 和 `--no-password` 三选一；仅在 Redis 确实未配置密码时使用 `--no-password`。

> `--password` 传入的密码可能出现在 Shell 历史或进程列表中。生产环境和自动化脚本建议使用权限受限的文件或标准输入，不要把真实密码写入共享日志。

`0shared` 的 `--count` 可指定 1～1000，省略时登记 10 条，默认允许回收复用。`--plan 1exclusive` 每次只登记 1 个自建 Redis 端点，`--count` 可省略或填 `1`，默认不回收复用。`--recyclable true|false` 可覆盖方案的回收设置。命令每次都会新增记录，不是更新现有实例；重试前先到资源池核对。

### 在 PaaS 界面配置 Redis 资源池（可选）

用平台管理员登录开发者中心，进入「平台管理 → 增强服务」（路径 `/plat-mgt/add-ons`），按[开发者中心 1.8 资源池指引](../../PaaS/1.8/BaseGuide/faq/error_code.md#4313022-资源池为空)在「服务方案」找到 Redis，打开 `0shared` 或 `1exclusive` 对应的「资源池」，点击「添加实例」，填写实际的 `host`、`port` 和 `password`，按需设置「可回收复用」后保存。检查资源池中的可用数量，再在对应应用的「模块配置 → 增强服务」确认发布后绑定的是预期方案。

如果已用上述任一方式把资源池准备好，后续使用脚本发布时加 `--skip-redis-init`，避免再登记默认共享实例；每次发布命令都需带此选项。

<a id="upload-bkce-saas"></a>

## 上传安装包（可选）

按应用执行 `deploy` 时会自动上传，不必重复执行本节。若希望先上传再发布，或后续在开发者中心页面发布，可选脚本和页面中的一种方式。无论哪种方式，上传完成后仍需配置变量并发布目标模块。

### 使用脚本上传

```bash
# 使用 $INSTALL_DIR/saas/bk_cmdb_saas.tgz
bash ./scripts/setup_bkce7_saas.sh upload bk_cmdb_saas

# 也可直接指定文件；仅在确需重传时加 --reupload
bash ./scripts/setup_bkce7_saas.sh upload "$INSTALL_DIR/saas/bk_cmdb_saas.tgz" --reupload
```

PaaS 默认按 SHA-256 去重，已导入相同内容时跳过。`--reupload` 将参数传给 PaaS 的 `smart_tool`，让相同内容的包也重新导入；**它不是部署命令的 `--force`，不会重启或重新发布运行中的模块**。上传后在应用的版本列表核对包版本。

### 在开发者中心页面上传

- **首次创建：** 在开发者中心首页点击「创建应用」，按页面选择「云原生应用 → S-Mart 应用」，选择下载好的包。核对解析到的应用 ID、版本后，点击「确认并创建应用」。
- **更新安装包：** 进入现有应用的「模块配置 → 构建配置」，点击「上传新版本」。同一 S-Mart 应用只需上传一次，不必按模块重复上传。若提示应用 ID 已存在，不要换 ID 重建，应进入原应用更新版本。

更多说明见[开发者中心 S-Mart 应用特性](../../PaaS/1.8/BaseGuide/topics/paas/smart_intro.md)。手工上传后，请先[检查应用环境变量](#saas-environment-variables)，再按[开发者中心发布步骤](#publish-saas-in-paas)发布。

<a id="install-cmdb-saas"></a>

## 部署配置平台 SaaS

配置平台 SaaS（`bk_cmdb_saas`）是配置平台后台对应的前端，发布 `web` 模块。脚本会从部署配置生成应用所需的 MongoDB、Redis 和 API 网关环境变量。如需调整连接池等设置，请在发布前使用[应用专用覆盖文件](#customize-saas-env)。

```bash
bash ./scripts/setup_bkce7_saas.sh deploy bk_cmdb_saas
```

使用 HTTPS 时，核对部署脚本在调用 `upsert_custom_domain` 时传递了 `--https_enabled`，并确认开发者中心的自定义域名和桌面链接均使用 HTTPS。

在开发者中心确认 `web` 模块已成功发布到生产环境。配置平台 SaaS 使用后台已注册的系统 `bk_cmdb`，没有名为 `bk_cmdb_saas` 的独立权限系统。脚本会补齐 `bk_cmdb` 的系统管理员；页面部署时如已在[初始化平台管理员](manual-install-bkce.md#init-admin)时授权，无需重复。未授权时，在中控机的 `$INSTALL_DIR/blueking` 下执行：

```bash
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bk_cmdb
```

用管理员账号打开生产访问地址，确认页面能加载业务或资源列表，而不只是返回登录跳转。

<a id="install-sops"></a>

## 部署标准运维

### 发布模块

确认 `$INSTALL_DIR/saas/bk_sops.tgz` 已下载。配套安装包的模块依次为 `default`、`callback`、`pipeline`、`api`：

```bash
bash ./scripts/setup_bkce7_saas.sh deploy bk_sops
```

脚本会为同一发布环境的四个模块初始化或复用同一个敏感变量 `BKAPP_CALLBACK_KEY`，生产与预发布分别管理。如果提示变量只配置了一部分或不一致，请在开发者中心核对并补齐原密钥。不要在重试时轮换密钥，也不要将密钥写入默认模板或日志。`--skip-default-env` 也会跳过回调密钥的自动初始化和一致性检查，首次安装时请保留默认行为。

在开发者中心确认四个模块均已在生产环境发布成功，且权限中心已注册 `bk_sops`。脚本发布会自动授予系统管理员；页面发布需在中控机的 `$INSTALL_DIR/blueking` 下执行：

```bash
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bk_sops
```

用管理员账号打开标准运维，确认能进入项目及流程页面。

部署失败时，参见 [SaaS 部署问题案例](troubles/deploy-saas.md#sops-pipeline-minimum-availability)。

<a id="install-aitsm"></a>

## 部署 IT 服务管理中心

### 发布模块

确认下载的是 `cw_aitsm`。`bk_itsm` 是另一个应用，不能通过修改包名替换。发布前先核对模块列表，无需解压：

```bash
bash ./scripts/operate_saas.sh get_module "$INSTALL_DIR/saas/cw_aitsm.tgz"
```

社区版只发布 `default` 模块。部分版本的部署脚本会遍历包中声明的全部模块。如果包里还包含 `async`，请先确认包和脚本与本次社区版部署匹配，避免额外发布模块。确认后再执行以下命令。

```bash
bash ./scripts/setup_bkce7_saas.sh deploy cw_aitsm
```

### 授予系统管理员

确认 `default` 模块已成功发布到生产环境，且权限中心已注册 `cw_aitsm`。脚本发布会自动授权；页面发布需在中控机的 `$INSTALL_DIR/blueking` 下执行：

```bash
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system cw_aitsm
```

<a id="init-aitsm-approval"></a>

### 初始化审批资源

在开发者中心确认 `default` 模块在生产环境发布成功。打开 `cw-aitsm` 网关，确认生产环境已经发布，再按调用应用核对资源权限。

- `bk_apigateway` 需要导入和查询流程、创建单据。若使用撤单、同步工单状态或查询审批任务，还要分别核对 `tickets_revoked`、`system_ticket_list`、`approval_tasks`。
- `bk_iam_v4` 需要注册系统、导入和查询流程等权限。具体资源见[审批接口授权案例](troubles/deploy-saas.md#aitsm-approval-permission)。

资源名以配套版本为准。按实际需要补齐缺项，保留已有授权及鉴权设置。

在中控机按顺序执行，逐条确认成功后再执行下一条：

```bash
./scripts/bk-admin.sh flush user
```

```bash
kubectl -n blueking exec deploy/bk-apigateway-dashboard -c bk-apigateway-dashboard -- \
  python manage.py register_to_itsm
```

```bash
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- \
  /usr/local/bin/python manage.py init_tenant_approval_process
```

确认用户刷新没有跳过 IT 服务管理中心。网关导入流程的接口可能异步执行，命令返回后还要在 IT 服务管理中心核对流程是否已启用。部分版本的网关申请和资源申请共用同一条流程，MCP 服务使用另一条。请逐项核对流程绑定，不能只比较数量。

在权限中心核对空间、角色、用户组和策略申请是否已关联相应的默认审批流程。若提示 `403 APP_NO_PERMISSION`，先核对被拒绝的应用和接口，补权后只重试失败的步骤。

用管理员账号打开 IT 服务管理中心的生产入口，发起一次测试审批，核对单据链接能打开、处理结果能回到申请端。

<a id="verify-saas-desktop"></a>

## 授权并验证桌面入口

全部基础 SaaS 发布并验收后，在中控机执行：

```bash
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" bkapp bk_cmdb_saas bk_sops cw_aitsm
./scripts/bk-admin.sh grant "$BK_ADMIN_VIRTUAL_USER_BK_USERNAME" bkapp bk_cmdb_saas bk_sops cw_aitsm
./scripts/set_desktop_default_app.sh -a 'bk_sops,cw_aitsm,bk_cmdb_saas'
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_sops,cw_aitsm,bk_cmdb_saas'
```

同时为平台管理员和服务虚拟用户授予 `bkapp` 权限，避免平台内部通过服务虚拟用户调用这些基础 SaaS 时返回 403。`set_desktop_default_app.sh` 为**追加模式**，会保留此前已设置的默认应用（如基础后台阶段已添加的 `bk_usermgr`、`bk_job`），为以后首次使用桌面的用户设置默认图标；已使用过桌面的用户需要单独执行 `add_user_desktop_app.sh` 添加。管理员账号应至少登录过一次蓝鲸桌面。完成后，从桌面分别打开配置平台、标准运维和 IT 服务管理中心，确认链接指向生产环境。

<a id="saas-environment-variables"></a>

## SaaS 环境变量说明

用 `deploy` 首次发布时，脚本会为需要发布的模块从 values 生成并导入变量，通常不必逐项填写。**只上传安装包不会执行这一步。** 若在开发者中心直接发布，请在对应应用的「模块配置 → 环境变量」中检查或补齐配置；支持逐条新增，也可按页面导出的模板批量导入。页面操作见[自定义环境变量](../../PaaS/1.8/BaseGuide/topics/paas/custom_configvars.md)。

### 作用范围与生效时间

- 环境变量属于某个应用的某个模块。`global` 表示该模块的全部环境，`prod` 仅用于生产，`stag` 仅用于预发布。脚本每次导入 `global` 和本次目标环境的变量。配置名区分大小写，`value` 写成字符串；不要把 `"false"`、`"0"` 当成 YAML 布尔值或数字填写。
- 开发者中心的 [PaaS 内置变量](../../PaaS/1.8/BaseGuide/topics/paas/builtin_configvars.md)和 Redis 等[增强服务注入的变量](../../PaaS/1.8/BaseGuide/topics/paas/services/modify_env.md)不等同于应用自定义变量。不要在自定义变量里覆盖平台保留变量，也不要用手工修改增强服务内置变量替代资源池配置。
- `description` 是说明，`is_sensitive` 标记敏感值。密码、密钥、含鉴权信息的 Redis URL 不写入共享文档或日志。保存变量或变更值后，需要重新发布对应模块才会注入运行容器。

<a id="list-saas-env"></a>

### 查询环境变量：PaaS 已保存值与 values 渲染值

在中控机的 `$INSTALL_DIR/blueking` 目录，用以下两个选项分别查询同一个应用和模块：

```bash
# 查看开发者中心已经保存的自定义变量，包括通过页面或 env set 保存的变量
bash ./scripts/setup_bkce7_saas.sh env list --paas --app-code bk_cmdb_saas --module web --env prod

# 查看本地 values 渲染后会交给导入步骤的变量，不写入 PaaS
bash ./scripts/setup_bkce7_saas.sh env list --values --app-code bk_cmdb_saas --module web --env prod
```

- `--paas` 和 `--values` 二选一。输出按模块、作用范围分组。`--env` 默认 `prod`，改为 `stag` 时列出 `global` 与 `stag`；同名不同范围分别显示，不合并成运行容器的最终值。
- 省略 `--module` 时，`--paas` 列出 PaaS 已注册的所有模块，不需要本地安装包；`--values` 从本地安装包读取模块列表。显式指定 `--module` 可直接按该模块渲染，不需要安装包；请填写真实模块名，不要填 `shared`。
- 普通变量显示具体值（带引号，换行等字符使用转义）；带敏感标记的值默认隐藏。确需查看时，在受控的交互终端加 `--show-sensitive`，不要重定向、接管道或分享终端输出。未标记敏感的值会正常显示，请勿把任何变量查询结果直接贴到工单或日志。
- `--values` 不包含仅在 PaaS 保存的变量或发布时另行初始化的值（如 SOPS 的 `BKAPP_CALLBACK_KEY`）。BKFlow 需要已有的本地密钥文件，查询不会生成密钥。两种查询都不会写入配置或重新发布，也不读取 Pod 的最终环境。

<a id="add-saas-env-keep-existing"></a>

### 新增一个变量并保留已有配置

已部署的 SaaS 如果只需要新增一个变量，先用 [`env list --paas`](#list-saas-env) 检查目标模块的 `global` 和目标环境中是否已有同名变量，再选择一种配置方式：

| 配置方式 | 如何新增 | 如何发布并保留已有配置 |
| --- | --- | --- |
| **通过 values 文件配置（推荐用于非敏感配置）** | 将新变量合并到 `environments/default/custom.yaml` 的 `saas.<应用 ID>.<模块>` 下，保留已有定义，便于审计和回退。专用覆盖文件只能改已有值，不能新增变量。 | 先对目标模块执行 [`deploy … --module <模块> --dry-run`](#preview-saas-deploy)。除计划新增的变量外，其他待导入项应显示「相同」；有意外差异时先核对，无法确认则改用下一种方式。确认后去掉 `--dry-run` 发布，**不加 `--skip-default-env`**，否则新变量不会导入。 |
| **通过命令配置** | 用 [`env set`](#set-saas-env) 给目标模块和作用范围新增一项，**不加 `--overwrite`**。此操作只保存到 PaaS，不修改 values；也可在开发者中心页面单独新增。 | 只重发目标模块，并加 **`--skip-default-env`**，跳过整批变量导入，保留 PaaS 已保存的新变量及其他配置；也可从开发者中心页面重发。 |

只想让变量生效、不想更换版本时，发布前先[查询已部署版本](#list-saas-versions)，确认与本地包目标版本一致。两种方式的完整示例见特性文档的[新增一个变量并保留已有配置](features.md#add-saas-env-keep-existing)。

### SaaS 的主要变量

以下是部署和排查常用的变量。完整定义以安装包配套的 `environments/default/values.yaml` 中 `saas.<应用 ID>` 为准；动态取值见同目录的 `<应用 ID>-env-values.yaml.gotmpl`。不要照抄其他环境的连接信息。

#### 配置平台 SaaS

应用 ID 为 `bk_cmdb_saas`，以下变量用于 `web` 模块。

| 变量 | 用途与取值 |
| --- | --- |
| `BK_CMDB_APP_CODE`、`BK_CMDB_APP_SECRET` | 后台应用 ID 默认是 `bk_cmdb`，密钥取本环境生成的 `app_secret.yaml`。不要改成前端应用 ID。 |
| `BK_HTTP_SCHEMA`、`BK_APIGW_BK_{CMDB,LOGIN,USER,NOTICE}_URL` | 按本环境的访问协议和主域名生成网关地址。通知相关变量不代表必须安装[消息通知中心](install-notice.md)或[消息通知渠道](install-notice-channel.md)，`BK_CMDB_ENABLE_BK_NOTICE` 默认 `"false"`；需要开启配置平台消息通知时将其设为 `"true"`，操作见[开启消息通知](install-notice.md#enable-notice)。 |
| `BK_CMDB_AUTH_SCHENE`、`BK_CMDB_APIGW_JWT_ENABLED`、`BK_CMDB_APIGW_JWT_PUBLICKEY` | 默认对接权限中心（`"iam"`）及网关 JWT。`BK_CMDB_AUTH_SCHENE` 沿用上游变量拼写；公钥由本环境的网关配置生成。 |
| `BK_CMDB_MONGODB_HOST`、`BK_CMDB_MONGODB_PORT`、`BK_CMDB_MONGODB_RS_NAME` | 从 `mongodb7.*` 读取连接端点、端口和副本集；短 Service 名会补齐集群域名。 |
| `BK_CMDB_MONGODB_USERNAME`、`BK_CMDB_MONGODB_PASSWORD`、`BK_CMDB_MONGODB_DATABASE` | 取 `cmdb.mainMongodb.*`，必须与配置平台后台使用同一个库和对应业务账号，不使用 MongoDB 管理员。 |
| `BK_CMDB_MONGODB_MECHANISM`、`BK_CMDB_MONGODB_MAX_IDLE_CONNS`、`BK_CMDB_MONGODB_MAX_OPEN_CONNS`、`BK_CMDB_MONGODB_SOCKET_TIMEOUT_SECONDS` | 默认分别为 `"SCRAM-SHA-1"`、`"100"`、`"3000"`、`"10"`。按后端认证方式和实际容量调整。 |
| `BK_CMDB_REDIS_SENTINEL_HOST`、`BK_CMDB_REDIS_SENTINEL_PORT`、`BK_CMDB_REDIS_PASSWORD`、`BK_CMDB_REDIS_DATABASE` | 使用部署 values 中的 `redis.*`，默认库编号 `"0"`。只登记 PaaS Redis 实例不会改变这些变量。 |

#### 标准运维

应用 ID 为 `bk_sops`，以下变量用于 `default`、`callback`、`pipeline`、`api` 四个模块。

| 变量 | 用途与取值 |
| --- | --- |
| `BKAPP_CALLBACK_KEY` | 脚本在同一发布环境的四个模块间初始化或复用同一个敏感值；预发布和生产分别管理。手工发布时须提前确认四个模块配置一致，不要在重试时轮换。 |
| `BK_NODEMGR_WEB_URL`、`BK_NODEMGR_ENABLE`、`BK_NODEMAN_ENABLE`、`BK_IAM_APIGW_HOST` | 访问地址按部署配置生成；默认启用节点管理 3.0 插件（`"1"`）、关闭旧插件（`"0"`），并对接权限中心 4.0 网关。 |

#### IT 服务管理中心

应用 ID 为 `cw_aitsm`，以下变量用于社区版发布的 `default` 模块。

| 变量 | 用途与取值 |
| --- | --- |
| `BK_PAAS_HOST`、`BKAPP_SAAS_URL`、`BKAPP_IAM_SERVICE`、`BKAPP_IAM_V4_APIGATEWAY_URL`、`BKAPP_IAM_V4_CALLBACK_URL` | 按实际入口生成访问地址和回调地址；`BKAPP_IAM_SERVICE` 默认 `"BK_IAM_V4"`。发布后仍需初始化审批资源。 |
| `BKAPP_REDIS_URL`、`C_FORCE_ROOT` | 缓存地址从 `redis.*` 渲染，含敏感凭据；`C_FORCE_ROOT` 默认 `"True"`，用于启动 Celery Worker。 |

<a id="customize-cmdb-saas-env"></a>
<a id="customize-saas-env"></a>

### 覆盖 SaaS 的默认变量（可选）

本节适用于使用 `saas-env.yaml.gotmpl` 渲染变量的安装包。请先[核对部署脚本的变量入口](#saas-script-flow)。

在 `$INSTALL_DIR/blueking/environments/default/` 下新建 `<应用 ID>-custom-values.yaml.gotmpl`，只填写要修改的变量。以配置平台 SaaS 的 `bk_cmdb_saas-custom-values.yaml.gotmpl` 为例：

```yaml
BK_CMDB_MONGODB_MAX_IDLE_CONNS: "200"
```

- 值必须是字符串，数字、布尔值也要加引号；`""` 表示显式设为空字符串。
- 专用文件只覆盖已定义变量的值，优先于全局 `custom.yaml` 中相同变量的 `value`，不改变其作用范围、说明或敏感标记。应用级文件只填写各目标模块均定义的变量。只改某个模块时，使用 `<应用 ID>-<模块>-custom-values.yaml.gotmpl`，它优先于应用级文件。
- 在全局 `custom.yaml` 定义新变量或修改元数据：`saas.<应用 ID>.shared` 适用于所有模块，`saas.<应用 ID>.<模块>` 可进一步覆盖，如 `saas.bk_cmdb_saas.web`。无需覆盖时不必创建专用文件。不要在专用文件中明文填写密码或密钥。

首次部署使用对应应用的 `deploy` 命令即可。对已部署的应用，修改专用覆盖文件后，按[通过 values 文件配置的发布步骤](#add-saas-env-keep-existing)先预览；除要修改的项外，其他待导入项应显示「相同」。只修改一个模块时，预览和发布都用 `--module` 指定该模块，不加 `--skip-default-env`。

<a id="set-saas-env"></a>

### 修改应用环境变量（可选）

`env set` 按应用、模块和环境写入一项变量，仅保存配置，不会自动发布。`--env` 可选 `prod`（生产）、`stag`（预发布）或 `global`（所有环境）；覆盖同名变量需要加 `--overwrite`。例如修改配置平台 SaaS 的全局连接池设置（与默认变量的作用范围一致）：

```bash
bash ./scripts/setup_bkce7_saas.sh env set \
  --app-code bk_cmdb_saas --module web --env global \
  --key BK_CMDB_MONGODB_MAX_IDLE_CONNS --value '200' --overwrite
```

敏感变量请使用 `--is-sensitive --value-file FILE`，或用 `--value-file -` 从标准输入读取；文件内容按原样传入，不要额外加换行。保存后，按[通过命令配置的发布步骤](#add-saas-env-keep-existing)重发目标模块，避免刚保存的值被默认变量覆盖。此命令需要配套的 7.3 PaaS 支持 `upsert_config_var`。

<a id="publish-saas-in-paas"></a>

## 可选：在开发者中心发布

脚本发布和页面发布二选一。页面发布仍需遵循上面的应用和模块顺序。

1. 确认已[上传配套安装包](#upload-bkce-saas)并[配置环境变量](#saas-environment-variables)。如果应用声明 Redis 等增强服务，先核对对应方案的[资源池](#paas-svc-redis)有可分配实例。
2. 在应用的「部署管理」选择生产环境和正确模块。预编译包选择对应的镜像版本；源码包构建会使用前面上传的 PaaS 运行时。
3. 点击「部署至生产环境」，查看部署日志。模块成功后，确认增强服务已绑定、应用进程没有连接或鉴权错误，并验证访问地址。
4. 页面发布不会执行脚本的收尾。请按应用要求配置域名、默认业务，完成[审批初始化](#init-aitsm-approval)和[桌面授权与验收](#verify-saas-desktop)。

<a id="list-saas-versions"></a>

## 查询已部署的模块版本

在中控机的 `$INSTALL_DIR/blueking` 目录执行：

```bash
bash ./scripts/setup_bkce7_saas.sh version list --app-code bk_sops --env prod
```

省略 `--module` 会列出该应用在开发者中心已注册的所有模块，加 `--module pipeline` 可只查一个模块。默认查 `prod`，可改为 `stag`。版本来自 PaaS 最近一次成功且未下架的发布记录，不是本地安装包的目标版本。未成功发布和已下架的模块无当前版本；有发布任务时另行标注，不把进行中的版本当作当前已部署版本。是否可用仍需检查工作负载和应用入口。

下一步：[部署节点管理及安装 Agent](config-nodeman.md)。
