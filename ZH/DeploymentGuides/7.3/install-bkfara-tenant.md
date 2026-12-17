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
>* [强依赖] PaaS（含 bkauth）、API 网关、配置平台、监控平台、[流程引擎服务（BKFlow）](./install-bkflow-tenant.md)、[AIDev 平台](./install-bkaidev-tenant.md)
>* [弱依赖] ITSM（工单跳转）、统一查询；缺少时对应功能不可用，不影响服务启动
>* 部署前请确认集群 Helm 版本 **不低于 3.17.3**：BKFara Chart 0.1.50 在 3.12.x 上渲染会报 `structured configuration conflicts with legacy env key MYSQL_AUTO_CREATE_DATABASES`

# 部署

## 部署前置条件

BKFara 强依赖 **流程引擎服务（BKFlow）** 和 **AIDev 平台**，两者未部署时 BKFara 的初始化 Job 会在网关同步、插件注册或智能体接入阶段失败。请先完成部署并确认可用，再开始 BKFara 部署：

| 产品 | 在 BKFara 中的作用 | 部署文档 |
| --- | --- | --- |
| 流程引擎服务（BKFlow） | 故障处置流程的编排与执行，初始化时需要 BKFlow 空间 ID | [部署流程引擎服务](./install-bkflow-tenant.md) |
| AIDev 平台 | 智能体运行底座，BKFara 的诊断/处置智能体建立在 AIDev 之上 | [部署 AIDev 平台](./install-bkaidev-tenant.md) |

部署完成后可以先确认底座是否就绪：

```bash
# AIDev 底座：deploy/bk-aidev-resource 应为 Running
kubectl -n bkaidev get deploy bk-aidev-resource

# 流程引擎为 SaaS 部署，按其文档「访问流程引擎服务」一节确认页面可打开
```

> 后文「自定义配置」需要填 BKFlow 的**数字空间 ID**（不是 AIDev 的 `x-space-id`），请提前准备好；多租户下还需确认目标租户已执行过 AIDev 的租户初始化。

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

