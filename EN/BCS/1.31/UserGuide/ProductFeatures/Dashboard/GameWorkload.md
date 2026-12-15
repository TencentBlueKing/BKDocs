# GameWorkload User Guide
## Features

GameDeployment is an enhanced Deployment for stateless services, customized for game scenarios.

GameStatefulSet is an enhanced StatefulSet for stateful services, customized for game scenarios.

### GameDeployment
- Highly available deployment of the operator
- Rolling update and in-place update
- Graceful deletion and update
- Canary release by setting a partition
- Step-by-step automated canary release
- HPA support
- Deletion of specified Pods
- Injection of a unique index into Pods
- Protection against accidental deletion
- Optional readinessGate
### GameStatefulSet

- Highly available deployment of the operator
- Automatic Pod migration when a node is lost
- Graceful deletion and update
- Rolling update and in-place update
- Step-by-step automated canary release
- Parallel update
- The maxSurge and maxUnavailable fields
- HPA support
- Protection against accidental deletion

## Component Installation



## Quick Experience
### GameDeployment

#### Create an Instance

Save the following content as gamedeployment-inplaceupdate.yaml and run `kubectl apply -f gamedeployment-inplaceupdate.yaml`.
```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: HookTemplate
metadata:
  name: test-hooktemplate
  labels:
      io.tencent.bcs.dev/deletion-allow: Always
spec:
  metrics:
  - name: webtest
    count: 10
    interval: 5s
    successfulLimit: 1
    successCondition: "asInt(result) == 1"
    provider:
      web:
        url: http://{{ args.PodIP }}:8080/hook
        jsonPath: "{$.result}"
        timeoutSeconds: 60  
  - name: webtest2
    count: 10
    interval: 2s
    successfulLimit: 1
    successCondition: "asInt(result) == 1"
    provider:
      web:
        url: http://{{ args.PodIP }}:8080/hook
        jsonPath: "{$.result}"
        timeoutSeconds: 60

---
apiVersion: tkex.tencent.com/v1alpha1
kind: HookTemplate
metadata:
  name: test-post
  labels:
      io.tencent.bcs.dev/deletion-allow: Always
spec:
  metrics:
  - name: patch-test
    provider:
      kubernetes:
        function: patch
        fields:
          - path: metadata.annotations.io.tencent.bcs.dev/game-pod-deleting
            value: "false"
    successfulLimit: 1
    interval: 10s
  - name: get-test
    provider:
      kubernetes:
        function: get
        fields:
          - path: metadata.annotations.io.tencent.bcs.dev/game-pod-deleting
            value: "false"
    successfulLimit: 1
    interval: 10s

---
apiVersion: tkex.tencent.com/v1alpha1
kind: GameDeployment
metadata:
  name: test-gamedeploy
  labels:
    app: test-gamedeploy
    io.tencent.bcs.dev/deletion-allow: Always
  annotations:
    tkex.bkbcs.tencent.com/gamedeployment-index-on: "true"
    tkex.bkbcs.tencent.com/gamedeployment-index-range: '{"podStartIndex": 100, "podEndIndex": 110}'
spec:
  updateStrategy:
    type: InplaceUpdate
    maxSurge: 0
    maxUnavailable: 25%
    partition: 0
  replicas: 2
  selector:
    matchLabels:
      app: test-gamedeploy
  preDeleteUpdateStrategy:
    hook:
      templateName: test-hooktemplate
  preInplaceUpdateStrategy:
    hook:
      templateName: test-hooktemplate
  postInplaceUpdateStrategy:
    hook:
      templateName: test-post
  template:
    metadata:
      labels: 
        app: test-gamedeploy
      annotations:
        io.tencent.bcs.dev/pod-cost-metrics-name: cpu;memory
        io.tencent.bcs.dev/pod-cost-metrics-weight: 2;0.001
        io.tencent.bcs.dev/pod-deletion-cost-sort-method: ascend
    spec:
      containers:
      - name: web
        image: hub.bktencent.com/blueking/game-demo:0.0.1
        imagePullPolicy: IfNotPresent
```
The expected result after creation is as follows:
```bash
# kubectl get gamedeployments.tkex.tencent.com  
NAME              DESIRED   UPDATED   UPDATED_READY   READY   TOTAL   AGE
test-gamedeploy   2         2         2               2       2       3m27s

# kubectl get hooktemplates.tkex.tencent.com 
NAME                AGE
test-hooktemplate   12m
test-post           12m
```
#### In-place Update
In gamedeployment-inplaceupdate.yaml, change the image of the GameDeployment to `image: hub.bktencent.com/blueking/game-demo:0.0.2`, and then run `kubectl apply -f gamedeployment-inplaceupdate.yaml`.

The expected result is as follows:
```bash
# kubectl get hookrun  
NAME                                                           PHASE     AGE
preinplace-test-gamedeploy-75c467595-wt9g5-test-hooktemplate   Running   7s
```
After a while, the preinplace HookRun finishes and the postinplace HookRun starts (a HookRun is deleted automatically after it finishes, so you may not see it in time; focus on whether the Pods are updated).

```bash
# kubectl get hookrun 
NAME                                                     PHASE     AGE
postinplace-test-gamedeploy-5ccfb5c6c4-b5w28-test-post   Running   3s
```

After the update is complete, the RESTARTS count of the corresponding Pods increases by one.
```bash
# kubectl get pod      
NAME                    READY   STATUS    RESTARTS   AGE
test-gamedeploy-b5w28   1/1     Running   1          102s
test-gamedeploy-wt9g5   1/1     Running   1          102s
```

#### Rolling Update
Save the following content in the file gamedeployment-rollingupdate.yaml:

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: GameDeployment
metadata:
  name: test-gamedeploy
  labels:
    app: test-gamedeploy
    io.tencent.bcs.dev/deletion-allow: Always
  annotations:
    tkex.bkbcs.tencent.com/gamedeployment-index-on: "true"
    tkex.bkbcs.tencent.com/gamedeployment-index-range: '{"podStartIndex": 100, "podEndIndex": 110}'
