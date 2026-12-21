# 部署消息通知中心

消息通知中心（`bk_notice`）是**基础可选组件**，用于展示和配置站内公告及个人消息，不随基础套餐安装。不需要站内通知功能可跳过本页。需要发送邮件、短信、语音或企业微信消息时，另见[部署消息通知渠道](install-notice-channel.md)。

## 部署并检查 SaaS

可在开发者中心页面手动部署，也可使用脚本自动上传安装包、导入环境变量并发布，任选一种方式。

确认基础后台和 PaaS 可用，并已完成 [SaaS 镜像拉取检查](saas-node-pull-images.md)和 [PaaS 运行时上传](paas-upload-runtimes.md)。应用版本以所用 7.3 制品清单和安装包信息为准，不要混用 7.2 的安装包。消息通知中心不在 `saas` 下载分组内，在中控机单独下载安装包，无需重复获取基础 SaaS 安装包：

<!-- TODO(发布前): 将通知中心安装包的下载命令切换为正式的 bkdl-7.3-stable.sh。 -->

```bash
bkdl-7-devel.sh -r latest bk_notice
```

### 在开发者中心页面部署

下载配套的 S-Mart 安装包后，按[上传安装包](manual-install-saas.md#upload-bkce-saas)操作。直链待提供期间，可将中控机已下载的原始包复制到浏览器所在电脑后上传。

| 应用 | 应用 ID | 浏览器下载链接 |
| --- | --- | --- |
| 消息通知中心 | `bk_notice` | TODO 待提供 |

上传后，在 `bk_notice` 的「应用配置 → 模块配置」中选择 `default` 模块，打开「环境变量」。按下表核对已有值，缺少的变量逐条新增，生效环境均选「全部环境」（`global`）。下表是 7.3 部署脚本默认导入的自定义变量，不包括 PaaS 自动注入的变量。

示例以主域名 `example.com`、HTTPS 为例。请按实际部署替换主域名和访问协议；若应用访问地址做过自定义，以开发者中心显示的实际地址为准。CSRF 信任源用英文逗号分隔，`http://` 开头的兼容和开发地址请按实际使用情况核对，不要一律替换为 HTTPS。

| 变量名 | 示例值 | 用途与取值说明 |
| --- | --- | --- |
| `BKAPP_APIGW_API_HOST` | `https://apps.example.com/bk--notice/` | API 网关访问通知中心的地址，填写通知中心的实际访问地址。 |
| `BKAPP_CSRF_TRUSTED_ORIGINS` | `https://*.example.com,http://*.example.com,http://dev.nav.example.com:8000,https://local.example.com:8000` | CSRF 信任源，按实际访问协议和域名填写。 |
| `BK_APIGW_PATH_PREFIX` | `1` | 用户态网关路径配置，按默认值填写字符串 `1`。 |
| `BK_IAM_V4_APIGATEWAY_URL` | `https://bkapi.example.com/api/bkiam/prod/` | 权限中心 4.0 的 API 网关地址，使用本环境的 `bkapi` 域名，保留 `/api/bkiam/prod/`。 |
| `BK_IAM_V4_CALL_BACK_URL` | `https://apps.example.com/bk--notice/` | 权限中心 4.0 回调通知中心的地址，填写通知中心的实际访问地址。 |

保存变量后，进入「部署管理」，选择「生产环境」和 `default` 模块，选择与本次上传的安装包对应的版本，点击「部署至生产环境」。部署成功后，继续完成下文的应用授权和桌面入口配置，再验证访问。

### 使用脚本部署

确认 `$INSTALL_DIR/saas/bk_notice.tgz` 已就位后，只部署通知中心：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
bash "$INSTALL_DIR/blueking/scripts/setup_bkce7_saas.sh" deploy bk_notice
```

脚本默认把通知中心发布到生产环境（`prod`），也可加 `--env stag` 发布到预发布环境。已部署后如修改了 values 或专用覆盖文件，按[续跑与重新发布](manual-install-saas.md#saas-script-flow)执行 `deploy bk_notice --force` 重新导入变量并发布。

在开发者中心确认目标环境发布成功。脚本按部署 values 和 `environments/default/bk_notice-env-values.yaml.gotmpl` 生成并导入变量，不需要照表逐项填写。如需覆盖默认值，按[覆盖 SaaS 的默认变量](manual-install-saas.md#customize-saas-env)配置 `environments/default/bk_notice-custom-values.yaml.gotmpl`，再重新发布。若已在开发者中心手动调整并希望保留，脚本发布时加 `--skip-default-env`。

发布失败时，参见 [SaaS 部署问题案例](troubles/deploy-saas.md)。

## 授权并添加桌面入口

应用发布成功后，在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" bkapp bk_notice
./scripts/bk-admin.sh grant "$BK_ADMIN_VIRTUAL_USER_BK_USERNAME" bkapp bk_notice
./scripts/set_desktop_default_app.sh -a 'bk_notice'
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_notice'
```

`grant` 同时为真实管理员和虚拟用户授予 `bk_notice` 应用使用权限，避免服务间调用返回 403。`set_desktop_default_app.sh` 为以后首次使用桌面的用户设置默认图标；已使用过桌面的用户不会自动补上图标，需执行 `add_user_desktop_app.sh` 单独添加。管理员账号应至少登录过一次桌面。

## 访问

按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)，确认蓝鲸桌面域名和 `apps.<主域名>` 均已解析到浏览器可达的蓝鲸入口地址，不要使用入口 Service 的 ClusterIP。解析生效后，用管理员账号登录蓝鲸桌面，点击「消息通知中心」；也可以直接访问开发者中心生产环境显示的应用地址（默认路径为 `apps.<主域名>/bk--notice/`）。

