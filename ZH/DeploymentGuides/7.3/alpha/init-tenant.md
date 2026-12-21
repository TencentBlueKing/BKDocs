# 创建新租户操作指南

本文档描述如何在蓝鲸平台中创建一个新租户，并完成各系统的初始化配置。

---

## 概述

创建新租户的完整流程分为以下步骤：

| 步骤 | 操作 | 说明 |
|------|------|------|
| 1 | **租户创建与系统初始化** | 调用 `bk-tenant-create.sh` 一键完成（内部编排创建租户、初始化首个用户、系统初始化等步骤） |
| 2 | **新增 Databus 服务** | 普通租户执行 `bkbase-helmfile/scripts/init-tenant-databus.sh` 配置独立的数据采集集群（system 租户不需要） |
| 3 | **授权租户管理员** | 为实际使用租户的人员授予各系统的管理权限（**必须执行**） |
| 4 | **配置租户集群** | 在开发者中心「平台管理 → 应用集群」中为新租户分配集群（**必须执行**，否则租户内无法部署应用） |
| 5 | **配置租户增强服务** | 在开发者中心「平台管理 → 增强服务」中为新租户配置 MySQL、RabbitMQ、蓝鲸制品库等增强服务的方案（需先完成步骤 4） |
| 6 | **上传节点管理组件包** | 为新租户上传 Agent、Proxy、插件、证书等组件包（`setup_bkce7.sh -u nodemgr_packages --tenant-id <租户>`，一次只能指定一个租户） |
| 7 | **初始化 AIDev 租户（已部署流程引擎服务时）** | 如已部署 bkflow（流程引擎服务），需手动为新租户执行一次 AIDev 租户初始化，脚本默认会跳过 |
| 8 | **验证与后续配置** | 确认租户可用，按需配置通知渠道、变量等 |

---

## 前置条件

- 已部署蓝鲸平台且系统租户 (`system`) 正常运行
- 确保以下工具已安装并可用：`kubectl`、`helmfile`、`yq`、`jq`
- 当前环境已配置好 kubeconfig，可以访问 Kubernetes 集群
- 以下命令均在部署中控机的 `$INSTALL_DIR/blueking` 目录下执行，且能连接到集群
- 已按 [install-bkce-tenant.md](./install-bkce-tenant.md) 生成 `~/.config/blueking/env.sh`，其中至少包含
  `BK_ADMIN_VIRTUAL_USER_LOGIN_NAME`（服务间调用虚拟用户的登录名）与
  `BK_<TENANT_ID>_SUPERUSER_LOGIN_NAME`（各租户第一个用户的登录名，`system` 租户为 `BK_SYSTEM_SUPERUSER_LOGIN_NAME`）。

---

## 步骤一：创建租户并初始化所有系统

### 命令

```bash
cd $INSTALL_DIR/blueking
./scripts/bk-tenant-create.sh <TENANT_ID> <ADMIN_PASSWORD> <USERNAME> <USER_PASSWORD> [TENANT_NAME] [PASSWORD_METHOD] [FIXED_PASSWORD]
```

### 参数说明

| 参数 | 是否必填 | 说明 |
|------|----------|------|
| `TENANT_ID` | 必填 | 租户唯一标识，如 `putong` |
| `ADMIN_PASSWORD` | 必填 | 租户 IDP 管理员（用户管理中的 `admin` 用户）的密码，密码长度至少 12 位, 密码必须包含小写字母, 密码必须包含数字, 密码必须包含特殊符号 |
| `USERNAME` | 必填 | 租户第一个真实用户的登录名。传空字符串时，脚本读取环境变量 `BK_<TENANT_ID>_SUPERUSER_LOGIN_NAME`（租户 ID 转大写、非字母数字字符替换为 `_`；`system` 租户为 `BK_SYSTEM_SUPERUSER_LOGIN_NAME`），取不到则报错退出 |
| `USER_PASSWORD` | 必填 | 第一个真实用户的密码，复杂度要求同上 |
| `TENANT_NAME` | 可选 | 租户显示名称，不填则默认与 TENANT_ID 相同 |
| `PASSWORD_METHOD` | 可选 | 后续新建用户的密码生成方式：`random`（默认）或 `fixed` |
| `FIXED_PASSWORD` | 条件必填 | `PASSWORD_METHOD` 为 `fixed` 时必填，作为后续新建用户的统一密码 |

