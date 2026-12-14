# bcs-ingress-controller 介绍
bcs-ingress-controller 是蓝鲸容器服务扩展 Ingress，多云环境下为业务服务提供灵活的流量接入方式

## 目前已经支持的云服务商
- Tencent TKE
- Amazon EKS
- Google GKE

# bcs-ingress-controller TKE 使用指南

## bcs-ingress-controller 介绍
bcs-ingress-controller 是蓝鲸容器服务扩展 Ingress，多云环境下为业务服务提供灵活的流量接入方式，目前支持的云服务商有 Tencent TKE、Amazon EKS、Google GKE

## 特性支持
- 支持 HTTPS，HTTP，TCP，UDP 协议
- 支持腾讯云 Clb 健康检查等参数配置
- 支持单个 ingress 同时控制多个 clb 实例
- 支持转发到 NodePort 模式和转发到直通 Pod 模式
- 支持单端口多 Service 流量转发，以及 WRR 负载均衡方法下权重配比
- 直通 Pod 模式下，支持 Service 内部通过 Label 选择 Pod，以及 WRR 负载均衡方法下权重配比
- 支持 StatefulSet 和 GameStatefulSet 端口段映射
- 云接口的客户端限流与重试
- 为任意 Pod 动态分配端口
## bcs-ingress-controller 组件部署
### 1. 腾讯云账户与权限
部署 bcs-ingress-controller 组件的 SecretID、SecretKey 至少需要有如下权限：
["clb:Describe*",
"clb:DescribeTargetHealth",
"clb:DescribeForwardLBListeners",
"clb:DescribeLoadBalancerListeners",
"clb:DescribeForwardLBBackends",
"clb:DescribeExclusiveClusters",
"clb:DescribeBlockIPList",
"clb:DescribeBlockIPTask",
"clb:DescribeClassicalLBByInstanceId",
"clb:DescribeClusterResources",
"clb:DescribeLoadBalancerListByCertId",
"clb:DescribeQuota",
"clb:DescribeSetInnerName",
"clb:DescribeCustomizedConfigList",
"clb:DescribeCustomizedConfigContent",
"clb:AutoRewrite",
"clb:ModifyTargetWeight",
"clb:BatchModifyTargetWeight",
"clb:CreateListener",
"clb:DeleteListener",
"clb:CreateRule",
"clb:DeleteRule",
"clb:ModifyRule",
"clb:ManualRewrite",
"clb:ModifyListener",
"clb:RegisterTargets",
"clb:DeregisterTargets",
"clb:BatchDeregisterTargets",
"clb:ReplaceCertForLoadBalancers",
"clb:DeleteLoadBalancerListeners",
"clb:BatchRegisterTargets",
"clb:BatchDeregisterTargets",
"clb:AssociateTargetGroups",
"clb:DescribeTargetGroupInstances",
"clb:DescribeTargetGroupList",
"clb:DescribeTargetGroups",
"clb:DisassociateTargetGroups",
"cvm:DescribeInstances"]

#### 账户授权
设置单独的权限需要添加自定义策略，参考 https://cloud.tencent.com/document/product/598/37739 ，然后给子账号授权该策略。

为了方便，可以给直接子账号授权预设策略中 CLB 全部权限和 CVM 只读权限，这样可以不用创建自定义策略。如：


#### 生成 Secret ID 和 Secret Key
参考 https://cloud.tencent.com/document/product/598/37140 通过子账号生成 Secret ID 和 Secret Key

### 2. 组件部署

在组件库中找到“BcsIngressController”，点击“启用”按钮


配置 TKE 集群所在 Region、SecretID、SecretKey 参数后即可点击“启用”按钮部署 bcs-ingress-controller 组件，填入 SecretID、SecretKey 内容记得用 base64 加密

```bash
echo -n "<SecretID>" | base64
echo -n "<SecretKey>" | base64
```




## bcs-ingress-controller 快速入门
### 1. 创建 CLB
参考 https://cloud.tencent.com/document/product/214/6149 创建腾讯云 CLB，地域和 VPC 需要和当前集群一致。实例类型选推荐类型，即【负载均衡（原“应用型负载均衡”）】。网络类型公网和内网都可以，IP 版本选 IPv4，其他默认即可。
创建完成后，进入负载均衡控制台获取 CLB ID。如：
### 2. 准备 workload
为了验证 ingress 绑定 pod ip，需要提前准备好对应的 workload，保存下面内容为 ingress-test.yaml
```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: ingress-test
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx
  namespace: ingress-test
  labels:
    app: nginx
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
      - name: nginx
        image: nginx:1.14.2
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: nginx
  namespace: ingress-test
spec:
  selector:
    app: nginx
  ports:
    - protocol: TCP
      port: 8080
      targetPort: 80
  type: NodePort
```
把以下内容保存为文件 nginx-sts.yaml
```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: nginx-sts
  namespace: ingress-test
  labels:
    app: nginx-sts
spec:
  replicas: 3
  serviceName: nginx-sts
  selector:
    matchLabels:
      app: nginx-sts
  template:
    metadata:
      labels:
        app: nginx-sts
    spec:
      containers:
      - name: nginx
        image: nginx:1.14.2
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: nginx-sts
  namespace: ingress-test
spec:
  selector:
    app: nginx-sts
  ports:
    - protocol: TCP
      port: 8080
      targetPort: 80
  type: ClusterIP
```

执行如下命令，创建 workload
```bash
kubectl apply -f ingress-test.yaml
kubectl apply -f nginx-sts.yaml
```
### 3. 安装组说明
- CVM 安全组：控制 CLB 到 CVM 的流量，如果开启默认放通，则不用特地设置 CVM 安全组，否则需要放通 CLB 到 CVM 后端端口。如果是 Pod 直通，则已 Pod 端口为后端端口设置安全组。
- CLB 安全组：控制客户端到 CLB 的流量，放通指定客户端即可


### 4. 快速体验
#### NodePort 转发
networkextension.bkbcs.tencent.com/lbids 替换为自己的 lb，
创建完成后，查看腾讯云 CLB 监听器，看 38080 端口是否被创建，后端 ip port 是否正常，ip 应该为 pod 所在节点的 ip，port 为 service 的 nodeport
```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test1
  namespace: ingress-test
  annotations:
    networkextension.bkbcs.tencent.com/lbids: lb-xxx
spec:
  rules:
  - port: 38080
    protocol: TCP
    services:
    - serviceName: nginx
      serviceNamespace: ingress-test
      servicePort: 8080
```
#### CLB 直通 Pod
networkextension.bkbcs.tencent.com/lbids 替换为自己的 lb
创建完成后，查看腾讯云 CLB 监听器，看 39090 端口是否被创建，后端 ip port 是否正常，ip 应该为 pod 的 ip，port 为 80
```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test2
  namespace: ingress-test
  annotations:
    networkextension.bkbcs.tencent.com/lbids: lb-xxx
spec:
  rules:
  - port: 39090
    protocol: TCP
    services:
    - serviceName: nginx
      serviceNamespace: ingress-test
      servicePort: 8080
      isDirectConnect: true
```
#### 端口段
networkextension.bkbcs.tencent.com/lbids 替换为自己的 lb
创建完成后，查看腾讯云 CLB 监听器，观察 30000-30001, 30002-30003, 30004-30005 三个端口段是否被创建，因为我们的验证 Pod 只监听一个 80 端口，所以只有 vport 映射的 80 端口是通的，30001 映射的 81，30002 映射的 82，30003 映射的 83，30004 映射的 84，30005 映射的 85 都不可访问是正常现象，主要看 CLB 的规则是否创建正确即可

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test3
  namespace: ingress-test
  annotations:
    networkextension.bkbcs.tencent.com/lbids: lb-xxx
