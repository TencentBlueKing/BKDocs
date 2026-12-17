# 介绍

BKFara 分析处置平台是蓝鲸体系下的智能故障诊断平台，面向运维和开发团队，以 A2A 的形式动态编排智能体，提供从告警接入、智能分析、根因定位到处置执行的一站式故障闭环能力。

| 层级 | 说明 |
| --- | --- |
| 统一入口 | 汇聚告警、事件、巡检、MCP 触发等多源信号，自动降噪聚合后进入故障分析流程 |
| 智能诊断 | 主智能体编排已知/未知双通道，调度拓扑分析、异常检测、日志关联等子智能体协同排障 |
| 分析与处置 | 分析侧对接自定义流程/Skill、AIDev 智能体、AIOps 模型；处置侧执行审核、通知、审计与 SOP 调用 |
| 知识与模型 | 排障知识库持续积累故障经验；AIOps 领域模型提供异常检测、维度下钻、告警降噪等能力 |
| 基础设施 | AIDev 提供智能体运行基础；监控平台提供告警、指标、Trace、日志、CMDB 等观测数据 |

# 前置依赖

>**提示**
>
>* [强依赖] PaaS（含 bkauth）、API 网关、配置平台、监控平台、[流程引擎服务（BKFlow）](./install-bkflow.md)、[AIDev 平台](./install-bkaidev.md)
>* [弱依赖] ITSM（工单跳转）、统一查询；缺少时对应功能不可用，不影响服务启动
>* 部署前请确认集群 Helm 版本 **不低于 3.17.3**：BKFara Chart 在 3.12.x 上渲染会报 `structured configuration conflicts with legacy env key MYSQL_AUTO_CREATE_DATABASES`

# 部署

## 部署前置条件

BKFara 强依赖 **流程引擎服务（BKFlow）** 和 **AIDev 平台**，两者未部署时 BKFara 的初始化 Job 会在网关同步、插件注册或智能体接入阶段失败。请先完成部署并确认可用，再开始 BKFara 部署：

| 产品 | 在 BKFara 中的作用 | 部署文档 |
| --- | --- | --- |
| 流程引擎服务（BKFlow） | 故障处置流程的编排与执行，初始化时需要 BKFlow 空间 ID | [部署流程引擎服务](./install-bkflow.md) |
| AIDev 平台 | 智能体运行底座，BKFara 的诊断/处置智能体建立在 AIDev 之上 | [部署 AIDev 平台](./install-bkaidev.md) |

部署完成后可以先确认底座是否就绪：

```bash
# AIDev 底座：deploy/bk-aidev-resource 应为 Running
kubectl -n bkaidev get deploy bk-aidev-resource

# 流程引擎为 SaaS 部署，按其文档「访问流程引擎服务」一节确认页面可打开
```

> 后文「自定义配置」需要填 BKFlow 的**数字空间 ID**（不是 AIDev 的 `x-space-id`），请提前准备好。

## 前置检查

检查是否已生成蓝鲸 app code `bk_fara` 对应的 secret：

```bash
kubectl -n blueking get cm bkauth-config -ojsonpath='{.data.config\.yaml}' | yq .accessKeys.bk_fara
```

>如果输出为 null，则需要执行以下 `【可选】生成蓝鲸 app code 对应的 secret` 部分