> 只想指定 `PASSWORD_METHOD` 而不改显示名称时，用空字符串占位：`... putong 'AdminPass@123' zhangsan 'UserPass@123' '' fixed 'FixedPass@123'`。

> 登录名建议按 `^[A-Za-z][A-Za-z0-9_]{8}$` 随机生成（首字符为字母，其后 8 位字母/数字/下划线），避免使用可预测的固定账号名。生成方式与各租户变量命名见 [install-bkce-tenant.md](./install-bkce-tenant.md) 的「初始化环境变量脚本」一节。

### 示例

```bash
# 显式传入登录名
./scripts/bk-tenant-create.sh putong 'YourPassword@123' zhangsan 'UserPass@123' '普通租户'
```

```bash
# 登录名改为从 env.sh 读取：BK_PUTONG_SUPERUSER_LOGIN_NAME
source ~/.config/blueking/env.sh
./scripts/bk-tenant-create.sh putong 'YourPassword@123' '' 'UserPass@123' '普通租户'
```

> 虚拟用户的登录名由脚本自动从 `BK_ADMIN_VIRTUAL_USER_LOGIN_NAME` 读取，无需作为参数传入；该变量为必填项，未设置时脚本直接报错退出。只有 `bk-tenant-admin.sh create` 这种低层命令才需要自行执行 `vuser` 步骤。

### 执行过程详解

`bk-tenant-create.sh` 只负责编排，每一步都通过调用 `bk-tenant-admin.sh` 的子命令完成，依次执行：

1. **创建租户**（`create`）— 在用户管理（usermgr）中创建租户并设置管理员密码，同时刷新租户缓存。若租户已存在则跳过。此步不再做任何系统初始化。
2. **初始化第一个真实用户**（`user <TENANT_ID> init local`）— 初始化本地数据源，创建第一个真实用户，并设定后续新建用户的密码生成方式。该步骤幂等。
3. **创建虚拟用户**（`vuser <TENANT_ID> set <BK_ADMIN_VIRTUAL_USER_LOGIN_NAME>`）— 为服务间调用准备专用身份（无密码、不能登录），已存在则复用。每个租户都必须有该虚拟用户，配置平台等系统的租户初始化会用到它。
4. **按顺序初始化必选系统**（任一失败则整体退出，并保留真实退出码）：
   - `iam4` — 权限中心（IAM V4）租户初始化
   - `cmdb` — 配置管理数据库添加租户 + 创建第一个业务
   - `paas` — PaaS 平台（当前使用共享资源，跳过私有资源初始化）
   - `job` — 作业平台租户初始化
   - `nodemgr` — 节点管理（V3）租户初始化
   - `itsm` — IT 服务管理租户初始化
   - `itsm_iam4` — ITSM 审批流程初始化（IAM V4）
   - `sops` — 标准运维租户初始化
5. **按顺序初始化可选系统**（失败只告警并跳过，不影响整体结果）：
   - `hcm` — 主机管理
   - `bkbase4` — 蓝鲸数据平台
   - `monitor` — 监控平台
   - `aidev` — AIDev 平台（未部署 AIDev 的环境会告警并跳过；默认跳过 bkflow 空间的创建）
   - `bkfara` — BKFara 分析处置平台（`register_tenant`：把租户接入 BKFara、登记 BKFlow 空间，并同步该租户在 CMDB 的业务；BKFara 每天还会定时做一次全量同步，所以这里输出 `created=0 updated=0 archived=0` 属正常。未部署 BKFara 的环境会告警并跳过；该命令需要 BKFara Chart ≥ 0.1.75）
