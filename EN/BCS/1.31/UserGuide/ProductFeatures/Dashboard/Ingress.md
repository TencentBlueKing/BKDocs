# Kubernetes Ingress

An Ingress is an API object that manages external access to the services in a cluster, typically HTTP. An Ingress can provide externally reachable URLs, load balancing, SSL, name-based virtual hosting, and more. An Ingress controller is responsible for fulfilling the Ingress, usually with a load balancer (such as the commonly used ingress-nginx).

You can view, create, update, and delete Ingresses under **Network > Ingresses** in the Dashboard.

## 1. Template Example

```yml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: servergame
spec:
  ingressClassName: nginx
  tls:
  - hosts:
      - demo.bcs.com
    secretName: servergame-secret
  rules:
  - host: demo.bcs.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: servergame
            port:
              number: 8080
```

> Note: The `extensions/v1beta1` and `networking.k8s.io/v1beta1` versions of Ingress were removed in Kubernetes 1.22. Use `networking.k8s.io/v1`.

## 2. Configuration Items

### 2.1 Name-based Virtual Hosting

`.spec.rules[]` sets name-based virtual hosts. With `host: demo.bcs.com` in the example, all requests to `https://demo.bcs.com:443/` are forwarded to the Pods behind the Service named `servergame`.

### 2.2 IngressClass

`.spec.ingressClassName` specifies which Ingress controller handles the Ingress. The corresponding Ingress controller must be installed in the cluster first.

### 2.3 TLS

An Ingress can be secured by specifying a Secret that contains a TLS private key and certificate. In the example, `.spec.tls` binds the TLS certificate in the Secret named `servergame-secret` to the domain `demo.bcs.com`. A sample of `servergame-secret` is as follows:

```yml
apiVersion: v1
data:
  tls.crt: base64 encoded cert
  tls.key: base64 encoded key
kind: Secret
metadata:
  name: servergame-secret
type: kubernetes.io/tls
```

## 3. Related Documents

To expose layer-4 or layer-7 services directly with a cloud load balancer (CLB), or to use game-oriented capabilities such as port pools and port range mapping, see [Bcs-ingress-controller](./BcsIngressController.md).
