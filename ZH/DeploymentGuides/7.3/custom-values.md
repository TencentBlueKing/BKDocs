# 自定义配置

<a id="download-backend"></a>

## 下载基础后台部署包

<!-- TODO(发布前): 将后台部署包下载命令切换为正式的 bkdl-7.3-stable.sh，并核对社区部署包的制品别名。 -->

完成[中控机工具安装](prepare-bkctrl.md#install-tools)后，沿用前面配置的 `INSTALL_DIR`，在中控机下载社区版后台部署包。脚本会解压到安装目录；不要把其他部署包叠加解压到同一目录。SaaS 和 Agent 安装包不在这一步下载。

```bash
bkdl-7-devel.sh -r latest bkhelmfile-st-subdomain
```

确认后台清单和凭据脚本已就位：

```bash
test -f "$INSTALL_DIR/blueking/base-blueking.yaml.gotmpl" &&
  test -f "$INSTALL_DIR/blueking/scripts/prepare_credentials.sh"
```

安装监控日志套餐时，还需要同层的 `bkbase-helmfile/`，详见[运维基础计算平台部署](install-co-suite.md#deploy-bkbase)。

<a id="prepare-gse-cert"></a>

## 准备 GSE 证书

<!-- TODO(发布前): 将 GSE 配套证书下载命令切换为正式的 bkdl-7.3-stable.sh，并核对正式发布清单。 -->

在中控机准备与部署包配套的 GSE 证书和私钥。隔离测试环境可使用开发清单提供的示例材料。正式环境请先核对制品别名和证书来源，使用为该环境签发的材料，避免多套环境共用示例私钥。

```bash
bkdl-7-devel.sh -r latest cert
```

下载后，在 `$INSTALL_DIR/blueking/environments/default/cert/` 检查文件是否齐全。这里的 GSE 证书与站点 HTTPS 证书不同，也不由 `prepare_credentials.sh` 生成：

```bash
(
  set -e
  cert_dir="$INSTALL_DIR/blueking/environments/default/cert"
  for file in gseca.crt gse_server.crt gse_server.key \
    gse_api_client.crt gse_api_client.key gse_agent.crt gse_agent.key; do
    test -s "$cert_dir/$file" || { printf '缺少 GSE 证书材料：%s\n' "$file" >&2; exit 1; }
  done
)
```

确认文件齐全后，还应核对证书与私钥是否配对、信任链和有效期；不要把私钥内容写入日志。

## 安装目录与配置层次

部署目录包含两个主要工作区：大多数命令在 `$INSTALL_DIR/blueking` 执行；[运维基础计算平台](install-co-suite.md#deploy-bkbase)使用独立的 `$INSTALL_DIR/bkbase-helmfile`。运行相对路径命令前先切换到对应目录。

| 文件或模板 | 用途 |
| --- | --- |
| `base-storage.yaml.gotmpl` | 基础存储服务的 release 清单。 |
| `base-kms.yaml.gotmpl` | 可选的 OpenBao、External Secrets Operator 和 BK-KMS，通过 `scripts/kms_ops.sh` 分阶段部署。 |
| `base-blueking.yaml.gotmpl` | 基础后台按批次安装，节点管理使用独立批次。 |
| `00-*.yaml.gotmpl`、`03-*.yaml.gotmpl` 等 | 独立部署的基础设施与扩展产品。运行时使用各产品页指定的模板。 |
| `environments/default/values.yaml`、`version.yaml` | 发布包提供的默认配置和版本清单，作为查看依据。 |
| `environments/default/custom.yaml` | 本环境的仓库、域名、存储等全局覆盖。 |
| 对应产品的 `*-custom-values.yaml.gotmpl` | 模板支持的产品覆盖；先确认 release 实际引用了该文件。 |

`release` 是 Chart 在指定命名空间中的一次安装。分步部署时，用 `-l seq=...` 选择整批，用 `-l name=...` 选择单个 release；不要把 Chart 名、Pod 名和 release 名混用。数组通常整体覆盖，按产品模板确认合并方式，不要假定只追加一项。

<a id="configure-repositories"></a>

## 配置仓库和域名

确认已经[准备中控机](prepare-bkctrl.md)并连接部署目标集群。当前内部测试使用 `dev` Helm 仓库和镜像源，这不是正式发布源。

```bash
cd "$INSTALL_DIR/blueking"
helm repo add blueking https://hub.bktencent.com/chartrepo/dev --force-update
helm repo update blueking
helm repo list
```

在 `environments/default/custom.yaml` 中合并以下设置，不要覆盖已有配置。该文件优先级高于默认 values；产品专属修改请写入各自的 `*-custom-values.yaml.gotmpl`，而不是直接修改发布包内的默认模板。

```yaml
imageRegistry: hub.bktencent.com/dev
domain:
  bkDomain: bkce7.bktencent.com
  bkMainSiteDomain: bkce7.bktencent.com
bkDomainScheme: http
```

替换示例域名。生产环境应当使用 HTTPS；请在部署后台前按[准备 HTTPS 入口](#configure-https)配置证书，并将 `bkDomainScheme` 改为 `https`。如集群容器日志目录不符合默认配置，运行 `./scripts/get_cri_root_dir.sh` 并在工作节点核对实际路径，再通过 `apps.bkappFilebeat.containersLogPath` 覆盖。

<a id="prepare-credentials" name="prepare-credentials"></a>

## 准备凭据（生成加密配置）

如需[启用密钥管理服务（KMS）](kms.md#enable-kms)，请在首次执行 `--init` **之前**配置 `kms.enabled: true`。凭据脚本按此开关准备相应模块的凭据。默认关闭，沿用本地凭据方式。

在中控机确认当前 kubeconfig 指向目标集群，再从 `$INSTALL_DIR/blueking` 执行。作业平台 TLS 材料的生成与校验使用 `default` 命名空间中的临时 `keytool` Pod，不要求预先创建 `blueking` 命名空间，也不会改变应用部署的命名空间。

```bash
(
  set -e
  cd "$INSTALL_DIR/blueking"
  ./scripts/prepare_credentials.sh --init
  ./scripts/prepare_credentials.sh --init --check
)
```

脚本依赖 `yq`、`jq` 和 `openssl`。生成和检查都可能使用临时 Pod。中控机已安装可用的 JDK 时，也可在执行上述两条命令前设置 `export KEYTOOL_IMAGE=local`，使用本机的 `keytool`。

全新部署用 `--init` 随机生成缺项并复用已有的有效凭据。`--init --check` 检查文件权限、凭据格式和平台管理员等必填项，不写入凭据文件。输出「凭据校验通过」后再继续。若已有应用密钥或网关密钥对，却缺少原 `credentials-values.yaml`，请先核对部署目录并恢复原材料。存量环境迁移使用 `--upgrade` 流程，不要删除凭据重新初始化。

| 生成文件（均位于 `environments/default/`） | 内容 |
| --- | --- |
| `credentials-values.yaml` | 平台管理员登录名 `platformAdmin.loginName` 和初始密码 `platformAdmin.password`，以及服务虚拟用户名 `bkAdminVirutalUser`、存储服务密码、用户管理内置凭据、网关和组件加密材料等。`platformAdmin` 只供部署脚本读取，不传给 Helm。 |
| `app_secret.yaml` | 蓝鲸应用的 `app_secret` |
| `bkapigateway_builtin_keypair.yaml` | 网关各自的 RSA 密钥对 |

脚本依据 `scripts/credential-references.yaml` 准备各模块使用的数据库账号与密码。部署对应 release 时，`presync` 钩子调用 `scripts/sync_db_users.sh` 建库或同步用户及授权。请保留原有账号配置，避免把数据库管理密码填入各模块。KMS 业务密钥、OpenBao 初始化材料、GSE 证书和 PaaS 集群访问令牌另行准备。

脚本不创建可登录桌面的管理员账户，也不生成 `~/.config/blueking/env.sh`；账号初始化及变量文件的处理见[初始化平台管理员](manual-install-bkce.md#init-admin)。生成文件权限为 `0600`，请加密备份，不要提交代码库或在工单里粘贴其内容。外部存储需要显式提供连接凭据时，先按[存储服务](storage-services.md)配置并统一校验。

<a id="configure-https"></a>

## 准备 HTTPS 入口（可选）

使用 HTTPS 时，应在部署后台前准备受客户端信任的 PEM 证书链 `fullchain.pem` 和匹配的私钥 `server.key`。证书须覆盖实际访问的主域名和各服务域名；通配符证书不覆盖主域名本身。使用内部 CA 时，浏览器、中控机及需要访问镜像仓库的工作节点都须信任该 CA。

使用蓝鲸配套的 ingress-nginx 时，在目标集群创建证书 Secret：

```bash
kubectl get namespace ingress-nginx || kubectl create namespace ingress-nginx
kubectl -n ingress-nginx create secret tls bk-ingress-tls --cert=fullchain.pem --key=server.key
```

在 `$INSTALL_DIR/blueking/environments/default/ingress-nginx-custom-values.yaml.gotmpl` 合并以下配置：

```yaml
controller:
  extraArgs:
    default-ssl-certificate: ingress-nginx/bk-ingress-tls
```

将全局配置 `bkDomainScheme` 设为 `https`：分步部署修改 `environments/default/custom.yaml`，快速部署修改传给 `--base-config` 的配置文件。若应用域名 `apps.<主域名>` 使用独立入口或前置负载均衡，应在实际终止 TLS 的位置配置证书和转发协议。部署完成后，确认桌面、SaaS 和镜像仓库的证书可信，访问不会被重定向回 HTTP。

## 准备 PaaS 集群管理配置和入口

脚本为 `blueking/bk-paasengine` 绑定 `cluster-admin`，创建或复用 `bk-paasengine-token` 长期令牌，并将连接信息写入 `paas3_initial_cluster.yaml`。该令牌能管理所有命名空间。执行前核对目标集群和授权范围，只在受控中控机保存，不要共享该文件或脚本输出。

```bash
(
  set -e
  umask 077
  ./scripts/create_k8s_cluster_admin_for_paas3.sh >/dev/null
  chmod 600 environments/default/paas3_initial_cluster.yaml
  yq -e '.tokenValue | length > 0' environments/default/paas3_initial_cluster.yaml >/dev/null
)
```

检查成功后再部署平台入口。若要启用 HTTPS，请先按[准备 HTTPS 入口](#configure-https)配置证书，再执行：

```bash
helmfile -f 00-ingress-nginx.yaml.gotmpl sync
kubectl -n ingress-nginx get pods,svc
```

如使用已有入口，则跳过这组安装命令，验证 IngressClass、转发规则、所需注解和 Service。Ingress 配置允许蓝鲸所需的 snippet，建议限制可创建或修改 Ingress 对象的主体。

<a id="cluster-dns" name="cluster-dns"></a>

### 配置集群内 DNS

下面使用蓝鲸部署的入口 Service，使用自有入口时取对应的 **ClusterIP**。不要把此地址用于集群外客户端。

```bash
BK_DOMAIN=$(yq -r '.domain.bkDomain' environments/default/custom.yaml)
INGRESS_SVC_IP=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')
test -n "$INGRESS_SVC_IP" && test "$INGRESS_SVC_IP" != None && \
  ./scripts/control_coredns.sh update "$INGRESS_SVC_IP" \
    "$BK_DOMAIN" "bkrepo.$BK_DOMAIN" "docker.$BK_DOMAIN" "helm.$BK_DOMAIN" \
    "bkapi.$BK_DOMAIN" "bkpaas.$BK_DOMAIN" "apps.$BK_DOMAIN" \
    "bkauth.$BK_DOMAIN" "bkuser.$BK_DOMAIN" "bkssm.$BK_DOMAIN" "bkiam-api.$BK_DOMAIN" \
    "bkiam.$BK_DOMAIN" "iam.$BK_DOMAIN" "cmdb.$BK_DOMAIN" \
    "job.$BK_DOMAIN" "jobapi.$BK_DOMAIN" "apigw.$BK_DOMAIN" \
    "bknodeman.$BK_DOMAIN" "nodemgr.$BK_DOMAIN" \
    "bkmonitor.$BK_DOMAIN" "bklog.$BK_DOMAIN"
./scripts/control_coredns.sh list
```

确认解析规则生效。如果 CoreDNS 由云服务或集群管理员托管，使用集群提供的 DNS 配置方式，并从一个运行中的 Pod 验证解析。入口 Service 重建后地址如有变化，需要同步更新相关记录。

下一步：[部署或对接存储服务](storage-services.md)。
