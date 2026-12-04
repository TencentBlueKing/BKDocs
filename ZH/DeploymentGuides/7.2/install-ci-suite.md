蓝鲸持续集成套餐包含“蓝盾”（流水线）平台和“代码检查”系统。使用“蓝盾”作为主入口。

<a id="install-ci" name="install-ci"></a>

# 部署蓝盾平台

## 检查依赖

### 流程服务
新的 RBAC 权限方案由 **权限中心** 提供能力支撑，会调用 **流程服务** 处理权限单据，请提前安装。

## 配置 coredns

在 **中控机** 执行：
``` bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
IP1=$(kubectl get svc -A -l app.kubernetes.io/instance=ingress-nginx -o jsonpath='{.items[0].spec.clusterIP}')
./scripts/control_coredns.sh update "$IP1" devops.$BK_DOMAIN
./scripts/control_coredns.sh list  # 检查添加的记录。
```

## 启用 JWT
>**注意**
>
>本功能在 `bk-ci-3.0.15-alpha.1` 引入，并随 `7.2.12` 发布 `3.0.15-alpha.4`。可查阅 [单产品更新索引](update.md) 获取最新版本号。

对蓝盾网关及所有微服务启用 JWT 认证，可以避免来自构建机或者内网其他来源的攻击。

请在 **中控机** 执行：
``` bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
bkci_custom_values=./environments/default/bkci/bkci-custom-values.yaml.gotmpl
touch "$bkci_custom_values"
yq -i '.config.bkCiJwtEnable=True' "$bkci_custom_values"
# 如果没有配置rsa private key，则重新生成覆盖。
if [ null = "$(yq e '.config.bkCiJwtRsaPrivateKey' "$bkci_custom_values")" ]; then
  # 原始的RSA私钥，需要为PKCS#8封装。基于私钥生成公钥。
  rsa_private_key=$(openssl genrsa 2048 | openssl pkcs8 -nocrypt -topk8)
  rsa_public_key=$(openssl rsa -pubout <<< "$rsa_private_key")
  # 提取key正文并移除换行。
  rsa_pri_cc=$(awk -v ORS="" '!/^-/' <<< "$rsa_private_key")
  rsa_pub_cc=$(awk -v ORS="" '!/^-/' <<< "$rsa_public_key")
  # yq修改配置文件。
  yq -i ".config.bkCiJwtRsaPrivateKey=\"$rsa_pri_cc\"|.config.bkCiJwtRsaPublicKey=\"$rsa_pub_cc\"" "$bkci_custom_values"
else echo "SKIP: .config.bkCiJwtRsaPrivateKey exist, will not overwrite."
fi
```

## 隔离构建容器
默认情况下，蓝盾构建 Pod 位于 bk-ci release 所在的 namespace。

通过 Kubernetes 的 **命名空间（Namespace）**机制，可在同一集群内实现构建机与蓝盾服务之间的基础隔离。

如果资源足够，也可以考虑文末 “蓝盾优化项” 中的 “使用独立的构建集群” 方案。

请在 **中控机** 执行：
``` bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
# 提前创建namespace
kubectl create namespace bkci-build
bkci_custom_values=./environments/default/bkci/bkci-custom-values.yaml.gotmpl
yq -i '.kubernetes-manager.kubernetesManager.builderNamespace="bkci-build"' "$bkci_custom_values"
```

>**提醒**
>
>如需清理以前放在 `blueking` ns 下的构建容器，可以执行如下命令查看： `kubectl get deployments -n blueking -l "bkci.dispatch.kubenetes/core,bkci.dispatch.kubenetes/watch-task"`。确认可清理后，把 `get` 替换为 `delete` 即可。

## 禁用编译加速

编译加速暂未开放，禁用相关对接功能。

