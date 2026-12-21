蓝鲸 V7.3 单租户部署

部署过程大致可以分为以下几个阶段：
1. 初始化中控机
2. 部署 k8s 集群
3. 完善配置文件
4. 部署存储服务
5. 部署基础套餐
6. 部署容器管理套餐

# 机器信息

配置参考 [环境要求](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/prepare.md)

本文使用：
- k8s master 8C32G TencentOS 3.2 * 1 （没有去除污点）
- k8s node 8C32G TencentOS 3.2 * 4

# 版本列表

## 公共组件

| NAME              | VERSION |
|-------------------|------------|
| kubernetes    | 1.30     |
| containerd     | 1.6.9 |
| bk-mysql8         | 8.0.37     |
| bk-rabbitmq       | 3.10.8     |
| bk-redis          | 6.2.7      |
| bk-redis-cluster  | 6.2.7      |
| bk-mongodb        | 7.0.12     |
| bk-elastic        | 7.16.2     |
| bk-zookeeper      | 3.8.0      |
| bk-etcd           | 3.5.4      |
| ingress-nginx  | 1.3.1    |
| provisioner       | 2.4.0   |
| bk-kafka           | 3.4.0   |
| bk-consul         |  1.12.2 |
| bk-influxdb       | 1.8.6   |

## 蓝鲸

`https://github.com/TencentBlueKing/helmfile-d/releases`

# 可选：配置 ssh 免密登录

在 **中控机** 执行如下命令：
```bash
# 集群所有机器的IP
k8s_ips=""
test -f /root/.ssh/id_rsa || ssh-keygen -N '' -t rsa -f /root/.ssh/id_rsa  # 如果不存在rsa key则创建一个。
# 开始给发现的ip添加ssh key，期间需要你输入各节点的密码。
for ip in $k8s_ips; do
  ssh-copy-id "$ip" || { echo "failed on $ip."; break; }  # 如果执行失败，则退出
done
```

# 在中控机安装工具

> 注：本文中控机与 `k8s master` 复用

## 补齐系统命令

如下命令在部署或者下载脚本中会用到。

请在 **中控机** 执行如下命令安装：
```bash
yum install -y unzip uuid pssh
```

## 安装蓝鲸下载脚本
```bash
mkdir -p ~/bin/
curl -sSf https://bkopen-1252002024.file.myqcloud.com/ce7/7.2-stable/bkdl-7.2-stable.sh -o ~/bin/bkdl-7.2-stable.sh && chmod +x ~/bin/bkdl-7.2-stable.sh
curl -sSfo ~/bin/bkdl-7-devel.sh https://bkopen-1252002024.file.myqcloud.com/ce7/bkdl-7-devel.sh && chmod +x ~/bin/bkdl-7-devel.sh
```

在 `V7` 版本，下载脚本的默认安装目录变为了 `$HOME/bkce7.3-install/`。
建议配置 `.bashrc` 文件固定 `INSTALL_DIR` 变量：
```bash
# 下载好的文件默认放置在 `$HOME/bkce7.3-install/` 下，如有修改，请调整此变量。
INSTALL_DIR=$HOME/bkce7.3-install/
# 把上述环境变量写入 bashrc
bashrc=$HOME/.bashrc
if grep -qxF "export INSTALL_DIR=\"${INSTALL_DIR%/}\"" "$bashrc"; then
  echo "$bashrc is up-to-date."
elif grep -qE "^export INSTALL_DIR=" "$bashrc"; then
  sed -ri 's|export INSTALL_DIR=.*|export INSTALL_DIR="'"${INSTALL_DIR%/}"'"|' "$bashrc"
else
  tee -a "$bashrc" <<<"export INSTALL_DIR=\"${INSTALL_DIR%/}\""
fi
# 重新加载变量
source "$bashrc"
echo "INSTALL_DIR=\"$INSTALL_DIR\"".
```

## 安装部署所需的工具

中控机需要安装如下命令。
- `jq`：部署脚本会调用 `jq` 命令，用于在中控机解析服务端 API 返回的 JSON 响应。
- `yq`：用于解析 helmfile 模板以及 values 文件（YAML 格式）。
- `helm`：蓝鲸使用 helm 进行编排。
- `helm-diff`：用于比较 helm release 差异。方便增量更新。
- `helmfile`：鉴于 helm release 数量较多，我们使用 helmfile 来控制流程和管理配置。

使用下载脚本下载 `tools`：
```bash
bkdl-7.2-stable.sh -r latest tools
```

将下载好的命令复制到系统 PATH 路径下：
```bash
# 安装部署脚本所需的命令到 /usr/local/bin/，请确保此路径在 $PATH 中
for _cmd in helmfile helm yq jq; do
  cp -v "${INSTALL_DIR:-INSTALL_DIR-not-set}/bin/$_cmd" /usr/local/bin/
done
# 安装helm-diff插件到 $HOME 目录。
tar xf "${INSTALL_DIR:-INSTALL_DIR-not-set}/bin/helm-plugin-diff.tgz" -C ~/
```

检查 helm diff 插件：
```bash
helm plugin list
```

预期输出 diff 及其版本：
```
NAME  VERSION DESCRIPTION
diff  3.1.3   Preview helm upgrade changes as a diff
```


# 搭建 k8s 基座

## 下载 bcs-ops

我们在中控机下载 bcs-ops 脚本包：
```bash
bkdl-7.2-stable.sh -ur latest bcs-ops
```

## 复制 bcs-ops 到 k8s master

将 bcs-ops 脚本包传输到 k8s master 上的 `/root` 目录（可自定义）。在中控机执行：
```bash
master_ip=xxx # 本文中控机与master复用，只需执行 cp -r "$INSTALL_DIR/bcs-ops" /root/
rsync -ra "$INSTALL_DIR/bcs-ops" root@"$master_ip":/root/
```

## 部署初始 master

蓝鲸 7.3 默认使用 k8s-1.30.11 版本，选择 containerd 作为 CRI。

请在中控机（`master`）上执行此命令：
```bash
cd /root/bcs-ops
# 如果不是腾讯云机器，则配置docker.io镜像为蓝鲸镜像站，请注意我们仅提供蓝鲸部署所需的镜像。
if ! grep -qF TencentCloud /etc/cloud/cloud.cfg 2>/dev/null; then export REPO_MIRRORS=https://hub.bktencent.com; fi
# 使用变量决定 k8s 版本及 cri 类型
K8S_VER="1.30.11" CRI_TYPE="containerd" ./bcs-ops -i master
```
安装成功后输出如下图所示

![k8s-installed](./assets/k8s-installed.png)

这表示你成功部署了一个 k8s 集群，此时你可以使用 `kubectl` 命令了。接下来开始添加节点吧。

## 扩容节点

### 复制 bcs-ops 到新机器

将 bcs-ops 脚本包传输到 **待扩容的机器** 上的 `/root` 目录（可自定义）。在 **中控机** 执行：
```bash
k8s_node="IP1 IP2..."
for node in $k8s_node; do
  rsync -ra "$INSTALL_DIR/bcs-ops" root@"$node":/root/
done
```
>**注意**
请务必从 **中控机** 的模板目录 `$INSTALL_DIR/bcs-ops` 复制。从集群其他节点复制的安装目录会携带对应节点的信息，引发集群混乱。

### 获取扩容命令

