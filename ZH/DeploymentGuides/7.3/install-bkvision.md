# 部署蓝鲸图表平台（BKVision）

蓝鲸图表平台（`bk_vision`）是按需部署的扩展 SaaS，不随基础套餐安装。它包含两个模块：`saas` 提供页面和接口，`pageshot` 负责生成看板截图。

## 部署前准备

- 确认[基础后台](install-bkce.md)、开发者中心、制品库和权限中心 4.0 已可用，并已[初始化平台管理员](manual-install-bkce.md#init-admin)。完成 [SaaS 镜像拉取检查](saas-node-pull-images.md)和 [PaaS 运行时上传](paas-upload-runtimes.md)。
- 完成[统一凭据初始化](custom-values.md#prepare-credentials)。`prepare_credentials.sh --init` 会按配置准备 BKVision 的对称加密密钥和截图签名密钥；继续使用本环境已有的值，不要为重试或重新发布另生成一套。
- 使用计算平台数据源时，先部署[运维基础计算平台（BKBase）](install-co-suite.md#deploy-bkbase)；使用 AI 功能时，先部署 [AIDev](install-bkaidev.md) 并接入可用模型。两项均不影响 BKVision 基础 SaaS 的发布顺序。

## 下载安装包

<!-- TODO(发布前): 核对正式清单中的 BKVision 制品别名和浏览器下载链接，再补充 bkdl-7.3-stable.sh 下载命令。 -->

使用与本次 7.3 部署配套的 S-Mart 安装包，不要混用 7.2 安装包。脚本不会代为下载；使用脚本部署时，将原始包保存为 `$INSTALL_DIR/saas/bk_vision.tgz`。使用开发者中心页面部署时，可直接上传原始包。两种方式都不需要解压或重新打包。

| 应用 | 应用 ID | 浏览器下载链接 |
| --- | --- | --- |
| 蓝鲸图表平台（BKVision） | `bk_vision` | TODO 待提供 |

## 部署 SaaS

脚本和页面发布二选一。两种方式都先发布 `pageshot`，确认成功后再发布 `saas`。

### 使用脚本部署

在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
test -s "$INSTALL_DIR/saas/bk_vision.tgz" &&
  bash ./scripts/setup_bkce7_saas.sh deploy bk_vision
```

脚本上传安装包，从部署 values 按模块生成并导入环境变量，再依次发布到生产环境（`prod`）。在开发者中心确认两个模块的生产环境均发布成功，并记录实际访问地址。

已部署的模块默认可能跳过。修改 values 或[专用覆盖文件](manual-install-saas.md#customize-saas-env)后，执行 `bash ./scripts/setup_bkce7_saas.sh deploy bk_vision --force` 重新导入变量并发布；不要加 `--skip-default-env`，否则不会导入这些改动。若是在开发者中心手动改值，优先在页面重新发布相应模块；如改用脚本发布且要保留手动配置，应加 `--force --skip-default-env`。发布失败时先查看开发者中心的部署日志，不要通过删除应用命名空间来强制重装。

### 在开发者中心页面部署

1. 按[上传安装包](manual-install-saas.md#upload-bkce-saas)操作。首次创建时核对应用 ID 为 `bk_vision`；已创建时在原应用上传新版本。同一个包只需上传一次。
2. 在「模块配置 → 环境变量」按下表核对并补齐变量。示例使用 HTTPS 和主域名 `bkce7.bktencent.com`；请按实际访问协议、域名和应用路径填写。密钥从本环境统一凭据取值，并在页面标记为敏感变量。
3. 在「部署管理」选择生产环境及与安装包匹配的版本，先发布 `pageshot`，成功后再发布 `saas`。核对两个模块的发布状态及实际访问地址。

以下是部署脚本默认导入的自定义变量，不包括 PaaS 自动注入的变量。`saas` 的默认配置面向生产环境；`pageshot` 的默认配置作用于全部环境。

| 模块 / 生效环境 | 变量 | 取值说明 |
| --- | --- | --- |
| `pageshot` / 全部环境 | `CHROME_BIN` | 配套镜像内的 Chromium 路径，默认为 `/app/node_modules/puppeteer/.local-chromium/linux-1002410/chrome-linux/chrome`。 |
| `pageshot` / 全部环境 | `TIMEZONE`、`PUPPETEER_SKIP_DOWNLOAD` | 分别为 `Asia/Shanghai` 和 `true`，使用镜像内预置的 Chromium。 |
| `saas` / 生产环境 | `BKAPP_SYMMETRIC_CIPHER_TYPE`、`BKAPP_SYMMETRIC_KEY` | 加密类型默认 `AES`；密钥取本环境凭据中的 `bkvision.symmetricKey`。 |
| `saas` / 生产环境 | `BKAPP_IFRAME_ROOT` | 主应用访问地址，示例：`https://apps.bkce7.bktencent.com/bk--vision/`。 |
| `saas` / 生产环境 | `BKAPP_SCREENSHOT_URL`、`BKV_SCREENSHOT_SIGN_SECRET` | 分别为截图模块实际地址（示例：`https://apps.bkce7.bktencent.com/prod--pageshot--bk--vision/`）和本环境的 `bkvision.screenshotSignSecret`。 |
| `saas` / 生产环境 | `BKAPP_IAM_PERMISSION_BACKEND`、`BKAPP_IAM_V4_SYSTEM_ID` | 分别为 `v4` 和 `bk_vision`。 |
| `saas` / 生产环境 | `BKAPP_IAM_V4_APIGATEWAY_URL` | 权限中心 4.0 网关地址，示例：`https://bkapi.bkce7.bktencent.com/api/bkiam/prod`。 |
| `saas` / 生产环境 | `BKAPP_IAM_V4_CALLBACK_URL` | 权限中心可访问的资源回调地址，示例：`https://apps.bkce7.bktencent.com/bk--vision/api/v1/iam/v4/resource/`。 |

完整定义见后台部署包 `blueking/environments/default/values.yaml` 的 `saas.bk_vision`，动态取值见同目录的 `bk_vision-env-values.yaml.gotmpl`。保存变量不会更新运行中的容器，需重新发布对应模块。

## 同步权限模型

脚本首次发布到生产环境时，会在两个模块都发布成功后同步 `bk_vision` 的权限模型，再授予系统管理员。后续重发或续跑不会自动重同步现有模型。页面发布或脚本发布后仍未注册系统时，确认两个模块均已成功、`BKAPP_IAM_V4_CALLBACK_URL` 与 `saas` 实际生产入口一致且权限中心能够访问，再在 `saas` 模块的 Web 进程中手工同步：

```bash
kubectl -n bkapp-bk0us0vision-prod get deploy
kubectl -n bkapp-bk0us0vision-prod exec deploy/bk0us0vision-m-saas--web -- \
  /app/.heroku/python/bin/python manage.py sync_iam_v4_model --apply
```

如命名空间、Deployment 名或 Python 路径不同，以实际生产工作负载和应用运行时为准；不要在 `pageshot` 容器执行。同步后，在权限中心确认已注册 `bk_vision` 并能看到权限模型。页面发布，或脚本发布成功但授权失败时，在中控机补授权，不必重新发布：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bk_vision
```

## 授予应用管理权限

在中控机为平台管理员授予开发者中心 `bk_vision` 应用的管理员角色。此授权用于管理应用，不替代权限中心的产品使用权限；如需服务虚拟用户访问应用管理或内部调用接口，可按需为 `$BK_ADMIN_VIRTUAL_USER_BK_USERNAME` 追加相同授权。

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" bkapp bk_vision
```

## 添加桌面图标

脚本发布已设置默认图标；页面发布后，在中控机执行以下命令，为首次使用蓝鲸桌面的用户设置默认图标：

```bash
cd "$INSTALL_DIR/blueking"
./scripts/set_desktop_default_app.sh -a 'bk_vision'
```

已使用过蓝鲸桌面的用户不会自动补图标。可为平台管理员单独添加，`-u` 使用管理员的 `BK_USERNAME`，不是登录名：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_vision'
```

## 访问与验证

按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)，确认蓝鲸桌面域名和 `apps.<主域名>` 均解析到浏览器可达的蓝鲸入口，不要填入口 Service 的 ClusterIP。登录蓝鲸桌面并打开「蓝鲸图表平台」；也可以从开发者中心打开 `saas` 模块的生产入口，默认路径为 `apps.<主域名>/bk--vision/`。

确认能正常登录，并且用户只能访问已授权的资源。使用有权限的数据集创建测试看板并生成截图，验证数据查询和 `pageshot` 服务；若截图失败，先核对截图模块发布状态、`BKAPP_SCREENSHOT_URL` 以及两个模块实际访问地址。

## 按需接入 BKBase 和 AIDev

以下命令只修改 `bk_vision` 的 `saas` 模块生产环境。`env set` 只保存变量；命令成功后，在开发者中心重发该模块的当前版本，或在确认本地安装包与当前运行版本一致后，使用 `deploy bk_vision --module saas --env prod --skip-default-env` 重发。无需重新上传安装包或发布 `pageshot`，也不要用整应用的 `deploy bk_vision --force` 代替。

以下命令在中控机的同一个 Bash 终端执行。如果 PaaS 不在默认的 `blueking` 命名空间，先将 `NAMESPACE` 导出为实际的 PaaS 命名空间。

```bash
cd "$INSTALL_DIR/blueking"

bkvision_set_env() {
  bash ./scripts/setup_bkce7_saas.sh env set \
    --app-code bk_vision --module saas --env prod --overwrite "$@"
}
```

### 接入 BKBase 数据源

确认 BKBase 网关可达，且 `bk_vision` 已获得所需 API 调用权限。将 BKBase API 版本切换为 `v4`：

```bash
bkvision_set_env --key BKAPP_BKBASE_API_VERSION --value v4
```

在开发者中心重新发布 `saas` 的当前生产版本。部署成功后，用有数据集访问权限的用户执行一次 BKBase 数据查询。

<a id="bkvision-connect-aidev"></a>

### 接入 AIDev

1. 在 AIDev 中确认模型可用。以下命令从 `environments/default/custom.yaml` 读取蓝鲸主域名和访问协议（未配置协议时默认 `http`），拼接 `bk-aidev` 生产网关地址。若网关使用了独立域名或路径，将最后一项 `--value` 改为 API 网关中显示的实际生产地址，不要填 AIDev 页面地址。命令全部成功后，在开发者中心第一次重新发布 `saas`，由部署流程初始化智能体。

   ```bash
   BK_DOMAIN=$(yq -er '.domain.bkDomain | select(. != "")' environments/default/custom.yaml) &&
     BK_SCHEME=$(yq -r '.bkDomainScheme // "http"' environments/default/custom.yaml) &&
     bkvision_set_env --key BK_AIDEV --value true &&
     bkvision_set_env --key BK_AI_DASH_ENABLED --value true &&
     bkvision_set_env --key BKAI_SYNC_ENABLED --value 1 &&
     bkvision_set_env --key BK_AIDEV_APIGW_ENDPOINT \
       --value "${BK_SCHEME}://bkapi.${BK_DOMAIN}/api/bk-aidev/prod"
   ```

2. 确认 `saas` 生产部署成功，且开发者中心已创建下表中的智能体应用。分别取得对应的应用密钥，不要使用 `bk_vision` 主应用的密钥代替。

   | 智能体应用 | `saas` 模块中的敏感环境变量 |
   | --- | --- |
   | `ai-bkvision-pnl`（图表生成） | `AI_GENERATE_PANEL_APP_SECRET` |
   | `ai-bkvision-dash`（仪表盘生成） | `AI_GENERATE_DASHBOARD_APP_SECRET` |
   | `ai-bkvision-rpt`（数据分析报告） | `AI_DATA_ANALYSE_REPORT_APP_SECRET` |
   | `ai-bkvision-ana`（仪表盘分析） | `AI_ANALYSE_DASH_AGENT_APP_SECRET` |

3. 将密钥分别保存在仅当前部署用户可读的文件中，文件内容只包含密钥本身，不加引号或末尾换行。将下列示例路径换成实际文件路径。也可直接在开发者中心的 `saas` 模块为生产环境添加这四个变量，并标记为敏感。不要把密钥写进命令参数或提交到仓库。

   ```bash
   bkvision_set_env --key AI_GENERATE_PANEL_APP_SECRET \
     --value-file /path/to/ai-bkvision-pnl.secret --is-sensitive &&
     bkvision_set_env --key AI_GENERATE_DASHBOARD_APP_SECRET \
       --value-file /path/to/ai-bkvision-dash.secret --is-sensitive &&
     bkvision_set_env --key AI_DATA_ANALYSE_REPORT_APP_SECRET \
       --value-file /path/to/ai-bkvision-rpt.secret --is-sensitive &&
     bkvision_set_env --key AI_ANALYSE_DASH_AGENT_APP_SECRET \
       --value-file /path/to/ai-bkvision-ana.secret --is-sensitive
   ```

4. 四项全部写入成功后，在开发者中心再次重新发布 `saas`。部署成功后，从 BKVision 发起一次已启用的图表生成或分析请求。
