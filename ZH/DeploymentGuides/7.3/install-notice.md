# 部署消息通知中心

消息通知中心（`bk_notice`）是**基础可选组件**，用于展示和配置站内公告及个人消息，不随基础套餐安装。不需要站内通知功能可跳过本页。需要发送邮件、短信、语音或企业微信消息时，另见[部署消息通知渠道](install-notice-channel.md)。

确认[基础后台](install-bkce.md)和开发者中心可用，并已完成 [SaaS 镜像拉取检查](saas-node-pull-images.md)和 [PaaS 运行时上传](paas-upload-runtimes.md)。

## 下载安装包

使用与本次蓝鲸 7.3 部署配套的 S-Mart 安装包，不要混用 7.2 的安装包。消息通知中心不在 `saas` 下载分组内，在中控机单独下载：

<!-- TODO(发布前): 将通知中心安装包的下载命令切换为正式的 bkdl-7.3-stable.sh。 -->

```bash
bkdl-7-devel.sh -r latest bk_notice
test -s "$INSTALL_DIR/saas/bk_notice.tgz"
```

如在开发者中心页面发布，可通过浏览器下载安装包。直链待提供期间，也可以将中控机已下载的原始包复制到浏览器所在电脑后上传，无需解压或重新打包。

| 应用 | 应用 ID | 浏览器下载链接 |
| --- | --- | --- |
| 消息通知中心 | `bk_notice` | TODO 待提供 |

## 部署并检查 SaaS

脚本部署和开发者中心页面部署任选其一。消息通知中心发布 `default` 模块，不需要像流程引擎一样预先生成回调密钥或模块间令牌。

### 使用脚本部署

在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
bash "$INSTALL_DIR/blueking/scripts/setup_bkce7_saas.sh" deploy bk_notice
```

脚本会导入安装包，根据部署 values 和 `environments/default/bk_notice-env-values.yaml.gotmpl` 生成页面部署所需的默认变量，按「全部环境」（`global`）保存，再发布 `default`。标准域名和访问协议下，无需先在开发者中心逐项填写。默认发布到生产环境（`prod`）；如需发布到预发布环境，可加 `--env stag`。

如实际入口或协议与默认值不同，按[覆盖 SaaS 的默认变量](manual-install-saas.md#customize-saas-env)配置 `environments/default/bk_notice-custom-values.yaml.gotmpl`。若应用已部署，只需重发 `default`。先预览：

```bash
bash ./scripts/setup_bkce7_saas.sh deploy bk_notice --module default --env prod --dry-run
```

核对目标版本和变量差异，确认没有意外覆盖后，去掉 `--dry-run` 发布。若是在开发者中心手动修改变量，则在页面重发 `default` 的当前版本；使用脚本时，确认本地包目标版本一致后，指定 `default` 并加 `--skip-default-env`，保留已保存的配置。不要用此参数跳过首次配置或导入 values 改动。

### 在开发者中心页面部署

1. 按[上传安装包](manual-install-saas.md#upload-bkce-saas)操作，确认应用 ID 为 `bk_notice`。只上传不会导入下表中的部署脚本默认值，也不会发布应用。
2. 在「模块配置 → 环境变量」选择 `default`，在首次发布前核对并补齐下表配置，生效环境选「全部环境」（`global`，与脚本一致）。示例使用 HTTPS 和主域名 `bkce7.bktencent.com`，请替换为实际协议、域名和应用路径。尚未发布时可用规划的入口配置，不需要先打开通知中心页面。

   | 环境变量 | 示例值 | 用途与取值说明 |
   | --- | --- | --- |
   | `BKAPP_APIGW_API_HOST` | `https://apps.bkce7.bktencent.com/bk--notice/` | API 网关访问通知中心的应用根地址；如有自定义入口，填网关实际可达的地址。 |
   | `BKAPP_CSRF_TRUSTED_ORIGINS` | `https://*.bkce7.bktencent.com` | 按实际访问协议和域名填写；多个来源用英文逗号分隔。表中是最简示例；仅在确有对应访问需求时添加 HTTP 或开发来源。 |
   | `BK_IAM_V4_APIGATEWAY_URL` | `https://bkapi.bkce7.bktencent.com/api/bkiam/prod/` | **必填。** 使用当前环境的权限中心 4.0 生产网关地址；发布钩子同步权限模型时也会用到。 |
   | `BK_IAM_V4_CALL_BACK_URL` | `https://apps.bkce7.bktencent.com/bk--notice/` | 标准部署可按示例显式填写，脚本默认填入。未配置时应用尝试使用平台提供的应用地址；若自动取到的地址不可达，显式填写权限中心能访问的应用根地址。应用会追加 `/iam/resource/api/v1/`，不要在变量里重复填写该路径。 |

   `BKPAAS_ADMIN_USERNAME` 由开发者中心注入，无需手填或照抄固定账号。出站 HTTPS 默认校验证书；使用内网 CA 时，请在应用运行环境中信任相应 CA，或将 `BK_OUTBOUND_SSL_VERIFY` 设为容器内可读的 CA 证书文件路径。不需要为全新部署关闭 TLS 校验、放开跨平台查询或开启免用户认证发布。