请在 **中控机** 执行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
bkci_custom_values=./environments/default/bkci/bkci-custom-values.yaml.gotmpl
yq -i '.turbo.enabled=false | .init.turbo=false | .init.plugin.enabled=false' "$bkci_custom_values"
```

## 配置加密

蓝盾会把凭证、证书、流水线回调、制品库 Token 等敏感数据用 AES 密钥加密后存入数据库。请在部署前生成自己的随机密钥，不要沿用默认值。

请在 **中控机** 执行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
bkci_custom_values=./environments/default/bkci/bkci-custom-values.yaml.gotmpl
touch "$bkci_custom_values"

bkCiStoreAesKey=$(openssl rand -base64 32 | LC_ALL=C tr -dc 'A-Za-z0-9!@#$%^&*()_+{}|:<>?~' | head -c 16)
bkCiTicketCertAesKey=$(openssl rand -base64 32 | LC_ALL=C tr -dc 'A-Za-z0-9!@#$%^&*()_+{}|:<>?~' | head -c 16)
bkCiTicketCredentialAesKey=$(openssl rand -base64 32 | LC_ALL=C tr -dc 'A-Za-z0-9!@#$%^&*()_+{}|:<>?~' | head -c 16)
bkCiEnvironmentBatchInstallAesKey=$(openssl rand -base64 32)
bkCiProcessCallbackAesKey=$(openssl rand -base64 32 | LC_ALL=C tr -dc 'A-Za-z0-9!@#$%^&*()_+{}|:<>?~' | head -c 16)
bkCiRepositoryAesGit=$(openssl rand -base64 32 | LC_ALL=C tr -dc 'A-Za-z0-9!@#$%^&*()_+{}|:<>?~' | head -c 16)
bkCiRepositoryAesGithub=$(openssl rand -base64 32 | LC_ALL=C tr -dc 'A-Za-z0-9!@#$%^&*()_+{}|:<>?~' | head -c 16)

yq -i "
  .config.bkCiStoreAesKey = \"$bkCiStoreAesKey\" |
  .config.bkCiTicketCertAesKey = \"$bkCiTicketCertAesKey\" |
  .config.bkCiTicketCredentialAesKey = \"$bkCiTicketCredentialAesKey\" |
  .config.bkCiEnvironmentBatchInstallAesKey = \"$bkCiEnvironmentBatchInstallAesKey\" |
  .config.bkCiProcessCallbackAesKey = \"$bkCiProcessCallbackAesKey\" |
  .config.bkCiRepositoryAesGit = \"$bkCiRepositoryAesGit\" |
  .config.bkCiRepositoryAesGithub = \"$bkCiRepositoryAesGithub\"
" "$bkci_custom_values"
```

检查配置
```bash
yq -e '
  (.config.bkCiStoreAesKey                      | length > 0) and
  (.config.bkCiTicketCertAesKey                  | length > 0) and
  (.config.bkCiTicketCredentialAesKey            | length > 0) and
  (.config.bkCiEnvironmentBatchInstallAesKey     | length > 0) and
  (.config.bkCiProcessCallbackAesKey             | length > 0) and
  (.config.bkCiRepositoryAesGit                  | length > 0) and
  (.config.bkCiRepositoryAesGithub               | length > 0)
' "$bkci_custom_values" >/dev/null \
  && echo "INFO: 7个关键配置校验通过" \
  || { echo "ERROR: 存在空字段，请检查 environments/default/bkci/bkci-custom-values.yaml.gotmpl" >&2; }
```

>**提示**
>
>上述密钥一经部署请不要随意变更：数据库中的敏感数据是用它们加密的，换成不同的密钥后将无法解密。需要更换时，请参照对应版本的升级文档执行密钥轮转。

## 部署蓝盾
请在 **中控机** 执行：
``` bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
helmfile -f 03-bkci.yaml.gotmpl sync  # 部署
# 在admin桌面添加应用，也可以登录后手动添加。如果未曾打开过桌面，则会提示 user(admin) not exists，可忽略。
scripts/add_user_desktop_app.sh -u "admin" -a "bk_ci"
# 设为默认应用。
scripts/set_desktop_default_app.sh -a "bk_ci"
```
部署需 5 ~ 10 分钟。上述命令结束后，可在中控机检查所有 Pod 是否正常：
``` bash
kubectl get pod -A | grep bk-ci
```

