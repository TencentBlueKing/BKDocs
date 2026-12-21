# SaaS 部署问题案例

正常部署流程见[部署步骤详解 —— SaaS](../manual-install-saas.md)。

<a id="saas-image-pull"></a>

## 首次发布 SaaS 时拉取镜像失败

### 表现

安装包已导入，发布时 Pod 却一直处于 `ErrImagePull` 或 `ImagePullBackOff`。本例中，中控机可访问制品库，但承载 SaaS 的节点未配置完整的仓库域名解析；补齐解析后，使用 HTTP 的仓库还需配置 containerd，否则运行时仍会尝试 HTTPS。

### 排查处理

1. 在开发者中心确认应用的命名空间，用 `kubectl describe pod` 查看失败 Pod 的镜像地址、所在节点及拉取事件。先区分 DNS 解析、连接或 TLS 错误与鉴权失败。
2. 从 **Pod 所在节点**检查 `docker.<主域名>` 和 `bkrepo.<主域名>`。前者是镜像仓库；访问 `/v2/` 得到 `WWW-Authenticate` 时，`realm` 可能指向后者。两个地址都必须能从节点访问，仅配置中控机 hosts 或集群 CoreDNS 不够。
3. 按[镜像拉取前置配置](../saas-node-pull-images.md)补齐节点 DNS 或 hosts。使用 HTTP 时，只给本环境的仓库配置专用 `hosts.toml`；使用 HTTPS 时，确认节点信任仓库及令牌服务的证书链。若名称、协议、证书均正确，但实际拉取仍报 `401`，检查应用环境的镜像拉取凭据和仓库授权，不要把未授权请求的响应当成 DNS 故障。
4. 用实际 Pod 确认镜像拉取成功、容器启动，并在开发者中心核对发布结果；再将已验证的配置应用到其余可能运行 SaaS 的节点。

### 总结

仓库 `/v2/` 返回带认证头的 `401` 只能证明该接口可达。验收要看实际应用镜像能否拉取，不能只看中控机的访问结果。

<a id="sops-pipeline-minimum-availability"></a>

## 标准运维 `pipeline` 首发未达到最小可用性

### 表现

首次部署标准运维时，开发者中心将 `pipeline` 模块标记为失败，报 `Deployment does not have minimum availability`。本例在发布约 1 分钟时便失败，尚未耗尽发布总体等待时间；随后工作负载自行就绪，但这条发布记录仍是失败。

### 排查处理

1. 先查看脚本和开发者中心的发布结果。配套部署脚本仅对 `pipeline` 的这类失败额外等待工作负载，最多等待 5 分钟；全部就绪后，只重试该模块一次。只有新的发布记录成功，脚本才会继续部署下一个模块。
2. 若脚本停止或没有恢复，在开发者中心确认 `pipeline` 生产环境的实际命名空间，再到中控机检查 Deployment、Pod 和事件：

   ```bash
   read -r -p '请输入 pipeline 生产环境的命名空间：' SAAS_NAMESPACE
   kubectl -n "$SAAS_NAMESPACE" get deploy,pod \
     -l 'bkapp.paas.bk.tencent.com/code=bk_sops,bkapp.paas.bk.tencent.com/module-name=pipeline'
   kubectl -n "$SAAS_NAMESPACE" get events --sort-by=.metadata.creationTimestamp
   ```

