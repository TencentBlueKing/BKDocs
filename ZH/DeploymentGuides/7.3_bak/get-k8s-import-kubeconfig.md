# 导入现有的 Kubernetes 集群

## 在中控机安装 kubectl

当 **中控机** 为 Kubernetes 控制平面节点（`master`）时，可以跳过本章节。

如果已经存在 `kubectl` 命令，请先检查客户端版本；建议与目标集群服务端版本保持一致（至少满足官方版本偏差策略），不一致时建议重新安装。

如果中控机和 `master` 操作系统及 CPU 架构一致，可将 `master` 上的 `/usr/bin/kubectl` 复制到 **中控机** 的 `/usr/local/bin/kubectl`（或 `/usr/bin/kubectl`）：

```bash
master_ip=10.0.0.1  # 替换为控制平面节点的 IP
scp root@"$master_ip":/usr/bin/kubectl /usr/local/bin/kubectl
```

其他系统或架构请参考 Kubernetes 官方文档安装与目标集群版本匹配的 `kubectl`：[在 Linux 系统中安装并设置 kubectl](https://kubernetes.io/zh-cn/docs/tasks/tools/install-kubectl-linux/)。

### 配置 kubectl 命令行补全
鉴于 `kubectl` 命令参数复杂，且部分资源实例名称随机。日常进行命令行操作时，启用命令补全功能会大幅提升效率。

在 **中控机** 上执行如下命令：
``` bash
yum install -y bash-completion
mkdir -p /etc/bash_completion.d/
# 写入默认的命令行补全配置文件。
kubectl completion bash > /etc/bash_completion.d/kubectl
# 补全会在下次登录时加载。如需在当前会话补全，主动加载之。
source /etc/bash_completion.d/kubectl
```

## 从 master 取得 kubeconfig

登录到 `master`，确认存在 `~/.kube/config`。
   * 如果能访问到 `master` 上的文件，可将 `master` 上的 `~/.kube/config`（或 `/etc/kubernetes/admin.conf`）复制到 **中控机** 的 `~/.kube/config` 路径下。
   * 如果使用了 Kubernetes 云服务，则厂商一般会提供 kubeconfig 导出功能，复制内容并写入 **中控机** 的 `~/.kube/config` 路径下即可。
   * 其他情况请自行解决。

## 中控机配置 kubectl 连接集群

需要更新 **中控机** 的 `/etc/hosts` 文件确保可访问 kubeconfig 文件中的 Kubernetes API Server 地址。

将 kubeconfig 写入 **中控机** 默认配置路径：`~/.kube/config`。

## 检查 Kubernetes 集群节点
在 **中控机** 上执行如下命令：
```bash
kubectl get nodes
```
其输出如下所示：
``` plain
# kubectl get nodes
NAME             STATUS   ROLES           AGE   VERSION
master-10-0-0-1  Ready    control-plane   14h   v1.30.11
node-10-0-0-2    Ready    <none>          13h   v1.30.11
node-10-0-0-3    Ready    <none>          13h   v1.30.11
node-10-0-0-4    Ready    <none>          13h   v1.30.11
node-10-0-0-5    Ready    <none>          13h   v1.30.11
node-10-0-0-6    Ready    <none>          13h   v1.30.11
```

如需了解对应 `node` 的详情，可使用命令：
```bash
kubectl describe nodes NAME  # NAME参数为 kubectl get nodes输出的 NAME 列
```

### kubectl 的常见报错
1. `Unable to connect to the server: dial tcp: lookup k8s-api.bcs.local: no such host`，请确保 **中控机** 能正常解析 `~/.kube/config` 文件中的 `cluster.server` 配置项中的域名。
2. `The connection to the server k8s-api.bcs.local:6443 was refused - did you specify the right host or port?`，请确保 **中控机** 到 `k8s-api.bcs.local`（提示的域名）的 6443 端口可达。一般需要检查目的服务器的防火墙，云服务器需额外检查安全组。
3. `Unable to connect to the server: dial tcp 10.0.0.254:6443: i/o timeout`，请确保 **中控机** 到 `k8s-api.bcs.local`（提示的域名）的网络可互通，以及目的服务器的防火墙，云服务器需额外检查安全组。


## 部署蓝鲸所需的调整项

### 配置默认命名空间
设置 Kubernetes 默认命名空间，方便后续操作。在中控机执行：
``` bash
kubectl config set-context --current --namespace=blueking
```

中控机到节点的 SSH 登录配置见[配置 SSH 免密登录](prepare-bkctrl.md#configure-ssh)。

## 下一步

[部署基础套餐](install-bkce.md)