6. **刷新用户组织架构缓存**（`flush <TENANT_ID> user`）— 同步 IAM V4 的组织架构与用户信息；itsm 未部署时自动跳过这一步。

> **注意**：
>
> * 各系统初始化有严格的先后依赖关系，脚本已内置排序（如 job 依赖 cmdb），请勿手动调整顺序。
> * 上面的必选、可选系统清单以 `bk-tenant-create.sh` 中的 `required_systems` / `optional_systems` 数组为准。后续版本若有增减，以脚本为准，本文档可能滞后。
> * 参数校验在创建租户之前完成，参数不合法不会产生半成品租户。
> * 无论成功或失败，脚本退出前都会输出租户的 IDP 登录地址，便于直接验证或排查。

> **从旧版本升级注意**：`bk-tenant-admin.sh create` 现在**只创建租户**，不再创建虚拟用户、不再初始化各系统。直接用 `create` 建完租户后，需自行按上面的顺序执行 `user` / `vuser` / `init` 等子命令。常规场景请统一使用 `bk-tenant-create.sh`。

---

## 步骤二：新增 Databus 服务（普通\|其他租户）

> system 租户无需执行此步骤。Databus 负责数据采集，每个普通租户需要独立的采集集群。

`bkbase-helmfile` 提供了 `scripts/init-tenant-databus.sh`，用它一次完成「生成本租户集群配置 → 合并集群列表 → 定向部署」，不需要手工改 values。

### 2.1 执行初始化脚本

在 `bkbase-helmfile` 所在的主机（通常为中控机）执行。该脚本也可直接作为**蓝鲸 JOB** 的 Bash 脚本运行，第一个参数传租户 ID（`system` 租户会被自动跳过）：

```bash
cd $INSTALL_DIR/bkbase-helmfile  # 进入 bkbase-helmfile 目录
bash scripts/init-tenant-databus.sh <TENANT_ID>
```

例如为租户 `putong` 创建采集集群：

```bash
bash scripts/init-tenant-databus.sh putong
```

预期输出：

> ``` plain
> 租户=putong，集群=vmraw-putong，Chart=<Chart 版本>
> ...
> 租户 putong Databus 初始化完成：bkbase-v4-databus-vmraw-putong
> ```

### 2.2 脚本做的事

| 动作 | 说明 |
| --- | --- |
| 生成租户集群配置 | 以 `environments/default/databus/vmraw-1-values.yaml.gotmpl` 为模板，写到 `environments/custom/databus/vmraw-<租户>-values.yaml.gotmpl`，并把 `clusterName`、`tenant.default` 改为当前租户 |
| 合并集群列表 | 在 `environments/custom/values.yaml` 的 `databus.clusters` 中合并「default 集群 + 已有 custom 集群 + 本租户集群」，同名集群以 custom 配置为准；重复执行不会追加重复项 |
| 校验并部署 | 确认本租户集群在列表中只有唯一一条记录后，执行 `helmfile -f 05-databus.yaml.gotmpl -l name=bkbase-v4-databus-vmraw-<租户> sync`，只同步本租户的 release |

> **注意**：
>
> * 脚本只写 `environments/custom/` 下的文件，不改 `environments/default/`，也**不会备份**已有文件，需要留档请先自行 `cp`。
> * 部署前会执行 `helm show chart` 校验 Chart 版本，版本不存在时直接退出，不会写入配置。

### 2.3 可选参数

| 变量 | 说明 |
| --- | --- |
| `BKBASE_HELMFILE_DIR` | bkbase-helmfile 目录，默认 `$INSTALL_DIR/bkbase-helmfile`，两者都没设置时用 `/data/bkhelmfile/bkbase-helmfile` |
| `INSTALL_DIR` | 未指定 `BKBASE_HELMFILE_DIR` 时，用于拼出上面的默认路径 |
| `DATABUS_VERSION` | 指定 Databus Chart 版本。不指定时的取值顺序：本租户已部署版本 → 系统 `vmraw-1` 的已部署版本 → values 中 `vmraw-1` 的 version |