spec:
  portMappings:
  - startPort: 30000
    protocol: TCP
    startIndex: 0
    endIndex: 3
    segmentLength: 2
    workloadKind: StatefulSet
    workloadName: nginx-sts
    workloadNamespace: ingress-test
    rsStartPort: 80
```

#### 端口池
步骤一：创建端口池
loadBalancerIDs 替换为自己的 lb

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: PortPool
metadata:
  name: pool1
  namespace: ingress-test
spec:
  poolItems:
  - itemName: item1
    loadBalancerIDs: ["lb-xxx"]
    startPort: 31000
    endPort: 31010
```
查看 Portpool 是否创建成功，status 为 ready 说明创建成功
```plain
kubectl describe portpool pool1 -n ingress-test
```
步骤二：声明命名空间使用端口池
给 ingress-test 命名空间打上 label
```bash
kubectl label ns ingress-test bcs-ingress-controller-inject=true
```
步骤三：声明 pod 使用端口池
给之前创建的 nginx deployment 打上 annotation，声明使用端口池。
annotaions 内容：
```plain
portpools.networkextension.bkbcs.tencent.com: "true"
ports.portpools.networkextension.bkbcs.tencent.com: "{端口池名称} {端口协议名称} {端口号}"
```
例如：
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-portpool
  namespace: ingress-test
  labels:
    app: nginx-portpool
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx-portpool
  template:
    metadata:
      labels:
        app: nginx-portpool
      annotations:
        portpools.networkextension.bkbcs.tencent.com: "true"
        ports.portpools.networkextension.bkbcs.tencent.com: "pool1 TCP 80"
    spec:
      containers:
      - name: nginx-portpool
        image: nginx:1.14.2
        ports:
        - containerPort: 80
```
创建完成后，查看腾讯云 CLB 监听器，观察 31000 - 31009 端口是否被监听，创建完后 31000 映射的 80 端口是正常的，其它端口因为没有在容器中监听，所以没有绑定后端服务

### 常用命令
```bash
# 查看 Ingress
kubectl get ingress.networkextension.bkbcs.tencent.com -n namespace
# 查看监听器
kubectl get listener -n namespace
# 查看端口池
kubectl get portpool -n namespace
# 查看端口池绑定 pod
kubectl get portbinding -n namespace
```


## bcs-ingress-controller 全部使用场景

### 1. CLB 转到 Service NodePort

#### 场景描述

* 命名空间 **default** 下有名为 **test-svc** 的 NodePort 类型的 Service
* service **test-svc** 中有端口号为 8080 的 TCP 端口，对应的 NodePort 为 31003
* service **test-svc** 8080 端口对应后端 pod 端口同样为 8080
* clb 实例的 id 是**lb-xxxxxxx**
* Overlay 集群，从集群外无法访问集群内 Pod 的 IP 地址
#### 想要达到的效果
* clb 流量无法直接转发到 Pod 上，需要转到对应 Service 的 NodePort 上
* 需要对外暴露 TCP 38080 端口

```text
clb(38080 port) ------> service对应pod所在的node节点(31003 port) -------> pod(8080)
```

配置示例

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test1
  annotations:
    networkextension.bkbcs.tencent.com/lbids: lb-xxxxxxx
spec:
  rules:
  - port: 38080
    protocol: TCP
    services:
    - serviceName: test-svc
      serviceNamespace: default
      servicePort: 8080
```
### 2. CLB 直通 Pod
#### 场景描述
* 命名空间 **default** 下有名为 **test-svc** 的 NodePort 类型的 Service
* service **test-svc** 中有端口号为 28080 的 TCP 端口
* service **test-svc** 28080 端口对应后端 deployment 中的 pod 端口为 8080
* Pod 拥有 underlay IP 地址，从集群外可以访问集群内 Pod 的 IP 地址（或者 Clb 实例开通了 SnatPro）
* clb 实例的 id 是 **lb-xxxxxxx**
#### 想要达到的效果
* 假设集群是 Underlay 的，流量需要直通 Pod
* 需要对外暴露 TCP 38080 端口

```text
clb(38080 port) ------> pod(8080)
```

配置示例

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test2
  annotations:
    networkextension.bkbcs.tencent.com/lbids: lb-xxxxxxx
spec:
  rules:
  - port: 38080
    protocol: TCP
    services:
    - serviceName: test-svc
      serviceNamespace: default
      servicePort: 28080
      isDirectConnect: true
```
注意：service 对应的 workload 需要在 `pod template` 中给容器暴露的端口指定 `containerPort`，如：
```yaml
apiVersion: apps/v1
kind: Deployment
...
spec:
...
  template:
...
    spec:
      containers:
      - name: nginx
        image: nginx:1.14.2
        ports:
        - containerPort: 80 # 对应 service 中的 targetPort
          protocol: TCP
```

### 3. 使用 hostPort
#### 场景描述
* 命名空间 **default** 下有名为 **test-svc** 的 Service
* service **test-svc** 中有端口号为 28080 的 TCP 端口
* service **test-svc** 28080 端口对应后端 deployment 中的 pod 端口为 8080，pod 8080 对应的 hostPort 为 18080
* clb 实例的 id 是 **lb-xxxxxxx**

#### 想要达到的效果

* 需要对外暴露 TCP 38080 端口

```text
clb(38080 port) ------> pod hostPort(18080)
```

配置示例

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test2
  annotations:
    networkextension.bkbcs.tencent.com/lbids: lb-xxxxxxx
spec:
  rules:
  - port: 38080
    protocol: TCP
    services:
    - serviceName: test-svc
      serviceNamespace: default
      servicePort: 28080
      isDirectConnect: true
      hostPort: true
```

### 4. CLB 对外暴露 HTTPS（单向验证）协议 443 端口
#### 场景描述

* 命名空间 **default** 下有名为 **test-svc** 的 NodePort 类型的 Service
* service **test-svc** 中有端口号为 8080 的 TCP 端口，对应的 NodePort 为 31003
* service **test-svc** 8080 端口对应后端 pod 端口同样为 8080
* Overlay 集群，从集群外无法访问集群内 Pod 的 IP 地址
* 腾讯云上 HTTPS 证书 ID 为**xxx**，单向验证
* clb 示例的 id 是**lb-xxxxxxx**

#### 想要达到的效果

* clb 流量无法直接转发到 Pod 上，需要转到对应 Service 的 NodePort 上
* 需要对外暴露 TCP 443 端口

