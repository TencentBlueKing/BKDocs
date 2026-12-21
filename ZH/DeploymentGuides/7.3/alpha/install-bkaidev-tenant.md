# 介绍

蓝鲸 AIDev 平台面向研发生命周期的关键阶段提供智能研发工具支持，也为业务侧的通用 AI 场景提供工具与自定义扩展能力。平台把智能体的开发、调试、发布和运营集中到一处，开发者无需自建模型服务和对话框架。

| 能力 | 说明 |
| --- | --- |
| 工作台 | 开箱即用，直接使用平台内置的智能体能力，无需自行开发、发布和做版本与渠道管理 |
| 智能体开发 | 以低代码方式创建并调试智能体，支持单智能体与流程类智能体两种形态 |
| 资源管理 | 提示词、角色、Skill、工具、MCP、知识库统一维护，可在多个智能体间复用 |
| 空间管理 | 知识、提示词、角色、工具/MCP、智能体等资源按空间隔离，可切换空间管理 |
| 服务市场 | 查看并使用当前平台内公开可用的智能体 |
| 凭证管理 | 统一管理智能体调用外部系统所需的凭证 |

**两种智能体形态**

- **单智能体**：配置提示词或引用角色、选择大模型、关联知识库与检索方式（语义检索 / 混合检索）、关联 Skill、工具与 MCP，并可为工具和 MCP 配置审批策略。
- **流程类智能体**：在画布上编排模型、智能体、知识库、插件四类节点，适合各环节只处理一小段逻辑、且顺序需严格固定的场景。

**发布与使用**

智能体调试完成后可发布到蓝鲸开发者中心，生成对应应用并以源码包或代码仓库方式部署；也可注册已在其他渠道发布的入口。发布后可对接页面聊天窗、API 调用、小鲸聊天窗、企业微信智能机器人等渠道，并在运营管理中查看各渠道的使用记录与会话内容。

**本文档的覆盖范围**

本文档面向多租户部署场景，覆盖 AIDev 底座部署、租户初始化、管理员授权，以及部署后开启平台 AI 特性（模型接入、作业平台与标准运维的 AI 分析、沙箱 daemon 包上传等）。智能体的实际开发与使用请参考产品文档。

> **提示**
>
> * 产品说明参见 [产品简介](../../BKAIDev/1.0/UserGuide/Introduce/README.md)、[智能体](../../BKAIDev/1.0/UserGuide/Feature/Agent.md)、[工作台](../../BKAIDev/1.0/UserGuide/Feature/Workstation.md)、[空间管理](../../BKAIDev/1.0/UserGuide/Feature/Space_Management.md)。
> * 上手路径：先按 [快速创建智能体](../../BKAIDev/1.0/UserGuide/QuickStart/Quick_Creation_of_Agent.md) 跑通一个智能体，再按需接入知识库与工具。
> * 智能体发布后需要在开发者中心完成部署，因此部署 AIDev 前请确保开发者中心（PaaS）已就绪。

# 部署

## 前置检查

检查是否已生成蓝鲸 app code 对应的 secret
```bash
kubectl -n blueking get cm bkauth-config -ojsonpath='{.data.config\.yaml}' | yq .accessKeys.bk_aidev
```
>如果输出为null，则需要执行以下 `【可选】生成蓝鲸 app code 对应的 secret` 部分

>**【可选】**生成蓝鲸 app code 对应的 secret
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
./scripts/generate_app_secret.sh environments/default/app_secret.yaml bk_aidev
# 重新部署bkauth
helmfile -f base-blueking.yaml.gotmpl -l name=bk-auth sync
```

网关预授权（后续正式出包后无需操作）
```bash
./scripts/bk-apigw-grant-api.sh bk-cmdb bk-sops cw-aitsm bkiam bk-flow-engine bkpaas3 bk-apigateway
```

mysql、rabbitmq 创建 bkaidev 相关信息

## 配置 coredns

需要在 coredns 注册新的域名，方便其他服务调用。
在中控机执行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
IP1=$(kubectl get svc -A -l app.kubernetes.io/instance=ingress-nginx -o jsonpath='{.items[0].spec.clusterIP}')
./scripts/control_coredns.sh update "$IP1" bkaidev.$BK_DOMAIN
./scripts/control_coredns.sh list  # 检查添加的记录。
```