三个服务使用独立的 MySQL 库，Redis 共用实例但逻辑 DB 必须彼此隔离：`bkfara_im` 用 Redis DB 11、`bkfara_agent` 用 DB 12、`bkfara_aiops` 用 DB 13。多租户下这些库由所有租户共用，**不需要为每个租户单独建库**，租户之间的数据通过业务空间区分（见 [租户初始化](#租户初始化)）。

BKFara Chart 自身不建库，但平台 `environments/default/mysql8-values.yaml.gotmpl` 的 `initdbScripts` 已包含 `bkfara_im`、`bkfara_agent`、`bkfara_aiops`：**全新初始化**的 MySQL 会自动建库，存量环境（数据目录已初始化）不会重跑 initdb，需按下述方式手工创建。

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

多租户下每个租户各有一个流程引擎空间，因此除了默认空间还要给出「租户 -> 空间」映射。空间由脚本创建（详见 [部署流程引擎服务](./install-bkflow-tenant.md#创建空间bkfara必做)），脚本以 JSON 输出，取字段后用 `yq` 写入。

先写系统租户的默认空间：

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
CUSTOM_VALUES=environments/default/bkfara-custom-values.yaml.gotmpl

# 创建（或复用）系统租户的空间
BKFLOW_JSON=$(./scripts/bk-flow-space-init.sh -t system)
BKFLOW_SPACE_ID=$(echo "$BKFLOW_JSON" | jq -r '.space_id')

: "${BKFLOW_SPACE_ID:?未能从脚本输出中取到 BKFlow 空间 ID}"

touch "$CUSTOM_VALUES"  # 文件不存在时先建空文件，避免 yq 报错
yq e -i '.global.bkfara.config.extraEnv.BKFLOW_SDK_DEFAULT_SPACE_ID = strenv(BKFLOW_SPACE_ID)' "$CUSTOM_VALUES"
```

再为其余租户逐个建空间，并把映射合并写入（脚本会读取 `$CUSTOM_VALUES` 里已有的映射表并在其上追加，`system` 条目由第一次执行写入）：

```bash
# 对每个普通租户执行一遍，租户 ID 换成实际值
BKFLOW_TENANT_SPACE_MAP=$(./scripts/bk-flow-space-init.sh -t test \
  | jq -r '.bkfara_extra_env.BKFLOW_TENANT_SPACE_MAP')

yq e -i '.global.bkfara.config.extraEnv.BKFLOW_TENANT_SPACE_MAP = strenv(BKFLOW_TENANT_SPACE_MAP)' "$CUSTOM_VALUES"

yq "." "$CUSTOM_VALUES"  # 确认字段已写入
```

写入后的文件形如：

```yaml
global:
  bkfara:
    config:
      extraEnv:
        BKFLOW_SDK_DEFAULT_SPACE_ID: "3"
        BKFLOW_TENANT_SPACE_MAP: '{"system":"3","test":"27"}'
```

>**提示**
>
>* 映射表里必须有 `system` 条目兜底，否则未命中映射的租户取不到空间。脚本会自动带上已有的 `system` 条目；若首次执行时还拿不到，可用 `--system-space-id` 指定。
>* 每个租户执行一次即可，脚本可重复执行：空间已存在时会查回原 ID，不会重复建空间。
>* 也可以一步写到位（跳过手工 `yq`）：`./scripts/bk-flow-space-init.sh -t <租户ID> --write`，它会按租户类型自动写 `BKFLOW_SDK_DEFAULT_SPACE_ID` 或合并 `BKFLOW_TENANT_SPACE_MAP`。
>* `BKFLOW_JSON` 里的 `bkfara_extra_env` 就是应写入 `global.bkfara.config.extraEnv` 的完整内容，需要核对时可直接 `jq -r '.bkfara_extra_env'`。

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

> 多租户下各租户共用同一个入口域名 `bkfara.$BK_DOMAIN`，这条记录只需要注册一次。

## 部署

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
helmfile -f 06-bkfara.yaml.gotmpl sync
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/add_user_desktop_app.sh -u "$BK_SYSTEM_SUPERUSER_BK_USERNAME" -a 'bk_fara'  # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_fara' # 添加默认图标
```

检查部署结果：

```bash
kubectl -n blueking get deploy,pod -l app.kubernetes.io/instance=bk-fara
kubectl -n blueking get job -l app.kubernetes.io/instance=bk-fara
kubectl -n blueking get deploy -l app.kubernetes.io/component=initialization-callback  # 初始化期间存在，完成后由发布流程收尾
```

>**提示**
>
>* 迁移不是独立 Job：每个服务初始化 Job（`bk-fara-<服务>-init-<哈希>-r1`）里都有一个 `migrate` initContainer 先跑建表，再看 Job 是否 `Completed`。
>* 回调 Deployment 名带渲染哈希后缀（形如 `bk-fara-incident-manager-callback-025bb6b8`），按标签查，不要写死名字。
>* 回调 Deployment 的 `BKFARA_CALLBACK_EXPIRES_AT` 由 values 模板按渲染时间 +24h 生成，超过窗口后回调接口失效，重新 `helmfile sync` 会刷新。
>* 首次安装必须保留 `stage=full` 与回调开关，否则插件注册不会执行。

## 网关授权

初始化 Job 会同步 `bk-fara` 网关，并按 Chart 内置的维护者名单（默认 `admin`）授予 MAINTAINER；其余管理员按需补授权：

```bash
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/bk-tenant-admin.sh grant "$BK_SYSTEM_SUPERUSER_BK_USERNAME" gw bk-fara
```

确认网关已注册：

```bash
./scripts/bk-tenant-admin.sh get apigw "name='bk-fara'"  # 应输出 bk-fara
```

需要换维护者名单时，在 custom values 里覆盖 `incident-manager.initialization.gateway.maintainers`（完整列表，不是增量）。

## 访问

BKFara 的访问入口为 `bkfara.$BK_DOMAIN`，由 Chart 的 Ingress 提供，域名在 `*.bkDomain` 通配证书范围内；集群内解析已在 [配置 coredns](#配置-coredns) 中注册。

确认 Ingress 已就绪：

```bash
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)
kubectl -n blueking get ingress | grep bkfara
curl -I "https://bkfara.$BK_DOMAIN/"
```

在用户 PC 的 hosts 中补一条 `bkfara.$BK_DOMAIN` 解析（与 `bkapi.$BK_DOMAIN` 等域名一起配置，方法见 [客户端配置 hosts 解析](./install-bkce-tenant.md#客户端配置-hosts-解析)），浏览器打开即可通过蓝鲸统一登录进入。

## 租户初始化

BKFara 自身的数据（智能体、处置流程、知识等）落在 `businessTenantId` 指定的业务空间，多租户部署固定为 `system`（见 `environments/default/tenant/bkfara-values.yaml.gotmpl`）。

但**每个新建的业务租户都要执行一次 `register_tenant`**：把该租户接入 BKFara（IM 与任务调度进程改为从数据库读租户空间，执行后无需重启服务）、登记其 BKFlow 空间，并立即同步该租户在配置平台（CMDB）的业务列表。不做这一步，该租户用户在 BKFara 里选不到业务，故障也无法关联到具体业务。好消息是 BKFara 每天会定时跑一次全量业务同步（见下方提示），新租户最迟在下一次定时同步后自动可见；不想等的话就手工执行一次。

用 `bk-tenant-create.sh` 创建租户时已内置该步骤（可选系统 `bkfara`，排在 `cmdb` 之后执行，失败只告警不中断）。手工创建租户、或该租户在 CMDB 里新增/归档业务后需要补同步时执行：

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录

# 方式一：走租户管理脚本（会先校验 BKFara 处于多租户模式）
./scripts/bk-tenant-admin.sh init bkfara <TENANT_ID>

# 方式二：直接执行管理命令
kubectl -n blueking exec deploy/bk-fara-incident-manager -c incident-manager -- \
  /app/code/venv/bin/python /app/code/manage.py register_tenant --tenant-id <TENANT_ID>
```

例如为新租户 `putong` 注册：

```bash
./scripts/bk-tenant-admin.sh init bkfara putong
```

预期输出形如：

```plain
INFO: init tenant(putong) for SYSTEM_ID: bkfara.
manage.py register_tenant: tenant=putong created=3 updated=0 archived=0
```

>**版本要求**
>
>`register_tenant` 是 BKFara Chart **0.1.75** 起才有的管理命令，低于该版本时容器里没有这个子命令，需要先升级 BKFara Chart。早期版本只有业务同步命令，仅做 CMDB 业务同步（不登记租户空间），可作为临时手段：
>
>```bash
>kubectl -n blueking exec deploy/bk-fara-incident-manager -c incident-manager -- \
>  /app/code/venv/bin/python /app/code/manage.py sync_tenant_businesses --tenant-id <TENANT_ID>
>```

>**提示**
>
>* 命令幂等：已同步的业务只更新名称/状态，不会重复创建；CMDB 中已归档的业务会在 BKFara 侧被停用。
>* **BKFara 每天会定时执行一次全量业务同步**（定时任务 `space-sync-space-data`，默认每天 09:50、时区 `Asia/Shanghai`，可在 django-celery-beat 的 Periodic tasks 里调整），同步范围覆盖全部可同步租户。所以手工执行时，该租户的业务往往已经被定时任务同步过，输出 `tenant=test created=0 updated=0 archived=0` 是**正常结果**——表示本次没有需要新增/更新/归档的业务，不是失败。
>* 正常有变更时输出形如 `tenant=putong created=3 updated=0 archived=0`；报 `租户不存在或不在 BKFara 的业务同步范围内` 说明该租户还没在用户管理中创建（同步范围取自用户管理的租户列表，可用 `SPACE_SYNC_TENANT_IDS` 收窄）。
>* 未部署 BKFara 的环境无需执行本步骤。

新增业务租户后，若该租户的管理员需要维护 `bk-fara` 网关，按 [网关授权](#网关授权) 对新用户再授权一次即可：

```bash
./scripts/bk-tenant-admin.sh grant "<租户管理员 bk_username>" gw bk-fara
```