3. 若持续出现 `ImagePullBackOff` 或镜像拉取时报 `401`，按[镜像拉取问题](#saas-image-pull)处理。如果事件指向节点资源不足或就绪探针失败，先处理相应的调度或启动问题。不要只延长 Helm 超时。
4. 若开发者中心仍显示失败，修复后在页面仅重试 `pipeline`，确认新发布成功。然后在中控机续跑标准运维安装，不加 `--force`，以便复用已成功的模块：

   ```bash
   cd "$INSTALL_DIR/blueking"
   source ~/.config/blueking/env.sh
   bash ./scripts/setup_bkce7_saas.sh deploy bk_sops
   ```

### 总结

Pod 后续就绪不会把失败的发布记录变成成功。本例仅重试 `pipeline` 后即成功续跑 `api`，无需重发其他模块。最终按[标准运维部署说明](../manual-install-saas.md#install-sops)核对四个模块和页面访问。

<a id="aitsm-approval-permission"></a>

## IT 服务管理中心初始化审批时报 `403 APP_NO_PERMISSION`

### 表现

IT 服务管理中心已发布；用户刷新和网关注册命令已经执行，但权限中心初始化审批时收到 `403 APP_NO_PERMISSION`。本例响应显示调用应用是 `bk_iam_v4`，被拒绝的是 `cw-aitsm` 网关的 `system_create` 资源。

### 排查处理

1. 根据错误响应核对调用应用、请求路径和网关资源，再对照当前制品的资源清单及授权记录。先分清失败的是网关注册还是权限中心初始化，不要把一个应用的授权给另一个应用。
2. 在 API 网关给实际调用应用补齐审批所需的资源权限。本例中，`bk_iam_v4` 缺少的权限涉及 `system_create`、`system_migrate`、`system_ticket_list`、`system_workflow_create`、`system_workflow_list`、`ticket_create`、`ticket_detail` 和 `workflows`；请以当前版本实际使用的资源为准，不授予整个网关权限，不关闭鉴权。
3. 授权后，只重跑失败的初始化命令。本例重跑的是[初始化审批资源](../manual-install-saas.md#init-aitsm-approval)中的 `init_tenant_approval_process`。回查权限中心的默认审批流程是否已导入，然后用测试单据验证能发起审批、打开单据并回传处理结果。

### 总结

`APP_NO_PERMISSION` 是调用应用缺少网关资源授权，不代表 SaaS 的 Pod 启动失败。补权后本例恢复了默认审批流程的初始化；初始化成功仍不能代替实际单据和回写验收。

<a id="flow-engine-reserved-env"></a>

## 流程引擎已导入，但配置第一个模块失败

### 表现

`bk_flow_engine` 已在开发者中心登记。部署脚本停在 `fail to config bk_flow_engine-default env`，还没有发起生产发布。这个提示只说明变量导入失败，需进一步核对配置。

### 排查处理

1. 先查开发者中心的应用版本、两个模块的变量和发布记录，确认失败发生在哪一步。若安装包使用 `saas/*-env-defaults.yaml`，可在中控机运行以下命令，仅查看变量名。

   ```bash
   cd "$INSTALL_DIR/blueking"
   yq -o=json . ../saas/bk_flow_engine-env-defaults.yaml |
     jq -r 'to_entries[] | [.key, (.value.env_variables | map(.key) | join(","))] | @tsv'
   ```

2. 部分 7.3 安装包同时为两个模块声明 `BKPAAS_MULTI_TENANT_MODE`。当配套 PaaS 校验器明确报 `保留前缀: BKPAAS_` 时，确认平台已按本站模式注入该变量，从**待导入的自定义变量**中去掉这一项。保留平台注入值。社区版单租户不要强制打开多租户开关。
3. 沿用本次生成的 `saas/bk_flow_engine_secret.env`。两个模块的 `BKFLOW_DEFAULT_CALLBACK_KEY` 相同。`default` 的 `APP_INTERNAL_TOKEN` 要与 `default-engine` 的 `INTERFACE_APP_INTERNAL_TOKEN` 一致，`default-engine` 的 `APP_INTERNAL_TOKEN` 要与 `default` 的 `DEFAULT_ENGINE_APP_INTERNAL_TOKEN` 一致。三项均按敏感变量配置。不要在工单、日志或命令行参数中传递原值。
4. 补齐缺失项后，从开发者中心按[流程引擎发布顺序](../install-flowengine.md)先发布 `default`，再发布 `default-engine`。保留原应用、版本和密钥。检查两个模块的生产状态、租户模式、入口及内部调用。

### 总结

新装时直接跳过默认变量会一并漏掉模块间的认证配置。已导入的应用无需重复上传。若提示涉及其他变量或权限，按实际校验结果处理。

<a id="saas-cached-image"></a>

## 同一镜像标签的副本运行了不同内容

### 表现

重装后沿用了原来的仓库地址和标签，应用发布成功，但部分或全部副本仍运行旧镜像。Pod 事件中可能出现 `already present on machine`。

### 排查处理

在应用的生产命名空间列出运行容器的镜像和摘要。用真实命名空间替换示例中的 `APP_NAMESPACE`。

```bash
ns=APP_NAMESPACE
kubectl -n "$ns" get pods -o json | jq -r '
  .items[] | select(.metadata.deletionTimestamp == null and .status.phase == "Running") |
  .spec.nodeName as $node | .status.containerStatuses[] |
  [$node, .name, .image, .imageID] | @tsv' | sort
kubectl -n "$ns" get bkapp -o json | jq -r '
  .items[] | [.metadata.name, .spec.build.image, .spec.build.imagePullPolicy] | @tsv'
```

按模块、仓库、标签和节点架构分组。与制品库中本次发布的镜像清单摘要比对。多架构镜像需选择对应平台的子清单。若运行时返回的是镜像配置摘要，应先确认它和清单的对应关系。命中缓存本身不代表镜像过期。

若确认旧缓存被 `IfNotPresent` 复用，优先发布有唯一版本标识的镜像。必须沿用同一标签时，先核对目标仓库内容，按平台支持的方式将受影响模块的拉取策略改为 `Always` 并滚动更新。核对发布记录、就绪副本、实际摘要和服务端点。再次发布时检查应用描述文件里的策略是否仍然生效。无需清空节点上其他应用的镜像。

如果模块有发布前任务，还需核对任务 Pod 执行时使用的镜像。滚动更新运行副本不会重新执行已完成的任务。若任务使用了旧镜像，应按目标版本检查数据库迁移和初始化结果，确认有缺项后再按应用的恢复步骤处理。不要直接重跑有写入操作的任务。