>**提示**
>
>**如果部署期间出错，请先查阅 《[部署问题排查](troubles/deploy-helm.md)》文档。**
>
>问题解决后，可重新执行 `helmfile` 命令。

## 注册默认构建镜像
我们提供了 `bkci/ci` 镜像用于提供构建环境。为了加速镜像下载过程，可以修改镜像地址为 `hub.bktencent.com/bkci/ci`，或者为你自己托管的内网 registry。

先检查数据库有没有历史数据：
``` bash
kubectl exec -it -n blueking bk-ci-mysql-0 -- /bin/bash -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -u root -e "USE devops_ci_store; SELECT IMAGE_NAME,IMAGE_CODE,IMAGE_REPO_NAME FROM T_IMAGE WHERE IMAGE_CODE = \"bkci\" ;"'
```
请根据结果进行操作：
* 如果有显示镜像数据，可以修改镜像地址为蓝鲸国内仓库，也可改为你已经缓存在内网的镜像：
  ``` bash
  kubectl exec -it -n blueking bk-ci-mysql-0 -- /bin/bash -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -u root -e "USE devops_ci_store; UPDATE  T_IMAGE SET IMAGE_REPO_NAME=\"hub.bktencent.com/bkci/ci\" WHERE IMAGE_CODE = \"bkci\" ;"'
  ```
  然后重新查询数据库，可以看到 `IMAGE_REPO_NAME` 列已经更新。
* 如果没有镜像，可以新增：
  ``` bash
  cd $INSTALL_DIR/blueking/
  bkCiJwtRsaPrivateKey=$(yq .config.bkCiJwtRsaPrivateKey environments/default/bkci/bkci-custom-values.yaml.gotmpl)
  JWT_TOKEN=$(kubectl -n blueking exec deploy/bk-ci-bk-ci-auth -c auth -- bash /data/workspace/scripts/bk-ci-gen-jwt-token.sh $bkCiJwtRsaPrivateKey 'init-iam')
  kubectl exec -n blueking deploy/bk-ci-bk-ci-store -- \
    curl -vs http://bk-ci-bk-ci-store.blueking.svc.cluster.local/api/op/market/image/init -X POST \
      -H "X-DEVOPS-JWT-TOKEN: $JWT_TOKEN" -H 'X-DEVOPS-UID: admin' -H 'Content-type: application/json' -d '{"imageCode":"bkci","imageName":"bkci","imageRepo":"hub.bktencent.com/bkci/ci","projectCode":"demo","userId":"admin"}' | jq .
  ```
  >**提示**
  >
  >当你单独卸载蓝盾重装后，可能出现查询镜像为空，但是新增镜像时报错 `{ status: 400, message: "权限中心创建项目失败" }` 的情况。这是因为权限中心存在蓝盾 `demo` 项目的数据所致，我们后续会优化蓝盾单独卸载的文档。请先手动新建项目，并修改上述代码中 `projectCode` 字段的值。

## 对接制品库
蓝盾依靠蓝鲸制品库来提供流水线仓库和自定义仓库，需要调整制品库的认证模式。

当 `bk-ci` release 成功启动后，我们开始配置蓝鲸制品库，并注册到蓝盾中。

### 修改 bk-repo custom values
请在 **中控机** 执行：
``` bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
case $(yq e '.auth.config.realm' environments/default/bkrepo-custom-values.yaml.gotmpl 2>/dev/null) in
  null|"")
    tee -a environments/default/bkrepo-custom-values.yaml.gotmpl <<< $'auth:\n  config:\n    realm: devops'
  ;;
  devops)
    echo "environments/default/bkrepo-custom-values.yaml.gotmpl 中配置了 .auth.config.realm=devops, 无需修改."
  ;;
  *)
    echo "environments/default/bkrepo-custom-values.yaml.gotmpl 中配置了 .auth.config.realm 为其他值, 请手动修改值为 devops."
  ;;
esac
```

