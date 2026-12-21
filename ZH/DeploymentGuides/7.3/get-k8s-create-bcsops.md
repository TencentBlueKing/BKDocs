# 使用 bcs-ops 脚本快速部署 Kubernetes 集群

`bcs-ops` 是蓝鲸容器管理平台提供的集群安装工具。本文使用 **Kubernetes 1.30.11** 和 **containerd**。已有可用集群请走[导入集群](get-k8s-import-kubeconfig.md)，不要在已有业务的节点上执行集群初始化命令。

## 下载 bcs-ops

<!-- TODO(发布前): 切换为正式的 bkdl-7.3-stable.sh，并按正式发布清单核对 bcs-ops 的获取方式。 -->

在中控机执行：

```bash
bkdl-7-devel.sh -ur latest bcs-ops
```

将 `$INSTALL_DIR/bcs-ops` 保留为未执行过初始化的模板。

### bcs-ops 支持的 Kubernetes 版本

`bcs-ops` 安装包支持以下 Kubernetes 版本：`1.20.15`、`1.23.17`、`1.24.15`、`1.27.15`、`1.28.11`、`1.30.11`。这是工具支持的版本列表，不代表蓝鲸 7.3 的兼容范围。本指南使用 **Kubernetes `1.30.11` + containerd**。

> **提示：** `bcs-ops` 仅在 Kubernetes 1.24 及更早版本（含 `1.24.x`）支持选择 Docker 作为容器运行时。Kubernetes 1.25 及以上请使用 containerd。

实际可用版本以下载包的清单为准。分发前在中控机执行以下命令，确认输出包含 `1.30.11`：

```bash
yq '.bcs-ops[].version' "$INSTALL_DIR/bcs-ops/env/offline-manifest.yaml"
```

## 可选：制作离线安装目录

> **TODO：** 补充离线安装目录的制作与使用步骤。

## 复制 bcs-ops 到初始控制平面节点（master）

先只复制到用于初始化集群的第一台控制平面节点。在中控机执行，将 `master_ip` 换成该节点的内网 IP：

```bash
master_ip=10.0.0.1
rsync -ra "$INSTALL_DIR/bcs-ops" root@"$master_ip":/root/
```

如果中控机就是初始控制平面节点，改用 `cp -a "$INSTALL_DIR/bcs-ops" /root/` 在本机复制。

> **提示：** `$INSTALL_DIR/bcs-ops` 是中控机的原始模板，只用于分发；`~/bcs-ops`（`root` 用户下即 `/root/bcs-ops`）是各节点的工作目录，在这里执行初始化或加入集群。即使中控机兼任节点，也要先复制再执行。

## 部署初始控制平面节点（master）

登录初始控制平面节点，以 `root` 执行初始化。其余控制平面节点在下一节使用 **Expand Control Plane** 命令加入集群，不重复初始化。

```bash
cd /root/bcs-ops
# 非腾讯云环境使用蓝鲸镜像站获取部署所需的 docker.io 镜像。
if ! grep -qF TencentCloud /etc/cloud/cloud.cfg 2>/dev/null; then
  export REPO_MIRRORS=https://hub.bktencent.com
fi
K8S_VER="1.30.11" CRI_TYPE="containerd" ./bcs-ops -i master
```

会开始输出安装日志，如下所示：

```text
[root@k8s-master bcs-ops]# ./bcs-ops -i master
├──[STEP 1/9] => [set_kernel_params] - [时间]
│   └──[SUCC] => 内核参数调优 配置成功
├──[STEP 2/9] => [set_ulimit] - [时间]
│   └──[SUCC] => set_ulimit : 当前值(204800).
├──[STEP 3/9] => [set_hostname] - [时间]
│   └──[SUCC] => set_hostname : 当前主机名(主机名).
├──[STEP 4/9] => [set_selinux] - [时间]
│   └──[SUCC] => set_selinux : 当前配置(Disabled).
├──[STEP 5/9] => [close_swap] - [时间]
│   └──[SUCC] => close_swap : 当前值(0B).
…
======================
Kubernetes Control Plane is running
<SOPS_VAR>CLUSTER_ENV:…</SOPS_VAR>
<SOPS_VAR>JOIN_CMD:…</SOPS_VAR>
<SOPS_VAR>MASTER_JOIN_CMD:…</SOPS_VAR>
======================
（扩容命令略去，此时无需保存。下文“获取扩容命令”会提供获取方法。）
======================
```

