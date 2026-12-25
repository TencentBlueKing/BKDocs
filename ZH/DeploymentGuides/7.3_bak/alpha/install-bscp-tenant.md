# 介绍

蓝鲸服务配置中心为业务提供全面的服务配置管理功能，支持文件型和键值（KV）型配置。通过集中化的配置管理，减少手动配置的工作量，提升配置管理的效率。

>**提示**
>
>* 在部署前，请根据实际业务需求评估其适用性。如果业务不需要复杂的配置管理功能，可以选择不部署此系统。
>* 部署该服务需提前确保蓝鲸集群内每个节点都已安装 Agent，以及提供 [容器监控数据上报](./install-co-suite-tenant.md#推荐：容器监控数据上报)

# 部署

## 检查 crd

检查命令如下：
```bash
kubectl get crd podmonitors.monitoring.coreos.com -o name
```
>参考输出为：`customresourcedefinition.apiextensions.k8s.io/podmonitors.monitoring.coreos.com`

如果显示 `"podmonitors.monitoring.coreos.com" not found` ，请先完成 [容器监控数据上报](install-co-suite.md#推荐：容器监控数据上报) 文档。

## 配置 coredns
需要在 coredns 注册新的域名，方便其他服务调用。

在中控机执行：
``` bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
IP1=$(kubectl get svc -A -l app.kubernetes.io/instance=ingress-nginx -o jsonpath='{.items[0].spec.clusterIP}')
./scripts/control_coredns.sh update "$IP1" bscp.$BK_DOMAIN bscp-api.$BK_DOMAIN
./scripts/control_coredns.sh list  # 检查添加的记录。
```

## 配置自定义凭证

BSCP 会把敏感配置（凭证等）在服务端加密后存库，加密密钥由 `bscp.credential.masterKey` 指定。该配置的默认值在 `environments/default/values.yaml` 中，是一个公开的示例字符串，**部署前必须替换成随机值**。

生成 master key 并写入 `custom.yaml`：

```bash
# 生成 32 位随机字符串（仅包含字母和数字）
export BSCP_MASTER_KEY=$(openssl rand -base64 48 | tr -dc 'a-zA-Z0-9' | head -c 32)

cd $INSTALL_DIR/blueking/  # 进入工作目录
yq -i '.bscp.credential.masterKey = strenv(BSCP_MASTER_KEY)' environments/default/custom.yaml

# 检查输出，应输出刚生成的 32 位字符串
yq '.bscp.credential.masterKey' environments/default/custom.yaml
```

>**注意**
>
>* `masterKey` 用于加密落库的敏感数据，**部署后不要再修改**：修改后已加密的存量数据将无法解密。
>* 请妥善保存该值，后续扩容、迁移或重建环境时需沿用同一个 `masterKey`。
>* `custom.yaml` 中的 `bscp.credential.masterKey` 会覆盖 `values.yaml` 里的默认值，无需改动 `values.yaml`。

## 部署 bscp
在中控机执行：
``` bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
helmfile -f 06-bkbscp.yaml.gotmpl sync
```

## 添加桌面图标

部署完成后，将「服务配置中心」设为默认桌面应用。用户首次打开蓝鲸桌面时，会自动获得该图标：

```bash
cd "$INSTALL_DIR/blueking"
./scripts/set_desktop_default_app.sh -a 'bk_bscp'
```

如果系统租户的平台管理员已经打开过蓝鲸桌面，在同一目录执行以下命令补上图标。`-u` 使用管理员的 `BK_USERNAME`，不是登录名：

```bash
source "$HOME/.config/blueking/env.sh"
./scripts/add_user_desktop_app.sh -u "$BK_SYSTEM_SUPERUSER_BK_USERNAME" -a 'bk_bscp'
```

# 访问

需要配置域名 `bscp.$BK_DOMAIN` 和 `bscp-api.$BK_DOMAIN`，操作步骤已经并入 《部署步骤详解 —— 后台》 文档 的 “[配置用户侧的 DNS](manual-install-bkce.md#hosts-in-user-pc)” 章节。

配置成功后，即可在桌面打开 “服务配置中心” 应用了。


# 下一步
* 回到《[部署基础套餐](install-bkce.md#next)》文档看看其他操作
* 开始 [了解服务配置中心](../../BSCP/1.30/UserGuide/Introduction/product_introduction.md)