## 自定义 symmetricKey

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BKAIDEV_TEMPLATE_FILE='./environments/default/bkaidev-custom-values.yaml.gotmpl'

touch "${BKAIDEV_TEMPLATE_FILE}"

# 生成 symmetricKey
export bkAidevSymmetricKey=$(openssl rand -base64 16)

# 4. 写入文件
yq -i '.symmetricKey = strenv(bkAidevSymmetricKey)' "$BKAIDEV_TEMPLATE_FILE"
```

## 下载安装包

在 **中控机** 运行，下载 AIDev 部署所需的平台文件（应用模板包、沙箱 daemon 等）：

```bash
bkdl-7-devel.sh -ur latest aidev
```

> **提示**
>
> 文件会下载到 bkdl 的安装目录，默认为 `/root/bkce7.3-install`（即 `$INSTALL_DIR`）。

## 部署

>**提示**
>
>AIDev 部署时定义了 hook：
>1. 在环境内的制品库创建所需的项目、仓库
>2. 部署后会上传 “智能体发布时使用的应用模板包” 到制品库中

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
helmfile -f 05-bkaidev.yaml.gotmpl sync

source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/add_user_desktop_app.sh -u "$BK_SYSTEM_SUPERUSER_BK_USERNAME" -a 'bk_aidev'  # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_aidev'# 添加默认图标
```


## 网关授权

```bash
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/bk-tenant-admin.sh grant "$BK_SYSTEM_SUPERUSER_BK_USERNAME" gw bk-aidev
```

## 租户初始化

```bash
kubectl -n bkaidev exec deploy/bk-aidev-resource -c resource -- python manage.py sync_tenants --tenant-id system
```

## 访问

