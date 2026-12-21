# Container Log Collection (Sidecar Mode)

BlueKing Log Platform (BKLog) uses DaemonSet mode for container log collection by default. If your cluster cannot deploy DaemonSet components, you can use Sidecar mode instead. Note that Sidecar mode currently supports file log collection only and does not support stdout log collection.

The example below uses Nginx, which writes logs to `/etc/nginxlog`. Mount this directory as an `emptyDir` volume so that both the sidecar container and the application container can access it. **(Focus on the `bkunifylogbeat`-related sections in the YAML below.)**

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    env: dev-test
    k8s-app: nginx-test
  name: nginx-test
  namespace: nginx-test
spec:
  replicas: 1
  selector:
    matchLabels:
      env: dev-test
      k8s-app: nginx-test
  template:
    metadata:
      labels:
        env: dev-test
        k8s-app: nginx-test
    spec:
      containers:
      - name: nginx
        image: 'nginx:latest'
        resources:
          limits:
            cpu: '1'
            memory: 1Gi
          requests:
            cpu: '1'
            memory: 1Gi
        volumeMounts:
          - mountPath: /etc/nginxlog
            name: nginxlog
      - name: bkunifylogbeat
        env:
          - name: POD_IP
            valueFrom:
              fieldRef:
                apiVersion: v1
                fieldPath: status.podIP
          - name: NODE_IP
            valueFrom:
              fieldRef:
                apiVersion: v1
                fieldPath: status.hostIP
          - name: MONITOR_K8S_CLUSTER_ID
            value: "BCS-K8S-XXXXX"  # CHANGEME: 这里需要改为实际的联邦集群ID
          - name: MONITOR_K8S_NODE_NAME
            valueFrom:
              fieldRef:
                fieldPath: metadata.name
        image: 'mirrors.tencent.com/build/blueking/bkunifylogbeat:7.7.2-rc.57'
        resources:
          limits:
            cpu: 500m
            memory: 1Gi
          requests:
            cpu: 500m
            memory: 1Gi
        volumeMounts:
          - mountPath: /etc/nginxlog
            name: nginxlog
            readOnly: true
          - mountPath: /etc/bkunifylogbeat
            name: bkunifylogbeat-config
          - mountPath: /data/lib   # 采集器数据文件目录，需要与 bkunifylogbeat-config 实际配置的 path.data 一致
            name: bkunifylogbeat-data
      volumes:
        - emptyDir: {}
          name: nginxlog # 日志目录，根据业务进程决定，这里仅举例。
        - emptyDir: {}
          name: bkunifylogbeat-data   # 采集器数据文件目录，必须
        - configMap:
            defaultMode: 420
            name: bkunifylogbeat-config
          name: bkunifylogbeat-config
```

You also need to create a ConfigMap in the same namespace as the workload—this example uses `bkunifylogbeat-config`. **Pay close attention to applying for a DataID and configuring the log collection path.**

```yaml
kind: ConfigMap
apiVersion: v1
metadata:
  name: bkunifylogbeat-config-
  namespace: nginx-test
data:
  bkunifylogbeat.conf: |-
    #==================== Main ================================================
    # Note: Main 内容无需关注，为平台内置。
    logging.level: error
    logging.to_stderr: true
    output.bkpush:
      enabled: true
      endpoint: "http://<ENDPOINT>/v1/beat"
      concurrency: 2
      timeout: 1m
    queue:
      mem:
        events: 32
        flush.min_events: 0
        flush.timeout: "1s"
    path.logs: /data/log/
    path.data: /data/lib/
    path.pid: /data/run/
   
    # Note: 如果希望日志采集器的日志保留至本地，而非错误输出，可以使用以下配置
    # logging:
    #  level: error
    #  to_stderr: false # 关闭错误输出
    #  rotateeverybytes: 10485760 # 单个文件大小
    #  keepfiles: 7 # 最大文件数

    #==================== monitoring ================================================
    # Note: monitoring 内容无需关注，为平台内置。
    xpack.monitoring.enabled: true
    xpack.monitoring.bkpipe:
      dataid: 1100015
      task_dataid: 1100016
      period: "60s"
      extra_labels:
      # 自监控维度补充（如无 POD_IP/HOST_IP 维度可忽略）
      - type: env
        source: POD_IP
        name: k8s_node_name
      - type: env
        source: HOST_IP
        name: k8s_host_ip

    #==================== bkunifylogbeat ================================================
    # Note: 用户需要关注 dataid 申请以及日志采集路径配置。
    bkunifylogbeat.maxbytes: 1024
    bkunifylogbeat.maxline: 12
    bkunifylogbeat.buffertimeout: 2
    bkunifylogbeat.eventdataid: -1
    bkunifylogbeat.multi_config: []
    bkunifylogbeat.tasks:
      - dataid: ${dataid} # CHANGE: dataid 需要在日志平台申请。 
        input: tail
        tail_files: false
        max_backoff: 1s  # 文件单次读取内容的最大等待时间
        scan_frequency: 1s  # 文件扫描发现周期
        type: log
        paths:
          - /etc/nginxlog/access.log # CHANGE: 日志采集路径
        # 注入用户自定义维度 按需填写（cluster_type 仅举例）
        # 即每条日志均会补充这个维度
        ext_meta:
          cluster_type: bcs
        # 使用环境变量作为上报维度 按需填写（POD_IP 仅作为举例）
        # 即每条日志均会补充这个维度
        ext_meta_env:
          pod_ip: POD_IP
        # 以下为过滤规则，有需要可以去掉注释
        # delimiter: '|'   # 日志分割符，用于将日志分割为多个部分用于下面的匹配。开启过滤时此项必填
        # filters:         # 过滤规则，组内为并的关系，组间为或的关系
        #  - conditions:   # 一组过滤规则，组内为并的关系
        #    - index: -1   # 匹配的日志分割下标，-1 代表全文匹配，1 代表以 "|" 分割的第一个子串，如此类推
        #      key: '123'  # 匹配的文本内容
        #      op: 'eq'    # 操作符，可选 "eq", "neq", "include", "exclude", "regex", "nregex"
    bkunifylogbeat.host_id_path: /var/host/hostid # 平台内置 无需关注
```