修改成功后，继续在工作目录执行如下命令使修改生效：
``` bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-repo apply
```

### 检查配置是否生效
检查 release 生效的 values 和 configmap 是否重新渲染。

请在 **中控机** 执行：
``` bash
helm get values -n blueking bk-repo | yq e '.auth.config.realm' - ;\
kubectl get cm -n blueking bk-repo-bkrepo-auth -o json | jq -r '.data."application.yml"' | yq e '.auth.realm' -
```
预期 2 条命令均显示 `devops`。如果任意配置没有生效，请检查上述 helmfile 命令的输出是否正常。

### 重启 bk-repo auth 微服务
因为 deployment 没有变动，所以不会自动重启，此处需要单独重启：
``` bash
kubectl rollout restart deployment -n blueking bk-repo-bkrepo-auth
```

### 在蓝盾中注册制品库
请在 **中控机** 执行：
``` bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
JWT_TOKEN=$(kubectl -n blueking exec deploy/bk-ci-bk-ci-auth -c auth -- bash /data/workspace/scripts/bk-ci-gen-jwt-token.sh $bkCiJwtRsaPrivateKey 'init-iam')
# 向project微服务注册制品库
kubectl exec -i -n blueking deploy/bk-ci-bk-ci-project -- curl -sS -X PUT -H 'Content-Type: application/json' -H "X-DEVOPS-JWT-TOKEN: $JWT_TOKEN" -H 'Accept: application/json' -H 'X-DEVOPS-UID: admin' -d "{\"showProjectList\":true,\"showNav\":true,\"status\":\"ok\",\"deleted\":false,\"iframeUrl\":\"//bkrepo.$BK_DOMAIN/ui/\"}" "http://bk-ci-bk-ci-project.blueking.svc.cluster.local/api/op/services/update/Repo"
```

## 流水线插件
蓝鲸精选了一批流水线插件，可以提供更多的能力。更多插件请探索 https://github.com/orgs/TencentBlueKing/repositories?q=ci 。

### 插件信息表
容器化环境中无法直接通过 作业平台 传输文件，故暂未提供对接 作业平台 的插件。相关改造计划请关注： https://github.com/TencentBlueKing/bk-ci/issues/9450

| 代号（atomCode） | 插件名称 | 描述 |
|--|--|--|
| uploadArtifact | 归档构件 | 本插件将构建机本地的文件归档至流水线仓库或自定义仓库，对产出物进行归档 |
| uploadReport | 归档报告 | 可将构建机上的 html 报告归档，同时发送邮件出来 |
| downloadArtifact | 拉取构件 | 将制品库中的文件拉取到构建机上，支持拉取流水线仓库或自定义仓库 |
| checkout | Checkout | checkout 插件为蓝盾平台提供基本的 git 拉取操作，可以拉取所有的 git 仓库 |
| run | RunScript | Execute the script plugin. Support cross-system use. |
| sendEmail | sendEmail | Send email to any one |
| SubPipelineExec | 子流水线调用 | 以同步/异步的方式启动运行指定的项目下的流水线 |
| AcrossProjectDistribution | 跨项目推送构件 | 跨项目上传构件至其他项目自定义仓库 |
| CodeCCCheckAtom | CodeCC 代码检查 | 支持 Linux、MacOS、Windows 系统下执行所有 CodeCC 代码检查工具，包括代码缺陷（bkcheck 等）、安全漏洞（敏感信息、高危组件等）、代码规范（CppLint、CheckStyle 等）、圈复杂度、重复率等。 |

### 下载插件
请在 **中控机** 执行：
``` bash
bkdl-7.2-stable.sh -ur latest ci-plugins
```

### 上传插件
此操作只能新建插件，每个插件只能上传一次，如果重复执行会报错 `{status": 2100001, "message": "系统内部繁忙，请稍后再试", …}`。

