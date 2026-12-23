# 部署消息通知渠道

消息通知渠道后台（`bk-cmsi`）负责发送邮件、短信、语音和企业微信消息，是**基础可选组件**，不随基础套餐安装。需要发送邮件、短信、语音或企业微信消息时，部署并配置实际使用的渠道。

> **与 7.2 的区别**
>
> - 7.2 的消息通知渠道（CMSI）由 API 网关的组件管理提供，渠道配置也在 API 网关中维护。
> - 7.3 将消息通知渠道拆分为独立后台产品 `bk-cmsi`，按[部署消息通知渠道](#deploy-bkcmsi)单独部署。
> - 7.3 的所有产品默认走 `bk-cmsi` 消息通知渠道，对应的 API 网关为 `bk-cmsi`（`bkapi.<主域名>/api/bk-cmsi/prod`）。渠道配置使用 `bk-admin.sh cmsi` 写入 `bk-cmsi`；配置后可以在 API 网关的 `bk-cmsi` 网关页面手动调试发送接口。
> - 从 7.2 升级的环境不会自动迁移 API 网关组件管理中的原有渠道配置，部署 `bk-cmsi` 后需要重新配置渠道并验证。

> **部署前提示**
>
> - 先完成[基础套餐部署](install-bkce.md)。
> - 渠道后台使用的加密密钥和健康检查令牌已由[凭据脚本](custom-values.md#prepare-credentials)生成。
> - `bk-cmsi` 负责发送邮件、短信、语音或企业微信等外部通知，部署并配置渠道后，在具体发送产品（如监控告警、标准运维通知等）中启用对应渠道即可；如需站内公告功能，另行按需部署[消息通知中心（`bk_notice`）](install-notice.md)，两者相互独立。

## 配置集群内 DNS

先在 CoreDNS 中将渠道后台域名指向入口 Service 的 ClusterIP，供集群内服务访问。在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
BK_DOMAIN=$(yq -r '.domain.bkDomain' environments/default/custom.yaml)
INGRESS_SVC_IP=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')
./scripts/control_coredns.sh update "$INGRESS_SVC_IP" "bkcmsi.$BK_DOMAIN"
./scripts/control_coredns.sh list
```

<a id="deploy-bkcmsi"></a>

## 部署消息通知渠道

在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f 06-bkcmsi.yaml.gotmpl sync
```

通知渠道组件不单独注册权限中心 4.0 系统，不需要执行 `iam4 system`；通过下方命令配置渠道。

## 配置通知渠道

可配置的渠道为 `mail`、`sms`、`voice` 和 `weixin`。先查看渠道配置模板，将 `mail` 换成实际使用的渠道即可查看对应模板：

```bash
cd "$INSTALL_DIR/blueking"
./scripts/bk-admin.sh cmsi mail template
```

按模板填写渠道配置后，将符合模板的渠道 JSON 传给 `./scripts/bk-admin.sh cmsi <渠道>` 保存：

```bash
./scripts/bk-admin.sh cmsi mail '<渠道配置 JSON>'
```

需要查看已配置的渠道时执行 `./scripts/bk-admin.sh cmsi`；启停已配置的渠道时，使用 `./scripts/bk-admin.sh cmsi <渠道> enable` 或 `disable`。请在受控终端配置，避免把实际 SMTP 密码、企业微信 Secret 或服务商密钥写入文档、终端历史或部署日志；渠道的 `true` 和 `false` 采用 JSON 小写布尔值。

配置完成后，可在 API 网关的 `bk-cmsi` 网关管理页通过「在线调试」手动调用发送接口，选择 `prod` 环境和对应资源，填写接收人及内容后发送请求，按响应确认渠道配置可用。

## 下一步

- 回到[部署总览](index.md#optional-base-components)，按需部署其他基础可选组件。
- 如需站内公告与个人消息功能，另行按需部署[消息通知中心（`bk_notice`）](install-notice.md)并[开启各产品站内通知](install-notice.md#enable-notice)。