看到 `Kubernetes Control Plane is running` 即表示初始控制平面节点已部署成功。可在初始控制平面节点执行 `kubectl get nodes` 检查节点状态；初始化输出中的扩容命令包含临时凭据，不要公开分享。

## 扩容节点

### 复制 bcs-ops 到待扩容节点

在中控机执行以下命令，将 `k8s_ips` 换成本次待加入集群的节点内网 IP，可填写新增的控制平面节点或工作节点。不要填入已初始化的节点。

```bash
k8s_ips="10.0.0.2 10.0.0.3"
for k8s_ip in $k8s_ips; do
  rsync -ra "$INSTALL_DIR/bcs-ops" root@"$k8s_ip":/root/
done
```

始终从中控机的模板复制。已初始化节点的安装目录带有本机信息，不能用作其他节点的模板。

### 获取扩容命令

在初始控制平面节点执行：

```bash
cd /root/bcs-ops
./bcs-ops -r joincmd
```

上述命令的输出如下图所示，不同类型的节点扩容命令不同，请按需选择：
* 如果要扩容 `master`，请复制 **Expand Control Plane** 下方的全部命令（已用红框标出）。控制平面节点总数通常为 1、3 或 5 台；需要高可用时，还须单独规划 API Server 入口。
* 如果要扩容 `node`，请复制 **Expand Worker Plane** 下方的全部命令（已用红框标出）。

![bcs-ops-joincmd](assets/bcs-ops-joincmd.png)

扩容命令可能包含临时凭据，不要公开分享。

### 可选：对接仅提供 HTTP 的内网镜像仓库

优先使用 HTTPS 和节点信任的证书。仅当受信任的内网仓库只提供 HTTP，且环境允许时，才在待扩容节点执行以下命令，将示例域名替换为实际仓库域名：

```bash
cd /root/bcs-ops
./k8s/insecure_registry.sh -c containerd -a registry.bkce7.bktencent.com
```

### 执行扩容

在每台待扩容节点上进入 `/root/bcs-ops`，设置所需镜像源，再粘贴并执行对应的扩容命令：

```bash
cd /root/bcs-ops
if ! grep -qF TencentCloud /etc/cloud/cloud.cfg 2>/dev/null; then
  export REPO_MIRRORS=https://hub.bktencent.com
fi
# 在此粘贴刚才复制的扩容命令。
```

扩容成功后，结尾会输出：

```text
This node has joined the cluster:
* Certificate signing request was sent to apiserver and a response was received.
* The Kubelet was informed of the new secure connection details.

Run 'kubectl get nodes' on the control-plane to see this node join the cluster.

Created symlink /etc/systemd/system/multi-user.target.wants/kubelet.service → /usr/lib/systemd/system/kubelet.service.
```

看到 `This node has joined the cluster` 后，继续检查节点是否就绪。

## 在中控机管理集群

### 安装 kubectl

