# 确保节点能拉取 SaaS 镜像

蓝鲸组件镜像来自[部署配置指定的镜像源](custom-values.md#configure-repositories)，当前内部测试使用 `hub.bktencent.com/dev`。开发者中心部署 SaaS 时还会从本环境的制品库拉取应用镜像，这两条链路都要可用。

先确认制品库、开发者中心和入口控制器已就绪，再配置节点解析及容器运行时。集群内 CoreDNS 和中控机或用户电脑上的 hosts 配置，都不能替代 Kubernetes 节点宿主机的解析。

## 配置 Kubernetes 节点解析

节点从 `docker.<主域名>` 拉取镜像，并按仓库返回的认证地址向 `bkrepo.<主域名>` 获取令牌。两个域名都要能从节点访问。已有统一 DNS 的环境，可直接在节点使用的 DNS 中配置这两条记录，无需改 `/etc/hosts`。

### 生成解析记录

在中控机执行。使用默认入口时，从 `ingress-nginx-controller` Service 获取 ClusterIP；使用自有入口，或节点无法访问该 ClusterIP 时，改用**节点可达且能按域名转发这两个服务**的入口地址。不要将 ClusterIP 用于集群外的用户电脑。

```bash
cd "$INSTALL_DIR/blueking"
BK_DOMAIN=$(yq -er '.domain.bkDomain' environments/default/custom.yaml)
INGRESS_IP=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')
printf '%s %s\n' "$INGRESS_IP" "docker.$BK_DOMAIN" "$INGRESS_IP" "bkrepo.$BK_DOMAIN"
```

确认主域名和入口地址不为空，且入口地址不是 `None`。配置前可先在节点上用 `curl --resolve` 指定该入口 IP，请求仓库 `/v2/`，确认入口可达；访问协议以实际部署配置为准。

### 批量更新节点 hosts

未配置统一 DNS 时，在每台可能运行 SaaS 的节点上添加上述记录。若中控机已配置到节点的 [SSH 免密登录](prepare-bkctrl.md#configure-ssh)，可在**同一终端**执行下面的命令批量更新。默认从 Kubernetes 获取所有节点的内网 IP（含控制平面）；如只需更新指定节点，将 `nodes` 改为这些节点的内网 IP 列表。使用托管节点且无法登录时，请使用节点侧 DNS。

```bash
(
  set -e
  [[ "$BK_DOMAIN" =~ ^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$ && "$BK_DOMAIN" != null ]] || exit 1
  [[ "$INGRESS_IP" =~ ^[0-9a-fA-F:.]+$ ]] || exit 1
  nodes=$(kubectl get nodes -o jsonpath='{.items[*].status.addresses[?(@.type=="InternalIP")].address}')
  test -n "$nodes" || exit 1
  for ip in $nodes; do
    printf '节点 %s\n' "$ip"
    ssh -o BatchMode=yes -o StrictHostKeyChecking=yes "$ip" bash -s -- "$INGRESS_IP" "$BK_DOMAIN" <<'NODE'
set -e
ip=$1
registry="docker.$2"
repo="bkrepo.$2"
missing=$(awk -v ip="$ip" -v registry="$registry" -v repo="$repo" '
  { sub(/#.*/, ""); for (i=2; i<=NF; i++) {
      name=tolower($i); sub(/\.$/, "", name)
      if (name == registry || name == repo) {
        if ($1 != ip || ++seen[name] > 1) conflict=1
      }
    }
  }
  END {
    if (conflict) exit 1
    if (!seen[registry]) print ip, registry
    if (!seen[repo]) print ip, repo
  }
' /etc/hosts) || { printf '%s\n' '已有冲突或重复的 hosts 记录，请检查后重试。' >&2; exit 1; }
if [ -n "$missing" ]; then
  backup=$(mktemp /etc/hosts.bak.XXXXXX)
  cp -p /etc/hosts "$backup"
  printf 'hosts 备份：%s\n' "$backup"
  printf '\n%s\n' "$missing" >> /etc/hosts
fi
NODE
  done
)
```

命令只补缺失的记录，写入前备份；发现旧地址或重复记录时会停止。若更换了入口 IP，先检查并更新已有记录，不要追加第二份。

### 从节点检查解析和仓库访问

在可能承载 SaaS 的节点执行，将主域名和协议换成部署时的实际值。若使用 HTTPS，请使用可信证书，不要用 `curl -k` 作为验收。

```bash
BK_DOMAIN=bkce7.bktencent.com
SCHEME=http
getent ahosts "docker.$BK_DOMAIN"
getent ahosts "bkrepo.$BK_DOMAIN"
curl -sS -D - -o /dev/null "$SCHEME://docker.$BK_DOMAIN/v2/"
```

确认两个域名均解析到预期入口。`200` 或带 `WWW-Authenticate` 响应头的 `401` 表示仓库接口可达。若返回认证地址（`realm`），也要确认该地址的域名和协议与制品库配置一致，且节点可访问。`401` 不代表令牌已获取或镜像已拉取。

## 配置 containerd 访问镜像仓库

在节点上用 `containerd config dump` 检查 CRI 的 registry `config_path`（常见为 `/etc/containerd/certs.d`）。以下以该目录为例；若实际路径不同，请使用实际路径。已有该仓库的 `hosts.toml` 时，先检查并合并，不要覆盖现有镜像策略。

### 使用 HTTP 仓库

仅当蓝鲸制品库使用 HTTP 时，在 `$config_path/docker.<主域名>/hosts.toml` 中明确指定 HTTP 地址，避免 containerd 默认尝试 HTTPS。以 `docker.bkce7.bktencent.com` 为例：

```toml
server = "http://docker.bkce7.bktencent.com"

[host."http://docker.bkce7.bktencent.com"]
  capabilities = ["pull", "resolve"]
```

配置仅用于本环境的制品库，不要写入 `_default` 或用于公开镜像源。生产环境建议使用 HTTPS。

### 使用 HTTPS 仓库

如果仓库及认证地址的证书已受节点信任，无需额外配置。使用内部 CA 时，将 CA PEM 放入该仓库专用目录，在同目录放置 `hosts.toml`。若认证地址使用另一个域名，也要确保 containerd 信任其证书链：

```toml
server = "https://docker.bkce7.bktencent.com"

[host."https://docker.bkce7.bktencent.com"]
  capabilities = ["pull", "resolve"]
  ca = "/etc/containerd/certs.d/docker.bkce7.bktencent.com/ca.crt"
```

如果修改了 containerd 主配置，按节点维护流程逐台生效；只更新已启用目录中的仓库配置时，按运行时版本确认是否自动加载。不要把 HTTPS 站点配置成跳过校验。先从一个节点用运行时做实际拉取；仓库要求登录时，通过已有的应用或测试 Pod 拉取凭据验证，不把账号密码放进命令历史。测试通过后再扩到其他节点池。

首个 SaaS 部署后，从开发者中心确认应用所在命名空间，用 `kubectl describe pod` 查看实际使用的镜像名和事件。若请求已到达仓库但仍然报未授权，检查该应用环境的拉取凭据和仓库授权，不要误判为 DNS 故障。

下一步：[下载并上传全部 PaaS 运行时到制品库](paas-upload-runtimes.md)，完成后再部署基础 SaaS。如需隔离应用负载，可另行[配置 SaaS 专用节点](saas-dedicated-node.md)。