```bash
# 指定 Chart 版本执行
DATABUS_VERSION=<版本> bash scripts/init-tenant-databus.sh putong
```

### 2.4 执行前提

* 需要 `yq`（Mike Farah **v4**）、`helm`、`helmfile` 都在 PATH 中，缺任意一个脚本会直接退出。
* 租户 ID 必须由小写字母、数字或连字符组成，且首尾为字母或数字；拼出的 release 名 `bkbase-v4-databus-vmraw-<租户>` 不能超过 53 个字符。
* 脚本幂等，可重复执行：集群配置文件会按模板重新覆盖，集群列表按名称去重。


---

## 步骤三：授权租户管理员（必须执行）

> **重要**：步骤一只完成了系统层面的租户初始化。虽然此时已有第一个真实用户（步骤一的 `USERNAME`），但该用户还没有任何管理权限。必须为实际使用该租户的人员执行授权操作，否则租户管理员将无法登录和使用各产品。

### 如何获取 BK_USERNAME

`BK_USERNAME` 即蓝鲸平台的用户唯一 ID。推荐用脚本按登录名查询：

```bash
./scripts/bk-tenant-admin.sh user <TENANT_ID> get-bk-username <LOGIN_NAME>
```

该命令只匹配属于该租户的真实用户，内置 `admin` 用户和虚拟用户（`BK_ADMIN_VIRTUAL_USER_LOGIN_NAME`）不会被匹配；查不到或匹配到多个同名用户时会报错退出。

其他查询方式（作为备选）：

1. **从个人页面查看**：访问 `https://bkuser.${BK_DOMAIN}/personal-center`，页面上的 `「用户ID」` 字段即为 `BK_USERNAME`。
2. **管理员桌面查看**：登录后进入「用户管理」，在用户详情页查看 `userid`。

### 3.1 授予 IAM 租户管理员权限

使该用户在租户内拥有权限中心的分配和审批能力：

```bash
./scripts/bk-tenant-admin.sh grant <BK_USERNAME> iam4 super
```

> `iam4` 对应 IAM V4（当前默认）；`super` 授予权限中心超级管理员（可省略，`grant <BK_USERNAME> iam4` 等价于 `grant <BK_USERNAME> iam4 super`）。如环境仍在使用 IAM V3，改用 `grant <BK_USERNAME> iam`。

`iam4` 支持以下子命令：

- `super`：授予超级管理员。
- `system <SYSTEM_ID>...`：授予指定接入系统的系统管理员，可一次指定多个 `SYSTEM_ID`；不带 `SYSTEM_ID` 执行时会列出可选值；传 `ALL` 表示授予全部接入系统。

```bash
# 查看可选的 SYSTEM_ID 列表
./scripts/bk-tenant-admin.sh grant <BK_USERNAME> iam4 system

# 授予 bk_cmdb、bk_job 的系统管理员
./scripts/bk-tenant-admin.sh grant <BK_USERNAME> iam4 system bk_cmdb bk_job

# 授予全部接入系统的系统管理员
./scripts/bk-tenant-admin.sh grant <BK_USERNAME> iam4 system ALL
```

### 3.2 授予 PaaS 应用管理员权限

授予该用户租户内所有应用的 `ADMINISTRATOR` 角色：

```bash
# 授予所有应用的 administror 权限
./scripts/bk-tenant-admin.sh grant <BK_USERNAME> bkapp ALL

# 或仅授予指定应用
./scripts/bk-tenant-admin.sh grant <BK_USERNAME> bkapp <APP_CODE_1> <APP_CODE_2>
```

### 3.3 授予 API 网关维护者权限（可选）

> 注：普通租户刚创建后是不存在网关的，无法看到其他租户下的网关列表。

授予该用户租户内所有网关的 `MAINTAINER` 角色：

```bash
# 授予所有网关的 maintainer 权限
./scripts/bk-tenant-admin.sh grant <BK_USERNAME> gw ALL

# 或仅授予指定网关
./scripts/bk-tenant-admin.sh grant <BK_USERNAME> gw <GW_NAME_1> <GW_NAME_2>
```