```text
clb(443 port)(www.qq.com)(/path1) ------> service对应pod所在的node节点(31003 port) -------> pod(8080)
```

配置示例

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test3
  annotations:
    networkextension.bkbcs.tencent.com/lbids: lb-xxxxxxx
spec:
  rules:
  - port: 443
    protocol: HTTPS
    certificate:
      mode: UNIDIRECTIONAL
      certID: xxx
    layer7Routes:
    - domain: www.qq.com
      path: /path1
      services:
      - serviceName: test-tcp
        serviceNamespace: default
        servicePort: 8080
```

### 5. StatefulSet/GameStatefulSet 端口段映射

#### 场景描述

* 命名空间 **game** 下有名为 **gameserver** StatefulSet，有 6 个 Pod
* **gameserver** 的每个 Pod 都需要单独直接对外提供 UDP 服务
* **gameserver** 每个 Pod 的端口号与 Pod 需要有一定对应关系
* **gameserver** clb 直通到每个 Pod，underlay 网络和 host 网络不需要额外设置
* VPC 路由方案（overlay）参考[在 TKE 上使用负载均衡直通 Pod](https://cloud.tencent.com/document/product/457/48793)
* clb 实例的 id 是**lb-xxxxxxx**

#### 想要达到的效果

* 端口映射
  * gameserver-0 对应 30000~30004 端口
  * gameserver-1 对应 30005~30009 端口
  * ……
  * gameserver-5 对应 30020~30024 端口

配置示例

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test4
  annotations:
    networkextension.bkbcs.tencent.com/lbids: lb-xxxxxxx
spec:
  portMappings:
  - startPort: 30000
    protocol: UDP
    # [startIndex, endIndex)，左闭右开区间
    startIndex: 0
    endIndex: 6
    segmentLength: 5
    # 目前支持StatefulSet和GameStatefulSet
    workloadKind: StatefulSet
    workloadName: gameserver
    workloadNamespace: game
    # rsStartPort: 3000 # 设置后端pod的起始端口
    # isRsPortFixed: false # 设置所有后端Pod端口是否一样
    # hostPort: false # 是否使用 hostPort
```

注意：
* 端口段映射依赖公网 clb 端口段映射接口，该接口只支持公网 clb 的 TCP 和 UDP 协议。
* 当 ignoreSegment 为 false 时，默认使用端口段接口，即一个端口段对应一个规则；而当 ignoreSegment 为 true 时，使用普通接口，一个端口对应一个规则；
* 使用端口段接口可以使得一个 clb 实例注册更多端口
* 使用 hostPort 需要开启 `isRsPortFixed` 和 `ignoreSegment`，同时需要定义端口段中所有端口的 `containerPort` 和 `hostPort`，如果使用随机 HostPort 方案，则可不手动指定 hostPort。

### 6. 随机 HostPort 方案
#### 场景描述
Kubernetes 技术已经成为潮流，但是 Kubernetes 的集群流量导入方案并不能够完美适应各种场景：

一般情况下，从集群外部进入集群内的流量，必定经过一层 service 或者 Ingress 的转发，存在一层性能损失；而且 k8s service 对 tcp 长连接的负载均衡不太理想（连接数较少的情况下，比如 30 个连接），会导致业务中长连接服务的负载不均衡，进而导致资源浪费以及故障时影响面可能较大。
很多云提供商借助云网络，能够实现负载均衡器直联 Pod，但是 Pod 需要消耗 VPC 内 underlay 的 IP 资源。如果在裸金属机器上，则就不能实现 Pod 的直接访问。
在无云基础设施的情况下，Pod 之间无法进行跨集群的服务发现。
有状态服务之间需要互访、同时供外部访问。
如果能够利用 Kubernetes hostport 特性，实现 hostport 的随机分配，在无云网络特别支持的情况下，也能够提供 Pod 之间的跨集群访问，同时避免 service 层转发带来的性能开销。将 pod 的监听端口映射到其所在 node 的某个随机可用的端口，从而集群内外都可以通过 node 上的这个端口来访问这个 pod

具体流程如下：

pod 启动的时候，把 pod 想要监听的端口随机映射到该 pod 所在 node 上的某个随机可用的端口
通过环境变量，在 pod 内进程启动之前，把 node 的 ip 和 port 告诉 pod 里的业务进程
pod 内的业务进程启动时，可以把该 node 的 ip 和 port 通过服务发现等机制告诉 k8s 集群内部或外部的其他业务进程
k8s 集群内部或外部的其他业务进程访问该 node 的 ip 和 port，node 会把流量转发给 pod，从而达到了与 pod 通信的目的

#### 使用方法
* 针对带有特定 annotation 的 Pod 进行 Hook

```shell
randhostport.webhook.bkbcs.tencent.com: "true"
ports.randhostport.webhook.bkbcs.tencent.com: "8080,metric"
```

* 被注入 Pod 内容变化过程

注入前的 Deployment

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-deployment
  labels:
    app: nginx
spec:
  replicas: 3
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
      annotations:
        randhostport.webhook.bkbcs.tencent.com: "true"
        # 可以是端口名字或者端口号
        ports.randhostport.webhook.bkbcs.tencent.com: "8080,metric"
    spec:
      containers:
      - name: nginx
        image: nginx:1.14.2
        ports:
        - containerPort: 8080
        - name: metric
          containerPort: 8081
```

注入后的 Pod

用户最终可以通过以下环境变量获取到注入信息
BCS_RANDHOSTPORT_FOR_CONTAINER_PORT_
BCS_RANDHOSTPORT_HOSTIP
BCS_RANDHOSTPORT_POD_NAME
BCS_RANDHOSTPORT_POD_NAMESPACE

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: nginx-deployment-xxxx-xxxxx
  metadata:
    labels:
      app: nginx
      # 注入随机hostport相关的label，用于pod亲和性调度，防止调度失败
      29001.randhostport.webhook.bkbcs.tencent.com: "29001"
      29323.randhostport.webhook.bkbcs.tencent.com: "29323"
    annotations:
      randhostport.webhook.bkbcs.tencent.com: "true"
      ports.randhostport.webhook.bkbcs.tencent.com: "8080,metric"
spec:
  containers:
  - name: nginx
    image: nginx:1.14.2
    ports:
    - containerPort: 8080
      hostPort: 29001
    - name: metric
      containerPort: 8081
      hostPort: 29323
    env:
    - name: BCS_RANDHOSTPORT_FOR_CONTAINER_PORT_8080
      value: "29001"
    - name: BCS_RANDHOSTPORT_FOR_CONTAINER_PORT_8081
      value: "29323"
    - name: BCS_RANDHOSTPORT_HOSTIP
      valueFrom:
        fieldRef:
          apiVersion: v1
          fieldPath: status.hostIP
    - name: BCS_RANDHOSTPORT_POD_NAME
      valueFrom:
        fieldRef:
          apiVersion: v1
          fieldPath: metadata.name
    - name: BCS_RANDHOSTPORT_POD_NAMESPACE
      valueFrom:
        fieldRef:
          apiVersion: v1
          fieldPath: metadata.namespace
  # 注入pod亲和性
  affinity:
    podAntiAffinity:
      requiredDuringSchedulingIgnoredDuringExecution:
        - labelSelector:
            matchLabels:
              29001.randhostport.webhook.bkbcs.tencent.com: "29001"
          topologyKey: kubernetes.io/hostname
        - labelSelector:
            matchLabels:
              29323.randhostport.webhook.bkbcs.tencent.com: "29323"
          topologyKey: kubernetes.io/hostname
```
#### 详细设计

