# 部署流程引擎服务

流程引擎服务（`bk_flow_engine`）是蓝鲸的流程编排底座，AIDev 的流程类智能体、标准运维的流程编排等能力都依赖它。

> **提示**
>
> 如果部署 AIDev 并使用流程类智能体，必须先完成本文档；否则 AIDev 的流程相关功能不可用，初始化 AIDev 租户时也会跳过流程相关部分。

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

具体步骤可参考 [《部署步骤详解 —— 后台》文档的“部署 SaaS”章节](./install-bkce.md#部署-saas)。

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
>部署如有异常，请先查阅 [SaaS 部署问题常见问题](./install-bkce.md#部署-saas)。

## 添加桌面图标

脚本部署时会自动把应用加到 `admin` 用户桌面，但蓝鲸 7.3 中 `admin` 不作为实际用户使用，需要为真实的管理员再添加一次：

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_flow_engine'  # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_flow_engine' # 添加默认图标
```

## 授权网关权限

```bash
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" gw bk-flow-engine
```

## 创建空间（bkfara 必做）

流程引擎以「空间」隔离模板与任务，空间需显式创建。bkfara 初始化时必须拿到一个已存在的空间 ID（`BKFLOW_SDK_DEFAULT_SPACE_ID`），否则 `prepare.py` 会报 `BKFLOW_SDK_DEFAULT_SPACE_ID: expected a non-empty string`。

用脚本创建空间并回显 ID：

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
./scripts/bk-flow-space-init.sh -t system
```

成功时 stdout 输出一个 JSON 对象，取 `space_id` 即可：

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

取值示例：

```bash
BKFLOW_SPACE_ID=$(./scripts/bk-flow-space-init.sh -t system | jq -r '.space_id')
echo "$BKFLOW_SPACE_ID"
```

也可以让脚本直接把结果合并进 bkfara 的自定义 values（等价于 [部署分析处置平台](./install-bkfara.md#自定义配置) 里的 `yq` 步骤）：

```bash
./scripts/bk-flow-space-init.sh -t system --write
```

>**提示**
>
>* 空间名在流程引擎内全局唯一（上限 32 字符）。重复执行时脚本会识别「已存在」，并从集群内查回原空间 ID，不会重复建空间。
>* 空间默认绑定 `bk_fara` 应用——空间下的资源只有该应用能操作。
>* 空间平台地址默认取 `https://bkfara.<domain.bkDomain>`，域名读自 `environments/default/custom.yaml`（其次 `values.yaml`）的 `domain.bkDomain`，无需手工填；需要指向其他地址时用 `-u` 覆盖。
>* 脚本会给请求带上 `X-Bk-Tenant-Id`（默认 `system`），并通过 `bk-apigateway-dashboard` Pod 发起调用，中控机无需外网访问。
>* 若返回权限不足，说明 `bk_fara` 尚未获得 `bk-flow-engine` 网关 `create_space` 接口的授权，需先用 `./scripts/bk-apigw-grant-api.sh` 补齐。
>* 只想在脚本/流水线里复现某个已知 ID：`./scripts/bk-flow-space-init.sh --space-id 3`（不创建，只回显）。

# 访问流程引擎服务

在蓝鲸桌面，添加应用 “蓝鲸流程引擎服务”，打开即可。

# 使用流程引擎服务

* [产品简介](../../BKFlow/1.8/UserGuide/Introduce/introduce.md)
* [快速入门](../../BKFlow/1.8/UserGuide/QuickStart/quick_start.md)
* [系统接入](../../BKFlow/1.8/UserGuide/SystemAccess/system_access.md)