后续如需更新插件，请访问 “蓝盾” —— “研发商店” —— “工作台” 界面，在列表中找到对应插件选择 “升级” 操作。

请在 **中控机** 执行：
``` bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
JWT_TOKEN=$(kubectl -n blueking exec deploy/bk-ci-bk-ci-auth -c auth -- bash /data/workspace/scripts/bk-ci-gen-jwt-token.sh $bkCiJwtRsaPrivateKey 'init-iam')
for f in ../ci-plugins/*.zip; do
  atom="${f##*/}"
  atom=${atom%.zip}
  echo >&2 "upload $atom from $f"
  kubectl exec -i -n blueking deploy/bk-ci-bk-ci-store -- \
    curl -s \
      http://bk-ci-bk-ci-store.blueking.svc.cluster.local/api/op/pipeline/atom/deploy/"?publisher=admin" \
      -H "X-DEVOPS-JWT-TOKEN: $JWT_TOKEN" -H 'X-DEVOPS-UID: admin' -F atomCode=$atom -F file=@- < "$f" | jq .
  # 设置为默认插件，全部项目可见。
  kubectl exec -n blueking deploy/bk-ci-bk-ci-store -- \
    curl -s http://bk-ci-bk-ci-store.blueking.svc.cluster.local/api/op/pipeline/atom/default/atomCodes/$atom \
      -H "X-DEVOPS-JWT-TOKEN: $JWT_TOKEN" -H 'X-DEVOPS-UID: admin' -X POST | jq .
done

```

## 浏览器访问