##### 整体架构



* randhostport 作为 bcs-webhook-server 的插件存在，减少了部署的复杂性和对 kube-apiserver 压力
* randhostport 拦截特定 Pod 的创建，监听 Pod 的变化
* randhostport 维护一个端口资源池

##### 随机端口分配策略



* 维护一个针对（端口号，已分配的 Pod 的数量）映射关系的优先级队列，以已分配的 Pod 数量为优先级，总是挑选已分配 Pod 最少的端口号作为本次随机的 hostport 端口号。
* 每次都 Pod 增加或者删除时，更新优先级队列中对应端口号的 Quantity 值。

### 7. NodePort 模式下，不同 Service 之间进行权重配比

#### 场景描述

* 命名空间 **test** 下有名为 **svc1** 和 **svc2**的两个 Service
* service **svc1** 和 **svc2** 中都有端口号为 8080 的 TCP 端口，**svc1** 对应的 NodePort 为 31003， **svc2** 对应的 NodePort 为 31004
* 80%的流量转给 svc1，20%的流量转给 svc2
* clb 实例的 id 是**lb-xxxxxxx**

#### 想要达到的效果

```text
clb(38080 port) -----80%---> service svc1 对应pod所在的node节点(31003 port) -----> svc1 pods(8080)
                  |--20%---> service svc2 对应pod所在的node节点(31004 port) -----> svc2 pod(8080)
```

配置示例

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test1
  annotations:
    networkextension.bkbcs.tencent.com/lbids: lb-xxxxxxx
spec:
  rules:
  - port: 38080
    protocol: TCP
    services:
    - serviceName: svc1
      serviceNamespace: default
      servicePort: 8080
      # 注意：这里的权重只是clb控制台上RS的权重，最终的流量比例，需要考虑后端实例的数量
      weight:
        value: 80
    - serviceName: svc2
      serviceNamespace: default
      servicePort: 8080
      weight:
        value: 20
```

### 8. 直通模式下，同 Service 不同 Deployment Pod 之间权重配比
#### 场景描述

* 存在名为 nginx-svc2 的 service，同时关联 nginx-v2-1 和 nginx-v2-2 不同的两个 deployment
* nginx-v2-1 和 nginx-v2-2 对应的 pod template labels 不同

#### 想要达到的效果

* nginx-v2-1 的 pods 在 clb 上对应的 rs ip 权重为 10
* nginx-v2-2 的 pods 在 clb 上对应的 rs ip 权重为 20

配置示例

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test-tcp
  namespace: ingress-test
  annotations:
    networkextension.bkbcs.tencent.com/lbids: lb-7hxxxxx
spec:
  rules:
  - port: 8080
    protocol: TCP
    services:
    - serviceName: nginx-v2
      serviceNamespace: ingress-test
      servicePort: 8080
      isDirectConnect: true
      subsets:
      - labelSelector:
          version: v2-1
        weight:
          value: 10
      - labelSelector:
          version: v2-2
        weight:
          value: 20
```

### 9. StatefulSet 端口 HTTP 协议一一映射
#### 场景描述

* 命名空间 **game** 下有名为 **gameserver** StatefulSet，有 6 个 Pod
* **gameserver** 的每个 Pod 都需要单独直接对外提供 HTTPS 服务
* **gameserver** 每个 Pod 的端口号与 Pod 需要有一定对应关系
* **gameserver** 拥有 underlay IP 地址或者是 Host 模式，或者 clb 开通了 Global Router 直通模式
* clb 实例的 id 是**lb-xxxxxxx**

#### 想要达到的效果

* 端口映射
  gameserver-0 对应 30000 端口
  gameserver-1 对应 30001 端口
  ……
  gameserver-5 对应 30005 端口

* 配置示例
    ```yaml
    - startPort: 30000
        protocol: HTTPS
        startIndex: 0
        endIndex: 6
        workloadKind: StatefulSet
        workloadName: gameserver
        workloadNamespace: game
        certificate:
          mode: UNIDIRECTIONAL
          certID: xxxxxxx
        routes:
        - domain: www.qq.com
          path: /path2
    ```

### 10. 为 Pod 动态分配云负载均衡器端口资源

#### 场景描述
在某些业务场景下，某些服务为了减少延迟，通常直接对客户端对外提供公网 IP 和端口，然而，服务器直接配置公网 IP 地址会存在一定安全风险，同时也面临公网 IP 消耗量大，无法保证高可用等问题。所以各大云厂商都提供了高可用的云负载均衡器，通过介入云负载均衡器能实现防护网络攻击，收敛 IP 地址，消除单点故障的效果。  
在云原生架构下，各大云厂商的都提供了 Kuberentes 原生 LoadBalancer 和 Ingress 对接云负载均衡器的实现，但是并没有提供为单个服务实例暴露公网端口的能力。基于 BCS 提供的 bcs-ingress-controller，用户可以实现为单个 Pod 分配一个或者一段端口，但是需要提前设计映射规则，在多环境多版本场景下，管理不够便捷直观。期望有一种更加直观的方案，在不需要提前设定映射规则的情况下，使得单个 pod 能够绑定云负载均衡器端口资源。该方案需要具有以下功能：

* 维护云负载均衡器端口资源池，能够动态地向资源池中增加和删除云负载均衡器
* Pod 通过简单的 annotation 进行端口资源绑定
* Pod 中程序需要读取到绑定的负载均衡器信息和端口信息，需要某种机制通知 Pod 绑定过程是否已完成
* 能够为 Pod 的同一端口分配多个云负载均衡器，实现多运营商接入
* 为端口分配增加时间窗口，使得同名 Pod 在重新调度之后能够复用原来的 VIP 和端口
* 为集群中可用端口资源提供可观测手段
#### 操作指引
#####  创建端口池

假设我们已经拥有了一个 id 为 lb-00001 的 clb 实例，我们就可以创建一个端口池资源

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: PortPool
metadata:
  name: test-pool1
  namespace: test
spec:
  poolItems:
  # 定义了一个包含31000-31099总共100个端口的端口池Item
  - itemName: item1 # 端口池item名称，每个item不能重名
    loadBalancerIDs: ["lb-00001"]
    protocol: "TCP" # 端口池的协议，不填则默认为 "TCP,UDP"
    startPort: 31000
    endPort: 31100
