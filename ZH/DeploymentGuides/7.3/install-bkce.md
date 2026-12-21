# 快速部署蓝鲸基础套餐

> **快速部署仅供体验蓝鲸。** 如需长期使用，请参考[分步部署文档](manual-install-bkce.md)，根据实际环境和业务需求调整资源规格、存储及其他部署配置。

本页适用于**全新部署及在同一环境中续跑快装**。先下载社区版基础后台部署包，再运行包内的 `setup_bkce7.sh -i base` 安装基础后台并初始化平台管理员。本页不安装 SaaS、节点管理或 Agent。

<!-- TODO(发布前): 将后台部署包下载命令切换为正式的 bkdl-7.3-stable.sh，并用正式制品验证快速部署。 -->
<!-- TODO(快装稳定后): 参考 7.2 快装章节补充 7.3 实测部署耗时范围。记录从执行 -i base 到管理员初始化完成的时间，区分首次拉镜像与已有缓存，并注明 CPU、磁盘 IO、网络和测试配置；不直接沿用 7.2 的数字。 -->
<!-- TODO(发布前): 将基础套餐的镜像源从 hub.bktencent.com/dev 切回 hub.bktencent.com，将 Helm 仓库从 chartrepo/dev 切回 chartrepo/blueking；同步检查快速与分步示例、网络要求和实际渲染结果，再用正式源复验。 -->

> 快速部署要求后台部署包包含支持本页参数的新版 `setup_bkce7.sh`；如果下载的是旧包，请使用[分步部署](custom-values.md)。

## 部署前准备

