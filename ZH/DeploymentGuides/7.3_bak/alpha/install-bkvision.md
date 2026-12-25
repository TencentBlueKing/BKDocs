# 介绍

蓝鲸图表平台（BKVision）是蓝鲸数据体系中的可视化工具。连接业务数据后，可以通过表单、SQL 或 API 配置图表，在画布上自由排布组件，也可以借助 AI 生成仪表盘与分析报告。

| 使用场景 | 功能入口 | 产出 |
| --- | --- | --- |
| 快速验证一个数据问题 | 快速分析 | 查询结果与图表 |
| 持续跟踪业务指标 | 仪表盘 | 可交互的业务看板 |
| 用自然语言分析数据 | AI 报告 | HTML 分析报告 |
| 定时发送业务看板 | 订阅推送 | 仪表盘图片 |
| 把看板集成到业务系统 | 嵌入管理 | 面向指定 SaaS 的嵌入配置 |
| 统一管理可复用对象 | 数据管理、全局资源 | 数据集、字典、变量、组件与水印策略 |

数据接入遵循「数据源 → 数据集 → 图表 → 仪表盘 → 分发」的顺序：数据源保存连接信息，数据集映射物理表并管理字段，图表与仪表盘在此基础上完成分析与展示，最后通过订阅或嵌入触达业务。AI 相关能力依赖 AIDev 提供的模型服务，计算平台数据源依赖 BKBase。

> **提示**
>
> * 本文档面向**单租户**部署场景（未开启 `enableMultiTenantMode`），BKVision 以 SaaS 包形式部署在 PaaS 上，租户固定为 `default`，没有租户初始化步骤。多租户环境请参考 [部署 BKVision（多租户）](./install-bkvision-tenant.md)。
> * 部署前请评估实际业务需求：仅需查看监控指标时可直接使用监控平台，需要自定义数据看板、分析报告或对外分发时再部署本系统。
> * 产品使用说明参见 [什么是 BKVision](../../BKVision/1.0/UserGuide/Introduction/What-is-bkvision.md)、[产品架构](../../BKVision/1.0/UserGuide/Introduction/Architecture.md)、[特点及优势](../../BKVision/1.0/UserGuide/Introduction/Benefits.md)。

# 部署

## 依赖信息

**必需服务**
- （缺失将影响核心功能）：BKBASE、IAM、bk-user、PaaS v3、BKRepo

**可选服务**
- （按需启用）：AIDEV/AI Services、SOAR、BKMonitor、CMDB、CMSI


## 部署

>这里需要提前将 `bk_vision` 包放置部署 saas 目录并改名为 `bk_vision.tgz`

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
./scripts/setup_bkce7.sh -i vision
```

脚本会依次完成：

1. 校验 `$INSTALL_DIR/blueking/saas/bk_vision.tgz`，解析包类型与版本；
2. 按包内模块逐个部署，其中 `pageshot` 负责看板截图，任一模块失败都会中断并清理命名空间；
3. 为对应模块导入必备环境变量（`saas` 写加解密、站点地址与 IAM V4 接入，`pageshot` 写 Chrome 路径与时区，见下文环境变量清单）；
4. 部署完成后设置默认桌面应用。

> **提示**
>
> * 重复执行 `-i vision` 时，已部署的模块会被识别并跳过，不会重建。
> * 脚本末尾会以 `admin` 调用 `add_user_desktop_app.sh` 添加桌面图标。单租户环境的超级管理员用户名是随机化的，这一步通常不生效，请按「配置桌面应用」一节用自己的超管用户名再执行一次。
> * 部署进度可用 `kubectl get pods -A | grep vision` 观察，SaaS 命名空间默认为 `bkapp-bk0us0vision-prod`（`SaaSEnv=prod`）。

### 租户初始化

单租户部署无需执行租户初始化，脚本部署完成即可使用。

### 授权 saas 管理员权限

```bash
source ~/.config/blueking/env.sh
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" bkapp bk_vision
```

也可以进入页面 `https://bkpaas.${BK_DOMAIN}/backend/admin42/applications/` ， 手动授权