```

当我们创建完 PortPool 之后，PortPool 会进行初始化，并完成负载均衡监听器的提前创建，我们需要等待 PortPool 中 item 的状态变成 Ready 之后，才能绑定端口资源。

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: PortPool
metadata:
  annotations:
  finalizers:
  - ingresscontroller.bkbcs.tencent.com
  name: test-pool1
  namespace: test
spec:
  poolItems:
  - endPort: 31100
    itemName: item1
    loadBalancerIDs:
    - lb-00001
    startPort: 31000
status:
  poolItems:
  - itemName: item1
    loadBalancerIDs:
    - lb-00001
    message: Ready
    poolItemLoadBalancers:
    - ips:
      - 1.1.1.1
      loadbalancerID: lb-00001
      loadbalancerName: test-nj-loadtest-public1
      region: ap-nanjing
      type: OPEN
    segmentLength: 0
    startPort: 31000
    endPort: 31100
    # 此时表示端口池Item已初始化成功
    status: Ready
```

##### 给需要注入端口的 Pod 所在 Namespace 打上端口注入标签

```shell
kubectl label ns test bcs-ingress-controller-inject=true
```

##### 给 Pod Template 增加端口池注解

用户只需要为 Pod Template 增加两条 annotations 即可给 Pod 注入端口池中的端口：

* portpools.networkextension.bkbcs.tencent.com: "true"
* ports.portpools.networkextension.bkbcs.tencent.com: "{端口池名称} {端口协议名称} {端口号}"

```yaml
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx
  namespace: test
  labels:
    app: nginx
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
      annotations:
        # 此注解表示Pod需要注入端口池
        portpools.networkextension.bkbcs.tencent.com: "true"
        # 此注解表示Pod需要关联通命名空间下的端口池test-pool1，暴露端口containerPort 80，且为TCP协议
        ports.portpools.networkextension.bkbcs.tencent.com: "test-pool1 TCP 80"
    spec:
      containers:
      - name: nginx
        image: nginx:latest
        ports:
        - containerPort: 80
        # 挂载annotation到文件目录/etc/podinfo，此路径用户可以自行定义
        volumeMounts:
        - mountPath: /etc/podinfo
          name: podinfo
      volumes:
      - name: podinfo
        downwardAPI:
          defaultMode: 420
          items:
          - fieldRef:
              apiVersion: v1
              fieldPath: metadata.annotations
            path: annotations
```

##### 读取端口信息和端口绑定状态

当 Pod 成功创建之后，bcs-ingress-controller 会自动给 Pod 注入端口信息，并根据实际端口绑定过程，动态修改 Pod 的 annotation 来通知 Pod

* poolbindings.portpool.networkextension.bkbcs.tencent.com： 此注解为 Pod 动态注入的详细端口信息
* status.portpools.networkextension.bkbcs.tencent.com：此注解为 Pod 绑定端口的状态，当绑定成功时，会从 NotReady 变成 Ready

```yaml
apiVersion: v1
kind: Pod
metadata:
  annotations:
    # 注入的端口端口
    poolbindings.portpool.networkextension.bkbcs.tencent.com: '[
        {
            "poolName":"test-pool1",
            "poolNamespace":"test",
            "loadBalancerIDs":[
               "lb-00001"
            ],
            "poolItemLoadBalancers":[
             {
                    "loadbalancerName":"test-nj-loadtest-public1",
                    "loadbalancerID":"lb-00001",
                    "region":"ap-nanjing",
                    "type":"OPEN",
                    "ips":[
                        "1.1.1.1"
                    ]
            }
            ],
            "poolItemName":"item1",
            "protocol":"TCP",
            "startPort":31000,
            "endPort":0,
            "rsStartPort":80
        }
    ]'
    portpools.networkextension.bkbcs.tencent.com: "true"
    ports.portpools.networkextension.bkbcs.tencent.com: test-pool1 TCP 80
    status.portpools.networkextension.bkbcs.tencent.com: Ready
  labels:
    app: nginx
  name: nginx-5c56b6f598-f64l7
  namespace: test
spec:
  containers:
  - env:
    - name: BCS_PORTPOOL_PORT_VIPLIST_TCP_80
      value: 1.1.1.1:31000
    image: nginx:1.15
    imagePullPolicy: IfNotPresent
    name: nginx
    ports:
    - containerPort: 80
      protocol: TCP
    volumeMounts:
    - mountPath: /etc/podinfo
      name: podinfo
  volumes:
  - downwardAPI:
      defaultMode: 420
      items:
      - fieldRef:
          apiVersion: v1
          fieldPath: metadata.annotations
        path: annotations
    name: podinfo
```

由于我们通过 downwardAPI 将 Pod 的 annotation 挂载成了一个文件，用户应用程序可以通过监听文件的内容来监听 pod 端口绑定状态的变化

进入容器之后，我们可以看到文件内容如下

```shell
kubectl exec -it nginx-d47f57c99-6wrzn -n test -- /bin/sh
# cat /etc/podinfo/annotations
kubernetes.io/config.seen="2021-07-27T10:15:00.995308727+08:00"
kubernetes.io/config.source="api"
poolbindings.portpool.networkextension.bkbcs.tencent.com="[{\"poolName\":\"test-pool1\",\"poolNamespace\":\"test\",\"loadBalancerIDs\":[\"lb-00001\"],\"poolItemLoadBalancers\":[{\"loadbalancerName\":\"test-nj-loadtest-public1\",\"loadbalancerID\":\"lb-00001\",\"region\":\"ap-nanjing\",\"type\":\"OPEN\",\"ips\":[\"1.1.1.1\"]}],\"poolItemName\":\"item1\",\"protocol\":\"TCP\",\"startPort\":31001,\"endPort\":0,\"rsStartPort\":80}]"
portpools.networkextension.bkbcs.tencent.com="true"
ports.portpools.networkextension.bkbcs.tencent.com="test-pool1 TCP 80"
status.portpools.networkextension.bkbcs.tencent.com="Ready"
```

##### 删除端口池

对于已分配端口的端口池，不能直接删除 PortPool。需要先清理掉已使用该端口池的 Workload，等清理完成 Workload 后，再删除 PortPool。

查看已使用端口池的 Pod 命令：

```plain
kubectl get portbinding --all-namespaces
```

portbinding 名称和命名空间就是使用端口池的 Pod 名称和命名空间。

##### 端口池详细配置

注意事项：

* PortPool 中可以动态增加和删除 item
* item 中的 loadBalancerIDs 一旦定义好不能修改，只能通过删除和新建 item 来修改
* item 中的端口如果已经被使用，则不能被删除，当端口被释放掉之后可以删除
* item 中的 startPort 不能修改；endPort 可以变大，但是不能变小
* aws 中不支持一个端口同时监听多种协议，因此需要在 item 中 `protocol`字段指定协议，且只能是`TCP`或`UDP`。腾讯云可以同时监听两种协议，如果需要创建两种协议的端口池，则不需要填此参数

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: PortPool
metadata:
  name: portpool-example1
  namespace: default
spec:
  poolItems:
  - itemName: item1
    loadBalancerIDs: ["lb-test1", "lb-test2"]
    protocol: TCP
    startPort: 30000
    endPort: 31000
  - itemName: item2
    loadBalancerID: ["lb-test3", "lb-test4"]
    startPort: 30000
    endPort: 31000