### 完整授权示例

为新租户 `putong` 的管理员 `p8z6hetxbsrjqwop` 完成全部授权：

```bash
./scripts/bk-tenant-admin.sh user putong get-bk-username zhangsan   # 先取 BK_USERNAME
./scripts/bk-tenant-admin.sh grant p8z6hetxbsrjqwop iam4 super
./scripts/bk-tenant-admin.sh grant p8z6hetxbsrjqwop bkapp ALL
./scripts/bk-tenant-admin.sh grant p8z6hetxbsrjqwop gw ALL
```

> **注意**：`grant` 命令会先校验用户所属租户，用户不存在或不属于有效租户时会报错退出，不会写入越权数据。请确保 `BK_USERNAME` 已在目标租户中存在（步骤一创建的第一个用户，或通过用户管理新建）。

---

## 步骤四：在开发者中心为新租户配置集群

> 新租户创建后，开发者中心（PaaS）尚未为其分配应用部署所需的集群，需在「平台管理」中手动配置，否则该租户下无法正常部署应用。

### 4.1 登录平台管理

1. 使用具备平台管理权限的账号登录开发者中心：`https://bkpaas.${BK_DOMAIN}`。
2. 点击顶部导航的 **「平台管理」**。

> 初始仅使用 `bk-tenant-admin su paas` 命令授权过的账号可访问平台管理；如需授权其他账号，可在「平台管理」→「用户管理」中添加平台管理员。

### 4.2 准备集群（按需）

在左侧菜单进入 **「应用集群」**，切换到 **「集群列表」** 页签，查看现有集群：

- **复用已有集群**（例如 system 租户已在使用的集群）：无需新增，直接进入 4.3。
- **新增独立集群**：在「集群列表」中新增集群，并按向导依次完成「选择集群」「组件配置」「组件安装」「集群特性」。新增集群时需要准备：
  - kube-apiserver 访问地址；
  - kube-apiserver 访问身份，支持「客户端证书」或「Bearer Token」，且该身份需具备 `cluster-admin` 权限；
  - 集群访问入口 IP（用于解析应用域名，详见 [部署后配置](./deployed-config.md) 中「开发者中心」一节）。

  各项参数的获取方式可参考 PaaS 文档《如何配置初始化集群》。

### 4.3 为新租户分配集群

1. 在 **「应用集群」** 页面切换到 **「集群配置」** 页签（对应地址：`https://bkpaas.${BK_DOMAIN}/plat-mgt/app-cluster?active=config`）。
2. 列表按租户展示「集群分配」情况，状态筛选包含「全部」「已配置」「未配置」。可在搜索框中输入新租户 ID（如 `putong`）定位，新租户此时应处于「未配置」状态。
3. 为该租户配置集群分配，选择 4.2 中准备好的集群并保存。

> 也可以在左侧菜单「概览」中查看各租户的「应用集群」配置状态，未配置的租户可通过「去配置」直接跳转到集群配置页面。

### 4.4 确认配置结果

- 返回「集群配置」页签，新租户状态应变为「已配置」，「集群分配」列显示所分配的集群名称。
- 在「概览」页面中，新租户的「应用集群」一列应显示为已配置。

> **注意**：每个租户至少需要分配一个可用集群，租户内的应用才可部署。

---

## 步骤五：在开发者中心为新租户配置增强服务

> 集群分配完成后，还需要为新租户配置增强服务（如 MySQL、RabbitMQ、蓝鲸制品库、蓝鲸 APM、Redis 等）。未配置的租户，其应用在申请或绑定增强服务时会失败（如错误码 `4313022 资源池为空`）。

### 5.1 进入增强服务配置

