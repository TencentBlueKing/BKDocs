# 部署分析处置平台（BKFara）

BKFara 用于告警接入、故障分析和处置，是 [AIOps 套餐](index.md#aiops-suite)的组成产品。先完成 AIDev 等依赖产品的部署，再安装 BKFara；基础后台安装命令不会安装 BKFara。

## 部署前准备

- 确认开发者中心、API 网关、配置平台和[监控平台](install-co-suite.md#deploy-monitor)可用，已部署 [AIDev](install-bkaidev.md)及[流程引擎服务](install-flowengine.md)，并验证两者可访问。使用工单跳转时，还需部署 IT 服务管理中心。
- 使用与 7.3 配套的 Helm、Helmfile、BKFara Chart 和镜像。BKFara 不支持使用旧版 Helm `3.12.x` 渲染，请使用 `3.17.3` 及以上的配套版本（7.3 示例工具包默认提供 `3.22.1`，见[准备中控机](prepare-bkctrl.md#install-tools)）。同步镜像时保留发布物定义的镜像路径和摘要。
- 确认已准备 `bk_fara` 的[应用密钥](custom-values.md#prepare-credentials)。

## 准备流程引擎空间

按[为 BKFara 准备流程引擎空间](install-flowengine.md#prepare-bkfara-space)创建或复用 `bkfara` 空间，并通过 `--write` 将空间 ID 写入部署配置。

确认 `environments/default/bkfara-custom-values.yaml.gotmpl` 中的 `global.bkfara.config.extraEnv.BKFLOW_SDK_DEFAULT_SPACE_ID` 与脚本返回的数字空间 ID 一致。这里填写的是 BKFlow 空间 ID，不是 AIDev 空间标识。

## 配置数据库账号和 Redis

先核对三个服务使用的 MySQL 数据库和 Redis 逻辑库：

| 服务 | MySQL 数据库 | Redis 逻辑库 |
| --- | --- | --- |
| `incident-manager` | `bkfara_im` | `11` |
| `agent-service` | `bkfara_agent` | `12` |
| `aiops-service` | `bkfara_aiops` | `13` |

[准备凭据](custom-values.md#prepare-credentials)时会生成或复用 `bkfara.mysql` 模块账号和密码。`06-bkfara.yaml.gotmpl` 会在同步前调用[数据库授权脚本](storage-services.md#module-db-users)为 `bkfara` 模块准备这三个数据库。使用外部 MySQL 时，先核对中控机和 Pod 的连接及建库授权条件。确认目标 Redis 支持上述逻辑库编号，且未被其他应用占用。

可先预览授权范围：

```bash
cd "$INSTALL_DIR/blueking"
bash scripts/sync_db_users.sh --mysql --module bkfara --dry-run
```

默认配置中，三个服务的迁移和运行均使用 `bkfara.mysql` 凭据。需要分离迁移和运行账号时，按配套 Chart 的约定为各自数据库授权，在 `environments/default/bkfara-custom-values.yaml.gotmpl` 的各服务项下合并 `credentials.runtime.mysql_user` 和 `credentials.runtime.mysql_password`，并核对迁移账号的权限。保留文件中已有的空间 ID、Redis 配置和其他字段；含凭据的文件只在中控机受控保存，不提交到仓库。

## 配置集群内 DNS

先确认集群内能按部署协议访问 `bkaidev.<主域名>`、`apps.<主域名>` 和 `bkapi.<主域名>`，再将 `bkfara.<主域名>` 指向入口 Service 的 ClusterIP。使用其他入口时，按[集群内 DNS](custom-values.md#cluster-dns)改用实际入口 Service 的 ClusterIP。

```bash
cd "$INSTALL_DIR/blueking"
BK_DOMAIN=$(yq -r '.domain.bkDomain' environments/default/custom.yaml)
INGRESS_SVC_IP=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')
./scripts/control_coredns.sh update "$INGRESS_SVC_IP" "bkfara.$BK_DOMAIN"
./scripts/control_coredns.sh list
```

## 部署 BKFara

在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f 06-bkfara.yaml.gotmpl sync
```

## 检查工作负载和初始化任务

以下命令使用默认命名空间 `blueking`；如部署时修改过命名空间，请替换为实际值。

```bash
helm -n blueking status bk-fara
kubectl -n blueking get deploy,pods,jobs,ingress -l app.kubernetes.io/instance=bk-fara
```

若资源未带上述标签，请根据实际资源名检查。确认工作负载就绪、迁移和初始化 Job 均成功，再进行以下授权。

## 授予 BKFara 系统管理员

确认权限中心 4.0 已注册系统 `bk-fara`，再为平台管理员授予该系统的管理员权限。该权限不等于 BKFara 应用内的空间管理员权限。

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bk-fara
```

## 授权网关权限

确认 `bk-fara` 网关已发布，再为平台管理员授予该网关的管理员权限。网关与权限中心系统同名，但两种授权不能互相替代。

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" gw bk-fara
```

## 添加桌面图标

将「分析处置平台」设为默认桌面应用，用户首次打开蓝鲸桌面时会自动获得该图标：

```bash
cd "$INSTALL_DIR/blueking"
./scripts/set_desktop_default_app.sh -a 'bk_fara'
```

如果平台管理员已使用过蓝鲸桌面，已有桌面不会自动补图标，可为该管理员单独添加：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_fara'
```

## 访问 BKFara

按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)，将 `bkfara.<主域名>` 指向浏览器可达的蓝鲸入口地址，而不是集群内的 ClusterIP。可从蓝鲸桌面打开「分析处置平台」，也可在浏览器直接访问该域名，确认统一登录正常。

## 验证分析处置链路

1. 在 BKFara 中确认能查询监控数据，并核对对接的流程引擎空间。
2. 用一条测试事件验证已配置的分析链路。仅看到页面或 Pod 就绪，不能证明分析链路可用。