spec:
  updateStrategy:
    type: RollingUpdate
  replicas: 2
  selector:
    matchLabels:
      app: test-gamedeploy
  preDeleteUpdateStrategy:
    hook:
      templateName: test-hooktemplate
  preInplaceUpdateStrategy:
    hook:
      templateName: test-hooktemplate
  postInplaceUpdateStrategy:
    hook:
      templateName: test-post
  template:
    metadata:
      labels: 
        app: test-gamedeploy
      annotations:
        io.tencent.bcs.dev/pod-cost-metrics-name: cpu;memory
        io.tencent.bcs.dev/pod-cost-metrics-weight: 2;0.001
        io.tencent.bcs.dev/pod-deletion-cost-sort-method: ascend
    spec:
      containers:
      - name: web
        image: hub.bktencent.com/blueking/game-demo:0.0.1
        imagePullPolicy: IfNotPresent
```
Run `kubectl apply -f gamedeployment-rollingupdate.yaml`. The expected result is as follows:
The predelete HookRun is running.

```bash
# kubectl get hookrun
NAME                                                           PHASE     AGE
predelete-test-gamedeploy-5ccfb5c6c4-b5w28-test-hooktemplate   Running   6s
```
After a while, the Pods are updated to the new version.
```bash
# kubectl get po
NAME                    READY   STATUS    RESTARTS   AGE
test-gamedeploy-ckfkr   1/1     Running   0          38s
test-gamedeploy-rw74v   1/1     Running   0          56s
```

#### Delete the Instance
Run `kubectl delete -f gamedeployment-inplaceupdate.yaml` to delete the instance.
```bash
# kubectl delete -f gamedeployment-inplaceupdate.yaml 
hooktemplate.tkex.tencent.com "test-hooktemplate" deleted
hooktemplate.tkex.tencent.com "test-post" deleted
gamedeployment.tkex.tencent.com "test-gamedeploy" deleted
```

### GameStatefulSet
#### Create an Instance
Save the following content as gamestatefulset-inplaceupdate.yaml and create it with `kubectl apply -f gamestatefulset-inplaceupdate.yaml`.

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: HookTemplate
metadata:
  name: test-hooktemplate
  labels:
    io.tencent.bcs.dev/deletion-allow: Always
spec:
  metrics:
  - name: webtest
    count: 10
    interval: 5s
    successfulLimit: 1
    successCondition: "asInt(result) == 1"
    provider:
      web:
        url: http://{{ args.PodIP }}:8080/hook
        jsonPath: "{$.result}"
        timeoutSeconds: 60  
  - name: webtest2
    count: 10
    interval: 2s
    successfulLimit: 1
    successCondition: "asInt(result) == 1"
    provider:
      web:
        url: http://{{ args.PodIP }}:8080/hook
        jsonPath: "{$.result}"
        timeoutSeconds: 60

---
apiVersion: tkex.tencent.com/v1alpha1
kind: HookTemplate
metadata:
  name: test-post
  labels:
    io.tencent.bcs.dev/deletion-allow: Always
spec:
  metrics:
  - name: patch-test
    provider:
      kubernetes:
        function: patch
        fields:
          - path: metadata.annotations.io.tencent.bcs.dev/game-pod-deleting
            value: "false"
    successfulLimit: 1
    interval: 10s
  - name: get-test
    provider:
      kubernetes:
        function: get
        fields:
          - path: metadata.annotations.io.tencent.bcs.dev/game-pod-deleting
            value: "false"
    successfulLimit: 1
    interval: 10s

---
apiVersion: tkex.tencent.com/v1alpha1
kind: GameStatefulSet
metadata:
  name: test-gameset
  labels:
    app: test-gameset
    io.tencent.bcs.dev/deletion-allow: Always
spec:
  serviceName: test-svc
  updateStrategy:
    type: InplaceUpdate
  replicas: 2
  selector:
    matchLabels:
      app: test-gameset
  preDeleteUpdateStrategy:
    hook:
      templateName: test-hooktemplate
  preInplaceUpdateStrategy:
    hook:
      templateName: test-hooktemplate
  postInplaceUpdateStrategy:
    hook:
      templateName: test-post
  template:
    metadata:
      labels: 
        app: test-gameset
    spec:
      containers:
      - name: web
        image: hub.bktencent.com/blueking/game-demo:0.0.1
        imagePullPolicy: IfNotPresent
```
The expected result is as follows:

```bash
# kubectl get gamestatefulsets.tkex.tencent.com
NAME               REPLICAS   READY_REPLICAS   CURRENT_REPLICAS   UPDATED_REPLICAS   UPDATED_READY_REPLICAS   AGE
test-gameset       2          2                2                  2                  2                        61s

# kubectl get hooktemplates.tkex.tencent.com 
NAME                AGE
test-hooktemplate   109s
test-post           109s
```

#### In-place Update
In gamestatefulset-inplaceupdate.yaml, change the image of the GameStatefulSet to `image: hub.bktencent.com/blueking/game-demo:0.0.2`, and then run `kubectl apply -f gamestatefulset-inplaceupdate.yaml`.

The expected result is as follows:
The preinplace HookRun is running.

```plain
kubectl get hookrun
NAME                                                    PHASE     AGE
preinplace-test-gameset-777f889cc-1-test-hooktemplate   Running   3s
```

After the update is complete, the RESTARTS count of the corresponding Pods increases by one.

```plain
# kubectl get pod 
NAME                 READY   STATUS    RESTARTS   AGE
test-gameset-0       1/1     Running   1          3m58s
test-gameset-1       1/1     Running   1          3m55s
```

#### Rolling Update
Save the following content in the file gamestatefulset-rollingupdate.yaml:

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: GameStatefulSet
metadata:
  name: test-gameset
  labels:
    app: test-gameset
    io.tencent.bcs.dev/deletion-allow: Always
spec:
  serviceName: test-svc
  updateStrategy:
    type: RollingUpdate
  replicas: 2
  selector:
    matchLabels:
      app: test-gameset
  preDeleteUpdateStrategy:
    hook:
      templateName: test-hooktemplate
  preInplaceUpdateStrategy:
    hook:
      templateName: test-hooktemplate
  postInplaceUpdateStrategy:
    hook:
      templateName: test-post
  template:
    metadata:
      labels:
        app: test-gameset
    spec:
      containers:
      - name: web
        image: hub.bktencent.com/blueking/game-demo:0.0.1
```
Run `kubectl apply -f gamestatefulset-rollingupdate.yaml`.

Expected result:

The predelete HookRun is running.

```bash
# kubectl get hookrun
NAME                                                   PHASE     AGE
predelete-test-gameset-c594b9cb8-1-test-hooktemplate   Running   3s
```
After a while, the update is complete and the corresponding Pods are rebuilt as new-version Pods.

```bash
#$ kubectl get pod
NAME                 READY   STATUS              RESTARTS   AGE
test-gameset-0       0/1     ContainerCreating   0          2s
test-gameset-1       1/1     Running             0          27s
```

#### Delete the Instance
```bash
kubectl delete -f gamestatefulset-inplaceupdate.yaml