```

* 端口段形式的端口池声明

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: PortPool
metadata:
  name: portpool-example1
  namespace: default
spec:
  poolItems:
  - itemName: item1
    loadBalancerIDs: ["lb-test1", "lb-test2"]
    # 此处声明了1000个端口，每5个端口一个段，总共可以供200个Pod使用
    startPort: 30000
    endPort: 31000
    segmentLength: 5
```

##### 更多 Pod 注解形式

```yaml
# 如果只指定端口池的名字，则默认查找pod所在命名空间的端口池
# 可用协议[TCP, UDP, TCP_UDP]
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool-sample TCP 8000

# 同时暴露TCP和UDP端口
# 实际会为Pod分配端口号相同的TCP和UDP两个端口
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool-sample TCP_UDP 8000

# 可以指定端口池的命名空间
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool1.ns1 TCP 8000

# 可以绑定 Pod hostPort，如 8000 为 containerPort，绑定 lb 时则使用 containerPort 对应的 hostPort
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool1.ns1 TCP 8000/hostport

# 可以使用端口名称来索引
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool1.ns1 TCP httpport

# 不指定协议，则默认以container的协议分配端口
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool1.ns1 httpport

# 多个端口
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool1.ns1 TCP 8000
  portpool1.ns1 UDP 8000
  portpool2.ns1 TCP 8080

# 多个端口
ports.portpools.networkextension.bkbcs.tencent.com: "portpool1.ns1 TCP 8000;portpool1.ns1 UDP 8000;portpool2.ns1 TCP 8080"
```

##### 为 Pod 端口设置保留时间

在某些情况下，Pod 名字是固定的，用户希望固定名字的 Pod 在重建之后依然使用原来的 VIP 和端口；此时可以通过下面的 Annotation 来设置 VIP 和端口保留时间

* "keepduration.portbinding.bkbcs.tencent.com": "5m"

时间字符串是一个十进制数序列，例如“5m”、或“2h45m”。 有效时间单位为“ns”、“us”（或“µs”）、“ms”、“s”、“m”、“h”。

##### 为 Pod 增加 readinessGate

如果在 clb 端口绑定好之前，需要 Pod 处于 NotReady 状态，则需要为 Pod 增加 readinessGate 相关的 annotations

* "readinessgate.portpools.networkextension.bkbcs.tencent.com": "true"
* 存在此 annotations，则会为 Pod 增加 readinessGate

##### 为每个 Pod 增加端口段

如果需要为一个 pod 暴露一整个端口段，则需要在端口池 crd 中定义段的长度。注：部署在 AWS 中不支持端口段。

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: PortPool
metadata:
  name: test-pool1
  namespace: test
spec:
  poolItems:
  # 定义了一个包含31000-31099总共100个端口的端口池Item
  - itemName: item1 # 端口池item名称，每个item不能重名
    loadBalancerIDs: ["lb-00001"]
    startPort: 31000
    endPort: 31100
    # 此处定义为每个Pod
    segmentLength: 5
```

容器中注入的端口是

```yaml
apiVersion: v1
kind: Pod
metadata:
  annotations:
  # 注入的端口端口
    poolbindings.portpool.networkextension.bkbcs.tencent.com: '[
        {
            "poolName":"test-pool1",
            "poolNamespace":"test",
            "loadBalancerIDs":[
               "lb-00001"
            ],
            "poolItemLoadBalancers":[
             {
                    "loadbalancerName":"test-nj-loadtest-public1",
                    "loadbalancerID":"lb-00001",
                    "region":"ap-nanjing",
                    "type":"OPEN",
                    "ips":[
                        "1.1.1.1"
                    ]
            }
            ],
            "poolItemName":"item1",
            "protocol":"TCP",
            "startPort":31000,
            "endPort":31004,
            "rsStartPort":80
        }
    ]'
    portpools.networkextension.bkbcs.tencent.com: "true"
    ports.portpools.networkextension.bkbcs.tencent.com: test-pool1 TCP 80
    status.portpools.networkextension.bkbcs.tencent.com: Ready
    ......
```

##### 为 Pod 注入自定义字段

在创建端口池时，可以为每个 poolItem 指定自定义字段（external）
```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: PortPool
metadata:
  name: test-pool1
  namespace: test
spec:
  poolItems:
  # 定义了一个包含31000-31099总共100个端口的端口池Item
  - itemName: item1 # 端口池item名称，每个item不能重名
    loadBalancerIDs: ["lb-00001"]
    protocol: "TCP" # 端口池的协议，不填则默认为 "TCP,UDP"
    startPort: 31000
    endPort: 31100
    external: "test" #自定义字段
```
自定义字段会被透传到绑定的 pod 上，用户可以通过监听文件来使用这个字段（见 2.5）。
```yaml
apiVersion: v1
kind: Pod
metadata:
  annotations:
    # 注入的端口
    poolbindings.portpool.networkextension.bkbcs.tencent.com: '[
        {
            "poolName":"test-pool1",
            "poolNamespace":"test",
            "loadBalancerIDs":[
               "lb-00001"
            ],
            "poolItemLoadBalancers":[
             {
                    "loadbalancerName":"test-nj-loadtest-public1",
                    "loadbalancerID":"lb-00001",
                    "region":"ap-nanjing",
                    "type":"OPEN",
                    "ips":[
                        "1.1.1.1"
                    ]
            }
            ],
            "poolItemName":"item1",
            "protocol":"TCP",
            "startPort":31000,
            "endPort":0,
            "rsStartPort":80,
            "external":"test" # 透传字段
        }
    ]'
    portpools.networkextension.bkbcs.tencent.com: "true"
    ports.portpools.networkextension.bkbcs.tencent.com: test-pool1 TCP 80
    status.portpools.networkextension.bkbcs.tencent.com: Ready
  labels:
    app: nginx
  name: nginx-5c56b6f598-f64l7
  namespace: test
spec:
  containers:
  - env:
    - name: BCS_PORTPOOL_PORT_VIPLIST_TCP_80
      value: 1.1.1.1:31000
    image: nginx:1.15
    imagePullPolicy: IfNotPresent
    name: nginx
    ports:
    - containerPort: 80
      protocol: TCP
    volumeMounts:
    - mountPath: /etc/podinfo
      name: podinfo
  volumes:
  - downwardAPI:
      defaultMode: 420
      items:
      - fieldRef:
          apiVersion: v1
          fieldPath: metadata.annotations
        path: annotations
    name: podinfo
