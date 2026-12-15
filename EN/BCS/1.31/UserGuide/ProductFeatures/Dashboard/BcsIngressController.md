# Introduction to bcs-ingress-controller
bcs-ingress-controller is the extended Ingress of BlueKing Container Service. It provides flexible traffic access for business services in multi-cloud environments.

## Supported Cloud Providers
- Tencent TKE
- Amazon EKS
- Google GKE

# bcs-ingress-controller Guide for TKE

## Introduction to bcs-ingress-controller
bcs-ingress-controller is the extended Ingress of BlueKing Container Service. It provides flexible traffic access for business services in multi-cloud environments. The currently supported cloud providers are Tencent TKE, Amazon EKS, and Google GKE.

## Supported Features
- HTTPS, HTTP, TCP, and UDP protocols
- Configuration of parameters such as Tencent Cloud CLB health checks
- A single Ingress controlling several CLB instances at the same time
- Forwarding to NodePort and forwarding directly to Pods
- Forwarding traffic on a single port to several Services, with weights under the WRR load balancing method
- In direct-to-Pod mode, selecting Pods by label within a Service, with weights under the WRR load balancing method
- Port range mapping for StatefulSet and GameStatefulSet
- Client-side rate limiting and retry for cloud APIs
- Dynamic port allocation for any Pod
## Deploy bcs-ingress-controller
### 1. Tencent Cloud Account and Permissions
The SecretID and SecretKey used to deploy bcs-ingress-controller need at least the following permissions:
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

