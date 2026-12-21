# Container Logs - Custom Reporting Guide

## I. Usage Guide

#### 0. Prerequisites

The deployment team must enable container log collection for the cluster in advance. Enabling it applies the following configuration to the cluster:

- Installs a DaemonSet (each node requires at least 0.1 CPU cores and 200 MB of memory reserved).
- Registers the `BkLogConfig` CRD resource.

Refer to the installation guide: [Container Log Collector Installation](container_collector_install.md)

#### 1. Apply for a Data ID in the UI

- Apply for a log reporting Data ID on the Custom Reporting page.

![BKLog Custom Reporting (English)](media/en_24_manage_custom_report.png)

- After submission, the Data ID appears in the list page as shown below.

![BKLog Custom Reporting (English)](media/en_24_manage_custom_report.png)

#### 2. Deploy Configuration via YAML

For example, to collect stdout logs from `bk-log-search-api` Pods in the `default` namespace:

```yml
apiVersion: bk.tencent.com/v1alpha1
kind: BkLogConfig
metadata:
  name: bk-log-search-api
spec:
  dataId: 1572997
  logConfigType: std_log_config
  namespace: default
  labelSelector:
    matchLabels:
      app.kubernetes.io/name: bk-log-search-api
      app.kubernetes.io/instance: bk-log-search-api
```

#### 3. View Logs in the UI

- Go to **Manage -> Log Collection**, and click **Explore** on the collection item to jump directly to the logs.
  ![BKLog Collection Items & Index Sets (English)](media/en_09_manage_collection_list.png)
- Or go directly to the **Explore** page and select the corresponding Index Set.
  ![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

## II. YAML Field Reference

- Three collection types are supported: stdout, container files, and node files.
- Data source matching methods include: all containers, specific workloads, and specific Pod labels.

| **Field** | **Type** | **Description** |
| - | - | - |
| `dataId` | `int64` | Data reporting pipeline ID |
| `logConfigType` | `string` | Collection type (`std_log_config` / `container_log_config` / `node_log_config`) |
| `namespace` | `string` | Target namespace |
| `allContainer` | `bool` | Collect logs from all containers in the specified namespace |
| `containerNameMatch` | `[]string` | Target container names (multiple names supported) |
| `workloadType` | `string` | Target workload type (`deployment`, `daemonset`, `statefulset`, `job`, `cronjob`, etc.) |
| `workloadName` | `string` | Target workload name |
| `labelSelector` | `metav1.LabelSelector` | Matches Pods by label; see the example below—follows standard [Kubernetes label selectors](https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/#label-selectors) |
| `path` | `[]string` | Log file paths (see example below); supports wildcard matching |
| `encoding` | `string` | Log file encoding (default: `utf-8`) |
| `delimiter` | `string` | Log delimiter; recommended default is `\|`. Must be a single character when `filters` are enabled, and must match the actual log delimiter for column-based matching |
| `filters` | `[]Filter` | Log retention rules; conditions within the same `conditions` group use AND logic, while multiple `filters` groups use OR logic |
| `filters[].conditions` | `[]Condition` | A single group of filter conditions; all conditions in the group must be satisfied |
| `filters[].conditions[].index` | `string` | `"-1"` matches the entire log line; positive integers match 1-based columns split by `delimiter` (starting from `"1"`) |
| `filters[].conditions[].key` | `string` | Text or regular expression to match |
| `filters[].conditions[].op` | `string` | Supported operators: `eq`, `neq`, `include`, `exclude`, `regex`, `nregex`; legacy operators `=` and `!=` remain compatible |
| `multiline` | `MultilineConfig` | Multiline log collection configuration |
| `extMeta` | `map[string][string]` | Additional metadata to report; **note: keys must not contain dots (`.`)** |
| `addPodLabel` | `bool` | Whether to report Pod labels |
| `addPodAnnotation` | `bool` | Whether to report Pod annotations |

```yml
# Container Log
apiVersion: bk.tencent.com/v1alpha1
kind: BkLogConfig
metadata:
  name: bkiam-saas  # 模块名称，建议app_code + module_name, 比如bklog_web，bklog_api
spec:
  dataId: 1   # 对应数据上报管道

  logConfigType: container_log_config   # 采集类型，枚举值：container_log_config、node_log_config、std_log_config
  namespace: default      # 匹配命名空间
  containerNameMatch:  # 非必填，用来精确匹配到某个容器
    - controller
  labelSelector:   # 非必填，但一般都会写上这个，用来定位匹配到自己的pod。比如下面的示例，匹配到environment=production,app=nginx的pod
    matchLabels:  
      environment: production
      app: nginx

  path:   # 非必填，容器文件采集 和 节点文件采集的时候才需要填写。支持通配符匹配路径，可以配置多个路径
    - /your/container/path/iam.log
    - /your/container/path/*.log
  encoding: 'utf-8'  # 非必填, 默认 utf-8，如果有特殊需求可以修改这里的编码

  # 日志内容过滤（非必填；标准输出、容器文件、节点文件均支持）
  # delimiter 默认使用 |；启用 filters 时必须为单个字符，按列匹配时需改为日志实际分隔符
  # 同一 conditions 内是 AND；多个 filters 之间是 OR；满足任意一组完整条件的日志才会保留并上报
  delimiter: '|'
  filters:
    - conditions:
        - index: '-1'   # -1 表示匹配整条日志；正数从第 1 列开始
          key: 'ERROR'
          op: include   # eq/neq/include/exclude/regex/nregex

  multiline: # 非必填，如果需要采集段日志才需要填写，默认采集行日志，不需要写这个
    pattern: '^\\['   # 首行匹配规则，正则模式
    maxLines: 20   # 段日志最大行数
    timeout: '5s'  # 最大等待时间，当匹配到首行后，最多等待指定的时间，超过则直接上报

---
# Node Log
apiVersion: bk.tencent.com/v1alpha1
kind: BkLogConfig
metadata:
  name: bkiam-saas
spec:
  dataId: 1

  logConfigType: node_log_config
  namespace: default
  containerNameMatch:
    - controller
  labelSelector:
    matchLabels:
      environment: production
      app: nginx

  path:
    - /your/node/path/iam.log
    - /your/node/path/*.log
  encoding: 'utf-8'
  multiline:
    pattern: '^\\['
    maxLines: 20
    timeout: '5s'

---
# Stdout
apiVersion: bk.tencent.com/v1alpha1
kind: BkLogConfig
metadata:
  name: bkiam-saas
spec:
  dataId: 1

  logConfigType: std_log_config
  namespace: default
  containerNameMatch:
    - controller
  labelSelector:
    matchLabels:
      environment: production
      app: nginx
```

## III. Collection Architecture

The current architecture uses a DaemonSet, which is the industry-standard approach for container log collection. It simplifies operations and supports stdout, container files, and node files. In the future, if a service has heavy log collection requirements, the collector can be attached to the application container as a Sidecar to achieve isolation.

> **Architecture Note**: The DaemonSet collector on each node watches Pods matching the `BkLogConfig` label selector and forwards logs to BKLog.