>**【可选】**生成蓝鲸 app code 对应的 secret
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
./scripts/generate_app_secret.sh environments/default/app_secret.yaml
# 重新部署 bkauth
helmfile -f base-blueking.yaml.gotmpl -l name=bk-auth sync
```

## 准备数据库与 Redis

三个服务使用独立的 MySQL 库，Redis 共用实例但逻辑 DB 必须彼此隔离。BKFara Chart 自身不建库，但平台 `environments/default/mysql8-values.yaml.gotmpl` 的 `initdbScripts` 已包含 `bkfara_im`、`bkfara_agent`、`bkfara_aiops`：**全新初始化**的 MySQL 会自动建库，存量环境（数据目录已初始化）不会重跑 initdb，需按下述方式手工创建。

在中控机执行：
```bash
# 具体根据环境内的蓝鲸使用的 mysql 来操作
kubectl -n blueking exec -it bk-mysql8-0 -- mysql -uroot -pblueking
```

```sql
CREATE DATABASE IF NOT EXISTS `bkfara_im` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE DATABASE IF NOT EXISTS `bkfara_agent` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE DATABASE IF NOT EXISTS `bkfara_aiops` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
```

## 自定义配置

需要补齐 BKFlow 空间 ID。流程引擎空间由脚本创建（详见 [部署流程引擎服务](./install-bkflow.md#创建空间bkfara必做)），脚本以 JSON 输出，取出 `space_id` 后用 `yq` 写入：

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
CUSTOM_VALUES=environments/default/bkfara-custom-values.yaml.gotmpl

# 创建（或复用）系统租户的默认空间，输出 JSON
BKFLOW_JSON=$(./scripts/bk-flow-space-init.sh -t system)
BKFLOW_SPACE_ID=$(echo "$BKFLOW_JSON" | jq -r '.space_id')

: "${BKFLOW_SPACE_ID:?未能从脚本输出中取到 BKFlow 空间 ID}"

touch "$CUSTOM_VALUES"  # 文件不存在时先建空文件，避免 yq 报错
yq e -i '.global.bkfara.config.extraEnv.BKFLOW_SDK_DEFAULT_SPACE_ID = strenv(BKFLOW_SPACE_ID)' "$CUSTOM_VALUES"

yq "." "$CUSTOM_VALUES"  # 确认字段已写入
```

写入后的文件形如：

```yaml
global:
  bkfara:
    config:
      extraEnv:
        BKFLOW_SDK_DEFAULT_SPACE_ID: "3"
```

>**提示**
>
>* 脚本可重复执行：空间已存在时会查回原 ID，不会重复建空间。
>* 也可以一步写到位：`./scripts/bk-flow-space-init.sh -t system --write`，效果与上面的 `yq` 相同。
>* `BKFLOW_JSON` 里的 `bkfara_extra_env` 就是应写入 `global.bkfara.config.extraEnv` 的完整内容，需要更多字段时可直接 `jq -r '.bkfara_extra_env'` 查看。

## 配置 coredns

BKFara 的访问地址 `bkFaraUrl` 以及初始化 Job、运行期回调都指向 `bkfara.$BK_DOMAIN`，需要在 coredns 注册该域名，方便集群内服务调用。
在中控机执行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
IP1=$(kubectl get svc -A -l app.kubernetes.io/instance=ingress-nginx -o jsonpath='{.items[0].spec.clusterIP}')
./scripts/control_coredns.sh update "$IP1" bkfara.$BK_DOMAIN
./scripts/control_coredns.sh list  # 检查添加的记录。
```

## 部署

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
helmfile -f 06-bkfara.yaml.gotmpl sync
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_fara'  # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_fara' # 添加默认图标
```

## 网关授权

初始化 Job 会同步 `bk-fara` 网关，并按 Chart 内置的维护者名单（默认 `admin`）授予 MAINTAINER；其余管理员按需补授权：

```bash
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" gw bk-fara
```

## 访问

BKFara 的访问入口为 `bkfara.$BK_DOMAIN`，由 Chart 的 Ingress 提供，域名在 `*.bkDomain` 通配证书范围内；集群内解析已在 [配置 coredns](#配置-coredns) 中注册。

在用户 PC 的 hosts 中补一条 `bkfara.$BK_DOMAIN` 解析（与 `bkapi.$BK_DOMAIN` 等域名一起配置，方法见 [客户端配置 hosts 解析](./install-bkce.md#配置解析)），浏览器打开即可通过蓝鲸统一登录进入。