### 配置桌面应用

```bash
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_vision' # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_vision' # 默认应用
```

### 同步 IAM V4 权限模型

单租户的 `setup_bkce7.sh -i vision` 把 `BKAPP_IAM_PERMISSION_BACKEND` 写为 `v4`（并填好 `BKAPP_IAM_V4_SYSTEM_ID`、网关地址、资源回调地址）。与 IAM V3 由 migrate 自动导入权限模型不同，V4 需要手工注册系统并同步权限模型，否则 IAM V4 中不会有该系统及其权限模型，页面鉴权与权限申请会失败：

```bash
kubectl -n bkapp-bk0us0vision-prod exec -it deploy/bk0us0vision-m-saas--web -- \
  /app/.heroku/python/bin/python manage.py sync_iam_v4_model --apply
```

> **命令里的名称说明**
>
> * `bk0us0vision-m-saas--web`：`bk_vision` 是多模块应用（`saas`、`pageshot`），PaaS 生成的 deploy 名为 `<应用>[-m-<模块>]--<进程>`，IAM 相关命令必须进 `saas` 模块的 web 进程，`pageshot` 模块没有该命令。
> * `/app/.heroku/python/bin/python`：容器内的系统 `python` 是 2.7 且不带 Django，直接 `python manage.py` 会抛 `ModuleNotFoundError`，要用 PaaS 运行时自带的 Python 3。
> * 若名称对不上，用 `kubectl get deploy -n bkapp-bk0us0vision-prod` 查实际部署名。

> **提示**
>
> * 该命令可重复执行，权限模型有变更时（如升级 BKVision 版本）再执行一次即可。
> * 若环境仍使用 IAM V3，需要把 `BKAPP_IAM_PERMISSION_BACKEND` 改为 `v3` 并按「2.2 IAM 权限后端 V3」补全变量，此步骤可跳过。

### 访问

BKVision 以 SaaS 形式部署在 PaaS 上，访问地址为 `http://apps.$BK_DOMAIN/bk--vision/`，域名已在 `*.bkDomain` 通配范围内，无需额外配置 coredns 记录。也可以直接从蓝鲸桌面点击「蓝鲸图表平台」图标进入。

### BKVision 部署环境变量清单（可选）


>上文通过脚本部署的方式已经默认导入部署必备环境变量，可选的功能如对接 `bkbase`、`bkaidev` 需自行参考下文启用
>适用于单租户版本（租户固定 `default`）。**必填项排在前面**，有默认值的列为可选。
`<BK_DOMAIN>` 替换为环境根域名；`user1,user2` 替换为真实用户名。

`bk_vision` 由 `saas`、`pageshot` 两个模块组成：`saas` 是主应用，页面、接口、IAM 与 AI 特性相关的变量都配在这个模块下；`pageshot` 只负责看板截图。配置环境变量前先选对模块，配到错误模块不会生效。

----
#### 1. 必填（运维手工配置，缺失会导致启动失败或核心功能不可用）

>PaaS 内置变量（`BKPAAS_*`、`BK_API_URL_TMPL` 等）由平台自动注入，不在本节列出。