需要配置域名 `devops.$BK_DOMAIN`，操作步骤已经并入《部署步骤详解 —— 后台》 文档 的 “[配置用户侧的 DNS](manual-install-bkce.md#hosts-in-user-pc)” 章节。

配置成功后，即可在桌面打开 “持续集成平台-蓝盾” 应用了。

蓝盾内置了 `demo` 项目，仅用于初始化用途，无法正常使用，请在登录后创建新的项目。

项目创建成功后，同步权限缓存需等待 10 秒，如果进入流水线界面后，在项目选择框看不到刚创建的项目，请等待后再刷新页面，然后选择项目。

>**提示**
>
>浏览器中遇到的报错或者异常，可先查阅 《[产品界面使用问题案例](troubles/bk-web.md)》文档。
>
>如果流水线中的插件执行失败或出现异常，可以查阅 《[蓝盾流水线插件问题案例](troubles/ci-dev.md)》文档。


# 部署代码检查系统

## 配置 coredns

在 **中控机** 执行：
``` bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
BK_DOMAIN=$(yq e '.domain.bkDomain' environments/default/custom.yaml)  # 从自定义配置中提取, 也可自行赋值
IP1=$(kubectl get svc -A -l app.kubernetes.io/instance=ingress-nginx -o jsonpath='{.items[0].spec.clusterIP}')
./scripts/control_coredns.sh update "$IP1" codecc.$BK_DOMAIN
./scripts/control_coredns.sh list  # 检查添加的记录。
```

## 配置 JWT

在 **中控机** 执行：
```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
bkCiJwtRsaPrivateKey=$(yq '.config.bkCiJwtRsaPrivateKey' ./environments/default/bkci/bkci-custom-values.yaml.gotmpl)
touch ./environments/default/bkci/bkcodecc-custom-values.yaml.gotmpl
yq -i ".config.bkCiJwtRsaPrivateKey=\"$bkCiJwtRsaPrivateKey\"" ./environments/default/bkci/bkcodecc-custom-values.yaml.gotmpl
# 检查是否生效
yq ".config.bkCiJwtRsaPrivateKey" ./environments/default/bkci/bkcodecc-custom-values.yaml.gotmpl
```

## 部署
请在 **中控机** 执行：
``` bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
helmfile -f 03-bkcodecc.yaml.gotmpl sync  # 部署
```
部署需 5 ~ 10 分钟。上述命令结束后，可在中控机检查所有 Pod 是否正常：
``` bash
kubectl get pod -A | grep bk-codecc
```

>**提示**
>
>**如果部署期间出错，请先查阅 《[部署问题排查](troubles/deploy-helm.md)》文档。**
>
>问题解决后，可重新执行 `helmfile` 命令。

## 蓝盾插件 CodeCCCheckAtom
### 上架插件 CodeCCCheckAtom
上文部署蓝盾时的 “流水线插件” 章节中，有上架插件 `CodeCCCheckAtom`（CodeCC 代码检查）。

如果此前未上架，请先参考该文档上架到研发商店。以备各项目自行安装，然后流水线中才能使用插件发起任务。

### 配置插件 CodeCCCheckAtom
目前 CodeCCCheckAtom 插件需要配置后方可使用。

进入配置界面：
* 你可以修改如下链接中的域名部分，快速直达： `http://devops.bkce7.bktencent.com/console/store/manage/atom/CodeCCCheckAtom/setting/private`
* 或者从蓝鲸桌面打开 “蓝盾” 应用，进入“研发商店” —— “工作台” 界面。在流水线插件列表中找到 CodeCC 代码检查（或英文版的 “CodeCC Code Check”），点击名称进入插件信息概览界面，切换到 “基本设置”，然后切换为 “私有配置”。

在 “私有配置” 界面，点击 “新增配置” 按钮新增如下四个配置项：

| 字段名 | 字段值及取值说明 | 适用范围 | 描述 |
|--|--|--|--|
| `BK_CODECC_PRIVATE_URL` | `http://codecc.bkce7.bktencent.com` （如果有自定义域名，请自行修改。此选项注意配置 coredns 添加 codecc 域名） | 全部 | |
| `BK_CODECC_PUBLIC_URL` | `http://codecc.bkce7.bktencent.com` （如果有自定义域名，请自行修改。） | 全部 | |
| `BK_CODECC_ENCRYPTOR_KEY` | `abcde` （默认: abcde , 不用调整） | 后端 | |
| `BK_CI_PUBLIC_URL` | `http://devops.bkce7.bktencent.com` （如果有自定义域名，请自行修改。） | 全部 | |


## 浏览器访问
需要配置域名 `codecc.$BK_DOMAIN`，操作步骤已经并入《部署步骤详解 —— 后台》 文档 的 “[配置用户侧的 DNS](manual-install-bkce.md#hosts-in-user-pc)” 章节。

域名配置成功后，先在桌面打开 “持续集成平台-蓝盾” 应用。然后展开顶部导航栏的 “服务” 菜单，在 “开发” 分组中找到 “代码检查” 链接打开。

>**提示**
>
>浏览器中遇到的报错或者异常，可先查阅 《[产品界面使用问题案例](troubles/bk-web.md)》文档。


# 蓝盾优化项
请按需选择优化项目，以加速构建过程。

## 提前在构建机拉取构建镜像
参考 “注册默认构建镜像” 步骤设置的构建镜像。提前在所有 node 拉取此镜像，可以加快 构建环境 启动速度。

如果你有 **基于上述镜像** 制作其他构建镜像，也可提前拉取到 node 上。

## 调整流水线构建容器规格
目前流水线默认容器规格较低，编译时速度较慢，且可能因为内存不足导致 OOM，可按如下方法调整：
1. 增大全局构建机配额。此配置会导致资源用量暴涨，建议配置独立构建集群。
2. 导入私有构建机来完成高负载的构建任务。

TODO 调整 pod limits

## 使用独立的构建集群
默认情况下，流水线复用了蓝鲸所在集群进行构建任务。

如果你有足够的资源，且存在频繁的构建需求，可以考虑使用独立的 k8s 集群，避免干扰到蓝鲸集群。

TODO 添加 build k8s


# 下一步
回到《[部署基础套餐](install-bkce.md#next)》文档看看其他操作。