使用 HTTPS 或调整过访问域名时，核对上述变量中的协议、域名及应用地址，尤其是 `BKAPP_APIGW_API_HOST`、`BKAPP_CSRF_TRUSTED_ORIGINS` 和 `BK_IAM_V4_CALL_BACK_URL`。手动部署时在开发者中心改值后重新发布 `default` 模块；脚本部署时按上文配置覆盖值后执行 `deploy bk_notice --force`。重新发布后，验证能否登录并打开通知中心页面。

<a id="enable-notice" name="enable-notice"></a>

## 开启消息通知

消息通知中心部署完成后，各产品默认未开启消息通知。目前各产品均已支持消息通知，请按实际部署情况分别开启后台和 SaaS 的消息通知；开启前需已部署并配置[消息通知渠道](install-notice-channel.md)。

### 后台开启

后台产品统一使用全局开关 `bkNotice.enabled`。在中控机启用该开关，再按[部署步骤详解 —— 后台](manual-install-bkce.md#deploy-base)的分层顺序逐层同步基础后台 release，上一层完成后再执行下一层：

```bash
cd "$INSTALL_DIR/blueking"
yq -i '.bkNotice.enabled = true' environments/default/custom.yaml
helmfile -f base-blueking.yaml.gotmpl -l seq=first sync
helmfile -f base-blueking.yaml.gotmpl -l seq=second sync
helmfile -f base-blueking.yaml.gotmpl -l seq=third sync
helmfile -f base-blueking.yaml.gotmpl -l seq=fourth sync
```

如已部署节点管理，再同步第五层：

```bash
helmfile -f base-blueking.yaml.gotmpl -l seq=fifth sync
```

如已部署日志平台或服务配置中心，还需重新同步对应 release：

```bash
helmfile -f 04-bklog-search.yaml.gotmpl sync
helmfile -f 06-bkbscp.yaml.gotmpl sync
```

监控平台需在消息通知中心注册平台：

```bash
kubectl -n blueking exec \
  "$(kubectl -n blueking get pods -l processType=web,app.kubernetes.io/instance=bk-monitor -o name | head -n 1)" \
  -c bk-monitor-web -- /app/venv/bin/python manage.py register_application
```

提示 “成功注册平台” 即开启成功。

### SaaS 开启

以下命令在中控机执行。修改 values 后重新发布对应 SaaS，使环境变量生效。

#### 标准运维（`bk_sops`）

```bash
cd "$INSTALL_DIR/blueking"
yq -i '.saas.bk_sops.shared.ENABLE_NOTICE_CENTER = {"env": "global", "value": "true", "description": "是否启用消息通知"}' environments/default/custom.yaml
bash ./scripts/setup_bkce7_saas.sh deploy bk_sops --force
```

#### 配置平台 SaaS（`bk_cmdb_saas`）

```bash
cd "$INSTALL_DIR/blueking"
yq -i '.saas.bk_cmdb_saas.web.BK_CMDB_ENABLE_BK_NOTICE.value = "true"' environments/default/custom.yaml
bash ./scripts/setup_bkce7_saas.sh deploy bk_cmdb_saas --force
```

#### IT 服务管理中心（`cw_aitsm`）

> **注意**
>
> 开启之后不能关闭。

```bash
kubectl -n bkapp-cw0us0aitsm-prod exec deploy/cw0us0aitsm--web -c web -- /app/.heroku/python/bin/python manage.py register_notice
```

执行注册命令，提示 “成功注册平台” 即开启成功。

开启后，在各产品的通知设置中选择通知渠道并发送测试消息验证。

## 下一步

- 回到[部署总览](index.md#optional-base-components)，按需部署其他基础可选组件。
- 部署[消息通知渠道](install-notice-channel.md)并配置通知渠道，再为各产品开启消息通知。