1. 在「平台管理」左侧菜单进入 **「增强服务」**（地址：`https://bkpaas.${BK_DOMAIN}/plat-mgt/add-ons/`）。
2. 默认位于 **「服务配置」** 页签。左侧为增强服务列表，分「远程增强服务」（蓝鲸制品库 bkrepo、MySQL、蓝鲸 APM otel、RabbitMQ）和「本地增强服务」（Redis）。
3. 点击某个增强服务，右侧列表会按租户展示该服务的「方案」配置情况，状态筛选包含「全部」「已配置」「未配置」，可通过搜索框按租户 ID 查找。

### 5.2 为新租户配置各增强服务

逐个点击左侧的增强服务，找到新租户（如 `putong`，此时应为「未配置」），为其选择对应的服务方案并保存。

- **服务方案**：在「服务方案」页签中维护。可复用 system 租户已有的方案（如 `default-mysql`、`default-bk-repo`），也可为新租户新建独立方案。
- **服务实例地址**：方案中引用的实例（MySQL、RabbitMQ、bkrepo 等）必须能被新租户所分配的应用集群访问。如果应用集群与平台集群不在同一个 Kubernetes 集群，需使用 NodePort 等对外可达的地址，不能使用集群内 Service 域名。
- **资源池**：对于带资源池的服务（如 Redis），需确认资源池中有可用实例，否则应用绑定时会提示「资源池为空」。
- **蓝鲸 APM（otel）**：如需为新租户的应用提供可观测能力，除在此处配置外，还需按 [部署后配置](./deployed-config.md) 中「开发者中心」一节的说明，确认 PaaS 已启用 OTel。

> 具体方案字段和实例信息的填写方法，可参考 PaaS 文档《部署 PaaS》中“配置平台增强服务”一节。

### 5.3 确认配置结果

- 逐个检查左侧增强服务，新租户状态应变为「已配置」，「方案」列显示所选方案。
- 在「概览」页面中，新租户的「增强服务」一列应显示为已配置。

> **注意**：如无需使用某项增强服务，可保持「未配置」，但该租户下依赖此服务的应用将无法部署或申请该服务。

---

## 步骤六：为新租户上传节点管理组件包

> 节点管理（bk-nodemgr）的 Agent、Proxy、插件和证书等组件包是**按租户**初始化的。部署节点管理后，system 租户已上传过一次；每新增一个租户，都需要为该租户再上传（初始化）一次，否则新租户无法在节点管理中安装 Agent 和插件。

### 前置条件

- 节点管理（`bk-nodemgr`）已部署，且 `nodemgr-file` Pod 处于 Running 状态。
- 组件包已下载到中控机。如尚未下载，在中控机执行：

```bash
bkdl-7-devel.sh -ur latest gse_agent gse_proxy bkmonitorbeat bkunifylogbeat bk-collector bk-nodemgr-relay
```

### 上传并初始化组件包

通过 `--tenant-id` 指定目标租户。该参数**一次只支持一个租户**，需要处理多个租户时，请逐个租户分别执行：

```bash
cd $INSTALL_DIR/blueking  # 进入工作目录

# 为新租户上传
./scripts/setup_bkce7.sh -u nodemgr_packages --tenant-id putong

# 如有多个租户，逐个执行
./scripts/setup_bkce7.sh -u nodemgr_packages --tenant-id other
```

### 参数说明

| 参数 | 是否必填 | 说明 |
|------|----------|------|
| `-u nodemgr_packages` | 必填 | 指定上传节点管理组件包 |
| `--tenant-id <TENANT_ID>` | 建议显式指定 | 目标租户 ID，仅支持单个租户；不指定时，按部署模式取默认租户（多租户模式为 `system`） |

> **注意**：脚本会先清理节点管理文件服务中的旧组件包缓存，再重新上传，因此对已有租户重复执行是安全的。

---

## 步骤七：初始化 AIDev 租户（已部署流程引擎服务时）

> AIDev 流程智能体相关功能强依赖前置产品「流程引擎服务」（bkflow）。AIDev 的租户初始化脚本在检测不到流程引擎服务时默认会跳过相关初始化，**新租户创建后不会自动补做**。如果环境中已部署 AIDev 和流程引擎服务，需要为新租户手动执行一次初始化；未部署流程引擎服务，或未使用 AIDev 流程智能体，可跳过本步骤。