在 **初始 master** 上执行如下命令可显示扩容命令：
```bash
# 注意这是 master node 上的 bcs-ops 目录，不是中控机的。
cd /root/bcs-ops
./bcs-ops -r joincmd
```

### 可选：配置 containerd insecure registry

如果使用内网容器镜像仓库，可能没有有效的 SSL 证书，则无法正常拉取镜像。此时可以配置 containerd 使用 http 拉取镜像。
在 **待扩容的机器** 上执行：
```bash
# 注意这是 node 上的 bcs-ops 目录，不是中控机的。
cd /root/bcs-ops
./k8s/insecure_registry.sh -c containerd -a 容器镜像仓库域名
```
### 执行扩容

---

临时：
```bash
k8s_node="IP1 IP2..."
pssh -H "${k8s_node}" -t 1200 --user root -I < <(/root/bcs-ops/bcs-ops -r joincmd |& awk '/Expand Worker Plane/,/-i node/' | grep -v 'Expand Worker Plane' | sed -r 's#.*(bcs-ops)#/root/bcs-ops/\1#')
```

---

在 **待扩容的机器** 上，先进入 `/root/bcs-ops`目录，然后粘贴刚才复制的命令：
```bash
# 注意这是 node 上的 bcs-ops 目录，不是中控机的。
cd /root/bcs-ops
# 如果不是腾讯云机器，则配置docker.io镜像为蓝鲸镜像站，请注意我们仅提供蓝鲸部署所需的镜像。
if ! grep -qF TencentCloud /etc/cloud/cloud.cfg 2>/dev/null; then export REPO_MIRRORS=https://hub.bktencent.com; fi
# 粘贴刚才复制的扩容命令并执行：
#set -a
#...
#./bcs-ops -i ...
```
扩容成功后, 会在结尾输出:
```
This node has joined the cluster:
* Certificate signing request was sent to apiserver and a response was received.
* The Kubelet was informed of the new secure connection details.

Run 'kubectl get nodes' on the control-plane to see this node join the cluster.

Created symlink /etc/systemd/system/multi-user.target.wants/kubelet.service → /usr/lib/systemd/system/kubelet.service.
```
 
# 在中控机管理集群

## 在中控机安装 kubectl

如果你的 **中控机** 同时兼任 `master`，则可 **跳过本章节**。

你可以参考 k8s 官方文档安装： https://kubernetes.io/zh/docs/tasks/tools/install-kubectl-linux/

在 **中控机** 上执行如下命令：
```bash
curl -LO https://dl.k8s.io/release/v1.30.0/bin/linux/amd64/kubectl
install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
```

## 配置 kubectl 命令行补全

在 **中控机** 上执行如下命令：
```bash
yum install -y bash-completion
mkdir -p /etc/bash_completion.d/
# 写入默认的命令行补全配置文件。
kubectl completion bash > /etc/bash_completion.d/kubectl
# 补全会在下次登录时加载。如需在当前会话补全，主动加载之。
source /etc/bash_completion.d/kubectl
```

## 配置 kubectl 连接集群

如果你的 **中控机** 同时兼任 `master`，则可 **跳过本章节**。
在 **中控机** 上执行如下命令（请替换 `k8s-master`为具体的主机名或 IP）：
```bash
mkdir -p ~/.kube
# 复制kubeconfig，如未配置免密登录请输入master的密码
cp *** ~/.kube/config
chmod 600 ~/.kube/config
```

## 检查 k8s 集群节点
在 **中控机** 上执行如下命令：
```bash
kubectl get nodes
```

其输出如下所示：
```
# kubectl  get node
NAME                 STATUS   ROLES           AGE     VERSION
master-10-0-0-1      Ready    control-plane   18m     v1.30.11
node-10-0-0-2        Ready    <none>          3m46s   v1.30.11
node-10-0-0-3        Ready    <none>          3m20s   v1.30.11
node-10-0-0-4        Ready    <none>          3m46s   v1.30.11
node-10-0-0-5        Ready    <none>          3m44s   v1.30.11
```

## 配置默认命名空间

设置 k8s 默认 ns, 方便后续操作。在中控机执行：
```bash
kubectl config set-context --current --namespace=blueking
```

## 可选：适配 localpv

bcs-ops 适配多种存储类，故不再制备 pv 目录。
如果你决意使用 localpv，请继续操作。
>**注意**
node 需要先加入集群，然后才能执行此命令。

需要登录到各 node 上操作（如果希望让 master 能提供 pv，则也需操作）：
```bash
# 注意这是 node 上的 bcs-ops 目录，不是中控机的。
cd /root/bcs-ops/
# 设置localpv的目录和数量。注意LOCALPV_DST_DIR需要和 values 里的 `localpv.hostDir` 一致
export LOCALPV_DIR=/data/bcs/localpv LOCALPV_DST_DIR=/mnt/blueking LOCALPV_COUNT=20
./system/mount_localpv
```
如果有扩容新机器，记得在新机器上执行。

# 自定义配置

## 下载所需的资源文件

请在 **中控机** 使用如下命令下载文件到 `$INSTALL_DIR` 目录。
```bash
bkdl-7-devel.sh -ur latest bkhelmfile-st-subdomain demo scripts
```

## 配置 helm 仓库

```bash
helm repo add blueking https://hub.bktencent.com/chartrepo/dev && helm repo update
```

## 配置全局 custom-values

导入自定义配置
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=bkce7-tenant.bktencent.com # 自行更改域名
BK_ADMIN_PASSWD=$(tr -cd '0-9a-zA-Z'< /dev/urandom|head -c 24;echo) # 生成默认租户账号超管登录密码
bkApigwToBkUserInnerBearerToken=$(tr -cd '0-9a-zA-Z'< /dev/urandom|head -c 32;echo) # 生成网关调用登录或用户管理内部 api token
# 服务间调用使用的虚拟用户登录名，部署时随机生成一次，default 租户下的各组件共用该登录名。
# 命名规则：首字符为字母 + 8 位字母/数字/下划线，即 ^[A-Za-z][A-Za-z0-9_]{8}$
BK_ADMIN_VIRTUAL_USER_LOGIN_NAME="$(printf '%s%s' "$(tr -cd 'a-z' < /dev/urandom | head -c 1)" "$(tr -cd 'a-zA-Z0-9' < /dev/urandom | head -c 8)")"
echo "BK_ADMIN_VIRTUAL_USER_LOGIN_NAME=$BK_ADMIN_VIRTUAL_USER_LOGIN_NAME"  # 请记录该值，后续步骤会用到
containersLogPath=$(./scripts/get_cri_root_dir.sh)
cat >> ./environments/default/custom.yaml << EOF
imageRegistry: hub.bktencent.com/dev
domain:
  bkDomain: $BK_DOMAIN
  bkMainSiteDomain: $BK_DOMAIN

# 各系统服务间调用时使用的虚拟用户 login_name（见下文「创建虚拟用户」一节）
bkAdminVirutalUser: "${BK_ADMIN_VIRTUAL_USER_LOGIN_NAME}"

bkuser:
  ## 默认租户初始超级管理员密码，注意：该配置仅首次部署初始化默认租户时候生效
  initalAdminPassword: "${BK_ADMIN_PASSWD}"
  bkApigwToBkUserInnerBearerToken: "${bkApigwToBkUserInnerBearerToken}"
apps:
  bkappFilebeat:
    containersLogPath: "${containersLogPath}" # 也到 node 上 containerd config dump

