# Kubernetes Ingress 说明

Ingress 是管理外部访问集群内服务（典型的如 HTTP）的 API 对象。Ingress 可配置提供外部可访问的 URL、负载均衡、SSL、基于名称的虚拟主机等。Ingress Controller 负责实现 Ingress，通常使用负载均衡器（如常用的 ingress-nginx）。

在资源视图的 **网络 > Ingresses** 中可以查看、创建、更新和删除 Ingress。

## 1. 模板示例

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

> 说明：`extensions/v1beta1`、`networking.k8s.io/v1beta1` 版本的 Ingress 已在 Kubernetes 1.22 中移除，请使用 `networking.k8s.io/v1`。

## 2. 配置项介绍

### 2.1 基于名称的虚拟主机

通过 `.spec.rules[]` 来设置基于名称的虚拟主机，如示例中的 `host: demo.bcs.com`，所有 `https://demo.bcs.com:443/` 的请求都会被转发给名称是 `servergame` 的 Service 后端所关联的 Pods。

### 2.2 IngressClass

通过 `.spec.ingressClassName` 指定由哪个 Ingress Controller 处理该 Ingress。集群中需要先安装对应的 Ingress Controller。

### 2.3 TLS

通过指定包含 TLS 私钥和证书的 Secret 可以加密 Ingress。如示例中，利用 `.spec.tls` 给域名 `demo.bcs.com` 绑定了名为 `servergame-secret` 的 Secret 的 TLS 证书。`servergame-secret` 的示意配置如下：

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

## 3. 相关文档

如果需要使用云负载均衡器（CLB）直接暴露四层 / 七层服务，或需要端口池、端口段映射等游戏场景能力，请参考 [Bcs-ingress-controller](./BcsIngressController.md)。