流程引擎服务的部署参考 [部署流程引擎服务](./install-bkflow-tenant.md)。部署完成后，为新租户执行初始化：

```bash
kubectl -n bkaidev exec deploy/bk-aidev-resource -c resource -- python manage.py sync_tenants --tenant-id <TENANT_ID>
```

例如为新租户 `putong` 初始化：

```bash
kubectl -n bkaidev exec deploy/bk-aidev-resource -c resource -- python manage.py sync_tenants --tenant-id putong
```

> **注意**：`--tenant-id` 为目标租户 ID，不要沿用 AIDev 部署文档里 system 租户的写法；该命令可重复执行。

---

## 步骤八：验证租户状态

### 查看租户列表

```bash
./scripts/bk-tenant-admin.sh list
```

输出示例：

```
TENANT    STATUS    NAME
system    normal    系统租户
putong    normal    普通租户
```

### 获取租户登录地址

```bash
./scripts/bk-tenant-admin.sh idp putong
```

### 验证多租户模式是否开启

脚本在执行初始化时会自动校验各系统的多租户模式配置。如果某个系统未开启多租户模式，会报错提示。

---

## 附录：其他常用租户管理命令

### 单独初始化某个系统

适用于某系统初始化失败后单独重试：

```bash
./scripts/bk-tenant-admin.sh init <SYSTEM_ID> <TENANT_ID>
```

支持的 `SYSTEM_ID`：

| 系统ID | 说明 |
|--------|------|
| `aidev` | AIDev 平台 |
| `bkbase4` | 计算平台 |
| `bkfara` | BKFara 分析处置平台（`register_tenant`：接入租户、登记 BKFlow 空间并同步该租户的业务空间，需多租户模式且 Chart ≥ 0.1.75） |
| `cmdb` | 配置平台 |
| `hcm` | 海垒 |
| `iam` | 权限中心（IAM V3） |
| `iam4` | 权限中心（IAM V4，当前默认） |
| `itsm` | IT 服务管理中心 |
| `itsm_iam` | ITSM 审批流程（IAM V3） |
| `itsm_iam4` | ITSM 审批流程（IAM V4，当前默认） |
| `job` | 作业平台 |
| `monitor` | 监控平台 |
| `nodeman` | 节点管理（V2，旧版） |
| `nodemgr` | 节点管理（V3，当前默认） |
| `paas` | 开发者中心 |
| `sops` | 标准运维 |

> `init` 子命令默认在初始化失败时仍返回 0，便于批量执行；需要让失败中断流程时，在命令前加 `LOOP_FAIL_ACTION=exit_ret`。`bk-tenant-create.sh` 内部即按这个方式调用。
>
> 实际可用清单以 `bk-tenant-admin.sh` 中的 `tenant_init_*` 函数为准。不带参数执行 `./scripts/bk-tenant-admin.sh init`，脚本会打印 `SYSTEM_ID must be one of: ...` 的完整列表（该调用本身以非 0 退出，属正常现象）。

### 管理租户真实用户

```bash
# 初始化租户的第一个真实用户（幂等），并设置后续新建用户的密码生成方式
./scripts/bk-tenant-admin.sh user <TENANT_ID> init local <USERNAME> <PASSWORD> [random|fixed] [FIXED_PASSWORD]

# 按登录名查询该租户真实用户的 BK_USERNAME
./scripts/bk-tenant-admin.sh user <TENANT_ID> get-bk-username <LOGIN_NAME>
```

### 重置租户管理员密码

```bash
./scripts/bk-tenant-admin.sh passwd <TENANT_ID> <NEW_PASSWORD>
```

### 修改租户显示名称

```bash
./scripts/bk-tenant-admin.sh rename <TENANT_ID> <NEW_NAME>
```

### 配置通知渠道（CMSI）

支持的渠道：`mail`、`sms`、`voice`、`weixin`。

