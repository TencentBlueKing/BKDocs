# 部署容器管理平台

容器管理平台（BCS）为容器监控和日志采集提供集群接入能力。先完成[基础套餐](install-bkce.md)，并确认基础集群的持久存储和制品库正常。需要观察容器数据时，先确保采集节点的 Agent 正常。

## 确认 StorageClass

执行 `kubectl get storageclass`。容器管理平台的 `bcs.storageClass` 默认是 `local-storage`，若集群并未提供该类，请在 `environments/default/custom.yaml` 合并配置：

```yaml
bcs:
  storageClass: 你的存储类名称
```

## 配置集群内 DNS

在 CoreDNS 中将 BCS 的域名指向入口 Service 的 ClusterIP，供集群内服务访问；如入口不是默认的 `ingress-nginx-controller`，请按[基础入口](custom-values.md#cluster-dns)使用实际 Service 的 ClusterIP。若基础阶段已注册 `docker.<主域名>` 和 `helm.<主域名>`，再次包含这两项为幂等更新。

```bash
cd "$INSTALL_DIR/blueking"
BK_DOMAIN=$(yq -r '.domain.bkDomain' environments/default/custom.yaml)
INGRESS_SVC_IP=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')
./scripts/control_coredns.sh update "$INGRESS_SVC_IP" "bcs.$BK_DOMAIN" "bcs-api.$BK_DOMAIN" "docker.$BK_DOMAIN" "helm.$BK_DOMAIN"
./scripts/control_coredns.sh list
```

## 部署 BCS

BCS 的安装钩子会生成 `environments/default/bcs/auto-generated-secrets.yaml`，安装输出也可能包含凭据。请在受控中控机执行，不要将完整输出复制到共享日志或工单。

```bash
cd "$INSTALL_DIR/blueking"
helmfile -f 03-bcs.yaml.gotmpl sync
```

命令返回成功后，再继续授权并添加桌面入口。

## 授予容器管理平台系统管理员

确认权限中心 4.0 已注册系统 `bk_bcs_app`，再为平台管理员授予该系统的管理员权限：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" iam4 system bk_bcs_app
```

## 授权网关权限

确认 `bk-bcs` 和 `bcs-api-gateway` 已在 API 网关注册，再为平台管理员授予这两个网关的管理员权限。此授权用于维护网关，不替代权限中心的系统管理员授权。

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先初始化平台管理员}" gw bk-bcs bcs-api-gateway
```

## 添加桌面图标

部署完成后，将「容器管理平台」设为默认桌面应用。用户首次打开蓝鲸桌面时，会自动获得该图标：

```bash
cd "$INSTALL_DIR/blueking"
./scripts/set_desktop_default_app.sh -a 'bk_bcs'
```

如果平台管理员已经打开过蓝鲸桌面，已有桌面不会自动补上图标。在同一目录执行以下命令，为该管理员添加图标：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_bcs'
```

## 访问容器管理平台

按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)，将 `bcs.<主域名>`、`bcs-api.<主域名>` 指向浏览器可达的蓝鲸入口地址，再从蓝鲸桌面打开「容器管理平台」。如果应用图标未出现，先确认当前管理员已登录过桌面，或从桌面的应用列表手动添加。

## 接入集群

- **导入现有集群**：按平台提示提供目标集群的 kubeconfig 或受管集群的访问凭据。导入后检查集群状态、命名空间和工作负载列表，确认使用的是当前部署目标。
- **通过平台自建集群**：需要使用标准运维流程，待安装主机应先完成 [GSE Agent 纳管](config-nodeman.md)。若要使用内置流程，确认对应模板已自动导入且具备执行权限；安装 release 成功不代表流程导入成功。
- **检查图表**：如果集群和工作负载已可见，但总览或节点监控图表暂无数据，须完成[容器监控数据上报](install-co-suite.md#container-metrics)并验证指标采集；它不是判断集群导入是否成功的唯一依据。

## 按需验收标准运维流程

1. 先确认标准运维生产环境已发布，操作账号有查看和执行模板的权限。打开标准运维的公共流程列表，按「BCS」筛选，核对自建集群功能所需模板与发布说明一致。
2. 如果 release 已就绪但模板不存在，在受控终端检查本次 BCS 安装日志中的导入钩子。先区分权限、接口不兼容和返回业务错误，不仅看 HTTP 状态；日志可能带凭据，不要原样分享。
3. 如果发布包提供可导入的标准运维流程文件，在标准运维的流程管理界面导入匹配版本的文件。导入前确认同名流程是否已被定制，不覆盖现有流程；导入后核对业务、作业和执行权限，用非生产主机验收流程。没有配套文件且自动导入失败时，可先使用「导入现有集群」，不要重复安装整个 BCS。

<!-- TODO(发布前): 验证标准运维自动导入钩子在 7.3 的有效入口，以及补发流程包的位置。 -->

下一步：[部署监控日志套餐](install-co-suite.md)。
