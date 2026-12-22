# 部署服务配置中心

服务配置中心（BSCP）是**基础可选组件**，集中管理和发布业务配置，支持文件型和键值型（KV）配置，不随基础套餐安装。

> **部署前提示**
>
> - 没有集中管理和发布业务配置的需求时，可以跳过本页。
> - 安装前，请先完成[基础套餐部署](install-bkce.md)，并按[节点管理部署指南](config-nodeman.md)确认集群内所有节点的 GSE Agent 均已安装并在线（包括控制平面和工作节点）。
> - **与 7.2 不同，7.3 默认不启用 BSCP 的 `PodMonitor`，无需预装 `podmonitors.monitoring.coreos.com` CRD，也无需先部署容器监控。** 如果要为 BSCP 启用 `PodMonitor` 采集，请先按[容器监控数据上报](install-co-suite.md#container-metrics)准备相关组件和 CRD。

BSCP 加密密钥由[凭据脚本](custom-values.md#prepare-credentials)生成，保存在 `credentials-values.yaml` 中的 `bscp.credential.masterKey`。请备份并保持其稳定；更换密钥后，原有密文可能无法解密。

## 配置集群内 DNS

先在 CoreDNS 中将 BSCP 的前端和 API 域名指向入口 Service 的 ClusterIP，供集群内服务访问。在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
BK_DOMAIN=$(yq -r '.domain.bkDomain' environments/default/custom.yaml)
INGRESS_SVC_IP=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')
./scripts/control_coredns.sh update "$INGRESS_SVC_IP" "bscp.$BK_DOMAIN" "bscp-api.$BK_DOMAIN"
./scripts/control_coredns.sh list
```

## 部署 BSCP

在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f 06-bkbscp.yaml.gotmpl sync
```

## 授予系统管理员

部署成功且权限中心已注册服务配置中心（`bk-bscp`）后，在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bk-bscp
```

## 添加桌面图标

部署完成后，将「服务配置中心」设为默认桌面应用。用户首次打开蓝鲸桌面时，会自动获得该图标：

```bash
cd "$INSTALL_DIR/blueking"
./scripts/set_desktop_default_app.sh -a 'bk_bscp'
```

如果平台管理员已经打开过蓝鲸桌面，已有桌面不会自动补上图标。在同一目录执行以下命令，为该管理员添加图标。`-u` 使用管理员的 `BK_USERNAME`，不是登录名：

```bash
source "$HOME/.config/blueking/env.sh"
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_bscp'
```

## 访问

按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)，将 `bscp.<主域名>` 指向浏览器可达的蓝鲸入口地址，不要使用集群内的 ClusterIP。解析生效后，可直接在浏览器打开该域名，或登录蓝鲸桌面，点击「服务配置中心」。

## 下一步

- 回到[部署总览](index.md#optional-base-components)，按需部署其他基础可选组件。
- 阅读[服务配置中心产品介绍](../../BSCP/1.30/UserGuide/Introduction/product_introduction.md)，了解文件型和键值型配置的使用场景。