```
自定义字段需要更新时，可以直接修改 PortPool.Spec 中对应 poolItem 的 external，ingress 会将更新应用到所有相关的 pod 上。

##### 配置 grafana 监控

详细 metric 指标

| 指标类型 | 指标 | 自定义 Label | 单位 | 具体含义 |
| :-- | --- | --- | --- | --- |
| counter | bcs_network_ingress_controller_cloud_request_total | errcode(错误码), rpc（函数调用哦） | 次 | controller 请求云 API 的接口次数 |
| summary | bcs_network_ingress_controller_cloud_response_time_sum,<br />bcs_network_ingress_controller_cloud_response_time_count | rpc（函数调用）| sum（秒）,count（次）| controller 请求云 API 的接口返回时延概况 |
| histogram | bkbcs_ingressctrl_lib_request_latency_seconds_bucket | handler（接口 handler 名字），method（接口方法），status（状态码），system（外部系统名称） | 秒 | controller 请求外部接口时延|
| counter | bkbcs_ingressctrl_lib_request_total| handler（接口 handler 名字），method（接口方法），status（状态码），system（外部系统名称） | 次 | controller 请求外部接口次数|
| histogram | bkbcs_ingressctrl_api_request_latency_seconds_bucket | handler（接口 handler 名字），method（接口方法），status（状态码） | 秒 | controller 自身接口响应时延|
| counter | bkbcs_ingressctrl_api_request_total| handler（接口 handler 名字），method（接口方法），status（状态码） | 次 | controller 自身接口被请求次数|
| gauge | cloudloadbalance_backendhealth_backend_status| host（http 域名）,lbid（clb ID）,listenerid（监听器 ID）,path（http 路径）,port（端口号）,protocol（协议类型）,rsip（绑定的后段 IP）,rsport（后端端口） | 0 代表不健康 1 代表健康 2 代表未知 | 云负载均衡监听器后端健康状态|
| counter | bkbcs_ingressctrl_cache_poolitem_portitem_total| itemname（端口池 item 名称）,poolkey（端口池 key）,protocol（端口池协议） | 个 | 端口池端口数量|
| counter | bkbcs_ingressctrl_cache_poolitem_portitem_used | itemname（端口池 item 名称）,poolkey（端口池 key）,protocol（端口池协议） | 个 | 端口池已使用端口数量 |

### 11. 跨域绑定

#### 场景描述
满足 P2P 等游戏业务中，多地同服的场景。客户后端服务集群在广州，客户希望在上海、北京等多地创建 CLB，绑定相同的广州后端服务集群。起到游戏加速、流量收敛的作用，有效保证数据传输质量，降低时延。

#### 前置条件
* 为自己申请的 clb 实例开启 snat pro2.0（即跨域绑定 2.0）功能，参考 开启 [snat pro2.0](https://cloud.tencent.com/document/product/214/48180)
* 配置 Snat IP（选择一个当前 CLB 所在 VPC 的子网中的 IP），参考 开启 [snat pro2.0](https://cloud.tencent.com/document/product/214/48180)
* （非跨域直连没有此需求）如果在跨域情况下需要使用直连模式，确保用户的 Pod 使用的 underlay 网络（vpc-cni）

#### ingress 示例
```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test-cross
  namespace: ingress
  annotations:
    # 跨域绑定需要给跨域的 lb 加上地域，如：ap-chongqing:lb-xxxxxxxx
    networkextension.bkbcs.tencent.com/lbids: "ap-chongqing:lb-xxxxxxxx,ap-shanghai:lb-xxxxxxxx"
spec:
  rules:
  - port: 38080
    protocol: TCP
    services:
    - serviceName: nginx-host
      serviceNamespace: ingress
      servicePort: 8080
```

#### 端口池 PortPool 示例

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: PortPool
metadata:
  name: test-pool1
  namespace: ingress
spec:
  poolItems:
  - itemName: item1
    loadBalancerIDs: ["ap-chongqing:lb-xxxxxxxx", "ap-shanghai:lb-xxxxxxxx"]
    startPort: 31000
    endPort: 31100
```

#### 使用限制

* **SNAT IP 的数量限制：10**
    * 配置多个 SNAT IP 的场景原理
    * 数量单个 CLB 的单个规则（四层监听器、七层 location），单个 SNAT IP 后单个后端之间的连接数最大是 5.5 万个，若增加 SNAT IP 或增加后端服务时，连接数等比增加
    * 若某 CLB 只有 1 个 SNAT IP，CLB 只绑定了 1 个 IP 的一个端口，此时该后端服务最多支持 5.5w 个连接
    * 若某 CLB 有 2 个 SNAT IP，CLB 后端绑定了 10 个端口，此时该 CLB 总的连接数是：2 x 10 x 5.5w = 110w 个
* **SNAT IP 在删除时，该 IP 上的所有连接会全部断开，请谨慎操作。**


## 更多参数解释
```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  # ingress的名字
  name: bcs-ingress1
  # ingress的命名空间
  namespace: test
  annotations:
    # 可以通过id和name来关联clb实例，优先匹配id，以下annotation二选一
    # 通过此annotation来关联多个clb实例，value的形式为"lb1-xxxxx,lb2-xxxxx,ap-xxxx:lb3-xxxxx"
    networkextension.bkbcs.tencent.com/lbids: lb-xxxxxx
    # 通过此annotation来关联多个clb实例，value的形式为"name1,name2,ap-xxx:name3"
    networkextension.bkbcs.tencent.com/lbnames: name1
spec:
  # rules是一个数组，每个数组元素定义单个端口到一个或者多个Service的映射
  rules:
    # rule定义的端口号，rule之间的端口号不能冲突
  - port: 1111
    # rule定义的端口协议，可选有[HTTP, HTTPS, TCP, UDP]
    protocol: TCP
    # TCP或者UDP监听器转发属性
    # 详情参考链接 https://cloud.tencent.com/document/product/214/30693
    listenerAttribute:
      # 会话保持时间，单位：秒。可选值：30~3600，默认 0，表示不开启。
      sessionTime: 100
      # 负载均衡策略：可选值：WRR, LEAST_CONN
      lbPolicy: WRR
      # 健康检查策略
      healthCheck:
        # 是否开启健康检查，如果不设置该选项，默认开启，采用腾讯云默认值
        enabled: true
        # 健康检查的响应超时时间（仅适用于四层监听器），可选值：2~60，默认值：2，单位：秒。响应超时时间要小于检查间隔时间。
        timeout: 2
        # 健康检查探测间隔时间，默认值：5，可选值：5~300，单位：秒。
        intervalTime: 15
        # 健康阈值，默认值：3，表示当连续探测三次健康则表示该转发正常，可选值：2~10，单位：次。
        healthNum: 3
        # 不健康阈值，默认值：3，表示当连续探测三次不健康则表示该转发异常，可选值：2~10，单位：次。
        unHealthNum: 3
    # TCP端口或者UDP端口映射的Service的数组
    services:
      # service的名字
    - serviceName: test-tcp
      # service的命名空间的名字
      serviceNamespace: default
      # service定义的service port的名字
      servicePort: 1111
      # 是否直通Pod，默认为false
      isDirectConnect: true
      # 是否使用 hostPort，默认为false
      hostPort: true
      # 属于该service的监听器后端的权重（只有负载均衡为WRR时才生效）
      weight:
        value: 10
    # HTTP端口的映射规则
  - port: 2222
    protocol: HTTP
    # 只对HTTP或者HTTPS端口生效，7层协议端口映射规则数组（port+domain+path确定唯一的规则）
    layer7Routes:
      # 7层规则的域名
    - domain: www.qq.com
      # 7层规则的url
      path: /test1
      # 7层规则的转发详细属性
      # 详情参考链接 https://cloud.tencent.com/document/product/214/30691
      listenerAttribute:
        # 会话保持时间，单位：秒。可选值：30~3600，默认 0，表示不开启。
        sessionTime: 100
        # 负载均衡策略：可选值：WRR, LEAST_CONN, IP_HASH
        lbPolicy: LEAST_CONN
        # 健康检查策略, 如果不设置该选项，默认开启，采用腾讯云默认值
        healthCheck:
          # 是否开启健康检查
          enabled: true
          # 健康检查的响应超时时间（仅适用于四层监听器），可选值：2~60，默认值：2，单位：秒。响应超时时间要小于检查间隔时间。
          timeout: 2
          intervalTime: 15
          healthNum: 3
          unHealthNum: 3
          # 健康检查状态码（仅适用于HTTP/HTTPS转发规则、TCP监听器的HTTP健康检查方式）。可选值：1~31，默认 31。1 表示探测后返回值 1xx 代表健康，2 表示返回 2xx 代表健康，4 表示返回 3xx 代表健康，8 表示返回 4xx 代表健康，16 表示返回 5xx 代表健康。若希望多种返回码都可代表健康，则将相应的值相加。注意：TCP监听器的HTTP健康检查方式，只支持指定一种健康检查状态码。
          httpCode: 31
          # 健康检查路径（仅适用于HTTP/HTTPS转发规则、TCP监听器的HTTP健康检查方式）。
          httpCheckPath: /
          # 健康检查方法（仅适用于HTTP/HTTPS转发规则、TCP监听器的HTTP健康检查方式），默认值：HEAD，可选值HEAD或GET。
          httpCheckMethod: HEAD
      # HTTP或者HTTPS规则映射的后端数组
      services:
      - serviceName: test2
        serviceNamespace: default
        servicePort: 2222
        # 属于该service的监听器后端的权重（只有负载均衡为WRR时才生效）
        weight:
          value: 10
```