```bash
# 查看当前通知渠道配置（不指定渠道时输出全部）
./scripts/bk-tenant-admin.sh cmsi <TENANT_ID>

# 查看某个渠道的配置模板
./scripts/bk-tenant-admin.sh cmsi <TENANT_ID> mail template

# 用 JSON 写入配置（基于模板修改，不要删减模板中的键）
./scripts/bk-tenant-admin.sh cmsi <TENANT_ID> mail '{"smtp_host": "smtp.example.com", "smtp_port": 465, ...}'

# 启用 / 停用某个已配置的渠道
./scripts/bk-tenant-admin.sh cmsi <TENANT_ID> mail enable
./scripts/bk-tenant-admin.sh cmsi <TENANT_ID> mail disable
```

> `TENANT_ID` 可以填 `default`。租户级渠道未配置时，会自动使用 `default` 的配置。配置为全量覆盖，请先执行 `template` 拿到完整结构再修改，避免遗漏键导致配置被清空。

### 管理租户公共变量

```bash
# 查看变量（JSON格式）
./scripts/bk-tenant-admin.sh var <TENANT_ID> json

# 设置变量
./scripts/bk-tenant-admin.sh var <TENANT_ID> set KEY VALUE

# 删除变量
./scripts/bk-tenant-admin.sh var <TENANT_ID> del KEY1 KEY2
```

### 授权租户管理员

详见 [步骤三：授权租户管理员](#步骤三授权租户管理员必须执行)。

---

## 故障排查

### 常见问题

1. **租户已存在**：`create` 会检测到已有租户并跳过创建，`bk-tenant-create.sh` 随后继续执行用户初始化与各系统初始化（可安全重跑）。如需重新创建，需先通过其他方式删除旧租户。

2. **某系统初始化失败**：
   - 检查该系统对应的 Helm Release 是否正常：`helm list -n <namespace>`
   - 检查 Pod 是否 Running：`kubectl get pods -n <namespace>`
   - 使用 `init` 子命令单独重试：`./scripts/bk-tenant-admin.sh init <SYSTEM_ID> <TENANT_ID>`
   - 修复后可整体重跑 `bk-tenant-create.sh`，已完成的步骤会跳过或复用。

3. **多租户模式未开启**：脚本会自动检测各系统的多租户配置，如果未开启会报错。需要先通过 Helm values 启用对应系统的多租户模式。

4. **虚拟用户不存在**：`bk-tenant-create.sh` 会自动创建。如果手动删除了，可通过 `vuser` 命令重建（登录名取自 `BK_ADMIN_VIRTUAL_USER_LOGIN_NAME`，需先 `source ~/.config/blueking/env.sh`）：
   ```bash
   source ~/.config/blueking/env.sh
   ./scripts/bk-tenant-admin.sh vuser <TENANT_ID> set "$BK_ADMIN_VIRTUAL_USER_LOGIN_NAME" "蓝鲸内部系统专用"
   ```
   查询其 BK_USERNAME：`./scripts/bk-tenant-admin.sh vuser <TENANT_ID> uid "$BK_ADMIN_VIRTUAL_USER_LOGIN_NAME"`

5. **查不到用户的 BK_USERNAME**：`user <TENANT_ID> get-bk-username` 只匹配该租户的真实用户，内置 `admin` 与虚拟用户不会命中。确认登录名是否正确、用户是否已在该租户创建。

### 日志与调试

- 设置 `DEBUG=1` 可查看详细执行日志
- 租户列表查询结果缓存在 `/tmp/tenant_list_cache-*`，1440分钟（24小时）后自动过期
- 使用 `flush` 命令可主动刷新缓存：`./scripts/bk-tenant-admin.sh flush <TENANT_ID> user`

---

## 下一步

租户创建并完成授权后，可继续以下部署工作（可并行）：

- [部署监控日志套餐](./install-co-suite.md)（建议先部署容器管理平台）
- [部署持续集成套餐](./install-ci-suite.md)

等监控平台部署完毕后，可以启动蓝鲸 API 测试工具进行验证。
