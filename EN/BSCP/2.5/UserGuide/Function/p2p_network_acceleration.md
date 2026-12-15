# P2P Network Acceleration

## Overview

P2P (Peer-to-Peer) lets machines connect and exchange data directly, without a central server for every transfer. Each node can both send and receive data.

BSCP uses the BlueKing GSE component for P2P acceleration. It is intended for large configuration files, such as game resource files.

## Benefits

* Bandwidth use: the file is split and transferred across nodes, so available bandwidth is used together
* Scale: more nodes add transfer capacity, which helps when many clients request the same file
* Load spread: transfer load is spread across nodes instead of staying on the file server (bkrepo/COS and similar storage)
* Cost: server bandwidth and hardware cost stay lower because the burst of a configuration release is not served only by the central store

## Prerequisites

* The bscp-sidecar image (container) and the node-management BSCP plugin must be version 1.3.0 or later
* The server must have GSE Agent 2.0 installed. In a container environment, install it on the cluster nodes
* A container environment must be connected to the BlueKing Container Service (BCS). P2P cannot be enabled otherwise
* Cluster nodes need the label `bkcmdb.tencent.com/bk-agent-id=<bk-agent-id>`. Clusters and nodes created through BCS already have this label. Use the script below to find nodes that do not

```bash
# Empty output means every node has the label bkcmdb.tencent.com/bk-agent-id.
# Non-empty output lists node names that are missing the label.
kubectl get nodes -o json | jq '.items[] | select(.metadata.labels | has("bkcmdb.tencent.com/bk-agent-id") | not) | .metadata.name'

# If the command above prints nothing, skip the rest of this section.

# Read the bk-agent-id from a node.
bk_agent_etc_path=$(ps -ef | awk '/gse_agent/  && !/awk / {sub(/\/gse_agent.conf$/, "", $NF); print $NF}'|tail -1)
bk_agent_id=$(cat ${bk_agent_etc_path}/.agent)
echo ${bk_agent_id}

# If the value is empty or the command fails, contact the BSCP maintainers.

# Label a node that is missing bkcmdb.tencent.com/bk-agent-id. Replace <node_name>.
kubectl label node <node_name> bkcmdb.tencent.com/bk-agent-id=${bk_agent_id}

# Check the label that was just added.
kubectl get node <node_name> --show-labels|grep 'bkcmdb.tencent.com/bk-agent-id='
```

## When to enable it

Enable P2P when a single configuration file is large and many nodes pull it. Use it when both of the following are true:

* A single configuration file is larger than 50 MB
* There are more than 50 client instances

If these conditions are not met, P2P can be slower than a normal client-to-server download.

## Container setup

Set the P2P environment variables on the BSCP containers (`bscp-init` and `bscp-sidecar`).

```yaml
# Enable P2P file download
- name: enable_p2p_download
  value: 'true'
# Required when P2P is enabled
# BCS cluster ID
- name: cluster_id
  value: BCS-K8S-xxxxx
# BSCP container name
- name: container_name
  value: bscp-init/bscp-sidecar
- name: pod_id
  valueFrom:
    fieldRef:
      apiVersion: v1
      fieldPath: metadata.uid
```

Prefer scheduling the Pod onto nodes that support P2P.

```yaml
affinity:
  nodeAffinity:
    preferredDuringSchedulingIgnoredDuringExecution:
    - weight: 1
      preference:
        matchExpressions:
        - key: bkcmdb.tencent.com/bk-agent-id
          operator: Exists
```

The manifest below is an example. For a fuller Sidecar example, see Client Management → Configuration Example → Sidecar in the product.

`project_key` and `env_name` are optional. When they are omitted, the server uses the business default project and that project's default environment named `Default`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: test-listener
  namespace: default
spec:
  selector:
    matchLabels:
      app: test-listener
  template:
    metadata:
      labels:
        app: test-listener
    spec:
      affinity:
        nodeAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 1
            preference:
              matchExpressions:
              - key: bkcmdb.tencent.com/bk-agent-id
                operator: Exists
      initContainers:
        - name: bscp-init
          image: ccr.ccs.tencentyun.com/blueking/bscp-init:v1.3.0
          env:
            - name: biz
              value: "2"
            - name: project_key
              value: "BK-BSCP-00001"
            - name: env_name
              value: "Default"
            - name: app
              value: demo-service
            - name: feed_addrs
              value: "xxx.com:9510"
            - name: token
              value: "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234"
            - name: labels
              value: '{"app":"demo"}'
            - name: temp_dir
              value: '/data/bscp'
            - name: enable_p2p_download
              value: 'true'
            - name: cluster_id
              value: BCS-K8S-xxxxx
            - name: container_name
              value: bscp-init
            - name: pod_id
              valueFrom:
                fieldRef:
                  apiVersion: v1
                  fieldPath: metadata.uid
          volumeMounts:
            - mountPath: /data/bscp
              name: bscp-temp-dir
      containers:
        - name: test-listener
          image: alpine
          command:
          - "/bin/sh"
          - "-c"
          - |
            apk add --no-cache inotify-tools
            echo "start watch ..."
            while true; do
            inotifywait -m /data/bscp/metadata.json -e modify |
                while read path action file; do
                    find /data/bscp/files
                done
            done
          resources:
            limits:
              memory: "128Mi"
              cpu: "500m"
          volumeMounts:
            - mountPath: /data/bscp
              name: bscp-temp-dir
        - name: bscp-sidecar
          image: ccr.ccs.tencentyun.com/blueking/bscp-sidecar:v1.3.0
          env:
            - name: biz
              value: "2"
            - name: project_key
              value: "BK-BSCP-00001"
            - name: env_name
              value: "Default"
            - name: app
              value: demo-service
            - name: feed_addrs
              value: "xxx.com:9510"
            - name: token
              value: "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234"
            - name: labels
              value: '{"app":"demo"}'
            - name: temp_dir
              value: '/data/bscp'
            - name: enable_p2p_download
              value: 'true'
            - name: cluster_id
              value: BCS-K8S-xxxxx
            - name: container_name
              value: bscp-sidecar
            - name: pod_id
              valueFrom:
                fieldRef:
                  apiVersion: v1
                  fieldPath: metadata.uid
          resources:
            limits:
              memory: "128Mi"
              cpu: "500m"
          volumeMounts:
            - mountPath: /data/bscp
              name: bscp-temp-dir
      volumes:
        - name: bscp-temp-dir
          emptyDir: {}
```