EOF
```

## 准备凭据（生成加密配置）

部署前统一用 `prepare_credentials.sh` 准备全部凭据：脚本按 `scripts/credential-references.yaml` 的声明，随机生成缺失的密码、密钥与证书材料，写入独立的凭据文件；已有的独立凭据文件会被复用，不会覆盖。

### 新装环境：初始化凭据

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
bash scripts/prepare_credentials.sh --init
```

脚本会生成/更新以下文件（权限均为 0600，不要提交到代码库）：

| 文件 | 内容 |
| --- | --- |
| `environments/default/credentials-values.yaml` | 存储与组件凭据：MySQL / MongoDB / ES / Redis / RabbitMQ 密码、制品库 AK/SK 与 JWT 密钥、作业平台加密与 SM2/RSA 密钥及网关 TLS 材料、PaaS 增强服务 Jwt Client Key、CMSI 加密密钥、API 网关 etcd 密码等 |
| `environments/default/app_secret.yaml` | 各蓝鲸应用（`app_code`）的 secret |
| `environments/default/bkapigateway_builtin_keypair.yaml` | 内置网关的 RSA 密钥对（每个网关独立） |
| `~/.config/blueking/env.sh` | 管理员与虚拟用户变量，统一带 `export`，并按 `enableMultiTenantMode` 自动适配单/多租户的变量名 |

> 之前需要逐项 `yq` 写入的加密配置（制品库 HMAC JWT 密钥与 admin 密码、PaaS 增强服务 Jwt Client Key、作业平台加密与证书、CMSI 加密密钥）现在都由这一个脚本覆盖，不需要再手工生成。若此前已用 `generate_app_secret.sh` / `generate_rsa_keypair.sh` 生成过对应文件，脚本会复用其中已有的值。

### 校验凭据

```bash
bash scripts/prepare_credentials.sh --check
```

只读校验：凭据文件是否完整、格式与公私钥配对是否正确、权限是否为 0600。输出「凭据校验通过」即为正常。

### 升级已有环境

已有环境更新代码后，**先跑迁移再部署**：

```bash
bash scripts/prepare_credentials.sh --upgrade   # 首次从本地最终渲染值迁移，后续复用并补齐缺项
bash scripts/prepare_credentials.sh --check
```

> * 首次迁移读取的是 KMS 混淆前的本地最终 values，误迁入的占位值可从本地配置恢复。
> * 共享的网关 RSA 会按网关拆分成独立密钥，重复执行不会再换钥；**回滚代码不会恢复旧密钥**，执行前请备份凭据文件。
> * 存量环境请用 `--upgrade`：`--init` 只复用已有的独立凭据文件，不会从原环境的最终渲染值迁移旧密码；对存量环境误用 `--init` 会导致新密钥与已有数据不匹配（声明为「仅首次生成」的凭据会直接报错，提示导入现用值）。

网关的 Django 密钥（`bkapigateway.djangoSecretKey`）也由该脚本管理：新装 `--init` 会随机生成一个独立值，不会等于 `apigatewayAppSecret`；存量环境 `--upgrade` 保持为空，网关回落到 `apigatewayAppSecret`，行为与升级前一致，不影响已签发的会话。存量环境如确需显式配置，在网关的 `bkapigateway-custom-values.yaml.gotmpl` 中设置 `keys.apigatewayDjangoSecretKey` 即可，取值必须与 `apigatewayAppSecret` 相同。

### 前置条件与其它参数

* 依赖 `yq`、`jq`、`openssl`，缺任意一个脚本直接退出。
* `--values-dir <DIR>` 指定环境目录，默认 `environments/default`。
* 脚本不查询集群、不部署组件，只准备本地材料；生成的凭据请自行妥善保存和备份。

## 生成 values 文件

还有一些 values 文件随着部署环境的不同而变化，所以我们提供了脚本快速生成。

### 生成蓝鲸 app code 对应的 secret 与 apigw keypair