#### Account Authorization
To set individual permissions, add a custom policy (see https://cloud.tencent.com/document/product/598/37739) and then grant the policy to the sub-account.

For convenience, you can grant the sub-account the preset policies for full CLB access and read-only CVM access, so that no custom policy needs to be created. For example:


#### Generate a Secret ID and Secret Key
See https://cloud.tencent.com/document/product/598/37140 to generate a Secret ID and Secret Key with the sub-account.

### 2. Deploy the Component

Find "BcsIngressController" in Cluster Tools and click the enable button.


After configuring the region of the TKE cluster, the SecretID, and the SecretKey, click the enable button to deploy bcs-ingress-controller. Remember to Base64-encode the SecretID and SecretKey you enter.

```bash
echo -n "<SecretID>" | base64
echo -n "<SecretKey>" | base64
```




## Quick Start with bcs-ingress-controller
### 1. Create a CLB
See https://cloud.tencent.com/document/product/214/6149 to create a Tencent Cloud CLB. The region and VPC must be the same as those of the current cluster. Select the recommended instance type, that is, "Cloud Load Balancer (formerly Application Load Balancer)". The network type can be public or private, the IP version is IPv4, and the other settings can be left at their defaults.
After creation, go to the CLB console to get the CLB ID. For example:
### 2. Prepare a Workload
To verify that the Ingress binds Pod IPs, prepare the corresponding workload in advance. Save the following content as ingress-test.yaml:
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
Save the following content as the file nginx-sts.yaml:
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

Run the following commands to create the workloads:
```bash
kubectl apply -f ingress-test.yaml
kubectl apply -f nginx-sts.yaml
```
### 3. Security Groups
- CVM security group: controls the traffic from the CLB to CVMs. If "allow by default" is enabled, no specific CVM security group setting is needed; otherwise allow traffic from the CLB to the backend ports of the CVMs. For direct-to-Pod mode, set the security group with the Pod port as the backend port.
- CLB security group: controls the traffic from clients to the CLB. Allow the specified clients.


### 4. Quick Experience
#### NodePort Forwarding
Replace networkextension.bkbcs.tencent.com/lbids with your own LB.
After creation, check the Tencent Cloud CLB listeners to see whether port 38080 is created and whether the backend IP and port are correct. The IP should be the IP of the node where the Pod runs, and the port should be the NodePort of the Service.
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
#### CLB Direct to Pod
Replace networkextension.bkbcs.tencent.com/lbids with your own LB.
After creation, check the Tencent Cloud CLB listeners to see whether port 39090 is created and whether the backend IP and port are correct. The IP should be the Pod IP, and the port should be 80.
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
#### Port Ranges
Replace networkextension.bkbcs.tencent.com/lbids with your own LB.
After creation, check the Tencent Cloud CLB listeners to see whether the three port ranges 30000-30001, 30002-30003, and 30004-30005 are created. Because the test Pod listens only on port 80, only port 80 mapped by the vport is reachable. It is normal that 81 mapped by 30001, 82 mapped by 30002, 83 mapped by 30003, 84 mapped by 30004, and 85 mapped by 30005 are unreachable. The point is to check whether the CLB rules are created correctly.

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

#### Port Pools
Step 1: Create a port pool
Replace loadBalancerIDs with your own LB.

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
Check whether the PortPool is created. A status of ready means it was created successfully.
```plain
kubectl describe portpool pool1 -n ingress-test
```
Step 2: Declare that the namespace uses port pools
Add the label to the ingress-test namespace:
```bash
kubectl label ns ingress-test bcs-ingress-controller-inject=true
```
Step 3: Declare that the Pod uses the port pool
Add an annotation to the nginx Deployment created earlier to declare that it uses the port pool.
Content of the annotations:
```plain
portpools.networkextension.bkbcs.tencent.com: "true"
ports.portpools.networkextension.bkbcs.tencent.com: "{port pool name} {port protocol name} {port number}"
```
For example:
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
After creation, check the Tencent Cloud CLB listeners to see whether ports 31000 - 31009 are listened on. Port 80 mapped by 31000 works normally; the other ports have no backend bound because nothing listens on them in the container.

### Common Commands
```bash
# View Ingresses
kubectl get ingress.networkextension.bkbcs.tencent.com -n namespace
# View listeners
kubectl get listener -n namespace
# View port pools
kubectl get portpool -n namespace
# View the Pods bound to port pools
kubectl get portbinding -n namespace
```


## All Usage Scenarios of bcs-ingress-controller

### 1. CLB to Service NodePort

#### Scenario

* A NodePort Service named **test-svc** exists in the **default** namespace
* The Service **test-svc** has TCP port 8080, and the corresponding NodePort is 31003
* Port 8080 of the Service **test-svc** maps to port 8080 of the backend Pods
* The ID of the CLB instance is **lb-xxxxxxx**
* The cluster is an overlay cluster, and Pod IPs cannot be reached from outside the cluster
#### Expected Result
* CLB traffic cannot be forwarded to Pods directly and must go to the NodePort of the Service
* TCP port 38080 must be exposed externally

```text
clb(38080 port) ------> node where the Pods of the Service run (31003 port) -------> pod(8080)
```

Configuration example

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
### 2. CLB Direct to Pod
#### Scenario
* A NodePort Service named **test-svc** exists in the **default** namespace
* The Service **test-svc** has TCP port 28080
* Port 28080 of the Service **test-svc** maps to port 8080 of the Pods in the backend Deployment
* Pods have underlay IP addresses that can be reached from outside the cluster (or SnatPro is enabled on the CLB instance)
* The ID of the CLB instance is **lb-xxxxxxx**
#### Expected Result
* Assume the cluster is an underlay cluster and traffic must go directly to Pods
* TCP port 38080 must be exposed externally

```text
clb(38080 port) ------> pod(8080)
```

Configuration example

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
Note: The workload behind the Service must specify `containerPort` for the ports exposed by the containers in the `pod template`, for example:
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
        - containerPort: 80 # Corresponds to the targetPort in the Service
          protocol: TCP
```

### 3. Use hostPort
#### Scenario
* A Service named **test-svc** exists in the **default** namespace
* The Service **test-svc** has TCP port 28080
* Port 28080 of the Service **test-svc** maps to port 8080 of the Pods in the backend Deployment, and the hostPort of Pod port 8080 is 18080
* The ID of the CLB instance is **lb-xxxxxxx**

#### Expected Result

* TCP port 38080 must be exposed externally

```text
clb(38080 port) ------> pod hostPort(18080)
```

Configuration example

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

### 4. Expose Port 443 over HTTPS (One-way Authentication) with a CLB
#### Scenario

* A NodePort Service named **test-svc** exists in the **default** namespace
* The Service **test-svc** has TCP port 8080, and the corresponding NodePort is 31003
* Port 8080 of the Service **test-svc** maps to port 8080 of the backend Pods
* The cluster is an overlay cluster, and Pod IPs cannot be reached from outside the cluster
* The ID of the HTTPS certificate on Tencent Cloud is **xxx**, with one-way authentication
* The ID of the CLB instance is **lb-xxxxxxx**

#### Expected Result

* CLB traffic cannot be forwarded to Pods directly and must go to the NodePort of the Service
* TCP port 443 must be exposed externally

```text
clb(443 port)(www.qq.com)(/path1) ------> node where the Pods of the Service run (31003 port) -------> pod(8080)
```

Configuration example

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

### 5. Port Range Mapping for StatefulSet/GameStatefulSet

#### Scenario

* A StatefulSet named **gameserver** with 6 Pods exists in the **game** namespace
* Each Pod of **gameserver** must provide a UDP service externally on its own
* The port numbers of each Pod of **gameserver** must correspond to the Pod in a defined way
* The CLB goes directly to each Pod of **gameserver**; no extra settings are needed for underlay or host networks
* For the VPC routing solution (overlay), see [Using a load balancer directly connected to Pods on TKE](https://cloud.tencent.com/document/product/457/48793)
* The ID of the CLB instance is **lb-xxxxxxx**

#### Expected Result

* Port mapping
  * gameserver-0 maps to ports 30000~30004
  * gameserver-1 maps to ports 30005~30009
  * ...
  * gameserver-5 maps to ports 30020~30024

Configuration example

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
    # [startIndex, endIndex), a left-closed, right-open interval
    startIndex: 0
    endIndex: 6
    segmentLength: 5
    # StatefulSet and GameStatefulSet are currently supported
    workloadKind: StatefulSet
    workloadName: gameserver
    workloadNamespace: game
    # rsStartPort: 3000 # The start port of the backend Pods
    # isRsPortFixed: false # Whether all backend Pods use the same port
    # hostPort: false # Whether to use hostPort
```

Note:
* Port range mapping relies on the port range mapping API of public CLBs, which supports only the TCP and UDP protocols of public CLBs.
* When ignoreSegment is false, the port range API is used by default, that is, one rule per port range. When ignoreSegment is true, the ordinary API is used, that is, one rule per port.
* The port range API allows more ports to be registered on one CLB instance.
* Using hostPort requires enabling `isRsPortFixed` and `ignoreSegment`, and the `containerPort` and `hostPort` of all ports in the port range must be defined. If the random hostPort solution is used, hostPort does not need to be specified manually.

### 6. Random HostPort
#### Scenario
Kubernetes has become mainstream, but the solutions for bringing traffic into a Kubernetes cluster do not fit every scenario perfectly:

In general, traffic entering the cluster from outside must be forwarded by a Service or Ingress, which costs some performance. In addition, Kubernetes Services do not balance long-lived TCP connections well when the number of connections is small (for example, 30 connections), which leads to unbalanced load for long-connection services, wasted resources, and a potentially larger blast radius when failures occur.
Many cloud providers can connect load balancers directly to Pods with the help of the cloud network, but Pods then consume underlay IP resources in the VPC. On bare-metal machines, Pods cannot be accessed directly.
Without cloud infrastructure, Pods cannot discover services across clusters.
Stateful services need to access each other and be accessed from outside at the same time.
By using the hostPort feature of Kubernetes with random hostPort allocation, cross-cluster access between Pods can be provided even without special support from the cloud network, while avoiding the performance overhead of Service-layer forwarding. The listening port of a Pod is mapped to a random available port on its node, so that the Pod can be reached through this node port from both inside and outside the cluster.

The flow is as follows:

When a Pod starts, the port the Pod wants to listen on is mapped to a random available port on the node where the Pod runs.
Before the processes in the Pod start, the IP and port of the node are passed to the business process in the Pod through environment variables.
When the business process in the Pod starts, it can announce the IP and port of the node to other business processes inside or outside the cluster through service discovery or similar mechanisms.
Other business processes inside or outside the cluster access the IP and port of the node, and the node forwards the traffic to the Pod, which achieves communication with the Pod.

#### Usage
* Pods with a specific annotation are hooked

```shell
randhostport.webhook.bkbcs.tencent.com: "true"
ports.randhostport.webhook.bkbcs.tencent.com: "8080,metric"
```

* How the content of an injected Pod changes

The Deployment before injection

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
        # Can be a port name or a port number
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

The Pod after injection

Users can finally get the injected information from the following environment variables:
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
      # Labels related to the random hostPort are injected for Pod affinity scheduling, to prevent scheduling failures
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
  # Pod affinity is injected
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
#### Detailed Design

##### Overall Architecture



* randhostport exists as a plugin of bcs-webhook-server, which reduces deployment complexity and the pressure on kube-apiserver
* randhostport intercepts the creation of specific Pods and watches Pod changes
* randhostport maintains a pool of port resources

##### Random Port Allocation Policy



* A priority queue of (port number, number of Pods allocated) mappings is maintained, with the number of allocated Pods as the priority. The port number with the fewest allocated Pods is always chosen as the random hostPort.
* Each time a Pod is added or deleted, the Quantity of the corresponding port number in the priority queue is updated.

### 7. Weights Between Services in NodePort Mode

#### Scenario

* Two Services named **svc1** and **svc2** exist in the **test** namespace
* Both **svc1** and **svc2** have TCP port 8080. The NodePort of **svc1** is 31003, and the NodePort of **svc2** is 31004
* 80% of the traffic goes to svc1 and 20% goes to svc2
* The ID of the CLB instance is **lb-xxxxxxx**

#### Expected Result

```text
clb(38080 port) -----80%---> node where the Pods of service svc1 run (31003 port) -----> svc1 pods(8080)
                  |--20%---> node where the Pods of service svc2 run (31004 port) -----> svc2 pod(8080)
```

Configuration example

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
      # Note: the weight here is only the weight of the RS in the CLB console. The final traffic ratio also depends on the number of backend instances
      weight:
        value: 80
    - serviceName: svc2
      serviceNamespace: default
      servicePort: 8080
      weight:
        value: 20
```

### 8. Weights Between Pods of Different Deployments Behind One Service in Direct Mode
#### Scenario

* A Service named nginx-svc2 exists and is associated with two different Deployments, nginx-v2-1 and nginx-v2-2
* The pod template labels of nginx-v2-1 and nginx-v2-2 are different

#### Expected Result

* The RS IP weight on the CLB for the Pods of nginx-v2-1 is 10
* The RS IP weight on the CLB for the Pods of nginx-v2-2 is 20

Configuration example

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

### 9. One-to-one HTTP Port Mapping for StatefulSet
#### Scenario

* A StatefulSet named **gameserver** with 6 Pods exists in the **game** namespace
* Each Pod of **gameserver** must provide an HTTPS service externally on its own
* The port numbers of each Pod of **gameserver** must correspond to the Pod in a defined way
* **gameserver** has underlay IP addresses or uses host mode, or the Global Router direct mode is enabled on the CLB
* The ID of the CLB instance is **lb-xxxxxxx**

#### Expected Result

* Port mapping
  gameserver-0 maps to port 30000
  gameserver-1 maps to port 30001
  ...
  gameserver-5 maps to port 30005

* Configuration example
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

### 10. Dynamically Allocate Cloud Load Balancer Ports to Pods

#### Scenario
In some business scenarios, services expose public IPs and ports directly to clients to reduce latency. However, configuring public IP addresses directly on servers carries security risks, consumes many public IPs, and cannot guarantee high availability. Major cloud providers therefore offer highly available cloud load balancers, which protect against network attacks, reduce the number of exposed IP addresses, and eliminate single points of failure.
In cloud-native architectures, major cloud providers offer implementations that connect the native Kubernetes LoadBalancer and Ingress to cloud load balancers, but none of them can expose public ports for a single service instance. With bcs-ingress-controller provided by BCS, users can allocate a port or a range of ports to a single Pod, but the mapping rules must be designed in advance, which is not convenient or intuitive to manage with multiple environments and versions. A more intuitive solution is desired, in which a single Pod can be bound to cloud load balancer ports without setting mapping rules in advance. The solution needs the following capabilities:

* Maintain a pool of cloud load balancer port resources, to which cloud load balancers can be added and removed dynamically
* Pods bind port resources with simple annotations
* The program in a Pod needs to read the bound load balancer and port information, and some mechanism must tell the Pod whether binding is complete
* Several cloud load balancers can be allocated to the same port of a Pod, for access through multiple carriers
* A time window is added to port allocation, so that a Pod with the same name can reuse the original VIP and port after it is rescheduled
* The available port resources in the cluster are observable
#### Operation Guide
##### Create a Port Pool

Assuming we already have a CLB instance with the ID lb-00001, we can create a port pool resource:

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: PortPool
metadata:
  name: test-pool1
  namespace: test
spec:
  poolItems:
  # Defines a port pool item with 100 ports in total, 31000-31099
  - itemName: item1 # The name of the port pool item; item names must be unique
    loadBalancerIDs: ["lb-00001"]
    protocol: "TCP" # The protocol of the port pool; defaults to "TCP,UDP" if not set
    startPort: 31000
    endPort: 31100
```

After the PortPool is created, it is initialized and the load balancer listeners are created in advance. Port resources can be bound only after the status of the items in the PortPool becomes Ready.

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
    # This means the port pool item has been initialized successfully
    status: Ready
```

##### Add the Port Injection Label to the Namespace of the Pods

```shell
kubectl label ns test bcs-ingress-controller-inject=true
```

##### Add Port Pool Annotations to the Pod Template

Add just two annotations to the Pod template to inject ports from the port pool into Pods:

* portpools.networkextension.bkbcs.tencent.com: "true"
* ports.portpools.networkextension.bkbcs.tencent.com: "{port pool name} {port protocol name} {port number}"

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
        # This annotation means the Pod needs ports injected from a port pool
        portpools.networkextension.bkbcs.tencent.com: "true"
        # This annotation means the Pod is associated with the port pool test-pool1 in the same namespace and exposes containerPort 80 over TCP
        ports.portpools.networkextension.bkbcs.tencent.com: "test-pool1 TCP 80"
    spec:
      containers:
      - name: nginx
        image: nginx:latest
        ports:
        - containerPort: 80
        # Mount the annotations to the directory /etc/podinfo; you can define this path yourself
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

##### Read Port Information and Port Binding Status

After a Pod is created, bcs-ingress-controller automatically injects port information into the Pod, and modifies the annotations of the Pod dynamically to notify it as port binding progresses.

* poolbindings.portpool.networkextension.bkbcs.tencent.com: the detailed port information injected into the Pod dynamically
* status.portpools.networkextension.bkbcs.tencent.com: the port binding status of the Pod, which changes from NotReady to Ready when binding succeeds

```yaml
apiVersion: v1
kind: Pod
metadata:
  annotations:
    # The injected ports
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

Because the annotations of the Pod are mounted as a file through the downwardAPI, the user application can watch the content of the file to follow changes in the port binding status of the Pod.

After entering the container, the content of the file is as follows:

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

##### Delete a Port Pool

A PortPool whose ports have been allocated cannot be deleted directly. Clean up the workloads that use the port pool first, and delete the PortPool after the workloads are cleaned up.

Command for viewing the Pods that use port pools:

```plain
kubectl get portbinding --all-namespaces
```

The name and namespace of a portbinding are the name and namespace of the Pod that uses the port pool.

##### Detailed Port Pool Configuration

Notes:

* Items can be added to and removed from a PortPool dynamically
* Once defined, the loadBalancerIDs of an item cannot be modified; they can only be changed by deleting and recreating the item
* An item whose ports are in use cannot be deleted; it can be deleted after the ports are released
* The startPort of an item cannot be modified; endPort can be increased but not decreased
* AWS does not support listening on several protocols on one port, so the protocol must be specified in the `protocol` field of the item and can only be `TCP` or `UDP`. Tencent Cloud can listen on both protocols at the same time; to create a port pool with both protocols, leave this parameter unset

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

* Declaring a port pool in the form of port ranges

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
    # 1000 ports are declared here, 5 ports per range, which can serve 200 Pods in total
    startPort: 30000
    endPort: 31000
    segmentLength: 5
```

##### More Forms of Pod Annotations

```yaml
# If only the name of the port pool is specified, the port pool is looked up in the namespace of the Pod by default
# Available protocols: [TCP, UDP, TCP_UDP]
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool-sample TCP 8000

# Expose TCP and UDP ports at the same time
# Two ports with the same port number, one TCP and one UDP, are actually allocated to the Pod
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool-sample TCP_UDP 8000

# The namespace of the port pool can be specified
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool1.ns1 TCP 8000

# The Pod hostPort can be bound. For example, 8000 is the containerPort, and the hostPort of that containerPort is used when binding the LB
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool1.ns1 TCP 8000/hostport

# A port name can be used as the index
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool1.ns1 TCP httpport

# If the protocol is not specified, the port is allocated with the protocol of the container by default
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool1.ns1 httpport

# Multiple ports
ports.portpools.networkextension.bkbcs.tencent.com: |-
  portpool1.ns1 TCP 8000
  portpool1.ns1 UDP 8000
  portpool2.ns1 TCP 8080

# Multiple ports
ports.portpools.networkextension.bkbcs.tencent.com: "portpool1.ns1 TCP 8000;portpool1.ns1 UDP 8000;portpool2.ns1 TCP 8080"
```

##### Set a Retention Time for Pod Ports

In some cases the Pod name is fixed, and users want a Pod with a fixed name to keep using the original VIP and port after it is rebuilt. Use the following annotation to set the retention time of the VIP and port:

* "keepduration.portbinding.bkbcs.tencent.com": "5m"

A duration string is a sequence of decimal numbers, such as "5m" or "2h45m". Valid time units are "ns", "us" (or "µs"), "ms", "s", "m", and "h".

##### Add a readinessGate to Pods

If a Pod must stay NotReady until the CLB port is bound, add the readinessGate annotations to the Pod:

* "readinessgate.portpools.networkextension.bkbcs.tencent.com": "true"
* If these annotations exist, a readinessGate is added to the Pod

##### Add a Port Range to Each Pod

To expose a whole port range for one Pod, define the length of the range in the port pool CRD. Note: port ranges are not supported for deployments on AWS.

```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: PortPool
metadata:
  name: test-pool1
  namespace: test
spec:
  poolItems:
  # Defines a port pool item with 100 ports in total, 31000-31099
  - itemName: item1 # The name of the port pool item; item names must be unique
    loadBalancerIDs: ["lb-00001"]
    startPort: 31000
    endPort: 31100
    # Defined here for each Pod
    segmentLength: 5
```

The ports injected into the container are:

```yaml
apiVersion: v1
kind: Pod
metadata:
  annotations:
  # The injected ports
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

##### Inject a Custom Field into Pods

When creating a port pool, a custom field (external) can be specified for each poolItem:
```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: PortPool
metadata:
  name: test-pool1
  namespace: test
spec:
  poolItems:
  # Defines a port pool item with 100 ports in total, 31000-31099
  - itemName: item1 # The name of the port pool item; item names must be unique
    loadBalancerIDs: ["lb-00001"]
    protocol: "TCP" # The protocol of the port pool; defaults to "TCP,UDP" if not set
    startPort: 31000
    endPort: 31100
    external: "test" # Custom field
```
The custom field is passed through to the bound Pods, and users can use it by watching the file (see 2.5).
```yaml
apiVersion: v1
kind: Pod
metadata:
  annotations:
    # The injected ports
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
            "external":"test" # Pass-through field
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
To update the custom field, modify the external of the corresponding poolItem in PortPool.Spec directly; the controller applies the update to all related Pods.

##### Configure Grafana Monitoring

Detailed metrics

| Metric type | Metric | Custom labels | Unit | Meaning |
| :-- | --- | --- | --- | --- |
| counter | bcs_network_ingress_controller_cloud_request_total | errcode (error code), rpc (function call) | count | Number of cloud API requests made by the controller |
| summary | bcs_network_ingress_controller_cloud_response_time_sum,<br />bcs_network_ingress_controller_cloud_response_time_count | rpc (function call) | sum (seconds), count | Overview of the response latency of cloud API requests made by the controller |
| histogram | bkbcs_ingressctrl_lib_request_latency_seconds_bucket | handler (handler name), method (API method), status (status code), system (external system name) | seconds | Latency of requests from the controller to external APIs |
| counter | bkbcs_ingressctrl_lib_request_total | handler (handler name), method (API method), status (status code), system (external system name) | count | Number of requests from the controller to external APIs |
| histogram | bkbcs_ingressctrl_api_request_latency_seconds_bucket | handler (handler name), method (API method), status (status code) | seconds | Response latency of the controller's own APIs |
| counter | bkbcs_ingressctrl_api_request_total | handler (handler name), method (API method), status (status code) | count | Number of requests to the controller's own APIs |
| gauge | cloudloadbalance_backendhealth_backend_status | host (HTTP domain), lbid (CLB ID), listenerid (listener ID), path (HTTP path), port (port number), protocol (protocol type), rsip (bound backend IP), rsport (backend port) | 0 means unhealthy, 1 means healthy, 2 means unknown | Backend health status of cloud load balancer listeners |
| counter | bkbcs_ingressctrl_cache_poolitem_portitem_total | itemname (port pool item name), poolkey (port pool key), protocol (port pool protocol) | count | Number of ports in the port pool |
| counter | bkbcs_ingressctrl_cache_poolitem_portitem_used | itemname (port pool item name), poolkey (port pool key), protocol (port pool protocol) | count | Number of used ports in the port pool |

### 11. Cross-region Binding

#### Scenario
This serves scenarios such as P2P games in which players in several regions share the same servers. The backend service cluster of a customer is in Guangzhou, and the customer wants to create CLBs in several regions such as Shanghai and Beijing and bind them to the same backend cluster in Guangzhou. This accelerates games and converges traffic, effectively guaranteeing data transmission quality and reducing latency.

#### Prerequisites
* Enable SNAT Pro 2.0 (that is, cross-region binding 2.0) for your CLB instance. See [SNAT Pro 2.0](https://cloud.tencent.com/document/product/214/48180)
* Configure the SNAT IP (select an IP in a subnet of the VPC where the CLB is located). See [SNAT Pro 2.0](https://cloud.tencent.com/document/product/214/48180)
* (Not required when no cross-region direct connection is needed) To use direct mode across regions, make sure the Pods use an underlay network (VPC-CNI)

#### Ingress Example
```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  name: test-cross
  namespace: ingress
  annotations:
    # For cross-region binding, add the region to the cross-region LB, for example ap-chongqing:lb-xxxxxxxx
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

#### PortPool Example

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

#### Limitations

* **Limit on the number of SNAT IPs: 10**
    * How configuring several SNAT IPs works
    * For a single rule (layer-4 listener or layer-7 location) of a single CLB, the maximum number of connections between a single SNAT IP and a single backend is 55,000. The number of connections grows proportionally when SNAT IPs or backends are added
    * If a CLB has only 1 SNAT IP and is bound to only one port of 1 IP, the backend service supports at most 55,000 connections
    * If a CLB has 2 SNAT IPs and 10 ports are bound on its backend, the total number of connections of the CLB is 2 x 10 x 55,000 = 1,100,000
* **When a SNAT IP is deleted, all connections on that IP are disconnected. Proceed with caution.**


## More Parameter Descriptions
```yaml
apiVersion: networkextension.bkbcs.tencent.com/v1
kind: Ingress
metadata:
  # The name of the Ingress
  name: bcs-ingress1
  # The namespace of the Ingress
  namespace: test
  annotations:
    # CLB instances can be associated by ID or by name; ID is matched first. Use one of the following two annotations
    # Use this annotation to associate several CLB instances. The value has the form "lb1-xxxxx,lb2-xxxxx,ap-xxxx:lb3-xxxxx"
    networkextension.bkbcs.tencent.com/lbids: lb-xxxxxx
    # Use this annotation to associate several CLB instances. The value has the form "name1,name2,ap-xxx:name3"
    networkextension.bkbcs.tencent.com/lbnames: name1
spec:
  # rules is an array. Each element defines the mapping from a single port to one or more Services
  rules:
    # The port number defined by the rule. Port numbers of different rules must not conflict
  - port: 1111
    # The port protocol defined by the rule. Options: [HTTP, HTTPS, TCP, UDP]
    protocol: TCP
    # Forwarding attributes of the TCP or UDP listener
    # For details, see https://cloud.tencent.com/document/product/214/30693
    listenerAttribute:
      # Session persistence time in seconds. Valid values: 30~3600. The default is 0, which means disabled.
      sessionTime: 100
      # Load balancing policy. Valid values: WRR, LEAST_CONN
      lbPolicy: WRR
      # Health check policy
      healthCheck:
        # Whether to enable health checks. If this option is not set, health checks are enabled by default with the Tencent Cloud defaults
        enabled: true
        # Response timeout of health checks (layer-4 listeners only). Valid values: 2~60. Default: 2. Unit: seconds. The response timeout must be less than the check interval.
        timeout: 2
        # Health check interval. Default: 5. Valid values: 5~300. Unit: seconds.
        intervalTime: 15
        # Healthy threshold. Default: 3, which means forwarding is considered normal after three consecutive healthy probes. Valid values: 2~10.
        healthNum: 3
        # Unhealthy threshold. Default: 3, which means forwarding is considered abnormal after three consecutive unhealthy probes. Valid values: 2~10.
        unHealthNum: 3
    # Array of Services mapped by the TCP or UDP port
    services:
      # The name of the Service
    - serviceName: test-tcp
      # The namespace of the Service
      serviceNamespace: default
      # The name of the service port defined by the Service
      servicePort: 1111
      # Whether to go directly to Pods. Default: false
      isDirectConnect: true
      # Whether to use hostPort. Default: false
      hostPort: true
      # The weight of the listener backends that belong to this Service (takes effect only when the load balancing policy is WRR)
      weight:
        value: 10
    # Mapping rules of the HTTP port
  - port: 2222
    protocol: HTTP
    # Takes effect only for HTTP or HTTPS ports. Array of layer-7 port mapping rules (port + domain + path identify a unique rule)
    layer7Routes:
      # The domain of the layer-7 rule
    - domain: www.qq.com
      # The URL of the layer-7 rule
      path: /test1
      # Detailed forwarding attributes of the layer-7 rule
      # For details, see https://cloud.tencent.com/document/product/214/30691
      listenerAttribute:
        # Session persistence time in seconds. Valid values: 30~3600. The default is 0, which means disabled.
        sessionTime: 100
        # Load balancing policy. Valid values: WRR, LEAST_CONN, IP_HASH
        lbPolicy: LEAST_CONN
        # Health check policy. If this option is not set, health checks are enabled by default with the Tencent Cloud defaults
        healthCheck:
          # Whether to enable health checks
          enabled: true
          # Response timeout of health checks (layer-4 listeners only). Valid values: 2~60. Default: 2. Unit: seconds. The response timeout must be less than the check interval.
          timeout: 2
          intervalTime: 15
          healthNum: 3
          unHealthNum: 3
          # Health check status codes (only for HTTP/HTTPS forwarding rules and the HTTP health check of TCP listeners). Valid values: 1~31. Default: 31. 1 means 1xx responses are healthy, 2 means 2xx responses are healthy, 4 means 3xx responses are healthy, 8 means 4xx responses are healthy, and 16 means 5xx responses are healthy. To treat several kinds of responses as healthy, add the corresponding values. Note: the HTTP health check of TCP listeners supports only one health check status code.
          httpCode: 31
          # Health check path (only for HTTP/HTTPS forwarding rules and the HTTP health check of TCP listeners).
          httpCheckPath: /
          # Health check method (only for HTTP/HTTPS forwarding rules and the HTTP health check of TCP listeners). Default: HEAD. Valid values: HEAD or GET.
          httpCheckMethod: HEAD
      # Array of backends mapped by the HTTP or HTTPS rule
      services:
      - serviceName: test2
        serviceNamespace: default
        servicePort: 2222
        # The weight of the listener backends that belong to this Service (takes effect only when the load balancing policy is WRR)
        weight:
          value: 10
```

## FAQ
If the component does not work properly, troubleshoot as follows:
1. Check the status of the gameingress-controller component
    ```bash
    # Check whether the running status of the component is abnormal
    kubectl get pod -n bcs-system|grep 'gameingress-controller'
    kubectl describe pod gameingress-controller-xxx -n bcs-system
    ```

2. Check the logs of the gameingress-controller component. Common problems are as follows:

    ```bash
    # Check whether there are error logs
    kubectl logs gameingress-controller-xxx -n bcs-system
    ```

- The log shows "is not add to global route"
  This usually means the CLB and the cluster are not in the same VPC. Use a CLB in the same VPC as the cluster.

  

- The log shows "has no permission"
  This means the account of the secret ID/secret key used to deploy bcs-ingress-controller lacks the required permissions. See the process for replacing the secret ID and secret key of the ingress controller for the permissions needed. Usually, after permissions are granted to the secret ID, bcs-ingress-controller and the Ingress instances do not need to be restarted; just wait for synchronization.

  

- bcs-ingress-controller fails to start
  Describing the Pod of the controller shows the following error:
  Message: OCI runtime create failed: container_linux.go:380: starting container process caused: process_linux.go:545: container init caused: setenv: invalid argument: unknown
  Cause: the secret ID and secret key are not Base64-encoded. Replace them by following the process for replacing the secret ID and secret key of the ingress controller.

  

- Creating a port range fails on Tencent Cloud public cloud
  CreateListener failed, err [TencentCloudSDKError] Code=FailedOperation, Message=uin not allow to create port range listener. The Tencent Cloud account must be added to the port range allowlist. Contact Tencent Cloud support to add it.

  

- Direct-to-Pod binding fails on Tencent Cloud public cloud
  BatchRegisterTargets failed, err [TencentCloudSDKError] Code=InvalidParameterValue, Message=Account {0} is not network shift up, do not support to register other ip
  The account must be a bandwidth-shift-up (bill-by-CLB) account. Contact Tencent Cloud support to confirm.

  

- The backend IP is bound to the CLB, but the service cannot be accessed through the CLB VIP

  - Check whether the Pod can be accessed normally with the Pod IP
  
  - Check whether the CVM security group policy allows CLB → CVM. See https://cloud.tencent.com/document/product/214/14733
  
    


- Health checks are normal, but the backend service cannot be accessed through the CLB VIP

  - Check whether the CLB security group allows the client IP

  - Check whether the CVM security group policy allows CLB → CVM. See https://cloud.tencent.com/document/product/214/14733

    

- Image pull fails
Check whether the image parameters in the values.yaml of Cluster Tools are correct. For image versions, see the bcs-ingress-controller changelog.
For chart versions above v1.26.0-alpha.1, the registry must be set in values.yaml.




- The log shows invalid header field value "TC3-HMAC-SHA256 Credential..."
  Cause: the Tencent Cloud secret ID and secret key are not configured correctly. Change them by following the process for replacing the secret ID and secret key of the ingress controller.




- Some CRDs are not created after reinstallation
  Cause: the interval between uninstalling and installing may have been too short, and the uninstallation had not finished.
  Solution: try reinstalling again.




- The log shows "loadbalancer not found"
  Cause: the LB region set in the values when bcs-ingress-controller was deployed differs from the region of the current LB.
  Solution:
  Method 1: change the tencentcloudRegion field in the values to the region of the LB (see the region list), and then update the component in Cluster Tools.
  Method 2: change the LB ID declared in the Ingress or PortPool to the format ap-xxx:lb-xxx.




- Not support to register other ip ['xxx.xxx.xxx.xxx'] before enable SnatPro

  Cause: the CLB and the cluster are not in the same region.

  Solution: 1. Use an LB in the same VPC and the same region as the cluster, or enable SnatPro for cross-region binding 2.0. See the BCS Ingress Controller cross-region binding guide.

  

- Pod creation waits for a long time and the webhook times out

  Cause: before the webhook request, a port pool was being created and held the lock of the whole port pool. The webhook can continue only after the port pool is created and the lock is released.

  

- The workload declares a port pool, but no CLB port is allocated to the Pod
  There are two possible causes:

  - The namespace is not labeled. Add the bcs-ingress-controller label to it

    ```kubectl label ns {namespace} bcs-ingress-controller-inject=true```

  - The port pool annotation is in the wrong place. It must be placed in the workload template, for example:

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
            # This annotation means the Pod needs ports injected from a port pool
            portpools.networkextension.bkbcs.tencent.com: "true"
            # This annotation means the Pod is associated with the port pool test-pool1 in the same namespace and exposes containerPort 80 over TCP
            ports.portpools.networkextension.bkbcs.tencent.com: "test-pool1 TCP 80"
    ```