## 常见问题
如果遇到组件无法正常工作的情况下，通过如下方法来排查问题
1. 查看 gameingress-controller 组件的状态
    ```bash
    # 查看组件运行状态是否异常
    kubectl get pod -n bcs-system|grep 'gameingress-controller'
    kubectl describe pod gameingress-controller-xxx -n bcs-system
    ```

2. 查看 gameingress-controller 组件日志，常见问题如下：

    ```bash
    # 确认是否存在错误日志
    kubectl logs gameingress-controller-xxx -n bcs-system
    ```

- 日志显示 is not add to global route
  通常为 CLB 和集群不在一个 vpc，使用和集群相同 vpc 的 CLB 即可。

  

- 日志显示 has no permission
  表示部署 bcs-ingress-controller 使用的 secret id/ secret key 账号没有相关权限，可以参考 Ingress-controller 替换 secret id & secret key 流程 查看需要的权限。通常给 secret id 分配权限后，不需要重启 bcs-ingress-controller 和 ingress 实例，等同步完就可以了。

  

- bcs-ingress-controller 启动失败
  describe controller 的 pod 显示错误如下：
  Message: OCI runtime create failed: container_linux.go:380: starting container process caused: process_linux.go:545: container init caused: setenv: invalid argument: unknown
  原因：secretid 和 secretkey 没有进行 base64，参考 Ingress-controller 替换 secret id & secret key 流程 替换

  

- 腾讯云公有云端口段创建失败问题
  CreateListener failed, err [TencentCloudSDKError] Code=FailedOperation, Message=uin not allow to create port range listener.需要给腾讯云账户添加端口段白名单，请联系腾讯云助手添加

  

- 腾讯云公有云直通 Pod 绑定失败
  BatchRegisterTargets failed, err [TencentCloudSDKError] Code=InvalidParameterValue, Message=Account {0} is not network shift up, do not support to register other ip
  需要账户为带宽上移用户，请联系腾讯云助手确认

  

- 后端 ip 已经绑定到 clb 上，但是用 clb vip 不能访问

  - 检查 pod 是否正常访问，使用 pod ip 能否正常访问
  
  - 检查 cvm 安全组策略，是否放通 clb → cvm，参考 https://cloud.tencent.com/document/product/214/14733 设置
  
    


- 健康检查正常，但 clb vip 不能访问后端服务

  - 检查 clb 安全组，查看是否放通客户端 ip

  - 检查 cvm 安全组策略，是否放通 clb → cvm，参考 https://cloud.tencent.com/document/product/214/14733 设置

    

- 镜像拉取失败
查看组件库 values.yaml 镜像相关参数是否填写正确，镜像版本参考 bcs-ingress-controller Changelog
chart 在 v1.26.0-alpha.1 以上需要在 values.yaml 中填写 registry。




- 日志显示 invalid header field value "TC3-HMAC-SHA256 Credential……"
  原因：腾讯云 secret id& secret key 没配置正确，按照 Ingress-controller 替换 secret id & secret key 流程 更改即可。




- 重新安装后，有些 crd 没创建
  原因：可能是卸载和安装间隔太快，还没卸载干净
  解决方法：可以再尝试重装一下




- 日志显示 loadbalancer not found
  原因：部署 bcs-ingress-controller 时 values 填的 lb 地域和当前 lb 地域不一致
  解决方法：
  方法一：修改 values 中 tencentcloudRegion 字段为 lb 的地域，地域列表，修改完更新组件库即可
  方法二：修改 ingress 或 portpool 中声明的 lb id，格式改为 ap-xxx:lb-xxx




- Not support to register other ip ['xxx.xxx.xxx.xxx'] before enable SnatPro

  原因：clb 和集群不在一个地域

  解决方法：1. 需要使用与集群相同的 VPC 和相同的地域的 lb，或者开启 SnatPro 开启跨域绑定 2.0，参考 BCS Ingress Controller 跨地域绑定指引

  

- pod 创建等待时间很长，webhook 超时

  原因：在 webhook 请求前，有端口池正在创建中，持有了整个端口池的锁，需要等待端口池创建完成，释放了锁，webhook 才能继续执行。

  

- workload 声明了端口池，但 pod 没有分配 clb 端口
  原因可能有两个：

  - namespace 没有打 label，需要打上 bcs-ingress-controller label

    ```kubectl label ns {namespace} bcs-ingress-controller-inject=true```

  - portpool 端口声明 annotation 位置有问题，需要放在 worload template 里面，如：

    ```plain
    apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: nginx
      namespace: mars
      labels:
        app: nginx
    spec:
      replicas: 1
      selector:
        matchLabels:
          app: nginx
      template:
        metadata:
          annotations:
            # 此注解表示Pod需要注入端口池
            portpools.networkextension.bkbcs.tencent.com: "true"
            # 此注解表示Pod需要关联通命名空间下的端口池test-pool1，暴露端口containerPort 80，且为TCP协议
            ports.portpools.networkextension.bkbcs.tencent.com: "test-pool1 TCP 80"
    ```