`app_secret.yaml` 与 `bkapigateway_builtin_keypair.yaml` 由前文的 [准备凭据](#准备凭据生成加密配置) 脚本一并生成，不需要单独执行 `generate_app_secret.sh` / `generate_rsa_keypair.sh`。

### 生成 paas 所需的 clusterAdmin
```bash
./scripts/create_k8s_cluster_admin_for_paas3.sh
```

## 安装localpv
```bash
helmfile -f 00-localpv.yaml.gotmpl sync
```


## 安装 ingress controller

```bash
helmfile -f 00-ingress-nginx.yaml.gotmpl sync
kubectl get pods -A -l app.kubernetes.io/name=ingress-nginx  # 查看创建的pod
```

## 配置 coredns

在部署过程中，会在容器内访问这些域名，所以需要提前配置 coredns，将蓝鲸域名解析到 service IP。
>**注意**
>
当 service 被删除，重建后 clusterIP 会变动，此时需刷新 hosts 文件。

因此需要注入 hosts 配置项到 `kube-system` namespace 下的 `coredns` 系列 pod，步骤如下：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
IP1=$(kubectl get svc -A -l app.kubernetes.io/instance=ingress-nginx -o jsonpath='{.items[0].spec.clusterIP}')
./scripts/control_coredns.sh update "$IP1" $BK_DOMAIN bkrepo.$BK_DOMAIN docker.$BK_DOMAIN bkapi.$BK_DOMAIN bkpaas.$BK_DOMAIN bkiam-api.$BK_DOMAIN bkiam.$BK_DOMAIN apps.$BK_DOMAIN bknodeman.$BK_DOMAIN nodemgr.$BK_DOMAIN job.$BK_DOMAIN jobapi.$BK_DOMAIN cmdb.$BK_DOMAIN apigw.$BK_DOMAIN bkuser.$BK_DOMAIN bkmonitor.$BK_DOMAIN bklog.$BK_DOMAIN iam.$BK_DOMAIN bkauth.$BK_DOMAIN
```

确认注入结果，执行如下命令：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
./scripts/control_coredns.sh list
```
参考输出如下：
```
        10.244.0.5 bkce7-tenant.bktencent.com
        10.244.0.5 bkrepo.bkce7-tenant.bktencent.com
        10.244.0.5 docker.bkce7-tenant.bktencent.com
        10.244.0.5 bkapi.bkce7-tenant.bktencent.com
        10.244.0.5 bkpaas.bkce7-tenant.bktencent.com
        10.244.0.5 bkiam-api.bkce7-tenant.bktencent.com
        10.244.0.5 bkiam.bkce7-tenant.bktencent.com
        10.244.0.5 apps.bkce7-tenant.bktencent.com
        10.244.0.5 bknodeman.bkce7-tenant.bktencent.com
        10.244.0.5 nodemgr.bkce7-tenant.bktencent.com
        10.244.0.5 job.bkce7-tenant.bktencent.com
        10.244.0.5 jobapi.bkce7-tenant.bktencent.com
        10.244.0.5 cmdb.bkce7-tenant.bktencent.com
        10.244.0.5 apigw.bkce7-tenant.bktencent.com
        10.244.0.5 bkuser.bkce7-tenant.bktencent.com
        10.244.0.5 bkmonitor.bkce7-tenant.bktencent.com
        10.244.0.5 bklog.bkce7-tenant.bktencent.com
        10.244.0.5 iam.bkce7-tenant.bktencent.com
        10.244.0.5 bkauth.bkce7-tenant.bktencent.com
```

# 部署蓝鲸存储服务

## 部署

```bash
helmfile -f base-storage.yaml.gotmpl sync
```

# 部署基础套餐

接下来的部署过程中，默认工作目录为 `$INSTALL_DIR/blueking/`。

## 部署基础套餐后台

> **提示**：
> 
> 在蓝鲸 7.3 中，默认将 esb 下线，如需要，可自行修改 values 打开

> **注意：网关登录地址开关 `useLoginV3Url` 需在部署/升级前确认**
>
> API 网关通过 `useLoginV3Url` 决定请求哪一个登录接口，在网关的 custom-values 中设置：
>
> | 取值 | 行为 |
> | --- | --- |
> | `true`（默认值） | 走网关的新版 bk-login 接口（`bk-login/`） |
> | `false` | 走 bk-login 旧接口，能否登录取决于 bk-login 是否开启 esb |
>
> 取值规则：
>
> - 多租户版本：`true`
> - 单租户版本：环境里的 bk-login 尚未提供新版登录接口时为 `false`；已包含新版登录接口时为 `true`
> - 通用判断：与该环境 bk-login 的 `esb enabled` 配置**相反**（esb 开启则填 `false`，esb 关闭则填 `true`）
>
> 这两个开关要在**部署前或升级前**一起确认：esb 的开关只表示是否部署 esb 服务，登录走哪条路径由 `useLoginV3Url` 决定。
>
> 配错的现象与处理：
>
> - 现象：登录时接口返回 **404**（请求打到了不存在的 bk-login 路径），用户无法登录。
> - 处理：核对 `useLoginV3Url` 与 bk-login 的 esb 开关是否匹配，改成正确取值后重新部署网关：`helmfile -f base-blueking.yaml.gotmpl -l name=bk-apigateway sync`。

部署第一层
```bash
helmfile -f base-blueking.yaml.gotmpl  -l seq=first sync
```

bkiam-saas 生成32位随机字符串作为 ITSM 系统的 token（首次部署后不可修改）

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
bkItsmSystemToken=$(tr -cd '0-9a-zA-Z'< /dev/urandom|head -c 32;echo)
touch ./environments/default/bkiam-v4-custom-values.yaml.gotmpl
yq -i ".bk-iam-saas.itsmSystemToken=\"${bkItsmSystemToken}\"" ./environments/default/bkiam-v4-custom-values.yaml.gotmpl

# 检查输出
yq ".bk-iam-saas.itsmSystemToken" ./environments/default/bkiam-v4-custom-values.yaml.gotmpl
```

部署第二层
```bash
helmfile -f base-blueking.yaml.gotmpl  -l seq=second sync
```

创建虚拟用户（内部系统调用身份）
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
# 与「配置全局 custom-values」中写入的 bkAdminVirutalUser 保持一致，可直接从 custom.yaml 读取
export BK_ADMIN_VIRTUAL_USER_LOGIN_NAME="$(yq e '.bkAdminVirutalUser' ./environments/default/custom.yaml)"
./scripts/bk-admin.sh vuser set "$BK_ADMIN_VIRTUAL_USER_LOGIN_NAME" "蓝鲸内部系统专用"
# 预期出现 "Successfully upserted virtual user: <上面读到的登录名>"
```

> 虚拟用户没有密码、不能登录，只作为平台组件之间调用 API 网关的身份标识：真实用户会因改密、离职而失效，内置 `admin` 只用于 IDP 页面管理用户，都不能用于服务间调用。配置平台等系统的租户初始化强依赖该用户存在，因此部署时必须先创建。

API 网关打开 iamV4 开关
用户管理和权限中心 4.0 就绪、服务虚拟用户已创建后，在全局 `environments/default/custom.yaml` 中打开开关。模板会将其渲染为网关 Dashboard 的环境变量 `BK_IAM_V4_ENABLED: "true"`，无需复制整组 `extraEnvVars`。

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
yq -i '.bkapigateway.iamV4Enabled = true' ./environments/default/custom.yaml

# 检查输出
yq '.bkapigateway.iamV4Enabled' ./environments/default/custom.yaml

# 重新部署 API 网关
helmfile -f base-blueking.yaml.gotmpl  -l name=bk-apigateway sync
kubectl -n blueking rollout status deploy/bk-apigateway-dashboard --timeout=300s
```

> 如果已在 `environments/default/bkapigateway-custom-values.yaml.gotmpl` 中覆盖 `dashboard.extraEnvVars`，该数组会整体替换模板值。此时需要在自定义数组中将 `BK_IAM_V4_ENABLED` 的值设为字符串 `"true"`，并保留其余需要的条目。

继续部署
```bash
helmfile -f base-blueking.yaml.gotmpl  -l seq=third sync
```

> 注： 这里要检查 cmdb init job 的日志，确保权限已经注册成功

## 绑定 bk-gse 所在主机（可选）

```bash
node_gse_data=$(kubectl get pod -A -l app=gse-data -o jsonpath='{.items[0].spec.nodeName}')
node_gse_file=$(kubectl get pod -A -l app=gse-file -o jsonpath='{.items[0].spec.nodeName}')
node_gse_task=$(kubectl get pod -A -l app=gse-cluster -o jsonpath='{.items[0].spec.nodeName}')

touch environments/default/bkgse-ce-custom-values.yaml.gotmpl
yq -i ".nodeSelector = {\"kubernetes.io/os\":\"linux\"} |
.gseData.nodeSelector = {\"kubernetes.io/hostname\": \"$node_gse_data\"} |
.gseFile.nodeSelector = {\"kubernetes.io/hostname\": \"$node_gse_file\"} |
.gseCluster.nodeSelector = {\"kubernetes.io/hostname\": \"$node_gse_task\"}" environments/default/bkgse-ce-custom-values.yaml.gotmpl

# 重新部署生效
helmfile -f base-blueking.yaml.gotmpl  -l name=bk-gse apply
```

## 部署作业平台

### 部署
```bash
helmfile -f base-blueking.yaml.gotmpl  -l seq=fourth sync
```

## 配置解析

### 客户端配置 hosts 解析

```bash
cd ${INSTALL_DIR:-~/bkce7.3-install}/blueking && ./scripts/dns-helper.sh $(ssh $(kubectl get pods -A -l app.kubernetes.io/name=ingress-nginx -o jsonpath='{.items[0].status.hostIP}') 'curl -s ip.sb')
```

### 配置中控机 DNS
请在中控机执行如下脚本更新 /etc/hosts 文件，可安全重复运行：
```bash
./scripts/dns-helper.sh lan | ./scripts/update-hosts-file.sh /etc/hosts /etc/hosts
```

## 初始化环境变量脚本

用户信息统一保存在 `~/.config/blueking/env.sh`，后续步骤通过 `source` 读取，避免重复输入。

> 提示：文件里包含明文密码，请只让当前用户可读（权限 600），不要提交到代码仓库。

登录名统一按 `^[A-Za-z][A-Za-z0-9_]{8}$` 随机生成（首字符为字母，其后 8 位字母/数字/下划线），避免使用可预测的固定账号名：

- default 租户第一个本地用户会被授权为超管，其登录名变量为 `BK_DEFAULT_SUPERUSER_LOGIN_NAME`；
- 服务间调用使用的虚拟用户登录名变量为 `BK_ADMIN_VIRTUAL_USER_LOGIN_NAME`，与 `custom.yaml` 中的 `bkAdminVirutalUser` 保持一致。

```bash
# 生成随机登录名：首字符为字母 + 8 位字母/数字/下划线
gen_login_name () { printf '%s%s' "$(tr -cd 'a-z' < /dev/urandom | head -c 1)" "$(tr -cd 'a-zA-Z0-9' < /dev/urandom | head -c 8)"; }

BK_DEFAULT_SUPERUSER_LOGIN_NAME="$(gen_login_name)"
# 生成 16 位随机密码：12 位随机字母数字 + 注入小写字母、数字和特殊字符（@#），整体打乱顺序，满足平台密码策略
BK_DEFAULT_SUPERUSER_PASSWORD="$({ openssl rand -base64 48 | tr -dc 'a-zA-Z0-9' | head -c 12; printf '%s' 'a9@#'; } | fold -w1 | shuf | tr -d '\n')"
# 虚拟用户登录名，沿用「配置全局 custom-values」步骤写入 custom.yaml 的值
BK_ADMIN_VIRTUAL_USER_LOGIN_NAME="$(yq e '.bkAdminVirutalUser' "$INSTALL_DIR/blueking/environments/default/custom.yaml")"

install -dv -m 700 ~/.config/blueking
# 用带引号的 heredoc 写入，密码里的 $、` 等特殊字符不会被展开
umask 077
cat > ~/.config/blueking/env.sh <<EOF
BK_DEFAULT_SUPERUSER_LOGIN_NAME=$(printf '%q' "$BK_DEFAULT_SUPERUSER_LOGIN_NAME")
BK_DEFAULT_SUPERUSER_PASSWORD=$(printf '%q' "$BK_DEFAULT_SUPERUSER_PASSWORD")
BK_ADMIN_VIRTUAL_USER_LOGIN_NAME=$(printf '%q' "$BK_ADMIN_VIRTUAL_USER_LOGIN_NAME")
EOF
chmod 600 ~/.config/blueking/env.sh
```

> 提示：`BK_DEFAULT_SUPERUSER_LOGIN_NAME` 是自动生成的，请把它连同密码一起记录下来，登录平台时需要使用。

后续使用时：

```bash
source ~/.config/blueking/env.sh
```

## 配置 default 租户数据源

**方式一：通过命令行初始化**

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
source ~/.config/blueking/env.sh   # 读取首个用户信息

kubectl -n blueking exec deploy/bkuser-web -c main -- python manage.py init_real_local_identity \
  --username="$BK_DEFAULT_SUPERUSER_LOGIN_NAME" --password="$BK_DEFAULT_SUPERUSER_PASSWORD"
```

执行完上述命令后，会在用户管理创建 `$BK_DEFAULT_SUPERUSER_LOGIN_NAME` 用户，并将其配置为用户管理管理员。

**方式二：通过页面初始化**

获取 default 租户管理员登录入口后页面访问输入账号即可
```bash
kubectl -n blueking exec deploy/bkuser-web -c main -- python manage.py get_builtin_management_login_url --tenant_id=default 2>/dev/null
```

idp 登录页面账号密码获取方式如下：
```bash
helm -n blueking get values bk-user -a | yq -o json | jq -r '"username: \(.bkuser.initialAdminUsername)\npassword: \(.bkuser.initialAdminPassword)"'
```

**配置本地数据源**

![bkuser-init-1](./assets/bkuser-init-1.png)

**登录设置**

![bkuser-init-2](./assets/bkuser-init-2.png)

建议将密码生成方式配置为固定，该租户下新增用户的密码固定为 `Bluking@2025`

![bkuser-init-3](./assets/bkuser-init-3.png)

配置租户管理员账号，用户名自行定义，该账号仅用于用户管理本身的数据维护

![bkuser-init-4](./assets/bkuser-init-4.png)

## 权限中心4.0同步组织架构

```bash
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- python manage.py sync_organization --tenant_id=default
```
预期出现
```
租户 default 组织架构同步完成：
  部门：新增 *，更新 *，删除 *
  用户：新增 *，更新 *，删除 *
  用户与部门关系：新增 *，更新 *，删除 *
```

## 记录管理员用户的 `BK_USERNAME` 变量

用户管理中的用户以 `BK_USERNAME`（即 `tenant_user_id`）作为唯一标识，与登录名（`LOGIN_NAME`）不是同一个值，可以通过 `LOGIN_NAME` 查询对应的 `BK_USERNAME`。

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
# 获取用户对应的 BK_USERNAME（即 tenant_user_id）
export BK_DEFAULT_SUPERUSER_BK_USERNAME=$(kubectl -n blueking exec deploy/bkuser-web -c main -- \
  python manage.py shell --no-startup -c "
from bkuser.apps.tenant.models import TenantUser
from bkuser.apps.data_source.constants import DataSourceTypeEnum
qs = TenantUser.objects.filter(
    tenant_id='default',
    data_source__type=DataSourceTypeEnum.REAL,
    data_source__owner_tenant_id='default',
    data_source_user__username='$BK_DEFAULT_SUPERUSER_LOGIN_NAME')
[print(u.id) for u in qs]
")

# 为空说明没查到，请确认已执行前面的初始化步骤、登录名填写一致
[ -n "$BK_DEFAULT_SUPERUSER_BK_USERNAME" ] || echo "ERROR: 未查到 $BK_DEFAULT_SUPERUSER_LOGIN_NAME 对应的 BK_USERNAME" >&2

# 存入环境变量文件
cat >> ~/.config/blueking/env.sh <<EOF
BK_DEFAULT_SUPERUSER_BK_USERNAME=$(printf '%q' "$BK_DEFAULT_SUPERUSER_BK_USERNAME")
EOF
```

> 提示：上面的查询只匹配方式一创建的本地数据源用户（`real`）。如果是用方式二在页面上初始化的管理员，数据源类型是 `builtin_management`，请把 `DataSourceTypeEnum.REAL` 换成 `DataSourceTypeEnum.BUILTIN_MANAGEMENT`。

### 记录虚拟用户的 `BK_USERNAME`

平台组件调用网关接口时使用的是 default 租户下的虚拟用户（登录名即 `BK_ADMIN_VIRTUAL_USER_LOGIN_NAME`），需要记录它对应的 `BK_USERNAME`（即 `tenant_user_id`）到变量 `BK_ADMIN_VIRTUAL_USER_BK_USERNAME`；数据平台等组件的配置会读取该变量。

```bash
source ~/.config/blueking/env.sh   # 读取 BK_ADMIN_VIRTUAL_USER_LOGIN_NAME

# 获取虚拟用户对应的 BK_USERNAME
export BK_ADMIN_VIRTUAL_USER_BK_USERNAME=$(./scripts/bk-admin.sh vuser uid "$BK_ADMIN_VIRTUAL_USER_LOGIN_NAME")

# 为空说明虚拟用户不存在，请先执行前面的 “创建虚拟用户” 步骤
[ -n "$BK_ADMIN_VIRTUAL_USER_BK_USERNAME" ] || echo "ERROR: 获取 $BK_ADMIN_VIRTUAL_USER_LOGIN_NAME 的 BK_USERNAME 失败，请确认已创建该虚拟用户" >&2

# 存入环境变量文件
cat >> ~/.config/blueking/env.sh <<EOF
BK_ADMIN_VIRTUAL_USER_BK_USERNAME=$(printf '%q' "$BK_ADMIN_VIRTUAL_USER_BK_USERNAME")
EOF

# 检查输出
cat ~/.config/blueking/env.sh
```

> 提示：`custom.yaml` 的 `bkAdminVirutalUser` 填的是虚拟用户的 **login_name**（即 `BK_ADMIN_VIRTUAL_USER_LOGIN_NAME`）；`BK_ADMIN_VIRTUAL_USER_BK_USERNAME` 只用于授权和数据平台（bkbase）等组件的配置。两者来自同一个虚拟用户，不要混用。

### 授权虚拟用户超管权限

```bash
./scripts/bk-admin.sh grant "$BK_ADMIN_VIRTUAL_USER_BK_USERNAME" iam4 super
```

## 给 default 租户下的管理员用户授权

管理员用户请根据自己环境修改

```bash
./scripts/bk-admin.sh grant ${BK_DEFAULT_SUPERUSER_BK_USERNAME} iam4 super # 授权权限中心超级管理员
./scripts/bk-admin.sh su ${BK_DEFAULT_SUPERUSER_BK_USERNAME} paas # 授权开发者中心管理员
./scripts/bk-admin.sh su ${BK_DEFAULT_SUPERUSER_BK_USERNAME} bkrepo # 授权制品库
./scripts/bk-admin.sh grant ${BK_DEFAULT_SUPERUSER_BK_USERNAME} gw ALL # 授权 API 网关
# 可选：授予全部接入系统的系统管理员
./scripts/bk-admin.sh grant ${BK_DEFAULT_SUPERUSER_BK_USERNAME} iam4 system ALL
```

> `iam4` 支持 `super`（超级管理员，默认）与 `system <SYSTEM_ID>...|ALL`（接入系统的系统管理员）两个子命令。

## 上传 PaaS runtimes 到制品库

### 下载基础文件

```bash
bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 common

for v in 2.7.18 3.6.8 3.6.12 3.10.5 3.11.10; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -r paas3-1.6 python=$v
done
for v in 3.11.14 3.11.17 3.12.12 3.12.15 3.13.11 3.13.17 3.14.2 3.14.9 3.15.1;do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 python-heroku24=$v
done
# 这些pip同时提供py2和py3版本。
for v in 9.0.2 19.1.1 20.0.2 20.1.1 20.2.3 20.2.4 20.3.4; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -r paas3-1.6 pip-whl-py23=$v
done
# 这些pip仅提供py3版本。
for v in 21.3.1 22.0.4 22.1.2 22.2.2 22.3.1 23.0.1; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -r paas3-1.6 pip-whl=$v
done

bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 uv

for v in 10.10.0 12.16.3 14.16.1 16.16.0 22.23.4 24.22.1 26.12.1; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -r paas3-1.6 node=$v
done

for v in 1.12.17 1.17.10 1.18.6 1.19.1 1.20.14 1.22.3 1.22.12 1.23.8 1.23.12 1.24.2 1.24.10 1.24.13 1.25.4 1.25.14 1.26.10 1.27.3; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 go=$v
done

# 下载python开发框架模板
bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 pysdk
# 下载node开发框架模板
bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 nodesdk
# 下载golang开发框架模板
bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 gosdk
```

### 上传文件

在 **中控机** 执行如下命令上传文件到制品库 `bkpaas` 项目下。
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
# 从 bk-repo secret中的 BLOBSTORE_BKREPO_CONFIG 变量读取账户信息并设置变量 PROJECT ENDPOINT USERNAME PASSWORD
source <(kubectl get secret -n blueking bkpaas3-apiserver-bkrepo-envs -o json | jq -r '.data.BLOBSTORE_BKREPO_CONFIG|@base64d|gsub(", ";"\n")|gsub("[{}]";"")')
# 搜索文件列表上传
while read filepath; do
  bucket="${filepath#../paas-runtimes/}"
  bucket="${bucket%%/*}"
  remote="/${filepath#../paas-runtimes/*/}"
  remote="${remote%/*}/"
  scripts/bkrepo_tool.sh -u "$USERNAME" -p "$PASSWORD" -P "$PROJECT" -i "$ENDPOINT/generic" -n "$bucket" -X PUT -O -R "$remote" -T "$filepath"
  sleep 1
done < <(find ../paas-runtimes/ -mindepth 2 -type f)
```

## 部署 SaaS

### 配置 node DNS

需要确保 node 能正常访问蓝鲸制品库的 Docker Registry 服务（入口域名为前面章节中配置的 `docker.$BK_DOMAIN`）。

一般配置 DNS 系统，或者修改 node 的 `/etc/hosts` 文件实现域名解析。

因为 node 内都使用 服务 IP 访问，所以域名指向 ingress 的 Cluster IP。

在中控机执行命令显示 hosts 项：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
IP1=$(kubectl get svc -A -l app.kubernetes.io/instance=ingress-nginx -o jsonpath='{.items[0].spec.clusterIP}')
kubectl get nodes -o=yaml | yq .items[].status.addresses[0].address | xargs -i ssh {} "echo -e \"$IP1 docker.$BK_DOMAIN\n$IP1 bkrepo.$BK_DOMAIN\" >> /etc/hosts"
```

### 可选：忽略 containerd 的 https 证书检查

>** 如果环境为 https，可忽略该步骤**

在 **中控机** 执行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
# 取全部 node 的ip，包括master
all_nodes="$(kubectl get nodes -o jsonpath='{.items[*].status.addresses[?(@.type=="InternalIP")].address}')"
# 从自定义配置中提取, 也可自行赋值
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml) 
# bkrepo-docker 服务入口
bkrepo_docker_fqdn="docker.$BK_DOMAIN"
for ip in $all_nodes; do
  ssh -n "$ip" "cd /root/bcs-ops && ./k8s/insecure_registry.sh -c containerd -a $bkrepo_docker_fqdn"
done

# 重启containerd 
kubectl get nodes -o=yaml | yq .items[].status.addresses[0].address | xargs -i ssh {} 'systemctl daemon-reload'
kubectl get nodes -o=yaml | yq .items[].status.addresses[0].address | xargs -i ssh {} 'systemctl restart containerd'
```

### 消息通知中心

> 这里需要提前将 `bk_notice` 的包放置部署 saas 目录(`$INSTALL_DIR/saas`)并改名为 `bk_notice.tgz`

```bash
mkdir -v $INSTALL_DIR/saas # 创建目录

cd $INSTALL_DIR/blueking
./scripts/setup_bkce7.sh  -i notice
```

注意：如果为 https 环境，则需要到开发者中心页面修改消息通知中心环境变量 `BKAPP_APIGW_API_HOST` 以及 `BKAPP_CSRF_TRUSTED_ORIGINS` 的 scheme。

### 部署蓝鲸配置平台

> 这里需要提前将包放置部署 saas 目录(`$INSTALL_DIR/saas`)并命名为 `bk_cmdb_saas.tgz`

```bash
mkdir -v $INSTALL_DIR/saas # 创建目录
```
部署
```bash
cd $INSTALL_DIR/blueking
./scripts/setup_bkce7.sh -i bk_cmdb_saas
```

### 标准运维

> 这里需要提前将包放置部署 saas 目录(`$INSTALL_DIR/saas`)并改名为 `bk_sops.tgz`

```bash
cd $INSTALL_DIR/blueking
./scripts/setup_bkce7.sh -i sops
```

### IT 服务管理中心

> 这里需要提前将 `cw_aitsm` 包放置部署 saas 目录并改名为 `cw_aitsm.tgz`

部署
```bash
cd $INSTALL_DIR/blueking
./scripts/setup_bkce7.sh -i cw_aitsm
```

同步 default 租户用户数据
```bash
./scripts/bk-admin.sh flush user
```

> 蓝鲸 7.3 默认使用 IT 服务管理中心（`cw_aitsm`）。如需继续使用旧版流程服务（`bk_itsm`），可自行安装。

#### API 网关初始化 ITSM 资源

```bash
kubectl -n blueking exec deploy/bk-apigateway-dashboard -c bk-apigateway-dashboard -- python manage.py register_to_itsm
```

#### ITSM 导入审批流程

```bash
# 单租户模式不需要 --tenant_id
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- \
  /usr/local/bin/python manage.py init_tenant_approval_process
```

### 授权 saas 管理员权限

```bash
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" bkapp bk_cmdb_saas bk_sops cw_aitsm bk_notice

# 虚拟用户同样需要这些应用的使用权限，否则服务间调用会 403
./scripts/bk-admin.sh grant "$BK_ADMIN_VIRTUAL_USER_BK_USERNAME" bkapp bk_cmdb_saas bk_sops cw_aitsm bk_notice
```
也可以进入页面  `https://bkpaas.${BK_DOMAIN}/backend/admin42/applications/` ， 手动授权

### 配置桌面应用

```bash
./scripts/add_user_desktop_app.sh -u $BK_DEFAULT_SUPERUSER_BK_USERNAME -a 'bk_sops,cw_aitsm,bk_cmdb_saas,bk_notice' # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_sops,cw_aitsm,bk_cmdb_saas,bk_notice' # 默认应用
```

## 部署节点管理

目前还需要两个节点管理并存，监控日志还未完全对接节点管理3.0。

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-nodeman sync

./scripts/add_user_desktop_app.sh -u $BK_DEFAULT_SUPERUSER_BK_USERNAME -a 'bk_job,bk_nodeman'  # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_job,bk_nodeman' # 添加默认图标
```

## 部署节点管理3.0

### 注册 gse 消息槽

获取 gse slot
```bash
kubectl -n blueking exec deploy/bk-apigateway-dashboard -- curl -s http://bk-gse-cluster:28808/api/v2/cluster/service/register/slot -d '{"bk_plugin_name":"bk-nodemgr-relay","http_callback":"http://bk-nodemgr-backend:28104/api/v3/proxy","remark":"bknodemgr relay slot"}'
```
输出结果参考如下：
```
{"code":0,"message":"success","data":{"slot_id":**,"token":"TOKEN-***"}}
# 命令执行后，也可以到 zk 里面获取对应 token，路径为： `/gse/v2/resource/slot/<slot_id>` 。
```
配置 gse slot
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
touch environments/default/bknodemgr-custom-values.yaml.gotmpl
nodemgrGseSlotId=""
nodemgrGseSlotToken=""
yq -i "
  .backend.config.gse.pluginSlotID=$nodemgrGseSlotId |
  .backend.config.gse.pluginSlotToken=\"$nodemgrGseSlotToken\"
" environments/default/bknodemgr-custom-values.yaml.gotmpl
# 检查结果
yq ".backend.config.gse" environments/default/bknodemgr-custom-values.yaml.gotmpl
```

### 配置默认直连网络单元

参考文档：[新环境配置默认直连网络单元（defaultDirectUnit）](https://github.com/TencentBlueKing/bk-nodemgr/blob/master/docs/operation/installation/default_direct_unit.md#%E6%96%B0%E7%8E%AF%E5%A2%83%E9%85%8D%E7%BD%AE%E9%BB%98%E8%AE%A4%E7%9B%B4%E8%BF%9E%E7%BD%91%E7%BB%9C%E5%8D%95%E5%85%83defaultdirectunit)

新环境安装时，如果**默认管控区域（id=0）内存在可直接访问管控面的节点**（即节点与 GSE 接入层之间没有网络隔离），需要在默认管控区域下提供一个**直连网络单元**（`is_direct=true`），否则默认管控区域内的 Agent 安装与管控通道建立会失败。

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
touch ./environments/default/bknodemgr-custom-values.yaml.gotmpl
export BK_GSE_TASK_IP=$(kubectl get pod -A -l app=gse-cluster -o jsonpath='{.items[0].status.hostIP}')
export BK_GSE_FILE_IP=$(kubectl get pod -A -l app=gse-file    -o jsonpath='{.items[0].status.hostIP}')
export BK_GSE_DATA_IP=$(kubectl get pod -A -l app=gse-data    -o jsonpath='{.items[0].status.hostIP}')
yq e -i '
  .backend.config.networkUnit.defaultDirectUnit.enabled = true |
  .backend.config.networkUnit.defaultDirectUnit.name = "default" |
  .backend.config.networkUnit.defaultDirectUnit.clusterEndpoints = [ strenv(BK_GSE_TASK_IP) + ":28668" ] |
  .backend.config.networkUnit.defaultDirectUnit.fileEndpoints    = [ strenv(BK_GSE_FILE_IP) + ":28925" ] |
  .backend.config.networkUnit.defaultDirectUnit.dataEndpoints    = [ strenv(BK_GSE_DATA_IP) + ":28625" ]
' ./environments/default/bknodemgr-custom-values.yaml.gotmpl

# 检查输出
yq '.backend.config.networkUnit.defaultDirectUnit' ./environments/default/bknodemgr-custom-values.yaml.gotmpl
```

预期输出：
```
enabled: true
name: "default"
clusterEndpoints:
  - 10.0.0.x:28668
fileEndpoints:
  - 10.0.0.x:28925
dataEndpoints:
  - 10.0.0.x:28625
```

### 部署

```bash
helmfile -f base-blueking.yaml.gotmpl  -l name=bk-nodemgr sync

./scripts/add_user_desktop_app.sh -u $BK_DEFAULT_SUPERUSER_BK_USERNAME -a 'bk_nodemgr'  # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_nodemgr' # 添加默认图标
```

### 绑定 bk-nodemgr-file 所在主机（可选）

节点管理的文件服务（`bk-nodemgr-file`）默认使用宿主机网络（`file.hostNetwork: true`）：对外下载地址取自 Pod 所在节点的 IP（`file.config.infoServer.bindIP` 中的 `__ADVERTISE_IPV4__`，下载端口 28203）。

`file.config.mountHostDir`（默认 `/data/bk-nodemgr-file-mount/`）是**母机上的文件缓存目录**，会被挂载到 Pod 里。当前默认启用 bkrepo 模式（`file.config.repo` 指向 `bkrepo.$BK_DOMAIN`），组件包的最终文件存储在 bkrepo 中；`file` 会根据本机是否存在对应的插件包缓存，决定直接返回还是回源 bkrepo 拉取。

因此 Pod 漂移到其它节点时，主要影响是**下载地址会跟着节点 IP 变化**（已发出去的安装脚本里的 IP 失效），而缓存目录丢失不会导致组件包丢失——文件会按需从 bkrepo 重新拉取。

集群节点较多、开启了节点伸缩，或希望组件包下载流量固定走某台机器时，建议把它固定到指定节点，做法与「绑定 bk-gse 所在主机」一致：

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
# 取 bk-nodemgr-file 当前所在节点；也可以直接填入希望固定的节点名（kubectl get node 查看）
node_nodemgr_file=$(kubectl get pod -A -l app=nodemgr-file -o jsonpath='{.items[0].spec.nodeName}')

touch environments/default/bknodemgr-custom-values.yaml.gotmpl
yq -i ".file.nodeSelector = {\"kubernetes.io/hostname\": \"$node_nodemgr_file\"}" environments/default/bknodemgr-custom-values.yaml.gotmpl

# 检查输出
yq ".file.nodeSelector" environments/default/bknodemgr-custom-values.yaml.gotmpl

# 重新部署生效，并确认 Pod 已落在目标节点
helmfile -f base-blueking.yaml.gotmpl  -l name=bk-nodemgr apply
kubectl get pod -A -l app=nodemgr-file -o wide
```

> 说明：
> - `bknodemgr-custom-values.yaml.gotmpl` 中已有 gse 消息槽、直连网络单元等配置，`yq -i` 只追加 `file.nodeSelector`，不会覆盖已有内容。
> - `file.nodeSelector` 会与顶层 `nodeSelector` 合并，因此固定的节点还需满足其它已配置的节点约束（例如 `kubernetes.io/os=linux`）。
> - 需要更换节点时，重新执行一遍上述命令即可。缓存目录是宿主机目录（`file.config.mountHostDir`），不会跟随 Pod 迁移；由于它只是缓存、原件在 bkrepo，换节点后组件包会按需回源拉取，**不需要重新上传**。仍建议在后面的「上传各类组件包」之前完成固定，避免切换后首批下载变慢。

### 网关授权

```bash
./scripts/bk-admin.sh grant $BK_DEFAULT_SUPERUSER_BK_USERNAME gw ALL
```

### 上传各类组件包

节点管理（bk_nodeman）部署后，需要先上传 Agent、Server(Proxy) 及 各类插件包。然后给 k8s 集群安装 Agent，实现纳管。

获取组件包

```bash
bkdl-7-devel.sh -ur latest gse_agent gse_proxy bkmonitorbeat bkunifylogbeat bk-collector bk-nodemgr-relay
```

> 不要再用 `nm_gse_full` 这一组：它会带上旧的插件合集包（`gse_plugins_freq.tgz`、`gse_plugins_extra.tgz`），而 7.3 的节点管理（`bk-nodemgr`）已不支持上传这类合集包，逐个指定上面的包即可。即使 `gse2/plugins/` 下还存在这些包，`setup_bkce7.sh` 在上传时也会跳过它们。

上传包
```bash
./scripts/setup_bkce7.sh -u nodemgr_packages
```

预期输出：
```
============================================================
summary: 9 success, 0 failed
successful files:
  - /bk-nodemgr/file/packages/cert/cert.nfVzU3.tgz
  - /bk-nodemgr/file/packages/bintool/bintool.tgz
  - /bk-nodemgr/file/packages/bintool/plugin_bintool.tgz
  - /bk-nodemgr/file/packages/agent/gse_clients.tgz
  - /bk-nodemgr/file/packages/server/gse_proxy.tgz
  - /bk-nodemgr/file/packages/plugin-v2/bk-collector.tgz
  - /bk-nodemgr/file/packages/plugin-v2/bkmonitorbeat.tgz
  - /bk-nodemgr/file/packages/plugin-v2/bkunifylogbeat.tgz
  - /bk-nodemgr/file/packages/plugin-v3/bk-nodemgr-relay.tgz
failed files:
============================================================
2026-09-23/18:42:19 [INFO] uploaded new gse packages (agent/proxy/plugin/cert)
```

### 访问

需要配置域名 `nodemgr.$BK_DOMAIN` ，操作步骤已经并入《部署步骤详解 —— 后台》文档的 “[配置用户侧的 DNS](manual-install-bkce.md#hosts-in-user-pc)” 章节。

配置成功后，即可在桌面打开 “节点管理3.0” 应用了。

### 安装 Agent

直接到节点管理3.0首页安装即可，无需再额外配置接入点。

## 部署消息通知渠道（可选）

部署
```bash
cd $INSTALL_DIR/blueking
helmfile -f 06-bkcmsi.yaml.gotmpl sync
```

### 初始化通知渠道

- cmsi 部署后需要初始化四个通知渠道：`mail, sms, voice, weixin`

初始化命令参考如下：
```bash
# 语音
./scripts/bk-admin.sh cmsi voice '{"qcloud_app_id": "sss", "qcloud_app_key": "ssss"}'
# 企业微信
./scripts/bk-admin.sh cmsi weixin '{"corp_id": "sss", "to_user": "", "wx_type": "qy", "agent_id": "4", "wx_token": "", "wx_app_id": "", "wx_secret": "", "corp_secret": "sss", "wx_template_id": ""}'
# 短信
./scripts/bk-admin.sh cmsi sms '{"qcloud_app_id": "ss", "qcloud_app_key": "ss", "qcloud_sms_sign": "【腾讯蓝鲸】"}'
# 邮件
./scripts/bk-admin.sh cmsi mail '{"smtp_pwd": "ss", "smtp_host": "smtp.exmail.qq.com", "smtp_port": 465, "smtp_user": "bk_sender@bktencent.com", "mail_sender": "bk_sender@bktencent.com", "smtp_usessl": True, "smtp_usetls": ""}'
```

# 部署容器管理套餐

## 确认 storageClass

在 **中控机** 检查当前 k8s 集群所使用的存储：
```bash
kubectl get sc
```
预期输出为：
```
NAME                      PROVISIONER                    RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
local-storage (default)   kubernetes.io/no-provisioner   Delete          WaitForFirstConsumer   false                  3d21h
```
如果输出的名称不是 `local-storage`，则需通过创建 `custom.yaml` 实现修改：
```bash
cd $INSTALL_DIR/blueking/
cat <<EOF >> environments/default/custom.yaml
bcs:
  storageClass: 填写上面的查询到的名称
EOF
```
## 配置 coredns

容器管理平台 会在 pod 内请求 蓝鲸制品库 提供的 helm 及 docker 仓库，需确保 coredns 配置正确。
在 **中控机** 执行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
IP1=$(kubectl get svc -A -l app.kubernetes.io/instance=ingress-nginx -o jsonpath='{.items[0].spec.clusterIP}')
./scripts/control_coredns.sh update "$IP1" bcs.$BK_DOMAIN bcs-api.$BK_DOMAIN docker.$BK_DOMAIN helm.$BK_DOMAIN
./scripts/control_coredns.sh list  # 检查添加的记录。
```

## 部署
```bash
helmfile -f 03-bcs.yaml.gotmpl sync

./scripts/add_user_desktop_app.sh -u $BK_DEFAULT_SUPERUSER_BK_USERNAME -a 'bk_bcs' # 现有用户添加桌面应用
./scripts/set_desktop_default_app.sh -a 'bk_bcs' # 默认应用
```

## 权限中心授权管理员

参考 [权限中心授权管理员](#权限中心授权管理员)


注：如果没有出现容器管理平台，等待 5~10 分钟再刷新看看


## 授权网关权限

```bash
./scripts/bk-admin.sh grant ${BK_DEFAULT_SUPERUSER_BK_USERNAME} gw ALL # 授权 API 网关
```

# 下一步

继续部署（可并行）：
- [部署监控日志套餐](./install-co-suite.md)（建议先部署容器管理平台）
- [部署持续集成套餐](./install-ci-suite.md)

等监控平台部署完毕后，可以 [启动蓝鲸 API 测试工具](helloworld)。（TODO）
在部署期间，可以在文档中心查看产品文档。