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

如果系统租户的平台管理员已经打开过蓝鲸桌面，在同一目录执行以下命令补上图标。基础套餐部署时已将管理员的 `BK_USERNAME` 保存到 `~/.bashrc`；若新终端中变量为空，请先加载该文件。`-u` 使用管理员的 `BK_USERNAME`，不是登录名：

```bash
./scripts/add_user_desktop_app.sh -u "$BK_SYSTEM_SUPERUSER_BK_USERNAME" -a 'bk_bscp'
```

# 访问

需要配置域名 `$BK_DOMAIN` ，操作步骤已经并入 《部署步骤详解 —— 后台》 文档 的 “[配置用户侧的 DNS](manual-install-bkce.md#hosts-in-user-pc)” 章节。

配置成功后，可以通过域名 `$BK_DOMAIN/bscp` 访问首页，也可在桌面打开 “服务配置中心” 应用。


# 下一步
* 回到《[部署基础套餐](install-bkce.md#next)》文档看看其他操作
* 开始 [了解服务配置中心](../../BSCP/1.30/UserGuide/Introduction/product_introduction.md)