需要配置域名 `bkaidev.$BK_DOMAIN` ，操作步骤已经并入 《部署步骤详解 —— 后台》 文档 的 “[配置用户侧的 DNS](manual-install-bkce.md#hosts-in-user-pc)” 章节。

配置成功后，即可在桌面打开 “AIDev 平台” 应用了。

## 授权管理员

在部署蓝鲸底座时已经授权过超级管理员，可以忽略该步骤。如需授权，也可以执行如下命令：
```bash
source ~/.config/blueking/env.sh
./scripts/bk-tenant-admin.sh grant "$BK_SYSTEM_SUPERUSER_BK_USERNAME" iam4 super
```

也可以自行到权限中心3.0授权。

# 产品开启 AI 特性

要使 AIDev 正常工作总共所需要的包以及镜像列表：
1. bkAidevTemplate.zip（部署 hook 已做）
2. 制品库-bkpaas项目-"docker-skills"镜像仓库-存在镜像 python-3.11-tencentos4、bkai-skill-image-base
3. 制品库-bkpaas项目-"bkpaas3-platform-assets"仓库-sandbox目录-存在包 "daemon"（部署 hook 已做）

目前支持 AI 特性产品：

- 作业平台
- 蓝鲸配置平台
- 标准运维
- 容器管理平台
- 数据库管理
- 服务配置中心
- 图表平台

## paas 平台新增内置环境变量（临时）

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
kubectl -n blueking exec -it deployments/bkpaas3-apiserver-web -- python manage.py upsert_builtin_config_var \
  --key BKPAAS_SSM_API_URL \
  --value http://bkssm.${BK_DOMAIN} \
  --description "BK-SSM服务地址"
```

## 上传 aidev skills 底座镜像

该步骤会将发布 skill 所需的应用 base 镜像推送至蓝鲸制品库以供开发者中心使用。

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
export DEST_PASSWORD="" # 需自行补充制品库 bkpaas3 用户对应密码
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
bkpaas3Password=$(yq eval-all '. as $item ireduce ({}; . * $item) | .paas.bkrepo.bkpaas3Password' ./environments/default/{custom,values}.yaml)
skillRepoName=$(yq eval-all '. as $item ireduce ({}; . * $item) | .bkaidev.bkrepo.skillRepoName' ./environments/default/{custom,values}.yaml)
./scripts/push_image_to_bkrepo.sh -s hub.bktencent.com/dev/blueking/bkai-skill-image-base:0.0.1 -d "docker.${BK_DOMAIN}/system.bkpaas/${skillRepoName}/bkai-skill-image-base:0.0.1" -u bkpaas3 -p "$bkpaas3Password"
./scripts/push_image_to_bkrepo.sh -s hub.bktencent.com/dev/blueking/python:3.11-tencentos4 -d "docker.${BK_DOMAIN}/system.bkpaas/${skillRepoName}/python:3.11-tencentos4" -u bkpaas3 -p "$bkpaas3Password"
```

## 配置可用模型

1. 需要先在权限中心给 AIDEV平台授权 `平台管理` 权限
2. 在AIDEV平台-平台管理-模型接入配置即可

## 配置空间可用应用

AIDev 的空间需要显式声明可用的蓝鲸应用，智能体发布时才能选到对应应用。在 `bk-aidev-resource` 服务的 pod 内执行：

```bash
# 多租户：空间 ID 为「租户 ID + 空间名」，system 租户即 system-bkaidev
SPACE_ID='system-bkaidev'

kubectl -n bkaidev exec deploy/bk-aidev-resource -c resource -- \
  python manage.py append_space_authorized_apps --space-id "$SPACE_ID" \
  bk_sops bk_job bk_aidev bk_dbm bk_cmdb bk_bscp bk_bcs_app bk_fara bk_vision --confirm
```

> **提示**
>
> * `--space-id` 带租户前缀：`system` 租户为 `system-bkaidev`，其他租户为 `<TENANT_ID>-bkaidev`（单租户部署时不带前缀，直接用 `bkaidev`）。每个租户都需要单独执行一次。
> * 应用编码列表用空格分隔，可按实际部署的产品增减；执行前请确认这些应用已部署并完成授权。
> * 去掉 `--confirm` 会先预览待追加的应用，确认无误后再带上该参数执行。

## 开启 AI 功能


```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
yq -i '.bkaidev.enabled=true' ./environments/default/custom.yaml
```

### 后台应用

基础套餐

```bash
helmfile -f base-blueking.yaml.gotmpl  -l name=bk-cmdb -l name=bk-job sync
```

检查配置是否生效
```bash
helm -n blueking get values bk-job |yq .bkai.enabled
# 预期输出 true
```

容器管理平台
```bash
helmfile -f 03-bcs.yaml.gotmpl sync
```

服务配置中心
```bash
helmfile -f 06-bkbscp.yaml.gotmpl sync
```

## Smart 应用

### 标准运维

`pipeline 模块`

|Key|是否敏感|Value|生效环境|描述|
|:-:|:-:|:-:|:-:|:-:|
|ENABLE_AI_NOTIFICATION|否|1|所有环境|AI分析通知开关|
|AI_ANALYSIS_FAIL_TASK_NOTIFY_TITLE|否|标准运维AI错误分析报告|所有环境|AI失败任务分析通知标题|
|AI_SUMMARY_TASK_NOTIFY_TITLE|否|标准运维任务执行情况AI总结报告|所有环境|AI总结报告通知标题|
|AI_SOPS_AGENT_URL|否|https://bkapi.${BK_DOMAIN}/api/bp-ai-sops/prod|所有环境|标准运维智能体网关|

`default 模块`

|Key|是否敏感|Value|生效环境|描述|
|:-:|:-:|:-:|:-:|:-:|
|AI_SOPS_AGENT_URL|否|https://bkapi.${BK_DOMAIN}/api/bp-ai-sops/prod|所有环境|标准运维智能体网关|
|BKAI_SYNC_ENABLED|否|1|所有环境|智能体初始化开关|

环境变量配置完成后，即可回到“部署管理”界面开始部署。

### 图表平台

图表平台（bk_vision）的 AI 特性由 4 个 Smart 应用提供，需要分两次部署：先开启智能体同步并重新部署，拿到 4 个应用的 `app_secret` 回填后再部署一次。

**第一步：开启 AI 特性**

在“开发者中心 → 部署管理 → 环境变量”中添加。`bk_vision` 有 `saas` 与 `pageshot` 两个模块，**下面这些变量都配在 `saas` 模块下**（`pageshot` 只负责看板截图，与 AI 特性无关）：

|Key|是否敏感|Value|生效环境|描述|
|:-:|:-:|:-:|:-:|:-:|
|BK_AIDEV|否|true|所有环境|开启 AIDev 集成|
|BK_AI_DASH_ENABLED|否|true|所有环境|是否启用仪表盘的 AI 功能|
|BKAI_SYNC_ENABLED|否|1|所有环境|智能体初始化开关，不开启则 `sync_aidev_agent` 直接跳过|
|BK_AIDEV_APIGW_ENDPOINT|否|AIDev 网关地址|所有环境|**无自动拼接，必配**|

配置完成后重新部署 bk_vision。部署流程会调用 `sync_aidev_agent` 初始化 AIDev，并新增 4 个 Smart 应用：

|智能体应用（app_code）|用途|
|:-:|:-:|
|`ai-bkvision-pnl`|图表生成|
|`ai-bkvision-dash`|仪表盘生成|
|`ai-bkvision-rpt`|数据分析报告|
|`ai-bkvision-ana`|仪表盘分析|

**第二步：取回 4 个应用的 app_secret**

在中控机执行，一次取回 4 个应用的 `app_secret`：

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
for code in ai-bkvision-pnl ai-bkvision-dash ai-bkvision-rpt ai-bkvision-ana; do
  printf '%s %s\n' "$code" "$(kubectl -n blueking exec deployments/bkauth -c bkauth -- \
    /app/bkauth access-key list -c /app/config.yaml --app-code="$code" \
    | awk -v c="$code" '$0 ~ c {print $3; exit}')"
done
```

只取其中一个时：

```bash
kubectl -n blueking exec deployments/bkauth -c bkauth -- /app/bkauth access-key list -c /app/config.yaml --app-code="ai-bkvision-ana" | awk '/ai-bkvision-ana/{print $3;exit}'
```

> 输出示例：`HFJqgbqJypH8h1E9pZKf7dTPU8WIk2ec4s86`。也可以在“开发者中心 → 应用 `ai-bkvision-*` → 基本信息”里查看 `app_secret`。

**第三步：回填 app_secret 并重新部署**

同样在 **`saas` 模块**下添加：

|Key|是否敏感|Value|生效环境|描述|
|:-:|:-:|:-:|:-:|:-:|
|AI_GENERATE_PANEL_APP_SECRET|是|`ai-bkvision-pnl` 的 app_secret|所有环境|图表生成智能体应用密钥|
|AI_GENERATE_DASHBOARD_APP_SECRET|是|`ai-bkvision-dash` 的 app_secret|所有环境|仪表盘生成智能体应用密钥|
|AI_DATA_ANALYSE_REPORT_APP_SECRET|是|`ai-bkvision-rpt` 的 app_secret|所有环境|数据分析报告智能体应用密钥|
|AI_ANALYSE_DASH_AGENT_APP_SECRET|是|`ai-bkvision-ana` 的 app_secret|所有环境|仪表盘分析智能体应用密钥|

配置完成后再次重新部署 bk_vision，4 个 Smart 应用即可在平台中使用。

> **提示**
>
> * 变量与应用的对应关系不要配错：`AI_GENERATE_PANEL_APP_SECRET` 对应**图表生成**（`ai-bkvision-pnl`），`AI_GENERATE_DASHBOARD_APP_SECRET` 才是**仪表盘生成**（`ai-bkvision-dash`）。
> * `setup_bkce7.sh -i vision` 对已部署模块会识别并跳过、不会重建，环境变量的改动需要在“部署管理”里重新部署才会生效。
> * 多租户下这 4 个智能体应用建在各自的 AIDev 空间里，每个开启 AI 特性的租户都要单独执行一遍本节步骤。

# 关联流程引擎服务

AIDev 流程智能体相关功能强依赖前置产品 `“流程引擎服务”` 部署，参考部署文档 [部署流程引擎服务](./install-bkflow-tenant.md)

部署完 “流程引擎服务” 后，需要重新执行一遍初始化 AIDev 命令
```bash
kubectl -n bkaidev exec deploy/bk-aidev-resource -c resource -- python manage.py sync_tenants --tenant-id system
```

# 运维手册

## 删除智能体

删除智能体完整流程：
1. 删除 bk-ai-bkjob-web 网关
2. 删除 ai-bkjob-web 开发者中心应用
3. AIDEV平台 - BKAIDev 空间 - 归档 "蓝鲸作业平台页面小鲸" 智能体
4. python manage.py delete_agent --agent-code "<智能体编码>" --username "<操作人>" # 确认无误后加上 --confirm 选项
5. 重新 sync bk-job