|#|分类|变量|值/示例|说明|
|:-:|:-:|:-:|:-:|:-:|
|1|加解密|`BKAPP_SYMMETRIC_CIPHER_TYPE`|`AES` 或 `SM4`|单租户 `setup_bkce7.sh` 写入的是 `AES`；全新环境也可改用 `SM4`，但需要解密 `AES` 存量数据时必须用 `AES`|
|2|加解密|`BKAPP_SYMMETRIC_KEY`|自定义强密钥|`AES` 时必填；`SM4` 未配回落 `SECRET_KEY`，仍建议显式配|
|3|站点|`BKAPP_IFRAME_ROOT`|`http://apps.<BK_DOMAIN>/bk--vision/`|可访问的 BKVision 站点域名（分享链接、嵌入、报表链接需要）|
|4|站点|`BKAPP_SCREENSHOT_URL`|`http://apps.<BK_DOMAIN>/prod--pageshot--bk--vision/`|截图服务地址，依赖 `pageshot` 模块|
|5|站点|`BKV_SCREENSHOT_SIGN_SECRET`|自定义|截图时免登录签名密钥，**为空则拒绝所有免登录访问**|
|6|站点|`BKAPP_APIGW_MAINTAINERS`|`user1,user2`|网关维护人，逗号分隔；默认 `admin`，`sync_apigw` 写入网关|
|7|其他|`BKVISION_ADMIN`|`user1,user2`|初始化超管，逗号分隔；**仅首次上线生效**，建议填单租户超管 `BK_DEFAULT_SUPERUSER_BK_USERNAME`|
|8|其他|`BKAPP_AUTH_IP`|`IP;IP`|web 进程出口 IP，用于向 MySQL 数据源申请授权，**分号分隔**|


----
#### 2. 按场景必填

>IAM V3 / V4 **二选一**。单租户的 `setup_bkce7.sh -i vision` 默认写 `v4`，若环境未启用 IAM V4 再切回 `v3`。

##### 2.1 IAM 权限后端 V4（单租户脚本默认）

|变量|值/示例|说明|
|:-:|:-:|:-:|
|`BKAPP_IAM_PERMISSION_BACKEND`|`v4`|脚本已写入，切到 V4 后端|
|`BKAPP_IAM_V4_SYSTEM_ID`|`bk_vision`|脚本已写入；默认 `bkvision`，**建议显式覆盖**|
|`BKAPP_IAM_V4_APIGATEWAY_URL`|`https://bkapi.<BK_DOMAIN>/api/bkiam/prod`|脚本已写入；默认空且**无自动拼接兜底**，必配|
|`BKAPP_IAM_V4_CALLBACK_URL`|`http://apps.<BK_DOMAIN>/bk--vision/api/v1/iam/v4/resource/`|脚本已写入；资源回调地址，必配|
|`BKAPP_IAM_V4_MANAGERS`|`user1,user2`|接入系统管理员，**必须英文逗号分隔**（需手工补）|
|`BKAPP_IAM_V4_SYSTEM_DESCRIPTION`|系统描述文案|可选|
>V4 部署后需手工执行 `sync_iam_v4_model` 注册系统并同步权限模型（见前文「同步 IAM V4 权限模型」）。

##### 2.2 IAM 权限后端 V3（可选，需手工切换）

只用 V4 则整节省略。

|变量|值/示例|说明|
|:-:|:-:|:-:|
|`BKAPP_IAM_PERMISSION_BACKEND`|`v3`|切回 V3 后端|
|`BKAPP_IAM_SYSTEM_ID`|`bk_vision`|默认 `bkvision`，**建议显式覆盖**|
|`BKAPP_IAM_SYSTEM_NAME`|`蓝鲸图表平台`|IAM 中展示的系统名|
|`BKAPP_IAM_SAAS_HOST`|`https://bkiam.<BK_DOMAIN>`|IAM SaaS 地址|
|`BKAPP_IAM_RESOURCE_API_HOST`|`http://apps.<BK_DOMAIN>/bk--vision/`|IAM 资源回调域名|
>⚠️ **V3 首次部署前**必须先在 IAM SaaS 完成两项前置（管理 API 白名单 + 分级管理员限额 `bk_vision:1000`），否则 migrate 会失败中断发布。

##### 2.3 启用 AI 能力时


> 下表的变量全部配置在 **`saas` 模块**下：`bk_vision` 由 `saas`、`pageshot` 两个模块组成，`pageshot` 只负责看板截图，AI 特性与它无关。

