# 部署流程引擎服务

流程引擎服务（`bk_flow_engine`）是蓝鲸的流程编排底座，AIDev 的流程类智能体、标准运维的流程编排等能力都依赖它。

> **提示**
>
> 如果部署 AIDev 并使用流程类智能体，必须先完成本文档；否则 AIDev 的流程相关功能不可用，初始化 AIDev 租户时也会跳过流程相关部分。部署完成后需要重新执行一遍 AIDev 的租户初始化，详见 [关联流程引擎服务](./install-bkaidev-tenant.md#关联流程引擎服务)。

## 在中控机使用脚本部署

### 下载安装包

在 **中控机** 运行：
```bash
bkdl-7.2-stable.sh -ur latest bk_flow_engine
```

### 使用脚本部署

在 **中控机** 运行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
./scripts/setup_bkce7.sh -i flow_engine
```

## 在开发者中心部署

本章节演示另外一种部署方法：在浏览器完成整个部署过程。效果和上文的“脚本部署”是相同的。

### 下载安装包

当浏览器访问“开发者中心”进行部署时，需要提前在浏览器里下载安装包：

| 名字及 app_code | 版本号 | 下载链接 |
|--|--|--|
| 流程引擎服务（bk_flow_engine） | 1.9.6 | https://bkopen-1252002024.file.myqcloud.com/saas-paas3/bk_flow_engine/bk_flow_engine-V1.9.6.tar.gz |

### 创建应用

在第一次部署时，需要先在 “开发者中心” 点击 “创建应用”，上传刚才的安装包。

具体步骤可参考 [《部署步骤详解 —— 后台》文档的“部署 SaaS”章节](./install-bkce-tenant.md#部署-saas)。

### 部署流程引擎服务（bk_flow_engine）

请参考上文 上传安装包 章节完成应用创建或者安装包更新。

流程引擎服务（bk_flow_engine）**无需额外配置**，所以可以直接在 “部署管理” 界面开始部署。

共有 **两个模块** 需要部署，详细步骤如下：

1. 切换面板到 “生产环境”。
2. 需要先部署 `default` 模块，点击“部署”按钮。
3. 弹出的“选择部署分支”下拉框，会展示最新版本，请注意确认。“镜像拉取策略”选择“`IfNotPresent`”即可。
4. 点击“部署至生产环境”按钮。开始部署，期间会显示进度及日志。
5. 等 `default` 模块 **部署成功后**，开始部署 `default-engine` 模块，重复步骤 2-4 即可。
6. 部署成功后，即可点击“访问”按钮了。如果访问出错或者白屏，可能是服务尚未启动完毕，稍等 1 分钟后重试。

>**提示**
>
>部署如有异常，请先查阅 [SaaS 部署问题常见问题](./install-bkce-tenant.md#部署-saas)。

## 添加桌面图标

脚本部署时会自动把应用加到 `admin` 用户桌面，但蓝鲸 7.3 中 `admin` 不作为实际用户使用，需要为真实的管理员再添加一次：

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/add_user_desktop_app.sh -u "$BK_SYSTEM_SUPERUSER_BK_USERNAME" -a 'bk_flow_engine'  # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_flow_engine' # 添加默认图标
```

## 授权网关权限

```bash
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/bk-tenant-admin.sh grant "$BK_SYSTEM_SUPERUSER_BK_USERNAME" gw bk-flow-engine
```

> **提示**
>
> 新增普通租户时，该租户的管理员需要在权限中心单独授权网关权限，可参考 [授权租户管理员](./init-tenant.md#步骤三授权租户管理员必须执行) 中的 `grant ... gw ALL`。

## 创建空间（bkfara 必做）

流程引擎以「空间」隔离模板与任务，空间需显式创建。多租户模式下空间按租户隔离：同一个应用要在**每个租户下各建一个空间**，空间所属租户必须与请求租户一致，跨租户访问会被拒绝。

bkfara 需要两份配置：

* `BKFLOW_SDK_DEFAULT_SPACE_ID`：默认空间，取系统租户的空间 ID，未命中映射时兜底；
* `BKFLOW_TENANT_SPACE_MAP`：`{"租户ID":"空间ID"}` 映射，按租户路由。

用脚本逐租户创建，结果以 JSON 输出：

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录

# 系统租户：默认空间
./scripts/bk-flow-space-init.sh -t system

# 其余租户：逐个执行，租户 ID 换成实际值
./scripts/bk-flow-space-init.sh -t test
```

系统租户的输出形如（非 system 租户只带 `BKFLOW_TENANT_SPACE_MAP`，且会保留已有的 `system` 条目）：

```json
{
  "space_id": 3,
  "space_name": "bkfara",
  "tenant_id": "system",
  "app_code": "bk_fara",
  "platform_url": "https://bkfara.example.com",
  "created": true,
  "bkfara_extra_env": {
    "BKFLOW_SDK_DEFAULT_SPACE_ID": "3",
    "BKFLOW_TENANT_SPACE_MAP": "{\"system\":\"3\"}"
  }
}
```

`bkfara_extra_env` 就是应合并进 `global.bkfara.config.extraEnv` 的内容：

```bash
# 取值
./scripts/bk-flow-space-init.sh -t test | jq -r '.space_id, .bkfara_extra_env.BKFLOW_TENANT_SPACE_MAP'

# 或让脚本直接合并写入 bkfara 自定义 values（按租户类型写对应键）
./scripts/bk-flow-space-init.sh -t system --write
./scripts/bk-flow-space-init.sh -t test   --write
```

写入后的 values 形如：

```yaml
global:
  bkfara:
    config:
      extraEnv:
        BKFLOW_SDK_DEFAULT_SPACE_ID: "3"
        BKFLOW_TENANT_SPACE_MAP: '{"system":"3","test":"4"}'
```

>**提示**
>
>* 空间名在流程引擎内全局唯一（上限 32 字符）。脚本默认按 `bkfara-<租户ID>` 命名（`system` 租户为 `bkfara`），可用 `-n` 覆盖。
>* 如果某个租户下已经有旧空间（名字不是默认值），用 `-n <已有空间名>` 指向它即可复用，避免重复建一个空空间。
>* 空间平台地址默认取 `https://bkfara.<domain.bkDomain>`，域名按 `yq` 合并 `environments/default/{values,custom}.yaml` 后取 `domain.bkDomain`，各租户通常共用同一个域名，无需手工填；确有租户使用独立域名时再用 `-u` 覆盖。
>* 映射表必须包含 `system` 条目兜底。脚本会读取 `bkfara-custom-values.yaml.gotmpl` 里已有的映射并在其上追加，按上面的顺序执行即可；确实拿不到时用 `--system-space-id` 指定。
>* 脚本会给请求带上 `X-Bk-Tenant-Id`（取 `-t` 的值），并通过 `bk-apigateway-dashboard` Pod 发起调用，中控机无需外网访问。
>* 若返回权限不足，说明 `bk_fara` 尚未获得 `bk-flow-engine` 网关 `create_space` 接口的授权，需先用 `./scripts/bk-apigw-grant-api.sh` 补齐。
>* 只想在脚本/流水线里复现某个已知 ID：`./scripts/bk-flow-space-init.sh -t <租户ID> --space-id 4`（不创建，只回显）。

## 重新初始化 AIDev 租户

如已部署 AIDev，流程引擎服务就绪后需要重新执行一次 AIDev 的租户初始化，否则流程类智能体仍然不可用：

```bash
kubectl -n bkaidev exec deploy/bk-aidev-resource -c resource -- python manage.py sync_tenants --tenant-id system
```

# 访问流程引擎服务

在蓝鲸桌面，添加应用 “蓝鲸流程引擎服务”，打开即可。

# 使用流程引擎服务

* [产品简介](../../BKFlow/1.8/UserGuide/Introduce/introduce.md)
* [快速入门](../../BKFlow/1.8/UserGuide/QuickStart/quick_start.md)
* [系统接入](../../BKFlow/1.8/UserGuide/SystemAccess/system_access.md)
