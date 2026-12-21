# 使用腾讯云 TKE 集群

可以在腾讯云容器服务控制台创建或选用已有的标准 Kubernetes 集群。选择满足[资源及环境要求](prepare.md)的节点规格、网络和存储，避免将蓝鲸部署到没有足够配额的业务集群。

## 创建或选择集群

- 选择配套发布包支持的 Kubernetes 版本和容器运行时。节点规格按资源要求评估；若采用托管控制平面，仍须单独为蓝鲸及扩展套餐准备可调度的工作节点。
- 规划 VPC、Pod 和 Service 网段，避免与需要互访的网络发生冲突，并按节点数和每节点 Pod 数量预留地址。跨可用区部署时，同时检查云盘的可用区和绑定策略。
- 优先使用内网 Kubernetes API，从同一可达网络的中控机部署。若只能使用公网 API，按需要限制来源地址，不把管理接口对全网开放。

## 在中控机管理集群

从集群控制台获取访问凭证，按[导入现有集群](get-k8s-import-kubeconfig.md)保存并验证 kubeconfig。随后检查：

```bash
kubectl get nodes -o wide
kubectl get storageclass
kubectl get ingressclass
kubectl get pods -n kube-system
```

确认节点池有足够的可调度资源、默认 StorageClass 符合部署要求。工作节点增减应通过集群对应的节点池管理，不直接修改 Kubernetes 节点列表。

## 规划平台入口

如使用云负载均衡，确认入口地址、监听端口、健康检查和安全组都已配置，并将平台域名和应用域名分别解析到实际入口。不要把 Service ClusterIP 配给浏览器。已有入口控制器时，明确蓝鲸 Ingress 使用哪个 IngressClass，不需要为蓝鲸停掉其他业务的控制器。使用自有入口请走[分步部署](custom-values.md)，并分别核对[入口证书](custom-values.md#configure-https)和[用户侧 DNS](manual-install-bkce.md#hosts-in-user-pc)。

开放端口前，先确定负载均衡后的真实后端：节点直连按宿主机监听端口放通，NodePort 模式按入口 Service 实际的 NodePort 放通。后端入站规则只允许实际负载均衡和健康检查来源；Kubernetes API 和 SSH 不跟随 Web 入口对外开放。配置完成后检查负载均衡后端健康状态，分别在中控机、用户网和工作节点验证：平台页面可打开，`apps` 路由到正确的控制器，节点可访问制品库。

```bash
kubectl get ingressclass
kubectl get ingress,svc -A
kubectl -n ingress-nginx get endpointslice -l kubernetes.io/service-name=ingress-nginx-controller
```

最后一条适用于发布包默认的入口 Service；使用其他控制器时替换命名空间和 Service 名。制品库镜像推送和应用包上传可能请求较大。若经过负载均衡及反向代理，确认请求体大小、缓冲和超时设置满足本环境的上传需求，再用实际测试包验收。

下一步：[快速部署基础套餐](install-bkce.md)。