|变量|值/说明|默认值|
|:-:|:-:|:-:|
|`BK_AIDEV`|`true`|空（关闭）|
|`BK_AI_DASH_ENABLED`|`true`|空，是否启用仪表盘的 AI 功能|
|`BKAI_SYNC_ENABLED`|`1`|空（关闭），不开启则 `sync_aidev_agent` 直接跳过|
|`BK_AIDEV_APIGW_ENDPOINT`|AIDEV 网关地址|空，**无自动拼接，必配**|
|`AI_GENERATE_PANEL_APP_SECRET`|智能体应用 `ai-bkvision-pnl`（**图表生成**）的 app_secret，开发者中心取回|空|
|`AI_GENERATE_DASHBOARD_APP_SECRET`|智能体应用 `ai-bkvision-dash`（**仪表盘生成**）的 app_secret，开发者中心取回|空|
|`AI_DATA_ANALYSE_REPORT_APP_SECRET`|智能体应用 `ai-bkvision-rpt`（**数据分析报告**）的 app_secret，开发者中心取回|空|
|`AI_ANALYSE_DASH_AGENT_APP_SECRET`|智能体应用 `ai-bkvision-ana`（**仪表盘分析**）的 app_secret，开发者中心取回|空|
>4 个 `AI_*_APP_CODE` 无需配置，代码已内置上表中的智能体应用名（`config/__init__.py`），只有这 4 个 SECRET 需回填。 取值流程：先跑 `sync_aidev_agent` 在 AIDEV 创建出这 4 个智能体应用 → 到开发者中心逐个取 app_secret → 回填 → 重启 `web` 进程。

##### 2.4 使用计算平台（BKBase）数据源时


|变量|说明|默认值|
|:-:|:-:|:-:|
|`BKAPP_BKBASE_APP_ID`|一般即 bkvision 自己|回落主应用 `APP_CODE`|
|`BKAPP_BKBASE_APP_SECRET`|同上|回落主应用 `SECRET_KEY`|
|`BKAPP_BKBASE_API_VERSION`|BKBase 版本号|默认为 v3，需要修改为 v4，**必填**|


----
#### 3. 可选（有默认值，按需覆盖）

|变量|默认值|说明|
|:-:|:-:|:-:|
|`BKAPP_IAM_V4_CLIENTS`|`[bk_vision]`|IAM V4 客户端列表，一般不动|
|`BKAPP_APIGW_NAME`|`bk-vision`|本应用网关名|
|`BK_APIGW_STAGE`|`prod`/`stag`|网关 stage，按 `BKPAAS_ENVIRONMENT` 自动取|
|`BKAPP_APIGW_GRANTED_APPS`|`bk_audit`|部署时预授权的下游 app_code，逗号分隔|
|`SYNC_APIGW_ENABLED`|`True`|网关同步总开关，置 `False` 则跳过|
|`SYNC_APIGW_RESOURCE_DELETE`|`1`|是否删除线上多余资源|
|`SYNC_APIGW_MCP_ENABLED`|`True`|是否注册 MCP Server|
|`BKAPP_SCREENSHOT_TOKEN_TTL`|`900`|截图令牌有效期（秒）|
|`BKAPP_IAM_SKIP`|未设置|**生产严禁开启**|
|`BKAPP_ENABLE_APIGW_DEBUG`|`False`|网关调试开关，生产强制关闭|
|`PIKA_LOG_LEVEL`|`INFO`|查询引擎日志级别，**配置时不可为空字符串**|
|`BKAPP_THREAD_POOL_MAX_WORKERS`|`4`|线程池大小|
|`BKAPP_BK_NOTICE_OPEN`|`False`|通知中心开关|
|`BKAPP_ENABLE_OTEL_TRACE`|`False`|调用链开关|
|`DEFAULT_SHARE_APPS`|空|默认嵌入应用|
|`BKAPP_SOAR_URL`|空|SQL 优化建议服务（可选）|
|`BKVISION_AI_SERVICES_URL`|空|AI 趋势预测服务（可选）|