若中控机已有与集群匹配的 `kubectl`（包括与初始控制平面节点复用的情况），可跳过。若中控机和初始控制平面节点使用相同操作系统和 CPU 架构，可从初始控制平面节点复制；否则参照 [Kubernetes 官方安装文档](https://kubernetes.io/zh/docs/tasks/tools/install-kubectl-linux/)安装。

```bash
master_ip=10.0.0.1  # 替换为初始控制平面节点的 IP
scp root@"$master_ip":/usr/bin/kubectl /usr/local/bin/kubectl
```

### 可选：配置 kubectl 命令补全

在 CentOS 8.6 中控机执行：

```bash
yum install -y bash-completion
install -d /etc/bash_completion.d
kubectl completion bash > /etc/bash_completion.d/kubectl
source /etc/bash_completion.d/kubectl
```

### 配置 kubectl 连接集群

如果中控机与初始控制平面节点是同一台机器，且 `kubectl` 已能管理目标集群，可跳过。在中控机执行，将 kubeconfig 存放在独立文件中，不覆盖已有的默认配置。如果示例路径已用于其他集群，请将以下命令中的路径统一替换为未使用的路径：

```bash
master_ip=10.0.0.1  # 替换为初始控制平面节点的 IP
install -d -m 700 "$HOME/.kube"
(
  umask 077
  scp root@"$master_ip":.kube/config "$HOME/.kube/blueking-7.3.yaml"
)
chmod 600 "$HOME/.kube/blueking-7.3.yaml"
export KUBECONFIG="$HOME/.kube/blueking-7.3.yaml"
```

如果 kubeconfig 中的 API Server 使用 `bcs.local` 且中控机无法解析，先查看初始控制平面节点的记录：`ssh root@"$master_ip" 'grep -w bcs.local /etc/hosts'`。核对 IP 后，在中控机补齐对应解析，不要覆盖其他集群依赖的记录。打开新终端后，重新导出 `KUBECONFIG` 再操作本集群。

### 检查集群节点

在中控机执行：

```bash
kubectl config current-context
kubectl get nodes
```

示例输出：

```text
# kubectl config current-context
kubernetes-admin@kubernetes
# kubectl get nodes
NAME             STATUS   ROLES           AGE   VERSION
master-10-0-0-1  Ready    control-plane   14h   v1.30.11
node-10-0-0-2    Ready    <none>          13h   v1.30.11
node-10-0-0-3    Ready    <none>          13h   v1.30.11
node-10-0-0-4    Ready    <none>          13h   v1.30.11
node-10-0-0-5    Ready    <none>          13h   v1.30.11
node-10-0-0-6    Ready    <none>          13h   v1.30.11
```

确认当前上下文指向目标集群、所有计划上线的节点均为 `Ready`。节点未就绪时，可用 `kubectl describe node <节点名>` 查看状态和事件。

集群就绪后，可按[中控机文档](prepare-bkctrl.md#configure-ssh)配置 SSH 免密登录。

## 部署蓝鲸前的调整

### 配置默认命名空间

确认当前上下文指向目标集群后，在中控机执行：

```bash
kubectl config set-context --current --namespace=blueking
```

### 准备本地卷

如已有可用的默认 StorageClass，可跳过本节。若使用蓝鲸 7.3 默认的本地卷（localpv），**建集群阶段只准备节点上的挂载点**。此时尚未下载蓝鲸基础后台部署包，不需要 Helmfile 配置文件，也不会创建 StorageClass 或 PV。

`bcs-ops` 不会自动准备本地卷挂载点。节点加入集群后，先按[中控机文档](prepare-bkctrl.md#configure-ssh)配置 SSH 免密登录，再从中控机对需要承载本地卷的节点执行以下命令：

```bash
node_ips=$(kubectl get nodes -o jsonpath='{.items[*].status.addresses[?(@.type=="InternalIP")].address}')
for ip in $node_ips; do
  ssh "$ip" 'cd /root/bcs-ops && LOCALPV_DIR=/data/bcs/localpv LOCALPV_DST_DIR=/mnt/blueking LOCALPV_COUNT=20 ./system/mount_localpv' || { echo "failed on $ip."; break; }
done
```

以上示例对 `kubectl get nodes` 返回的所有节点执行；如只需部分节点承载本地卷，将 `node_ips` 改为这些节点的内网 IP 列表。`LOCALPV_DST_DIR` 须与后续部署配置中的 `localpv.hostDir` 保持一致。后续新增节点需要承载本地卷时，也要在新节点上执行。

后续选择[快速部署](install-bkce.md)时，如果集群没有默认 StorageClass，快装脚本会安装内置本地卷 provisioner。选择分步部署时，在[下载基础后台部署包](custom-values.md#download-backend)并[初始化和校验凭据](custom-values.md#prepare-credentials)后，按[存储服务说明](storage-services.md#prepare-storageclass)手动安装，并检查默认 StorageClass 和 PV。已在本节完成挂载的节点无需重复准备。

### 配置所需的内核模块

在每台需要承载工作负载的节点上，以 `root` 执行以下命令加载 `br_netfilter` 并让系统在重启时加载。若从中控机通过 SSH 执行，整段命令须在目标节点运行。

```bash
printf '%s\n' br_netfilter > /etc/modules-load.d/br_netfilter.conf
modprobe br_netfilter
```

下一步：[部署基础套餐](install-bkce.md)。
