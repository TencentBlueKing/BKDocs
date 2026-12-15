# Kubernetes Service

A Service is an abstraction in Kubernetes: a logical group of Pods and a policy for accessing them, often called a microservice. The Pods targeted by a Service are usually determined by a label selector.

## 1. Template Example

```yml
kind: Service
apiVersion: v1
metadata:
  name: servergame
spec:
  type: NodePort
  selector:
    app: servergame
  ports:
  - name: http
    protocol: TCP
    port: 8080
    targetPort: http
    nodePort: 30000
```

## 2. Configuration Items

### 2.1 ServiceTypes

ServiceTypes lets you specify the kind of Service you want. The default is `ClusterIP`:

- ClusterIP: Exposes the Service on a cluster-internal IP. The Service is reachable only from within the cluster. This is the default ServiceType.
- NodePort: Exposes the Service on a static port (NodePort) of each node's IP. A NodePort Service routes to a ClusterIP Service, which is created automatically. The Service can be reached from outside the cluster by requesting `<NodeIP>:<NodePort>`.
- LoadBalancer: Exposes the Service externally with the load balancer of a cloud provider. The external load balancer routes to the NodePort and ClusterIP Services.
- ExternalName: Maps the Service to the content of the externalName field (for example, foo.bar.example.com) by returning a CNAME record with its value. No proxy of any kind is created.

In the example above, the Service uses the NodePort type (`.spec.type: NodePort`) and specifies the service port `nodePort: 30000` (if it is not specified, the system allocates one at random from the service node port range).

### 2.2 Selector

`.spec.selector` associates the Service with the specified Pods. In the example, the `servergame` Service proxies requests to Pods that have the label `app=servergame`, on TCP port 8080.

### 2.3 Ports

`.spec.ports[]` describes the mapping between the port the Service receives on and the ports of the backend Pods. A Service can map a receiving port to any targetPort. By default, targetPort is set to the same value as the port field. targetPort can be a port number of the Pod or a string (the name of a port of the backend Pod).
`.spec.ports[i].protocol` supports TCP and UDP, and defaults to TCP.

## 3. Service in Practice: the Rumpetroll Game

The following examples show how Services are used in the BCS demo game: rumpetroll2 exposes the backend game rooms, and redis exposes the redis service. rumpetroll2 proxies requests to Pods with the label `app=web`. `clusterIP: None` means that rumpetroll2 is a headless Service, which suits Pods managed by a StatefulSet.

```yml
apiVersion: v1
kind: Service
metadata:
  name: rumpetroll2
  namespace: rumpetroll-v2
  labels:
    app: rumpetroll-v2
spec:
  ports:
  - port: 80
    name: web
  clusterIP: None
  selector:
    app: web
```

```yml
apiVersion: v1
kind: Service
metadata:
  name: redis
  namespace: rumpetroll-v2
spec:
  selector:
    app: redis-v2
  ports:
  - name: default
    protocol: TCP
    port: 6379
    targetPort: 6379
```