hooktemplate.tkex.tencent.com "test-hooktemplate" deleted
hooktemplate.tkex.tencent.com "test-post" deleted
gamestatefulset.tkex.tencent.com "test-gameset" deleted
```

## Game workload Hook
### Overview
Most complex applications have many external dependencies, or dependencies on their own data metrics, during a release. For example, data must be migrated before an instance is scaled or updated; routing must be changed before an instance is scaled in; an instance must wait for game matches to end before it is scaled in or updated. In addition, during a canary release, we sometimes need to check from Prometheus monitoring data whether the metrics are as expected, to decide whether to continue the canary release to more instances.

These can be regarded as hooks in the application release process: the result of a hook determines whether the next step of the release can continue. Both GameDeployment, for stateless applications, and GameStatefulSet, for stateful applications, have this release requirement.

bk-bcs abstracts a general operator at the Kubernetes level: bcs-hook-operator. Its main responsibility is to execute hooks according to hook templates and record the hook status. GameDeployment or GameStatefulSet watches the final status of a hook and decides what to do next according to the hook result.

The interaction architecture between GameDeployment/GameStatefulSet and bcs-hook-operator when hooks are used during an application release:



### hooktemplate
A HookTemplate defines a template for a hook. Several metrics can be defined in one HookTemplate, and each metric is a hook to be executed. In a metric you can define parameters such as the number of hook calls, the interval between two calls, the success condition, and the provider. The provider defines the hook type. Three types of hooks are currently supported: webhook, Prometheus, and Kubernetes.

#### Web Type

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: HookTemplate
metadata:
  name: test-hooktemplate
  namespace: test
spec:
  args:
    - name: abc
      value: "123"
  metrics:
  - name: webtest
    count: 10
    interval: 3s
    successfulLimit: 1
    successCondition: "asInt(result) == 1"
    provider:
      web:
        url: http://{{ args.PodIP }}:8080/hook?podnamespace={{ args.PodNamespace }}&podname={{ args.PodName }}&podcontainer={{ args.PodContainer[0] }}&podip={{ args.PodIP }}&abc={{ args.abc }}
        jsonPath: "{$.result}"
        timeoutSeconds: 60    
```

#### Prometheus Type
When setting success/failure conditions, pay attention to the type returned by the query. The asInt function applies only to variables of type string. The following is an example where the returned type is string:
```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: HookTemplate
metadata:
  namespace: test
  name: test-hooktemplate
spec:    
  metrics:
  - name: promtest
    count: 10
    interval: 1s
    consecutiveErrorLimit: 10
    failureCondition: "asInt(result) == 0"
    provider:
      prometheus:
        query: prometheus_operator_watch_operations_failed_total{controller="alertmanager"}
        address: http://po-prometheus-operator-prometheus.thanos.svc.cluster.local:9090
```
If the query returns a vector, comparisons such as "==" cannot be used; use an index to get the value instead. If the values in the vector are not strings, the asInt function cannot be used, otherwise an error is reported. The following is an example where the returned type is a vector whose values are float64:

`successCondition: "result[0] == 0"`

If the query returns a vector whose elements are numeric, and you only need to check whether a value is in the array, set the success/failure condition as follows:

`successCondition: "0 in result"`

If the returned type is scalar, type conversions such as asInt cannot be used; compare directly.

`successCondition: "result == 0"`

The return type of a query can be determined from the code that exposes the metric, and it can also be converted with functions in the query. For example, adding the `vector()` or `scalar()` function to the query converts the return value to a vector or scalar. See https://prometheus.io/docs/prometheus/latest/querying/functions/


#### Kubernetes Type
1. Function: supports get and patch operations on specific fields of specific resource objects.