1. 按[资源及环境要求](prepare.md)和[准备中控机](prepare-bkctrl.md)准备下载器、工具和 Kubernetes 集群，确认当前 kubeconfig 指向正确集群。快速安装使用 `blueking` 命名空间。
2. 在中控机[下载基础后台部署包](custom-values.md#download-backend)。首次部署时执行下方命令，将部署包完整解压到 `$INSTALL_DIR/`，保留 `$INSTALL_DIR/blueking/` 下的脚本和配套模板；后续下载的 SaaS 安装包另存于 `$INSTALL_DIR/saas/`。在同一环境中续跑时复用已就位的部署包，不重复解压。

   ```bash
   bkdl-7-devel.sh -r latest bkhelmfile-st-subdomain
   ```

3. 检查集群存储：已有一个可用的默认 StorageClass 时，快装复用该默认类，不另建默认类。没有默认类、且计划使用蓝鲸内置本地卷时，先按[存储指南](storage-services.md#prepare-storageclass)准备工作负载节点的本地挂载点（默认位于 `/mnt/blueking`），无需手动初始化凭据或安装 provisioner。快装会部署 localpv 并创建默认类 `local-storage`，但不会配置节点磁盘或挂载点。有多个默认类时，请先明确保留哪个；如果要自定义 StorageClass 名称或 localpv Chart 模板，请按存储指南分步配置。
4. 将下方配置保存为 `~/blueking-base.yaml`，把两个域名替换为实际使用的同一个小写域名。`bkce7.bktencent.com` 仅用于展示格式，快速安装会拒绝 `example.com` 及其子域名。使用 HTTPS 时，先按[准备 HTTPS 入口](custom-values.md#configure-https)配置证书 Secret 和控制器，并将 `bkDomainScheme` 改为 `https`。快速安装使用 `ingress-nginx/ingress-nginx-controller` 和集群 CoreDNS；已有其他入口或托管 DNS 时，请走分步部署。

```yaml
imageRegistry: hub.bktencent.com/dev
domain:
  bkDomain: bkce7.bktencent.com
  bkMainSiteDomain: bkce7.bktencent.com
bkDomainScheme: http
```

若制品库使用只能挂载到单个节点的云盘，先按[制品库共享单节点读写卷](storage-services.md#bkrepo-rwo)配置组件调度。

如需启用密钥管理服务（KMS），请在首次快装前按[启用 KMS](kms.md#enable-kms)核对配套 Chart，并将 `kms.enabled: true` 合并到上面的配置文件。默认不启用。

在中控机可先执行以下只读命令，确认目标集群、节点、默认存储类和命名空间内的 release：

```bash
kubectl config current-context
kubectl get nodes -o wide
kubectl get storageclass
helm list -n blueking --all
```

PaaS 服务账号、基础存储服务和基础后台 release 由快速安装命令处理，不需事先手动部署。制品库镜像代理、外部存储及自有入口需要按相应页面准备，快速命令不会替你开通这些外部资源。

## 安装基础后台

在 Linux 中控机上，进入已解压的 `$INSTALL_DIR/blueking`，运行包内的 `scripts/setup_bkce7.sh`。当前内部测试使用上面的 `dev` 镜像源，并在每条快装命令中显式指定 `dev` Helm 仓库。只手动添加 Helm 仓库不够：快装脚本会按 `REPOSITORY` 重新配置 `blueking` 仓库。正式安装前，可用 `--dry-run` 查看执行顺序：

```bash
cd "$INSTALL_DIR/blueking" &&
  REPOSITORY=https://hub.bktencent.com/chartrepo/dev \
  bash ./scripts/setup_bkce7.sh -i base --base-config ~/blueking-base.yaml --example-cert --dry-run
```

预览显示 9 个阶段。若部署包、配置和凭据文件已就绪，脚本会只读核对当前 kubeconfig 指向的集群、默认 StorageClass，以及目标 release 的 Chart 版本和状态，标明哪些会复用、重试或安装。物料还未就绪时，只展示计划，不判断实例状态。预览不下载制品、不生成或打印凭据、不修改部署配置或集群资源。请通过正式安装命令执行，不要复制整段预览输出运行。

确认后，去掉 `--dry-run` 执行安装。脚本复用已下载的基础后台部署包；在隔离测试环境首次安装时，可用 `--example-cert` 下载示例 GSE 证书：

```bash
cd "$INSTALL_DIR/blueking" &&
  REPOSITORY=https://hub.bktencent.com/chartrepo/dev \
  bash ./scripts/setup_bkce7.sh -i base --base-config ~/blueking-base.yaml --example-cert
```

脚本将配置写入 `$INSTALL_DIR/blueking/environments/default/custom.yaml`，不会覆盖已有配置或证书。若已经在部署目录内配置好，可省略 `--base-config`。[GSE 配套证书](custom-values.md#prepare-gse-cert)无需手动调整。

### 脚本执行流程

脚本会显示目标集群和蓝鲸域名。**整个过程无需输入管理员账号或密码。**

1. **准备部署凭据。** 调用 `prepare_credentials.sh` 生成并校验凭据，包括服务虚拟用户登录名，以及平台管理员的随机登录名和初始密码。
2. **准备平台入口和集群访问。** 配置平台入口和集群内 DNS。为 `blueking/bk-paasengine` 绑定集群管理员权限并准备长期访问令牌。安装前请核对集群授权范围，保护好 `paas3_initial_cluster.yaml`。
3. **检查默认存储类并部署基础存储。** 使用内置 `localpv` 时，确认 `local-storage` 对应的 PV 已处于 `Available`（可用）或 `Bound`（已绑定）状态。若未发现卷，请检查节点挂载点和 `kube-system` 命名空间中的 provisioner。
4. **分四批部署基础后台。** 启用 KMS 时，脚本在第一批前安装 OpenBao、External Secrets Operator 和 BK-KMS，暂缓同步 BK-KMS 网关。第一批完成后，脚本检查网关后置迁移和内置网关同步，核对 `bkiam` 公钥。第二批就绪后，脚本创建服务虚拟用户、启用网关与权限中心 4.0 的对接，重新同步网关。启用 KMS 时还会补同步 BK-KMS 网关，然后继续部署第三、四批。
5. **初始化平台管理员。** 第四批部署完成后，脚本创建平台管理员并授权。

安装完成后，在受控中控机从 `$INSTALL_DIR/blueking/environments/default/credentials-values.yaml` 的 `platformAdmin` 段获取[初始登录信息](#desktop-login)。密码不会打印到安装日志；`~/.config/blueking/env.sh` 保存账号名、内部标识、域名和集群指纹，不保存密码。

若中途失败，先查看报错及相关 release、Pod、Job，处理原因后在同一集群和部署目录中重跑原命令。若用户管理的 Django 版本不支持 `--no-imports`，且快装在查询管理员时中断，请按[分步初始化平台管理员](manual-install-bkce.md#init-admin)核对并接续。基础存储和后台默认复用已部署的同版本 release，重试 `failed` 项，安装缺失项。启用 KMS 时，脚本仍会执行各阶段的 KMS 同步和检查，复用原密钥与初始化材料。已就绪的配置和凭据不会被覆盖；不要通过清空已有 release 或删除凭据来重跑。

如果调整了同版本 Chart 的 values，或者确实要重新同步已部署项，请先用 `--dry-run --force` 检查范围，再在安装命令上加 `--force`。这里的 `--force` 是快装脚本参数，不是 Helm 的强制替换，不会卸载 release 或重置凭据，也不会重同步已作为默认类使用的正常 localpv。若遇到版本不一致、`pending-*`、非快装目标 release、已有实例但缺少原凭据、或管理员配置无法与当前环境匹配，请先排查，必要时按[后台分步流程](manual-install-bkce.md)接续。

<a id="update-dns"></a>

## 更新 DNS

快速部署已配置集群内 CoreDNS，正常情况下不需要重复更新。若入口 Service 重建后 ClusterIP 发生变化，请按[配置集群内 DNS](custom-values.md#cluster-dns)更新解析。

<a id="hosts-in-bk-ctrl"></a>

### 配置中控机 DNS

在中控机下载 DNS 配套脚本：

<!-- TODO(发布前): 将下载命令切换为 bkdl-7.3-stable.sh，并核对脚本制品。 -->

```bash
bkdl-7-devel.sh -ur latest -i "$INSTALL_DIR" dns_helper_cmd update_hosts_file_cmd
```

在中控机执行以下命令。`dns-helper.sh` 从部署配置读取主域名，`lan` 使用 `ingress-nginx` 所在节点的内网 IP。若中控机通过负载均衡或代理访问蓝鲸，将 `lan` 换成实际可达的入口 IPv4 地址；不要使用入口 Service 的 ClusterIP。

```bash
(
  set -e
  cd "$INSTALL_DIR/blueking"
  bk_domain=$(yq -er '.domain.bkDomain' environments/default/custom.yaml)
  test -n "$bk_domain"
  hosts_records=$(./scripts/dns-helper.sh lan)
  test -n "$hosts_records"
  backup=$(mktemp /etc/hosts.bak.XXXXXX)
  cp -p /etc/hosts "$backup"
  printf 'hosts 备份：%s\n' "$backup"
  ./scripts/update-hosts-file.sh /etc/hosts /etc/hosts <<< "$hosts_records"
)
```

上述命令先备份中控机的 `/etc/hosts`，再通过脚本更新。若文件已有蓝鲸域名，先确认每个域名只出现一次，且各占一行，不与其他域名共用一条记录。直接使用入口节点 IP 时，入口所在节点发生变化后，请重新执行上述命令。若 `apps.<主域名>` 使用独立入口，合并前将生成记录中的 `apps` 地址改为实际入口 IP。

### 配置用户侧的 DNS

中控机的 `/etc/hosts` 不会影响访问蓝鲸的电脑。请按《[配置用户侧的 DNS](manual-install-bkce.md#hosts-in-user-pc)》选择入口地址，并在 DNS 服务器或访问蓝鲸的电脑上配置解析。

<a id="desktop-login"></a>

### 访问蓝鲸桌面

1. **在实际访问蓝鲸的电脑上确认解析。** 使用 hosts 时，按上一节链接中的步骤生成记录，并确认已将主域名和服务域名记录加入这台电脑的 hosts 文件。只修改中控机的 `/etc/hosts` 不会影响其他电脑。使用统一 DNS 时，确认这台电脑使用的 DNS 已配置这些记录。
2. **获取平台管理员初始登录信息。** 在安装蓝鲸的中控机上执行下列命令，查看快装生成的管理员登录名 `loginName` 和初始密码 `password`：

   ```bash
   yq -e '.platformAdmin | {"loginName": .loginName, "password": .password}' \
     "$INSTALL_DIR/blueking/environments/default/credentials-values.yaml"
   ```

   命令会在当前终端显示初始密码，请勿将输出复制到共享日志或截图中。若已修改过密码，请使用修改后的密码。

3. **打开浏览器登录。** 使用部署时配置的协议（HTTP 或 HTTPS）和主域名访问蓝鲸桌面，用上一步获取的平台管理员账号登录。主域名解析正确但页面打不开时，检查入口端口及转发配置；使用 HTTPS 时，同时核对证书。登录后若个别服务打不开，检查对应服务域名是否也指向预期入口。

## 验收并继续部署

登录桌面后，检查网关、权限中心和开发者中心。启用 KMS 的环境还要[检查 KMS 和业务凭据同步](kms.md#verify-kms)。然后依次：

1. [配置节点解析并检查 SaaS 镜像仓库](saas-node-pull-images.md)，[上传 PaaS 运行时](paas-upload-runtimes.md)后，再[部署基础套餐 SaaS](manual-install-saas.md)。
2. [配置节点管理并安装 Agent](config-nodeman.md)。
3. 按需部署[基础可选组件](index.md#optional-base-components)、[扩展产品](index.md#optional-products)和 [AIOps 套餐](index.md#aiops-suite)。