3. 按[开发者中心发布步骤](manual-install-saas.md#publish-saas-in-paas)，在「部署管理」选择生产环境、`default` 模块和本次上传的版本，再发布。发布钩子会初始化数据库和缓存表、同步权限模型和 API 网关、登记内置平台，无需先进入 Pod 手动执行。两种部署方式都应在开发者中心确认发布成功后，再继续下文的授权和访问验证。

如果发布失败，先在部署日志里定位失败步骤。权限模型同步失败时，优先核对权限中心 4.0 网关地址和证书信任；其他问题参见 [SaaS 部署问题案例](troubles/deploy-saas.md)。

## 授权并添加桌面入口

发布成功且权限中心已注册 `bk_notice` 后，在中控机执行以下命令。脚本发布到生产环境时已自动授予系统管理员，可跳过 `iam4 system` 这一行；页面发布需手工执行。这里的系统 ID 是 `bk_notice`，不是网关名 `bk-notice`。

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bk_notice
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" bkapp bk_notice
./scripts/bk-admin.sh grant "$BK_ADMIN_VIRTUAL_USER_BK_USERNAME" bkapp bk_notice
./scripts/set_desktop_default_app.sh -a 'bk_notice'
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_notice'
```

`grant` 同时为真实管理员和虚拟用户授予 `bk_notice` 应用使用权限，避免服务间调用返回 403。`set_desktop_default_app.sh` 为以后首次使用桌面的用户设置默认图标；已使用过桌面的用户不会自动补上图标，需执行 `add_user_desktop_app.sh` 单独添加。管理员账号应至少登录过一次桌面。

## 访问

按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)，确认蓝鲸桌面域名和 `apps.<主域名>` 均已解析到浏览器可达的蓝鲸入口地址，不要使用入口 Service 的 ClusterIP。解析生效后，用管理员账号登录蓝鲸桌面，点击「消息通知中心」；也可以直接访问开发者中心生产环境显示的应用地址（默认路径为 `apps.<主域名>/bk--notice/`）。

使用 HTTPS 或调整过访问域名时，核对上述变量中的协议、域名及应用地址，尤其是 `BKAPP_APIGW_API_HOST`、`BKAPP_CSRF_TRUSTED_ORIGINS` 和 `BK_IAM_V4_CALL_BACK_URL`。如需修改，按上文对应的配置方式只重发 `default` 模块，再验证能否登录并打开通知中心页面。

首次部署还应确认 `bk-notice` 网关已发布到生产环境，并验证权限预检、申请跳转和权限中心回调正常。若已有接入的子平台，可发布一条限定范围的测试公告，验证子平台能展示，再撤销该公告。页面可打开不代表公告下发链路已经验证。

<a id="enable-notice" name="enable-notice"></a>

## 开启消息通知

消息通知中心部署完成后，按下文为已部署且支持接入的产品开启**站内消息通知（平台公告与个人消息）**。当前 IT 服务管理中心（`cw_aitsm`）不支持接入消息通知中心，无需执行开启操作。

> **与消息通知渠道（`bk-cmsi`）的区别**：本节的 `bkNotice.enabled` 与各产品注册命令仅用于接入**站内消息通知中心（`bk_notice`）**，不以部署 `bk-cmsi` 为前置。如需发送邮件、短信、语音或企业微信等外部通知，请另行按需部署并配置[消息通知渠道](install-notice-channel.md)，两者相互独立。

### 后台开启

后台产品统一使用全局开关 `bkNotice.enabled`。在中控机启用该开关，再按[部署步骤详解 —— 后台](manual-install-bkce.md#deploy-base)的分层顺序逐层同步基础后台 release，上一层完成后再执行下一层：

```bash
(
  set -e
  cd "$INSTALL_DIR/blueking"
  yq -i '.bkNotice.enabled = true' environments/default/custom.yaml
  helmfile -f base-blueking.yaml.gotmpl -l seq=first sync
  helmfile -f base-blueking.yaml.gotmpl -l seq=second sync
  helmfile -f base-blueking.yaml.gotmpl -l seq=third sync
  helmfile -f base-blueking.yaml.gotmpl -l seq=fourth sync
)
```

如已部署节点管理（`bk-nodeman` / `bk-nodemgr`），再同步第五层：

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

以下命令在中控机执行，以生产环境为例。修改 values 后先预览，核对本地包目标版本和变量差异。除了本次要开启的通知开关，其他待导入项应显示「相同」。按 values 路线发布时，不加 `--skip-default-env`，否则开关不会导入。

如果有无法确认的差异，不要批量导入。可按[单独写入变量并保留已有配置](manual-install-saas.md#add-saas-env-keep-existing)操作：标准运维在四个模块分别设置，配置平台只设置 `web`；再在页面重发对应模块，或用脚本加 `--skip-default-env` 重发。

#### 标准运维（`bk_sops`）

`ENABLE_NOTICE_CENTER` 定义在 `shared` 下，四个模块均继承。先预览整应用重发，逐一检查 `default`、`callback`、`pipeline` 和 `api` 的差异：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
yq -i '.saas.bk_sops.shared.ENABLE_NOTICE_CENTER = {"env": "global", "value": "true", "description": "是否启用消息通知"}' environments/default/custom.yaml
bash ./scripts/setup_bkce7_saas.sh deploy bk_sops --env prod --force --dry-run
```

确认后，去掉 `--dry-run`，保留 `--force` 发布所有目标模块。

#### 配置平台 SaaS（`bk_cmdb_saas`）

只需重发 `web` 模块：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
yq -i '.saas.bk_cmdb_saas.web.BK_CMDB_ENABLE_BK_NOTICE.value = "true"' environments/default/custom.yaml
bash ./scripts/setup_bkce7_saas.sh deploy bk_cmdb_saas --module web --env prod --dry-run
```

确认后，去掉 `--dry-run`，保留 `--module web` 发布。

开启后，可在消息通知中心发布一条限定范围的测试公告，验证各已接入产品能正常展示。

## 下一步

- 回到[部署总览](index.md#optional-base-components)，按需部署其他基础可选组件。
- 如需发送邮件、短信、语音或企业微信通知，另行按需部署[消息通知渠道（`bk-cmsi`）](install-notice-channel.md)并配置实际渠道。
