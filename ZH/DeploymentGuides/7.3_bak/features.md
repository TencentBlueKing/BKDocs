# 7.3 特性

本文以 7.2.21 为基准，说明蓝鲸社区版 7.3 **全新部署**时的产品组合、默认行为和配置变化。产品功能更新见[版本日志](../../VersionLog/7.3/v73.md)，安装步骤见[部署指南](index.md)。

<!-- TODO(发布前): 使用正式配套制品复核本页的版本与默认配置。 -->

**快速定位**：[部署变化](#deployment-overview) · [ESB 默认关闭](#esb-disabled-by-default) · [账号与凭据](#platform-identity) · [权限中心审批链路](#iam-approval-flow) · [存储与全局配置](#storage-and-global-values) · [SaaS 部署](#saas-deployment) · [SaaS 环境变量](#saas-env-values) · [消息通知渠道](#message-notifications) · [节点管理与插件](#node-management) · [监控与日志](#monitoring-datalink) · [AI 特性与 AIOps](#ai-features)

<a id="deployment-overview"></a>

## 部署变化

[快速部署](install-bkce.md)只安装基础后台并初始化平台管理员，不部署基础 SaaS、节点管理、Agent 或按需套餐。下表按部署阶段列出 7.3 的主要变化。

| 部署阶段 | 产品或组件 | 7.3 的变化 |
| --- | --- | --- |
| 基础后台 | [用户管理与权限中心](#user-and-iam-v4) | 默认使用用户管理 V3 和权限中心 4.0。 |
| 基础后台 | [ESB 默认关闭](#esb-disabled-by-default) | 不启用旧 ESB 兼容，也不部署 ESB 服务。 |
| 基础后台 | [存储组件](#storage-and-global-values) | 内置 MySQL 升至 8.4、MongoDB 升至 7.0；新装凭据由脚本统一准备。 |
| 基础 SaaS | [SaaS 环境变量通过 values 管理](#saas-env-values) | 发布脚本按模块生成并导入变量，不再需要为脚本支持的应用逐项填写默认变量。 |
| 基础后台与 SaaS | [权限中心审批链路](#iam-approval-flow) | 权限中心 4.0（`bkiam-v4`）对接 `cw_aitsm`，替代 7.2 的 `bkiam` → `bk_itsm` 组合。 |
| 节点与 Agent | [节点管理 3.0](#node-management)（`bk-nodemgr`） | 使用新版入口管理 Agent、Proxy 和插件；部署后另行上传组件包。 |
| 基础可选组件 | [消息通知渠道](#message-notifications)（`bk-cmsi`） | CMSI 从 API 网关组件管理拆出，作为独立后台按需部署。 |
| 监控日志套餐 | [运维基础计算平台 BKBase v4](#monitoring-datalink) | 先部署 BKBase v4，再部署监控和日志平台；指标改存 VictoriaMetrics，日志仍存 Elasticsearch。 |
| AIOps 套餐与产品接入 | [AI 特性与 AIOps](#ai-features) | 按需部署 AIDev、BKFara；已部署产品的 AI 能力需分别开启，不随基础套餐启用。 |
| 独立扩展 SaaS | [蓝鲸图表平台（BKVision）](install-bkvision.md)（`bk_vision`） | 提供独立部署入口，用于制作和展示数据看板，不随基础 SaaS 发布。 |

<a id="esb-disabled-by-default"></a>

## ESB 默认关闭

蓝鲸社区版 7.3 **全新部署默认不启用旧 ESB 兼容，也不部署 ESB 服务**。API 网关的两个配置项默认均为 `false`：

| 配置项 | 控制内容 |
| --- | --- |
| `legacyEsb.enabled` | 是否启用旧 ESB 兼容。 |
| `bkEsb.enabled` | 是否部署 ESB 服务。 |

<a id="platform-identity"></a>

## 账号与凭据

<a id="user-and-iam-v4"></a>

### 用户管理 V3 与权限中心 4.0

7.2 默认使用用户管理 V2 和权限中心 3.0。7.3 全新部署的 `bk-user` 使用 V3，API 网关默认使用新版登录入口；权限中心改用 `bk-iam-v4`，不再部署旧版。

| 配置项 | 7.3 默认行为 |
| --- | --- |
| `useLoginV3Url` | API 网关的产品级配置，默认 `true`，使用用户管理 V3 的登录入口。 |
| `bkiam.enabled` | 默认 `false`，只控制旧版权限中心，不影响 `bk-iam-v4`。 |
| `bkapigateway.iamV4Enabled` | API 网关对接权限中心 4.0 的全局开关，初始为 `false`。用户管理、权限中心和服务虚拟用户就绪后，快装会将其设为 `true` 并重新部署网关；分步部署在同一阶段手动开启。 |
| `apiserver.iamVersion` | 开发者中心的产品级配置，默认 `v4`。 |

详见[部署基础套餐后台](manual-install-bkce.md#deploy-base)。审批单据的处理方式见[权限中心审批链路](#iam-approval-flow)。

### 平台管理员与服务虚拟用户

7.3 全新部署不再使用固定的 `admin` 作为平台管理员登录名。`prepare_credentials.sh --init` 分别生成两类账号的登录名，写入 `environments/default/credentials-values.yaml`。续跑复用已有值；账号由后续部署步骤在用户管理中创建。

| 账号 | 配置项 | 用途与区别 |
| --- | --- | --- |
| 平台管理员（实体用户） | `platformAdmin.loginName`、`platformAdmin.password` | 登录蓝鲸桌面和管理平台。新装随机生成登录名和初始密码；快装直接读取这两项初始化管理员，不提示输入，也不将这两项传给 Helm。见[获取初始登录信息](install-bkce.md#desktop-login)。 |
| 服务虚拟用户 | `bkAdminVirutalUser` | 供配置平台、作业平台、权限中心、节点管理等组件进行服务间调用。仅随机生成登录名；无密码，不能登录蓝鲸桌面。字段名沿用模板中的 `Virutal` 拼写。 |

#### 登录名与内部用户标识

**`LOGIN_NAME` 是登录名，`BK_USERNAME` 是蓝鲸内部用户标识。** 在蓝鲸 7.3 全新部署中，同一个账号的这两个值不是一回事：登录页识别实体用户的登录名；权限中心、开发者中心和桌面管理等接口使用 `BK_USERNAME`（用户管理中的 `tenant_user_id`）识别用户。内部标识在用户创建后查询取得，不能从登录名推算，也不应拿来登录。

初始化完成后，部署流程将两个账号的登录名和内部标识写入中控机的 `~/.config/blueking/env.sh`。在新终端执行 `source "$HOME/.config/blueking/env.sh"` 后，可直接在后续运维命令中引用这些变量：

| 环境变量 | 记录的值 | 什么时候用 |
| --- | --- | --- |
| `BK_DEFAULT_SUPERUSER_LOGIN_NAME` | 平台管理员的登录名，来自 `platformAdmin.loginName`。 | 在蓝鲸登录页输入它，并使用对应密码；也可用它查询该管理员的内部标识。 |
| `BK_DEFAULT_SUPERUSER_BK_USERNAME` | 上面同一个管理员的内部标识。 | 给平台管理员授权、设置开发者中心管理员或给其添加桌面应用时使用，例如 `bk-admin.sh grant`、`bk-admin.sh su` 和 `add_user_desktop_app.sh -u`。 |
| `BK_ADMIN_VIRTUAL_USER_LOGIN_NAME` | 服务虚拟用户的登录名，对应配置项 `bkAdminVirutalUser`。 | 创建或查询虚拟用户，以及填写明确要求虚拟用户 `login_name` 的组件配置时使用。它虽然叫登录名，但虚拟用户没有密码，不能登录蓝鲸桌面。 |
| `BK_ADMIN_VIRTUAL_USER_BK_USERNAME` | 上面同一个虚拟用户的内部标识。 | 为虚拟用户授权，或给节点管理、BKBase 等组件传入要求 `bk_username` 的服务调用身份时使用。可用 `./scripts/bk-admin.sh vuser uid "$BK_ADMIN_VIRTUAL_USER_LOGIN_NAME"` 查询。 |

> 名称后缀用来区分取值：登录页使用管理员的 `*_LOGIN_NAME`；运维命令要求 `BK_USERNAME` 时，则按授权对象选择管理员或虚拟用户对应的 `*_BK_USERNAME`。不要将两类账号或两种标识互换。具体变量以本环境为准，见[初始化平台管理员](manual-install-bkce.md#init-admin)。

适配 7.3 的 SaaS 则通过 `BKPAAS_ADMIN_USERNAME` 读取服务虚拟用户的**登录名**，不再写死 `admin`。部署开发者中心时，Helmfile 将 `bkAdminVirutalUser` 传给 PaaS Chart 的 `apiserver.bkAdminUsername`；支持该变量的 PaaS 再将服务端 `ADMIN_USERNAME` 作为内置变量注入发布的 SaaS 模块。它不是实体管理员登录名、`BK_USERNAME`、中控机运维变量或脚本导入的自定义变量；使用配套版本时无需逐个应用手动添加。

### 凭据初始化与文件

`prepare_credentials.sh --init` 统一准备账号、存储密码、应用密钥及组件间认证材料，**默认只补齐缺项，不更换已有凭据**。以下文件均位于 `$INSTALL_DIR/blueking/environments/default/`，权限为 `0600`。部署完成后请妥善备份，不要提交到 Git 或打进发布包。

| 文件 | 保存内容 |
| --- | --- |
| `credentials-values.yaml` | 平台账号、存储服务及组件的访问凭据、加密和签名材料。 |
| `app_secret.yaml` | 按应用 ID 保存密钥，例如 `appSecret.bk_job`、`appSecret.bk_nodemgr`，用于应用身份认证。 |
| `bkapigateway_builtin_keypair.yaml` | 按内置网关保存 `builtinGateway.<网关名>` 下的 `appCode`、`privateKeyBase64`、`publicKeyBase64`；每个内置网关使用独立的 RSA 密钥对。 |

以下是 `credentials-values.yaml` 的主要配置项。平台管理员的登录凭据见上节。

| 用途 | 主要配置项 | 说明 |
| --- | --- | --- |
| 用户管理 | `bkuser.initalAdminPassword`、`bkuser.encryptSecretKey`、`bkuser.bkApigwToBkUserInnerBearerToken` | 分别用于内置维护账号、登录服务加密和 API 网关内部认证。内置维护账号不是桌面管理员；字段名沿用模板拼写。 |
| 内置存储 | `mysql.rootPassword`、`mongodb7.rootPassword`、`mongodb7.replicaSetKey`、`redis.password`、`redisCluster.password`、`rabbitmq.password`、`rabbitmq.erlangCookie`、`elasticsearch.password`、`bkapigateway.etcd.password` | 生成访问密码及 MongoDB 副本集、RabbitMQ 节点间认证材料；`root`、`elastic` 等固定用户名不随机化。 |
| 业务数据库账号 | `bkauth.mysql.*`、`bkapigateway.mysql.*`、`paas.mysql.*`、`job.mysql.*` 等 | 新装按模块准备账号和密码。同步组件时按需建库、创建账号和授权，见[业务库和账号的创建时机](storage-services.md#module-db-users)。 |
| 配置平台、管控平台与制品库存储 | `cmdb.mainMongodb.*`、`cmdb.watchMongodb.*`、`cmdb.zookeeper.*`、`gse.mongodb.*`、`gse.zookeeper.token`、`bkrepo.externalMongodb.*` | 为访问 MongoDB 或 ZooKeeper 准备独立账号或令牌；配置平台的主库和监听库凭据分开配置。 |
| API 网关与权限中心 4.0 | `bkapigateway.encryptKey`、`bkapigateway.djangoSecretKey`、`bk-iam-saas.itsmSystemToken`、`bkiamv4.rabbitmq.*` | 网关分别生成加密密钥与 Django 签名密钥，后者不复用应用密钥；权限中心使用独立的 RabbitMQ 账号和对接 IT 服务管理中心的系统令牌。 |
| 制品库管理与网关认证 | `bkrepo.common.password`、`bkrepo.jwtSecretKey`、`bkrepo.gateway.accessKey`、`bkrepo.gateway.secretKey`、`bkrepo.gateway.authorization` | 准备管理员密码、JWT 签名密钥和网关凭据；`authorization` 由同组 `accessKey`、`secretKey` 派生，无需另填。 |
| 作业平台服务凭据 | `job.mongodb.*`、`job.rabbitmq.*`、`job.bkrepo.*`、`job.security.actuator.user.password` | 分别用于访问 MongoDB、RabbitMQ、制品库以及认证 Actuator 管理端点。 |
| 作业平台加密与 TLS | `job.encrypt.password`、`job.encrypt.sm2PrivateKey`、`job.encrypt.sm2PublicKey`、`job.security.privateKeyBase64`、`job.security.publicKeyBase64`、`job.gatewayTLS.*` | 准备加密口令、SM2 和 RSA 密钥对以及作业网关的密钥库、信任库和密码。公私钥须成对保留；作业网关 TLS 与站点 HTTPS、GSE 配套证书无关。 |
| 节点管理 3.0 | `nodemgr.mongodb.*`、`nodemgr.bkrepo.*`、`nodemgr.jwt.symmetricKey`、`nodemgr.encryptKey` | 准备 MongoDB 和制品库的访问凭据、JWT 密钥和后端加密密钥，不含 GSE 槽位 token。 |
| 开发者中心与消息通知渠道 | `paas.encryptKey`、`paas.servicesJwtClientKey`、`paas.healthzToken`、`paas.rabbitmq.*`、`paas.bkrepo.*`、`cmsi.encryptSecretKey`、`cmsi.healthzToken` | 准备 PaaS 加密、服务间 JWT 认证和健康检查凭据，以及 RabbitMQ、制品库账号；通知渠道使用独立的加密密钥和健康检查令牌。 |
| 监控平台、日志平台与 AIDev | `bkmonitor.rabbitmq.*`、`bkmonitor.bkrepo.*`、`bklog.rabbitmq.*`、`bklog.bkrepo.*`、`bkaidev.rabbitmq.*`、`bkaidev.bkrepo.*` | 启用对应套餐时，各产品使用独立的 RabbitMQ 和制品库账号。 |
| 服务配置中心 | `bscp.credential.masterKey`、`bscp.mysql.password`、`bscp.vaultMysql.password`、`bscp.redis.password`、`bscp.bkrepo.*` | 准备加密主密钥和依赖服务凭据；默认 Vault 的 MySQL 密码复用 `bscp.mysql.password`。已有密文的环境不要重新生成主密钥。见[服务配置中心](install-bscp.md)。 |
| 蓝鲸图表平台 | `bkvision.symmetricKey`、`bkvision.screenshotSignSecret` | 分别用于主应用加密和看板截图签名，部署 [BKVision SaaS](install-bkvision.md) 时使用。 |

**不由凭据脚本生成的材料**：PaaS 初始应用集群的 `apps.k8sInitialCluster.token` 来自 Kubernetes ServiceAccount，GSE 证书及对应材料来自配套证书包，节点管理 3.0 的 GSE 槽位 token 来自槽位注册。接入外部存储时，要使用外部服务已有的账号和密码。详见[统一凭据](custom-values.md#prepare-credentials)。

<a id="cw-aitsm"></a>
<a id="iam-approval-flow"></a>

## 权限中心审批链路

7.3 全新部署不仅将权限中心从 3.0 更新到 4.0，也更换了处理权限申请单据的服务：

| 版本 | 审批链路 | 说明 |
| --- | --- | --- |
| 7.2.21 | `bkiam` → `bk_itsm` | 权限中心 3.0（Helm release `bk-iam`）调用旧版流程服务处理权限申请单据。 |
| 7.3 | `bkiam-v4` → `cw_aitsm` | 权限中心 4.0（Helm release `bk-iam-v4`）对接新版 IT 服务管理中心，不再用 `bk_itsm` 处理权限申请单据。 |

**权限中心仍负责发起权限审批，并在审批通过后授予权限；对接的审批服务负责流转单据和回传结果。** 7.3 中，权限中心后台就绪不代表审批可用；还需部署 `cw_aitsm`、完成接口授权和审批流程初始化。具体步骤和回传验收见[初始化审批资源](manual-install-saas.md#init-aitsm-approval)。

<a id="storage-and-global-values"></a>

## 存储与全局配置

### 内置存储版本

下表对比全新部署的**默认镜像版本**，不是 Helm Chart 版本。RabbitMQ 保持 3.10.8，实际取值以配套部署包配置为准。

| 组件 | 7.2.21 | 7.3 |
| --- | --- | --- |
| MySQL | 8.0.37 | **8.4.11** |
| MongoDB | 4.4.10 | **7.0.12** |
| Redis（单实例与 Redis Cluster） | 6.2.7 | 6.2.24 |
| Elasticsearch | 7.16.2 | 7.17.29 |
| ZooKeeper | 3.8.0 | 3.8.8 |
| etcd | 3.5.4 | 3.5.36 |

- **MySQL**：内置实例仍为 `bk-mysql8`，通过 `bitnamiMysql8.enabled` 启停，连接配置仍使用 `mysql.*`。
- **MongoDB**：内置实例改为 `bk-mongodb7`，默认启用 `bitnamiMongodb7.enabled`，不再部署旧的 `bk-mongodb`。配置平台、管控平台、作业平台、制品库和节点管理 3.0 默认使用 `mongodb7.host`、`mongodb7.host_port`、`mongodb7.rsName` 连接，不再读取旧的 `mongodb.*`；`mongodb7.replicaCount` 和 `mongodb7.size` 只影响内置实例。

使用内置组件时无需手动指定镜像版本。使用自建数据库时，在部署基础后台前配置外部连接并关闭对应的内置实例，见[部署或对接存储服务](storage-services.md#external-storage)。

### 全局配置的默认行为

需要覆盖全局 values 时，把改动写入 `$INSTALL_DIR/blueking/environments/default/custom.yaml`，不要直接修改部署包的 `values.yaml`。

| 配置项 | 7.3 的变化 |
| --- | --- |
| `gse.env` | 默认 `gse`，是环境标识而不是目录。节点管理 3.0 根据它生成 Agent、插件通信（IPC）和主机标识（`hostid`）等路径；配置平台、监控和日志采集也使用相同标识生成对应路径。 |
| `mysql.host`、`redis.host`、`rabbitmq.host` 等 | 配置键不变。已适配的模板会把内置 Kubernetes Service 短名补全为服务所在命名空间的完整域名，不会给外部 IP 或完整域名添加集群 DNS 后缀。见[外接存储](storage-services.md#external-storage)。 |
| `bkDomainScheme` | 配置键不变。设为 `https` 时，开发者中心初始应用集群的 `enable_https_by_default` 为 `true`。这不会替代入口证书，见[准备 HTTPS 入口](custom-values.md#configure-https)。 |

### 默认业务与业务集 ID

| 配置平台对象 | 7.2.21 | 7.3 |
| --- | --- | --- |
| 蓝鲸业务（`bk_biz_id`） | `2` | `1` |
| 蓝鲸业务集（`bk_biz_set_id`） | `9991001` | `1` |

两个默认值相同，但代表不同对象。API 网关的 `BCS_CLUSTER_BK_BIZ_ID`、监控平台的 `monitor.config.defaultBkBizID`、日志平台的 `BKAPP_BLUEKING_BK_BIZ_ID` 使用**业务 ID**；保留给监控调用的 `bk-nodeman` 后端参数 `config.bluekingBizId` 实际使用**业务集 ID**。使用默认模板无需手填；复用自定义配置时，应按字段含义填写 7.3 环境中的实际 ID。

<a id="saas-and-notifications"></a>
<a id="saas-deployment"></a>

## SaaS 部署

### 按应用发布

7.3 使用独立脚本**按应用 ID 发布 SaaS**。完成[部署前置准备](manual-install-saas.md#saas-deployment-flow)并下载应用包后，例如在中控机发布配置平台 SaaS：

```bash
cd "$INSTALL_DIR/blueking"
source ~/.config/blueking/env.sh
bash ./scripts/setup_bkce7_saas.sh deploy bk_cmdb_saas
```

脚本上传安装包，按模块[生成并导入环境变量](#saas-env-values)，再发布模块。默认发布到生产环境（`prod`），可用 `--env stag` 发布到预发布环境。[单独登记 Redis 实例](manual-install-saas.md#paas-svc-redis)和[单独上传安装包](manual-install-saas.md#upload-bkce-saas)都不会触发发布。

<a id="saas-env-values"></a>
<a id="saas-环境变量通过-values-管理"></a>

## SaaS 环境变量通过 values 管理

**7.2 按部署指南在开发者中心手动新增或批量导入环境变量；7.3 使用配套脚本发布时，默认从部署 values 生成变量，并在发布前导入开发者中心（PaaS）。** 例如，配置平台 SaaS 的 MongoDB 连接信息从 `mongodb7.*` 和 `cmdb.mainMongodb.*` 生成，不用在后台配置和 SaaS 环境变量里重复填写。

脚本通过 `saas-env.yaml.gotmpl` 按模块渲染变量。Helmfile 只执行 `write-values`，不安装或更新 Helm release。脚本先导入目标环境（`prod` 或 `stag`）及 `global` 的变量，再发布模块；没有要导入的变量时直接发布。**只上传安装包不会导入变量**；直接在 PaaS 页面发布时，仍需检查或补齐对应模块的配置。

### 配置来源与覆盖顺序

下表按优先级从低到高排列，后者覆盖前者。配置文件位于 `$INSTALL_DIR/blueking/environments/default/`。

| 配置来源 | 适用场景 |
| --- | --- |
| 应用模板 `<应用 ID>-env-values.yaml.gotmpl` | 根据部署 values 和凭据生成动态默认值。域名、数据库连接等共用配置优先在对应的平台配置中调整。 |
| 默认 `values.yaml` 与全局 `custom.yaml` | 默认定义位于 `saas.<应用 ID>.shared` 或 `saas.<应用 ID>.<模块>`，模块配置覆盖 `shared`。新增变量或调整定义写入 `custom.yaml` 的对应路径，不直接修改部署包的默认文件。 |
| 应用专用 `<应用 ID>-custom-values.yaml.gotmpl` | 覆盖该应用已有变量的值。例如在 `bk_cmdb_saas-custom-values.yaml.gotmpl` 中写 `BK_CMDB_MONGODB_MAX_IDLE_CONNS: "200"`。 |
| 模块专用 `<应用 ID>-<模块>-custom-values.yaml.gotmpl` | 仅覆盖指定模块的同名变量，优先于应用专用文件。 |

**`shared` 是同一个应用下所有模块的公共变量定义，不是一个可发布的模块。** 渲染某个模块时，脚本先读取 `saas.<应用 ID>.shared`，再合并 `saas.<应用 ID>.<模块>`；同名变量以模块中显式填写的字段为准，其余字段仍继承自 `shared`。只给一个模块用的变量，直接写在该模块下，不要放进 `shared`。

例如，下面在 `custom.yaml` 中为标准运维各模块定义生产日志级别 `INFO`，只将 `pipeline` 模块的值改为 `WARN`（变量名仅为示例）：

```yaml
saas:
  bk_sops:
    shared:
      APP_EXAMPLE_LOG_LEVEL:
        env: prod
        value: "INFO"
    pipeline:
      APP_EXAMPLE_LOG_LEVEL:
        value: "WARN"
```

`shared` 决定**哪些模块继承**，`env` 决定变量在各模块的**哪个环境生效**。上例中 `pipeline` 仍继承 `env: prod`，因此预发布不导入这一项；如果只重发 `pipeline`，也不会把这次配置写入其他模块。

应用和模块专用文件使用平铺的 `变量名: "值"` 格式，只改已定义变量的 `value`，不改作用范围（`env`）、说明（`description`）或敏感标记（`is_sensitive`）。

### 查询已保存值和本地渲染值

[用 `env list --paas` 和 `env list --values` 分别查询](manual-install-saas.md#list-saas-env)。前者反映开发者中心当前保存的配置，后者反映中控机上 values 合并后的渲染结果；两边不同通常说明页面改动尚未同步到 values，或本地改动尚未导入 PaaS。两种查询都不写入配置、不发布，也不代表 Pod 当前实际读取的值。

<a id="add-saas-env-keep-existing"></a>

### 新增一个变量并保留已有配置

以配置平台 SaaS 的 `web` 模块为例，只给生产环境新增一个变量。请先在开发者中心或用 [`env list --paas`](manual-install-saas.md#list-saas-env) 确认该模块的生产和全局配置没有同名变量。下面的 `CMDB_EXAMPLE_FLAG` 仅为示例，实际请使用应用会读取的变量名。以下两种配置方式任选其一，配置后再执行发布命令。

#### 方式一：通过 values 文件配置（推荐）

将新变量合并到 `$INSTALL_DIR/blueking/environments/default/custom.yaml` 的对应节点，不要替换已有的 `saas:` 配置。建议将不含敏感值的配置纳入版本管理，便于审计变更、复核和回退。不要把明文密钥写进配置文件或版本库。

```yaml
saas:
  bk_cmdb_saas:
    web:
      CMDB_EXAMPLE_FLAG:
        env: prod
        value: "true"
        description: "示例开关"
```

此时新变量只保存在文件中，尚未写入开发者中心。发布前给相同部署命令加 [`--dry-run`](manual-install-saas.md#preview-saas-deploy)，按变量名和作用环境检查差异。**除计划新增的变量外，本次会导入的 `global` 和目标环境变量应显示「相同」**。若其他变量显示「新增」「将覆盖」或「无法比对」，先核对；无法确认时改用方式二，不要直接重新导入整批变量。预览不会输出变量值或写入 PaaS。

#### 方式二：通过命令配置

用 [`env set`](manual-install-saas.md#set-saas-env) 直接给目标模块新增一项，**不加 `--overwrite`**。命令只写入开发者中心，不会修改 values 文件，也不会自动发布。敏感值使用 `--is-sensitive --value-file FILE`，不要把明文密钥放在命令行上。

```bash
cd "$INSTALL_DIR/blueking"
bash ./scripts/setup_bkce7_saas.sh env set \
  --app-code bk_cmdb_saas --module web --env prod \
  --key CMDB_EXAMPLE_FLAG --value 'true' --description '示例开关'
```

### 重新发布模块使配置生效

以下命令在 `$INSTALL_DIR/blueking` 执行。先用 `bash ./scripts/setup_bkce7_saas.sh deploy --help` 确认支持 `--module`。单模块发布使用本地安装包声明、且已上传到开发者中心的版本；如果只想让变量生效，先[查询该模块当前已部署的版本](manual-install-saas.md#list-saas-versions)，确认与本地包的目标版本一致。

- **通过 values 文件配置**：核对无误后重新渲染并导入目标模块变量，再发布。**不要加 `--skip-default-env`**，否则新变量也不会被导入。

  ```bash
  bash ./scripts/setup_bkce7_saas.sh deploy bk_cmdb_saas --module web --env prod
  ```

- **通过命令配置**：确认 `env set` 成功后，加 `--skip-default-env`，跳过整批变量导入，保留已保存的新变量和原有配置。

  ```bash
  bash ./scripts/setup_bkce7_saas.sh deploy bk_cmdb_saas \
    --module web --env prod --skip-default-env
  ```

`--module` 仅重发指定的已部署模块，不上传安装包、不登记 Redis，也不执行域名、权限和桌面等应用级收尾。BKFlow 单模块重发必须加 `--skip-default-env`，请采用方式二，以保留现有回调密钥和模块间令牌。旧包不支持 `--module` 时，可先在开发者中心新增变量，再用页面重发当前版本。首次安装仍走整应用流程。发布后，核对新增变量已生效、原有配置未变化。

详见[发布流程与取值优先级](manual-install-saas.md#saas-script-flow)、[常用环境变量](manual-install-saas.md#saas-environment-variables)和[覆盖默认变量](manual-install-saas.md#customize-saas-env)。

<a id="message-notifications"></a>

## 消息通知渠道

7.2 的 CMSI 由 API 网关组件管理提供；7.3 将其拆为独立后台 `bk-cmsi`。它是**基础可选组件**，不随基础套餐安装。需要发送邮件、短信、语音或企业微信消息时，按需部署并配置实际使用的渠道。

7.3 各产品默认调用 `bk-cmsi` 网关（`bkapi.<主域名>/api/bk-cmsi/prod`）。通过 `06-bkcmsi.yaml.gotmpl` [部署消息通知渠道](install-notice-channel.md)，用 `./scripts/bk-admin.sh cmsi <渠道>` 配置，再在网关的「在线调试」中验证发送接口。

<a id="node-management"></a>

## 节点管理与插件

### 节点管理 3.0 与组件包

全新部署统一使用**节点管理 3.0**（`bk-nodemgr`）安装 Agent、管理 Proxy 与插件，通过网络单元配置直连和跨网接入。旧版节点管理 2.x（`bk-nodeman`）不再提供前端或 SaaS（`ingress.enabled`、`saas.enabled` 为 `false`），但保留后端供监控平台调用（`backend.enabled` 为 `true`），无需手动启用旧版入口。

基础套餐快装不上传节点管理组件包。部署 `bk-nodeman` 后端后，需[单独上传 `bkmonitorbeat`](config-nodeman.md#upload-nodeman-bkmonitorbeat)。部署节点管理 3.0 后，仍需运行 `./scripts/setup_bkce7.sh -u nodemgr_packages` [上传组件包](config-nodeman.md#download-nodemgr-packages)；这两次上传的目标不同，不再使用 7.2 的 `nm_gse_full` 流程。

<a id="nodemgr-plugin-v2-v3"></a>

### V2 与 V3 插件目录

V2、V3 是两代插件规范，**不是 Agent 版本**。两代插件都由目标主机上的 GSE Agent（`gse_agent`）托管。

| 对比项 | V2 | V3 |
| --- | --- | --- |
| 安装方式 | 沿用共享的 `plugins/` 目录 | 使用 `plugin/<插件分组>/<插件名>/` 独立部署和升级 |
| GSE 托管命名空间 | `nodeman` | `bk-nodemgr` |
| 常见日志根目录 | `/var/log/gse/plugins/` | `/var/log/gse/plugin/` |

以下为 Linux 默认 GSE 环境 `gse` 中 `bkmonitorbeat` 在目标主机上的典型路径。V3 路径中的 `default` 是插件分组名，不是管控单元名。

| 文件或目录 | V2 | V3 |
| --- | --- | --- |
| 根目录 | `/usr/local/gse/plugins/` | `/usr/local/gse/plugin/default/bkmonitorbeat/` |
| 可执行文件（相对根目录） | `bin/bkmonitorbeat` | `bin/bkmonitorbeat` |
| 主配置（相对根目录） | `etc/bkmonitorbeat.conf` | `etc/bkmonitorbeat.conf` |
| 子配置（相对根目录） | `etc/bkmonitorbeat/` | `etc/bkmonitorbeat/` |
| 数据和运行时目录 | 共享 `data/`、`run/`，可另行配置 | 插件目录下独立的 `data/`、`run/`，如 PID 文件 |

实际路径以节点管理的 `gseDeployConfs` 和插件配置为准；未下发的插件或子配置不会出现。上传输出中的 `plugin-v2`、`plugin-v3` 是服务端制品分类，不是目标主机目录名。

> **不要在同一台主机同时运行 V2 和 V3 的 `bk-collector`。** GSE 托管命名空间只区分进程，不隔离监听端口。两代 `bk-collector` 默认使用相同端口；切换时先停止 V2，确认端口释放后再启动 V3 并验证上报。

更多差异见[《插件 V2 / V3 部署模式、兼容共存与迁移方案》](https://github.com/TencentBlueKing/bk-nodemgr/blob/master/docs/concepts/plugin/v2_v3_compatibility_and_migration.md)第 6 节。

<a id="monitoring-datalink"></a>

## 监控与日志

### 数据链路对比

7.3 的主要变化在采集后的处理和存储：**指标经 BKBase v4 写入 VictoriaMetrics，日志经 BKBase v4 清洗后仍写入 Elasticsearch。**

| 环节 | 7.2.21 | 7.3 |
| --- | --- | --- |
| 指标采集 | GSE Agent 托管 `bkmonitorbeat`、`bk-collector` 等；容器指标由 `bkmonitor-operator` DaemonSet 采集 | 采集方式不变。数据仍经 `gse_agent`、GSE Server（`gse-data`）写入 Kafka。 |
| 指标处理 | 监控平台自身的数据链路组件（`transfer`）处理 | 改由 BKBase v4 接入和处理，BKBase 与监控平台共用 Kafka。 |
| 指标存储与查询 | InfluxDB 随监控存储部署，`unify-query` 查询 InfluxDB 等存储 | `bkbase-vm` 的 `vminsert`、`vmselect`、`vmstorage` 分别负责写入、查询和持久化，`unify-query` 通过 BKBase v4 接口查询。 |
| 日志处理与检索 | `bklog-collector`、`bkunifylogbeat` 等经 GSE 上报；日志平台使用 Elasticsearch | 采集方式不变。日志经 Kafka 进入 BKBase v4 的 `bk_log` DataLink 清洗，由 `ElasticSearchBinding` 写入基础套餐 Elasticsearch；`bklogDefaultEs` 指向同一套 Elasticsearch。日志和事件不写入 VictoriaMetrics。 |

```mermaid
flowchart LR
  M["主机与容器指标"] --> T["7.2：监控平台 transfer"] --> I["InfluxDB"]
  M --> B["7.3：BKBase v4"] --> V["VictoriaMetrics"]
  L["7.3：采集日志"] --> C["BKBase v4 清洗"] --> E["Elasticsearch"]
```

### 部署、配置与验收

- **部署顺序**：7.3 需先部署 BCS，再按 BKBase v4 → 监控平台 → 日志平台部署，7.2 可直接部署监控和日志平台。BKBase 使用独立的 `bkbase-helmfile`，生成配置时强依赖 BCS 网关凭据用于计算资源编排（使用容器监控、容器日志等功能时还需在 BCS 纳管当前集群）；默认复用基础套餐的 Redis 和 Elasticsearch，并部署 MySQL、HDFS、Doris 和 VictoriaMetrics。
- **监控存储**：7.2 的 `monitor-storage.yaml.gotmpl` 部署 Kafka、Consul 和 InfluxDB；7.3 的 `blueking/monitor-storage.yaml.gotmpl` 虽仍保留 InfluxDB 定义，但部署套餐时只选择 Kafka 和 Consul。7.3 默认设置 `influxdb-proxy.enabled: false`，指标链路不依赖 InfluxDB。
- **容量规划**：为 VictoriaMetrics 规划 CPU、内存和数据卷（单卷建议 100 GiB），同时为 BKBase 的 MySQL、HDFS、Doris 以及 Kafka、Elasticsearch 留出容量。见[资源及环境要求](prepare.md#bkbase-storage-sizing)。
- **配置位置**：`vmstorage.resources` 在 `bkbase-helmfile/environments/custom/vm-values.yaml.gotmpl` 覆盖；`vm.storageClass` 在 `bkbase-helmfile/environments/custom/values.yaml` 设置，留空时使用集群默认 StorageClass。`unify-query` 的 `bk_data.uri_path` 默认为 `api/bk-base/prod/v4`；独立部署 BKBase Redis 时，按 BKBase 的 `ddRedis` 配置设置 `monitor.config.bkBaseRedisHost`、`bkBaseRedisPort`、`bkBaseRedisPassword`。
- **验收**：主机和所需的容器指标可查后，再部署日志平台。部署日志平台前，确认 Elasticsearch 为 `green`，并禁止自动创建 `write_*` 索引；部署后单独验证日志采集与检索。

详见[部署监控日志套餐](install-co-suite.md#deploy-bkbase)。

<a id="ai-features"></a>

## AI 特性与 AIOps

7.3 支持开发和发布智能体，也支持在作业平台、标准运维、蓝鲸图表平台等产品中按需启用 AI 能力。**基础套餐不会部署 AIOps 套餐，也不会自动开启各产品的 AI 功能。** 部署 AIDev 后，仍需按产品接入；使用产品内的 AI 功能不要求部署 BKFara。

### AIOps 套餐

| 产品 | 用途与部署依赖 |
| --- | --- |
| [AI 开发助手（AIDev）](install-bkaidev.md)（`bk-aidev`） | 提供智能体工作台，支持开发、调试和发布智能体。部署并初始化后，先接入可用模型并验证智能体。 |
| [分析处置平台（BKFara）](install-bkfara.md)（`bk-fara`） | 用于告警接入、故障分析和处置。先部署 AIDev，确认监控平台可用，并准备[流程引擎空间](install-flowengine.md#prepare-bkfara-space)。 |

<a id="ai-xiaojing"></a>

### 作业平台与标准运维的 AI 小鲸

启用 AI 后，作业平台和标准运维的页面右下角提供 **AI 小鲸**入口。除打开助手外，也可以从脚本编辑器或任务页面发起针对当前内容的检查和分析，不必先切换到 AIDev。

| 产品 | 页面入口与用途 |
| --- | --- |
| 作业平台 | **脚本编辑器**：点击 AI 小鲸检查当前脚本，获取语法、逻辑问题及修改建议。**失败步骤的执行结果页**：脚本执行失败时，可结合脚本、参数和日志分析报错；文件分发失败时，可查看失败原因和处理建议。详见[作业平台 AI 小鲸](../../JOB/3.12/UserGuide/Features/AI-assistant.md)。 |
| 标准运维 | **页面悬浮助手**：可结合当前页面查询产品用法。**任务执行页**：通过「失败排查」或失败节点的 AI 入口分析原因，也可用「任务总结」回顾执行情况。**脚本编辑器**：可辅助编写或检查脚本。详见[标准运维 AI 助手](../../SOPS/3.35/UserGuide/ProductFeatures/ai_and_mcp.md)。 |

页面内主动发起分析，与模板自动发送 AI 分析通知是两项不同能力；需要自动通知时，还要另外开启通知配置。AI 小鲸提供辅助建议，不能替代脚本审查和安全检查。

### 各产品按需开启 AI

接入 AIDev 前，确认模型可用、目标产品已部署，并为产品应用授予所需的 AIDev 生产网关 API 权限。需要在 AIDev 中发布产品智能体时，将对应应用加入 AIDev 空间；**空间可选应用、网关授权和产品开关是三件事，不能互相替代。**

| 产品 | 能力与开启方式 |
| --- | --- |
| 作业平台 | 开启共用的后台开关 `bkaidev.enabled` 后，只同步目标 release，再验证智能体和 [AI 小鲸入口](#ai-xiaojing)。 |
| 配置平台后台、容器管理平台、服务配置中心 | 已部署的产品可用同一后台开关接入 AIDev；各产品的智能体同步、发布和验收要求不同。 |
| 标准运维 | 配置 `default` 模块的智能体接入；如需分析通知，另行配置 `pipeline` 模块，两者都要填入实际使用的智能体网关地址。先重新发布 `default` 并验证智能体和网关，再按需重新发布 `pipeline`。 |
| 蓝鲸图表平台（BKVision） | 支持图表和仪表盘生成、数据分析报告及仪表盘分析。按[图表平台接入 AIDev](install-bkvision.md#bkvision-connect-aidev)配置并分两次发布 `saas` 模块，无需重新发布 `pageshot`。 |

开关、模块变量及验证步骤见[产品开启 AI 特性](install-bkaidev.md#enable-product-ai)。日志平台的自然语言辅助查询、API 网关的 AI 网关等其他产品能力见[版本日志](../../VersionLog/7.3/v73.md)，不在上表的接入流程中。
