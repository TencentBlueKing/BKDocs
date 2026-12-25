# 准备中控机

本指南默认在 Linux 中控机上使用 `root` 用户执行部署命令。中控机需要能够读取目标集群配置并访问蓝鲸发布资源。

## 补齐系统命令

以 CentOS 8.6 为例，在中控机安装以下工具：

```bash
yum install -y curl tar gzip xz unzip openssl rsync
```

检查系统命令是否可用：

```bash
command -v curl tar gzip xz unzip openssl rsync
```

<a id="install-bkdl" name="install-bkdl"></a>

## 安装蓝鲸下载脚本

<!-- TODO(发布前): 改用正式的 bkdl-7.3-stable.sh，并更新脚本下载地址、本地保存路径和用法示例。 -->

当前部署验证暂用 `bkdl-7-devel.sh` 从内部 devel 通道（`ce7/devel`）下载 7.3 制品，这不是社区版正式发布通道。中控机需能访问内部制品的下载源。请将脚本下载到 `~/bin`：

```bash
mkdir -p ~/bin/ &&
  curl -fsSL 'https://bkopen-1252002024.file.myqcloud.com/ce7/bkdl-7-devel.sh' \
    -o ~/bin/bkdl-7-devel.sh &&
  chmod +x ~/bin/bkdl-7-devel.sh
```

将 `~/bin` 加入当前终端的 `PATH`，然后不带参数执行脚本，查看用法：

```bash
export PATH=~/bin:"$PATH"
bkdl-7-devel.sh
```

> **提示**：如果在新终端中提示 `command not found`，请确认 `~/bin` 已加入 `PATH`。可按本机运维约定将上述 `PATH` 设置写入 Bash 初始化文件。

## 固定安装目录（推荐）

建议执行以下命令，在 `~/.bashrc` 中固定 `INSTALL_DIR`。如果配置已存在，命令会按需更新，不会重复追加。各章节下载资源和部署时均使用同一安装目录。

```bash
# 下载好的文件默认放置在 `~/bkce7.3-install/` 下，如有修改，请调整此变量。
INSTALL_DIR=~/bkce7.3-install/
# 把上述环境变量写入 bashrc
bashrc=~/.bashrc
if grep -qxF "export INSTALL_DIR=\"${INSTALL_DIR%/}\"" "$bashrc"; then
  echo "$bashrc is up-to-date."
elif grep -qE "^export INSTALL_DIR=" "$bashrc"; then
  sed -ri 's|export INSTALL_DIR=.*|export INSTALL_DIR="'"${INSTALL_DIR%/}"'"|' "$bashrc"
else
  tee -a "$bashrc" <<<"export INSTALL_DIR=\"${INSTALL_DIR%/}\""
fi
# 重新加载变量
source "$bashrc"
echo "INSTALL_DIR=\"$INSTALL_DIR\""
```

<a id="install-tools"></a>

## 安装部署所需的工具

<!-- TODO(发布前): 将 tools 和 helm_cmd 的下载命令切换为正式的 bkdl-7.3-stable.sh，并核对正式制品清单。 -->

中控机需要安装以下工具：

* `jq`：用于解析部署脚本收到的 JSON 响应。
* `yq`：用于读取和修改 YAML 配置文件。
* `helm`：用于安装和管理 Helm release。7.3 示例工具包提供 Helm `3.22.1`（部署 BKFara 要求 Helm `3.17.3` 及以上版本，不要沿用旧版 `3.12.x`）。
* `helm-diff`：用于比较 Helm release 的变更。
* `helmfile`：用于编排 Helm release 的部署顺序和管理配置。

使用下载脚本下载 `tools`，其中已包含 Helm `3.22.1`：

```bash
bkdl-7-devel.sh -r latest tools
```

如果只需下载 Helm `3.22.1`，可单独下载 `helm_cmd`。已下载 `tools` 时不用重复执行：

```bash
bkdl-7-devel.sh -ur latest helm_cmd
```

将下载好的命令复制到系统 `PATH` 路径下，并解压 Helm Diff 插件：

```bash
# 安装部署所需的命令到 /usr/local/bin/，请确保此路径在 $PATH 中。
for _cmd in helmfile helm yq jq; do
  cp -v "${INSTALL_DIR:-INSTALL_DIR-not-set}/bin/$_cmd" /usr/local/bin/
done
# 安装 Helm Diff 插件。
tar xf "${INSTALL_DIR:-INSTALL_DIR-not-set}/bin/helm-plugin-diff.tgz" -C ~/
```

如果只下载了 `helm_cmd`，且其他工具已经就绪，只需复制 Helm：

```bash
cp -v "${INSTALL_DIR:-INSTALL_DIR-not-set}/bin/helm" /usr/local/bin/
```

检查 Helm 和 Helm Diff 插件：

```bash
/usr/local/bin/helm version --short
/usr/local/bin/helm plugin list
```

Helm 版本应显示 `v3.22.1`（可能带构建信息），插件列表中应有 `diff`，例如：

```plain
NAME    VERSION    DESCRIPTION
diff    3.1.3      Preview helm upgrade changes as a diff
```

如需缓存镜像，见[缓存容器镜像](docker-registry-cache.md)。

<a id="choose-k8s" name="choose-k8s"></a>

## 选择集群来源

无论采用哪种方式，都应在部署蓝鲸前从中控机运行 `kubectl get nodes`，确认能管理目标集群，并检查计划使用的工作节点状态。

- [导入现有的 Kubernetes 集群](get-k8s-import-kubeconfig.md)
- [新建 Kubernetes 集群（bcs-ops）](get-k8s-create-bcsops.md)
- [使用腾讯云 TKE 集群](get-k8s-purchase-tke.md)

<a id="configure-ssh"></a>

## 配置 SSH 免密登录

部署脚本中不会登录到其他节点，本文档中为了方便你快速上手，一些命令片段会直接从中控机上调用 `ssh` 登录 Kubernetes 节点（包括控制平面）执行命令。

如果你提前配置免密登录，则可直接复制这些命令使用。

>**提示**
>
>如果你所在的公司有安全规范禁止直接添加公钥授权，可跳过此章节，到时手动 ssh 到对应机器操作即可。

在 **中控机** 执行如下命令：
``` bash
# 集群所有机器的IP
node_ips=$(kubectl get nodes -o jsonpath='{.items[*].status.addresses[?(@.type=="InternalIP")].address}')
test -f /root/.ssh/id_rsa || ssh-keygen -N '' -t rsa -f /root/.ssh/id_rsa  # 如果不存在rsa key则创建一个。
# 开始给发现的ip添加ssh key，期间需要你输入各节点的密码。
for ip in $node_ips; do
  ssh-copy-id "$ip" || { echo "failed on $ip."; break; }  # 如果执行失败，则退出
done
```

常见报错：
1. `Host key verification failed.`，且开头提示 `REMOTE HOST IDENTIFICATION HAS CHANGED`: 检查目的主机是否重装过。如果确认没连错机器，可以使用 `ssh-keygen -R IP地址` 命令删除 `known_hosts` 文件里的记录。