2. Resource objects:
      * Add the Group, Version, and Kind variables to the args field of the HookTemplate to specify a specific resource object. The default is the Pod object.
      * Only the GVKs of GameDeployment and GameStatefulSet can be specified. To support more kinds of objects, permissions must be added to the RBAC of hook-operator; contact the platform administrators.
      * The name and namespace of the resource object are forced to be the default PodName and PodNamespace in the args field of the HookRun (to prevent operating other people's resources).

3. Specific fields:
      * Multiple fields are supported. Each field contains a path and a value.
      * path only supports the form "metadata.annotations.xxx"; that is, only the annotations field can be operated.
      * For a patch operation, value is the value written to the corresponding field of the resource object. For a get operation, value is the expected value.
      * The object to be operated must already have the annotations field, because the patch operation does not create fields recursively.

4. Operation function:
      * Only get and patch are supported.
      * A get operation compares the actual value with the expected value. It fails if they differ; when there are several fields, it fails if any one of them differs.
      * A patch operation writes value to the corresponding path of the object. It fails if an error occurs; when there are several fields, the whole operation fails if any one of them fails.
      * A Kubernetes metric does not need successfulCondition, but successfulLimit must be specified.

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: HookTemplate
metadata:
  name: test-hooktemplate
  namespace: test
spec:
  metrics:
  - name: patch-test
    provider:
      kubernetes:
        function: patch
        fields:
          - path: metadata.annotations.io.tencent.bcs.dev/game-pod-deleting
            value: "false"
    successfulLimit: 1
    interval: 10s
  - name: get-test
    provider:
      kubernetes:
        function: get
        fields:
          - path: metadata.annotations.io.tencent.bcs.dev/game-pod-deleting
            value: "false"
    successfulLimit: 1
    interval: 10s
```

A Kubernetes-type hook can also be used to cut off and restore CLB traffic before and after an in-place update. For example, run the following preinplace hook before the update to set clb-weight to 0 and clb-weight-ready to false, and then wait for bcs-ingress-controller to act. After the CLB traffic is cut off, bcs-ingress-controller sets clb-weight-ready to true; the hook then succeeds and the in-place update can start (the preinplace hook is set in the spec.preInplaceUpdateStrategy field of the GameWorkload).

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: HookTemplate
metadata:
  name: test
  namespace: default
spec:
  metrics:
  - name: patch-test
    provider:
      kubernetes:
        function: patch
        fields:
          - path: metadata.annotations.networkextension.bkbcs.tencent.com/clb-weight
            value: "0"
          - path: metadata.annotations.networkextension.bkbcs.tencent.com/clb-weight-ready
            value: "false"
    successfulLimit: 1
    interval: 10s
  - name: get-test
    provider:
      kubernetes:
        function: get
        fields:
          - path: metadata.annotations.networkextension.bkbcs.tencent.com/clb-weight 
            value: "0"
          - path: metadata.annotations.networkextension.bkbcs.tencent.com/clb-weight-ready
            value: "true"
    successfulLimit: 1
    interval: 10s
```

After the update succeeds, run the following postinplace hook to set clb-weight to 1 and clb-weight-ready to false, and then wait for bcs-ingress-controller to act. After the CLB traffic is restored, bcs-ingress-controller sets clb-weight-ready to true; the hook then succeeds and the Pod starts receiving traffic (the postinplace hook is set in the spec.postInplaceUpdateStrategy field of the GameWorkload).

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: HookTemplate
metadata:
  name: test
  namespace: default
spec:
  metrics:
  - name: patch-test
    provider:
      kubernetes:
        function: patch
        fields:
          - path: metadata.annotations.networkextension.bkbcs.tencent.com/clb-weight
            value: "1"
          - path: metadata.annotations.networkextension.bkbcs.tencent.com/clb-weight-ready
            value: "false"
    successfulLimit: 1
    interval: 10s
  - name: get-test
    provider:
      kubernetes:
        function: get
        fields:
          - path: metadata.annotations.networkextension.bkbcs.tencent.com/clb-weight 
            value: "1"
          - path: metadata.annotations.networkextension.bkbcs.tencent.com/clb-weight-ready
            value: "true"
    successfulLimit: 1
    interval: 10s
```

#### Parameter Description
1. args

    The parameters required by the hook. BCS provides the four parameters above by default. You can configure only the key, and the value is passed in automatically when the HookRun is created. With preDeleteUpdateStrategy/preInplaceUpdateStrategy, the four parameters above are supported by default.

    

    The PodContainer parameter stores the name of each container in the order defined in the spec, in the form PodContainer[0], PodContainer[1], ...
      For a preInplace HookRun, there is also a default parameter ModifiedContainer, which stores the names of the containers that triggered the in-place update (that is, the containers whose images changed) in the form ModifiedContainer[0], ModifiedContainer[1], ...

    

    The PodIP, PodName, PodNamespace, and PodContainer prefilled in args are related to the Pod status, so they apply only to the hooks of preDeleteUpdateStrategy/preInplaceUpdateStrategy/postInplaceUpdateStrategy. A hook in canary targets the whole application, so the args field does not apply to canary.hook.

2. metrics

   Several metrics can be defined in the metrics of a template. Each metric configures one hook call, and the provider in the metric defines the type of the hook.

3. count

   count is the number of hook calls the metric needs to complete. If neither count nor interval is configured, only one hook call is made. If only interval is configured, hook calls are made indefinitely until the success or failure condition is met. If count is configured and greater than 1, interval must be configured.

4. interval

   interval is the time between two hook calls. If it is not defined, only one hook call is made.

5. successCondition

   successCondition is the success condition of the hook.

6. failureCondition

   failureCondition is the failure condition of the hook.

7. failureLimit

   failureLimit defines the number of failures that marks the metric as failed: if the metric fails more than n times, the metric is failed.
   If count is configured and failureLimit is less than count, the metric is marked as failed when the number of errors reaches failureLimit.
   If count is configured and the metric still fails after count executions, the metric is considered to have reached the threshold while still failing and is marked as successful, so that forced deletion is possible.

8. consecutiveErrorLimit

   consecutiveErrorLimit defines the number of consecutive errors allowed for the hook. For example, if it is set to 4, the metric is failed as soon as 4 consecutive checks fail.

9. successfulLimit

   successfulLimit defines the number of successes that marks the metric as successful: as soon as n calls return success, the metric is successful.

10. consecutiveSuccessfulLimit

    consecutiveSuccessfulLimit defines the number of consecutive successful executions after which the metric is marked as successful.

11. provider

     The type of the hook. Only webhook, prometheus, and k8s are currently supported.

     Taking the webhook type as an example, url defines the address of the webhook call, jsonPath extracts a field from the returned JSON, and timeoutSeconds specifies the timeout (10s by default).

     The url can be configured as a template, for example http://{{ args.PodIP }}:9091. hookrun-controller renders the actual value from args when it makes the hook call.

     **Note that there is a space between parameters such as args.PodIP and the double braces.**
     The webhook type currently supports only the GET method.
     Note: If the in-cluster Prometheus is used as the provider, set address to `http://po-prometheus-operator-prometheus.thanos.svc.cluster.local:9090`.

#### Other Parameters
1. Protection against accidental deletion
    In Kubernetes, deleting a CRD cascades to all its CRs. If the CRD of HookTemplate is deleted by mistake (for example, by uninstalling the component by mistake), all HookTemplate instances in the cluster are deleted with it, which has a serious impact. To prevent this, an admission webhook validates the deletion of the CRD and CRs of HookTemplate and acts according to the value of the corresponding label on the CRD and CR.
    The labels on the CRD of HookTemplate have the following effects (empty by default, which means deletion is not allowed):

      | **key**                           | **value**    | **Effect**                                                   |
      | --------------------------------- | ------------ | ------------------------------------------------------------ |
      | io.tencent.bcs.dev/deletion-allow | Always       | Deletion is always allowed                                   |
      | io.tencent.bcs.dev/deletion-allow | Cascading    | Deletion is not allowed if cascading resources exist, for example when HookTemplate instances exist while the CRD of HookTemplate is being deleted |
      | No labels                         | No labels    | Deletion is not allowed                                      |

2. Execution policy

   The execution order of the metrics in one HookTemplate can be specified with the Policy field. Two policies are currently supported, and the default is Parallel.

   - Parallel: all metrics are executed in parallel.

   - Ordered: all metrics are executed in order; the next metric starts only after the previous one finishes.

    ```yaml
    apiVersion: tkex.tencent.com/v1alpha1
    kind: HookTemplate
    metadata:
      ...
    spec:
      policy: Parallel
    ```

### HookRun
A HookRun is an actually running hook CRD created from a HookTemplate. bcs-hook-operator monitors and controls the running status and lifecycle of the HookRun, executes hooks according to the definitions in its metrics, and records the results of hook calls in real time.

#### HookRun Example
```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: HookRun
metadata:
  name: test-gamedeployment-67864c6f65-4-test
  namespace: default
spec:
  metrics:
  - name: webtest
    provider:
      web:
        jsonPath: '{$.age}'
        url: http://1.1.1.1:9091
    successCondition: asInt(result) < 30
  terminate: true
status:
  metricResults:
  - count: 1
    failed: 1
    measurements:
    - finishedAt: "2020-11-09T10:08:49Z"
      phase: Failed
      startedAt: "2020-11-09T10:08:49Z"
      value: "32"
    name: webtest
    phase: Failed
  phase: Failed
  startedAt: "2020-11-09T10:08:49Z"
```
#### HookRun Parameters
Users generally do not need to set HookRun parameters; the controller generates the HookRun from the HookTemplate automatically.
There is one case in which HookRun parameters need to be set manually: when a HookRun is running and you want to interrupt it. Do not delete the HookRun manually, because the controller recreates it automatically. Instead, manually set the spec.terminate field of the HookRun to true, and the HookRun is interrupted.

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: HookRun
metadata:
  ...
spec:
  terminate: true
```

## GameDeployment Features

### Sample CRD Definition
GameDeployment is an enhanced implementation of the native Kubernetes Deployment. A typical GameDeployment is defined as follows:
```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: GameDeployment
metadata:
  name: test-gamedeployment
  namespace: test
  labels:
    app: test-gamedeployment
spec:
  replicas: 5
  selector:
    matchLabels:
      app: test-gamedeployment
  scaleStrategy:
    podsToDelete:
    - test-gamedeployment-ghrwg
  minReadySeconds: 5
  updateStrategy:
    type: InplaceUpdate
    partition: 0
    maxUnavailable: 1
    maxSurge: 0
    paused: false
    inPlaceUpdateStrategy:
      gracePeriodSeconds: 30
  preDeleteUpdateStrategy:
    hook:
      templateName: test
  preInplaceUpdateStrategy:
    hook:
      templateName: test-inplace
  template:
    metadata:
      labels:
        app: test-gamedeployment
    spec:
      containers:
      - name: nginx
        image: nginx:1.7.9
        imagePullPolicy: IfNotPresent
        resources:
          requests:
            cpu: 20m
          limits:
            cpu: 20m
```
### CR Fields
For the detailed field definitions of GameDeployment and their meanings, see the API documentation:
http://htmlpreview.github.io/?https://github.com/Tencent/bk-bcs/blob/master/docs/features/bcs-gamedeployment-operator/API_Reference.html


### Rolling Update and In-place Update
Field involved: updateStrategy
updateStrategy.type supports two update methods, RollingUpdate and InplaceUpdate. Compared with the native Deployment, the InplaceUpdate mode is added.
Rolling update is the update strategy supported natively by Kubernetes: old-version Pods are deleted and new-version Pods are created. Because creating a Pod requires scheduling, the overhead is large and the speed is slow, and information such as shared memory is lost.
In-place update restarts only the containers in the Pod and keeps everything else unchanged. Because no scheduling is needed, it is fast, and information such as shared memory is kept.

Note: InplaceUpdate only supports updating the image field by restarting containers in place, and updating the labels/annotations fields without restarting or rebuilding. If any other field is changed, the in-place update does not take effect.

Each mode has its own strategy settings. For example, inPlaceUpdateStrategy.gracePeriodSeconds determines the graceful period of an in-place update, and rollingUpdate.partition determines the release proportion of a rolling update.

How spec.updateStrategy.inPlaceUpdateStrategy.gracePeriodSeconds works and how to use it:
gracePeriodSeconds is used to switch service traffic smoothly during an in-place update. With the in-place update strategy, you can configure the spec/updateStrategy/inPlaceUpdateStrategy/gracePeriodSeconds parameter. If it is set to 30 seconds, then before updating a Pod in place, GameDeployment first sets the Pod to unready through the ReadinessGate, and restarts the containers in the Pod only after 30 seconds. During these 30 seconds, because the Pod is unready, Kubernetes removes the Pod from the endpoints of the Service. After the in-place update succeeds, GameDeployment sets the Pod to ready again, and Kubernetes adds the Pod back to the endpoints of the Service. This logic keeps service traffic lossless throughout the in-place update. The default value of gracePeriodSeconds is 0; in that case GameStatefulSet/GameDeployment updates the containers in the Pod in place immediately, which may cause loss of service traffic.

Reference configuration for GameDeployment

```yaml
updateStrategy:
    type: InplaceUpdate
    inPlaceUpdateStrategy:
      gracePeriodSeconds: 30
    paused: false
    partition: 0
    maxUnavailable: 1
    maxSurge: 0
```



### In-place Update: Policy

Field involved: updateStrategy.inplaceUpdateStrategy.policy
Optional values: DisOrdered (default), OrderedReady, OrderedUpdated
Previously, the order in which containers were updated in place was undefined, and the next container was updated only after the previous one finished, which has a large impact on Pods whose containers depend on each other.
A policy can now be specified for updating containers in place. The following policies are available:

- DisOrdered: the default policy; the order of in-place container updates is not guaranteed.
- OrderedReady: containers are updated in the order in which they are defined; the next container is updated only after the previous one is updated and Ready.
- OrderedUpdated: containers are updated in the order in which they are defined; the next container is updated as soon as the previous one is updated.

```yaml
updateStrategy:
    type: InplaceUpdate
    inPlaceUpdateStrategy:
      policy: DisOrdered
```



### Graceful Deletion and Update

Fields involved: preDeleteUpdateStrategy, preInplaceUpdateStrategy, postInplaceUpdateStrategy

```yaml
spec:
  preDeleteUpdateStrategy:
    hook:
      templateName: test-delete
  preInplaceUpdateStrategy:
    hook:
      templateName: test-inplace
  postInplaceUpdateStrategy:
    hook:
      templateName: test-post 
```

These fields call the defined hooks before an application instance is deleted or updated to confirm whether the deletion or update can proceed, and call the defined hooks after an in-place update to perform some operations. This feature is used together with the HookTemplate and HookRun resources. Before using it, make sure bcs-hook-operator is deployed and the corresponding HookTemplate is defined.

When a Pod is deleted, the HookRun object for preDeleteUpdateStrategy.hook.templateName is created first, and hook-operator runs the metric validation logic to decide whether the Pod can be deleted.
When a Pod is updated, the HookRun object for preInplaceUpdateStrategy.hook.templateName is created first, and hook-operator runs the metric validation logic to decide whether the Pod can be updated in place.
(If only preDeleteUpdateStrategy is defined and the update strategy is InplaceUpdate, the rule for preDeleteUpdateStrategy.hook.templateName is triggered to determine whether the Pod can be updated in place. It is recommended to define a separate strategy for each of the two scenarios.)
After a Pod is updated in place, the HookRun object for postInplaceUpdateStrategy.hook.templateName is created, and hook-operator runs the metrics to perform operations after the in-place update.

**Note**: **Only Pod deletion and update operations performed by the controller (scale-in, rolling update, in-place update) are supported. These strategies are not triggered if a user deletes a Pod manually.**



### Canary Release with a Partition

Field involved: updateStrategy.partition in GameDeployment, used for canary release
The partition is the number or percentage of old-version Pods to keep. It defaults to 0 and controls the number of instances in a canary release. The partition here does not represent any ordinal. For compatibility, the number of instances in an InplaceUpdate canary release is also configured with this parameter.
If a partition is set during a release:

- If it is a number, the controller updates (replicas - partition) Pods to the latest version.
- If it is a percentage, the controller updates (replicas * (100% - partition)) Pods to the latest version.



### Maximum Unavailable Pods During a Rolling Update

Field involved: updateStrategy.maxUnavailable
The number of instances updated in each batch; these instances are unavailable during the update. For example, with 8 instances and maxUnavailable set to 2, 2 instances are rolled or restarted in place per batch, and the next batch starts after these 2 instances are updated. It can be an integer or a percentage. The default value is 25%.



### Maximum Extra Pods Created Before a Rolling Update

Field involved: updateStrategy.maxSurge
During a rolling update, if each batch first deletes maxUnavailable old-version Pods and then creates new-version Pods, only replicas - maxUnavailable instances can serve during the whole update. When the total number of replicas is small, this affects the service capacity of the application. With maxSurge set, maxSurge extra Pods are created before the rolling update, the update then proceeds batch by batch, and the maxSurge extra Pods are deleted after the update is complete, which guarantees the total number of serving instances throughout the update. The default value of maxSurge is 25%.



### Interactive Canary Release

Field involved: updateStrategy.canary

```yaml
canary:
      steps:
      - partition: 3
      - pause: {}
      - partition: 2
```

In this configuration, assume the desired number of instances is 4 and the in-place restart update strategy is used. Five canary release steps are configured:

- Step 0: partition is 3; 1 instance in total is released.
- Step 1: the canary release is paused and waits for user intervention. The user must manually change updateStrategy.paused to false to continue.
- Step 2: partition is 2; 2 instances in total are released.
- Step 3: the canary release is paused for 60 seconds, and the following steps continue after 60 seconds.
- Step 4: a hook call is made with the HookTemplate named test. If the returned result is as expected, the following steps continue. Otherwise the canary release is paused and waits for the user to decide manually whether to continue the release or roll back.
  If a step-by-step canary release is not needed, spec.updateStrategy.canary does not need to be configured.



### Pause a Release

Field involved: updateStrategy.paused
A release can be paused by setting paused to true. However, this field only affects the update process, not scaling: if replicas changes, the number of Pods still changes accordingly.



### HPA Support

A GameDeployment can be scaled automatically with HPA.



### Scale In Specified Pods

Field involved: scaleStrategy.podsToDelete
Used in GameDeployment; optional. If Pod names are written in the podsToDelete list, the controller deletes these Pods first. The controller automatically removes Pods that have already been deleted from the podsToDelete list.
Note:

- If Pod names are only added to podsToDelete without changing replicas, the controller deletes the specified Pods and then creates new Pods.
- If podsToDelete is not specified, the controller selects Pods to delete in the default order: not-ready < ready, unscheduled < scheduled, and pending < running. If PodDeletionCost exists, Pods are also sorted by cost before being selected for deletion.



### Inject a Unique Index into Pods

This feature requires the following annotations in the YAML of the GameDeployment: the annotation switch and the index range configuration.

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: GameDeployment
metadata:
  annotations:
    tkex.bkbcs.tencent.com/gamedeployment-index-on:  "true"
    tkex.bkbcs.tencent.com/gamedeployment-index-range:  '{"podStartIndex": 100, "podEndIndex": 110}'
```

The injected unique ID is exposed to users through an environment variable. Read the Pod environment variable 'POD_INDEX' to get the unique index injected into the Pod.



### Protection Against Accidental Deletion

In Kubernetes, deleting a CRD cascades to all its CRs. If the CRD of GameDeployment is deleted by mistake (for example, by uninstalling the component by mistake), all GameDeployment instances in the cluster are deleted with it, which has a serious impact. Likewise, if a GameDeployment instance is deleted by mistake, all its Pods are deleted with it.
To prevent this, an admission webhook validates the deletion of the CRD and CRs of GameDeployment and acts according to the value of the corresponding label on the CRD and CR.
The labels on the CR and CRD of GameDeployment have the following effects (empty by default, which means deletion is not allowed):

| **key**                           | **value**    | **Effect**                                                   |
| --------------------------------- | ------------ | ------------------------------------------------------------ |
| io.tencent.bcs.dev/deletion-allow | Always       | Deletion is always allowed                                   |
| io.tencent.bcs.dev/deletion-allow | Cascading    | Deletion is not allowed if cascading resources exist, for example when HookTemplate instances exist while the CRD of HookTemplate is being deleted |
| No labels                         | No labels    | Deletion is not allowed                                      |

When deleting a GameDeployment, it is recommended to set io.tencent.bcs.dev/deletion-allow=Cascading, scale the replicas down to 0, and then delete the GameDeployment.
If you are sure you want to delete it, set io.tencent.bcs.dev/deletion-allow=Always, after which it can be deleted, as shown below:

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: GameDeployment
metadata:
  name: test-gamedeployment
  namespace: test
  labels:
    app: test-gamedeployment
    io.tencent.bcs.dev/deletion-allow: Always
```



### Optional readinessGate

In earlier versions, the following readinessGate was always added to the Pods managed by a GameDeployment:

```yaml
readinessGates:
  - conditionType: InPlaceUpdateReady
```

In version 1.27.0 and later, this readinessGate is optional. Use spec.disableReadinessGate to control whether it is added: false means the readinessGate is added to Pods, and true means it is not added.

```yaml
spec:
  disableReadinessGate: false
```

Note: The value of this field cannot be changed under the in-place update strategy. Because it modifies the ReadinessGate field of the Pod, an in-place update fails. Rebuild the Pods with a recreate or rolling update first, and then switch to the in-place update strategy for it to take effect.



## GameStatefulSet Features

### Sample CRD Definition

GameStatefulSet is an enhanced implementation of the native Kubernetes StatefulSet. A typical GameStatefulSet is defined as follows:

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: GameStatefulSet
metadata:
  name: test-gamestatefulset
  namespace: test
  labels:
    app: test-gamestatefulset
spec:
  serviceName: "test"
  replicas: 5
  selector:
    matchLabels:
      app: test-gamestatefulset
  podManagementPolicy: OrderedReady
  updateStrategy:
    type: InplaceUpdate
    rollingUpdate:
      partition: 0
    paused: false
    inPlaceUpdateStrategy:
      gracePeriodSeconds: 30
    canary:
      steps:
      - hook:
          templateName: test
      - partition: 3
      - pause: {}
      - partition: 2
      - pause:
          duration: 60
  preDeleteUpdateStrategy:
    hook:
      templateName: test
  preInplaceUpdateStrategy:
    hook:
      templateName: test-inplace
  template:
    metadata:
      labels:
        app: test-gamestatefulset
    spec:
      containers:
      - name: nginx
        image: nginx:1.7.9
        imagePullPolicy: IfNotPresent
        resources:
          requests:
            cpu: 20m
          limits:
            cpu: 20m
```



### CR Fields

For the detailed field definitions of GameStatefulSet and their meanings, see the API documentation: http://htmlpreview.github.io/?https://github.com/Tencent/bk-bcs/blob/master/docs/features/bcs-gamestatefulset-operator/API_Reference.html



### Graceful Deletion and Update

Fields involved: preDeleteUpdateStrategy/preInplaceUpdateStrategy

```yaml
spec:
  preDeleteUpdateStrategy:
    hook:
      templateName: test-delete
  preInplaceUpdateStrategy:
    hook:
      templateName: test-inplace
  postInplaceUpdateStrategy:
    hook:
      templateName: test-post
```

These fields call the defined hooks before an application instance is deleted or updated to confirm whether the deletion or update can proceed, and call the defined hooks after an in-place update to perform some operations. This feature is used together with the HookTemplate and HookRun resources. Before using it, make sure bcs-hook-operator is deployed and the corresponding HookTemplate is defined.

When a Pod is deleted, the HookRun object for preDeleteUpdateStrategy.hook.templateName is created first, and hook-operator runs the metric validation logic to decide whether the Pod can be deleted.
When a Pod is updated, the HookRun object for preInplaceUpdateStrategy.hook.templateName is created first, and hook-operator runs the metric validation logic to decide whether the Pod can be updated in place.
(If only preDeleteUpdateStrategy is defined and the update strategy is InplaceUpdate, the rule for preDeleteUpdateStrategy.hook.templateName is triggered to determine whether the Pod can be updated in place. It is recommended to define a separate strategy for each of the two scenarios.)
After a Pod is updated in place, the HookRun object for postInplaceUpdateStrategy.hook.templateName is created, and hook-operator runs the metrics to perform operations after the in-place update.
Note: Only Pod deletion and update operations performed by the controller (scale-in, rolling update, in-place update) are supported. These strategies are not triggered if a user deletes a Pod manually.



### Update Strategy

Field involved: updateStrategy
updateStrategy.type supports three update methods: RollingUpdate, OnDelete, and InplaceUpdate. Compared with the native StatefulSet, the InplaceUpdate mode is added.

Each mode has its own strategy settings. For example, inPlaceUpdateStrategy.gracePeriodSeconds determines the graceful period of an in-place update, and rollingUpdate.partition determines the release proportion of a rolling update.

How spec/updateStrategy/inPlaceUpdateStrategy/gracePeriodSeconds works and how to use it:
gracePeriodSeconds is used to switch service traffic smoothly during an in-place update. With the in-place update strategy, you can configure the spec/updateStrategy/inPlaceUpdateStrategy/gracePeriodSeconds parameter. If it is set to 30 seconds, then before updating a Pod in place, GameStatefulSet/GameDeployment first sets the Pod to unready through the ReadinessGate, and restarts the containers in the Pod only after 30 seconds. During these 30 seconds, because the Pod is unready, Kubernetes removes the Pod from the endpoints of the Service. After the in-place update succeeds, GameStatefulSet/GameDeployment sets the Pod to ready again, and Kubernetes adds the Pod back to the endpoints of the Service. This logic keeps service traffic lossless throughout the in-place update. The default value of gracePeriodSeconds is 0; in that case GameStatefulSet/GameDeployment updates the containers in the Pod in place immediately, which may cause loss of service traffic.

Note: InplaceUpdate only supports updating the image field by restarting containers in place, and updating the labels/annotations fields without restarting or rebuilding. If any other field is changed, the in-place update gets stuck!

The following is a reference configuration for the GameStatefulSet workload type:

```yaml
updateStrategy:
    type: InplaceUpdate
    inPlaceUpdateStrategy:
      gracePeriodSeconds: 30
    paused: false
    rollingUpdate:
      partition: 0
```



### In-place Update: Policy

Field involved: updateStrategy.inplaceUpdateStrategy.policy
Optional values: DisOrdered (default), OrderedReady, OrderedUpdated
Previously, the order in which containers were updated in place was undefined, and the next container was updated only after the previous one finished, which has a large impact on Pods whose containers depend on each other.
A policy can now be specified for updating containers in place. The following policies are available:

- DisOrdered: the default policy; the order of in-place container updates is not guaranteed.
- OrderedReady: containers are updated in the order in which they are defined; the next container is updated only after the previous one is updated and Ready.
- OrderedUpdated: containers are updated in the order in which they are defined; the next container is updated as soon as the previous one is updated.

```yaml
updateStrategy:
    type: InplaceUpdate
    inPlaceUpdateStrategy:
      policy: DisOrdered
```



### Interactive Canary Release

Field involved: updateStrategy.canary

```yaml
canary:
      steps:
      - partition: 3
      - pause: {}
      - partition: 2
      - pause: {duration: 60}
```

In this configuration, assume the desired number of instances is 4 and the in-place restart update strategy is used. Five canary release steps are configured:

- Step 0: partition is 3; 1 instance is released.
- Step 1: the canary release is paused and waits for user intervention. The user must manually change updateStrategy.paused to false to continue.
- Step 2: partition is 2; 2 instances are released.
- Step 3: the canary release is paused for 60 seconds, and the following steps continue after 60 seconds.
- Step 4: a hook call is made with the HookTemplate named test. If the returned result is as expected, the following steps continue. Otherwise the canary release is paused and waits for
  the user to decide manually whether to continue the release or roll back.
  If a step-by-step canary release is not needed, spec.updateStrategy.canary does not need to be configured.



### Pause a Release

Field involved: updateStrategy.paused
A release can be paused by setting paused to true. However, this field only affects the update process, not scaling: if replicas changes, the number of Pods still changes accordingly.



### Number of Canary Instances in a Rolling or In-place Update

Field involved: updateStrategy.rollingUpdate.partition in GameStatefulSet
The partition is the number or percentage of old-version Pods to keep. It defaults to 0 and controls the number of instances in a canary release. The partition here does not represent any ordinal. For compatibility, the number of instances in an InplaceUpdate canary release is also configured with this parameter.



### Parallel Update and Deletion

Field involved: podManagementPolicy

```yaml
podManagementPolicy: Parallel
```

Used in GameStatefulSet. "OrderedReady" and "Parallel" are supported, with the same definitions as in StatefulSet; the default is OrderedReady. Unlike StatefulSet, if Parallel is configured, not only are Pod instances deleted and created in parallel, they are also updated in parallel automatically. The maxUnavailable and maxSurge fields are both taken into account in a parallel update.



### maxUnavailable and maxSurge

1. Maximum unavailable Pods during a rolling or in-place update (maxUnavailable)
   Field involved: updateStrategy.rollingUpdate.maxUnavailable in GameStatefulSet
   The number of instances updated in each batch; these instances are unavailable during the update. For example, with 8 instances and maxUnavailable set to 2, 2 instances are rolled or restarted in place per batch, and the next batch starts after these 2 instances are updated. It can be an integer or a percentage. The default value is 25%.
   **It takes effect only when podManagementPolicy is Parallel, and only during updates.**

   

2. Maximum extra new-version Pods created before a rolling or in-place update (maxSurge)
   Field involved: updateStrategy.rollingUpdate.maxSurge in GameStatefulSet
   With maxSurge set, maxSurge extra new-version Pods are created first, the update then proceeds batch by batch, and the maxSurge extra Pods are deleted after the update is complete, which guarantees the total number of serving instances throughout the update. For example, with 8 instances and maxSurge set to 2, two new-version instances are created before the update, the old-version instances are then processed, and the two extra instances are deleted after the update is complete. The default value of maxSurge is 0.
   **It takes effect only when podManagementPolicy is Parallel, and only during updates.**



### HPA Support

A GameStatefulSet can be scaled automatically with HPA.



### Service Name

Field involved: serviceName
Used in GameStatefulSet; required. This parameter is the name of the Service that governs the GameStatefulSet. The Service must be created before the GameStatefulSet and is responsible for the network identity of the Pods. If your Pods are completely independent (no service discovery is needed), you can specify any Service (it does not need to be created in advance; in effect it just adds a subdomain to the Pods). However, most applications need service discovery, in which case creating a headless Service is necessary. You can then resolve the IPs of all Pods through my-headless-service.my-namespace.svc.cluster.local, or the IP of a single Pod through my-pod.my-headless-service.my-namespace.svc.cluster.local.



### Protection Against Accidental Deletion

In Kubernetes, deleting a CRD cascades to all its CRs. If the CRD of GameStatefulSet is deleted by mistake (for example, by uninstalling the component by mistake), all GameStatefulSet instances in the cluster are deleted with it, which has a serious impact. Likewise, if a GameStatefulSet instance is deleted by mistake, all its Pods are deleted with it.
To prevent this, an admission webhook validates the deletion of the CRD and CRs of GameStatefulSet and acts according to the value of the corresponding label on the CRD and CR.
The labels on the CR and CRD of GameStatefulSet have the following effects (empty by default, which means deletion is not allowed):

| **key**                           | **value**    | **Effect**                                                   |
| --------------------------------- | ------------ | ------------------------------------------------------------ |
| io.tencent.bcs.dev/deletion-allow | Always       | Deletion is always allowed                                   |
| io.tencent.bcs.dev/deletion-allow | Cascading    | Deletion is not allowed if cascading resources exist, for example when HookTemplate instances exist while the CRD of HookTemplate is being deleted |
| No labels                         | No labels    | Deletion is not allowed                                      |

When deleting a GameStatefulSet, it is recommended to set io.tencent.bcs.dev/deletion-allow=Cascading, scale the replicas down to 0, and then delete the GameStatefulSet.
If you are sure you want to delete it, set io.tencent.bcs.dev/deletion-allow=Always, after which it can be deleted, as shown below:

```yaml
apiVersion: tkex.tencent.com/v1alpha1
kind: GameStatefulSet
metadata:
  name: test-gamestatefulset
  namespace: test
  labels:
    app: test-gamestatefulset
    io.tencent.bcs.dev/deletion-allow: Always
```



### Optional readinessGate

In earlier versions, the following readinessGate was always added to the Pods managed by a GameDeployment:

```yaml
readinessGates:
  - conditionType: InPlaceUpdateReady
```

In version 1.27.0 and later, this readinessGate is optional. Use spec.disableReadinessGate to control whether it is added: false means the readinessGate is added to Pods, and true means it is not added.

```yaml
spec:
  disableReadinessGate: false
```

Note: The value of this field cannot be changed under the in-place update strategy. Because it modifies the ReadinessGate field of the Pod, an in-place update fails. Rebuild the Pods with a recreate or rolling update first, and then switch to the in-place update strategy for it to take effect.



### Hook-based Release Control

Hooks can be configured in the application release process, and the hook result determines whether the next step of the release can continue.



### Autoscaling

Automatic scaling of services is supported in combination with the native HPA. Hook-based release control can also be configured to ensure graceful scale-in and prevent online services from being killed forcibly.
The following is an HPA configuration example for GameDeployment:

```yaml
apiVersion: autoscaling/v2beta2
kind: HorizontalPodAutoscaler
metadata:
  name: goserver-hpa
spec:
  scaleTargetRef:
    apiVersion: tkex.tencent.com/v1alpha1
    kind: GameDeployment
    name: test-gamedeployment
  minReplicas: 1
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 80
```

