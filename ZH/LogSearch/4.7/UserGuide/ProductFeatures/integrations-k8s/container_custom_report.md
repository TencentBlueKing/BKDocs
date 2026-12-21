# 容器日志-自定义上报使用文档

## 一、使用方式

#### 0. 前置条件

部署侧需要提前将集群的日志采集开启，开启后会在集群应用上如下的配置

- 安装daemonset，节点至少需要预留0.1核，内存200M资源
- 注册上BkLogConfig的CRD资源

请参阅安装文档：[容器日志采集器安装](container_collector_install.md)

#### 1. 页面申请数据ID

- 在页面上申请日志上报dataid

![](media/27279504.png)

- 提交后，dataid会展示在列表页面，如下图所示

![](media/27279501.jpg)

#### 2. 走yaml形式下发

比如：采集default集群中bk-log-search-api的pod的标准输出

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

#### 3. 页面查看

- 可从管理-采集列表页面，点击检索跳转过去查看    
  ![](media/27279502.jpg)
- 可直接去检索页面查看，选择对应的索引集    
  ![](media/27279503.jpg)

## 二、yaml字段说明

- 采集类型分为三种，标准输出、容器文件、节点文件
- 数据源匹配方式有：所有容器、指定工作负载、指定PodLabels

| **字段** | **类型** | **说明** |
| - | - | - |
|  dataId  |  int64  |  对应数据上报管道  |
|  logConfigType  |  string  |  采集类型(std_log_config/container_log_config/node_log_config)  |
|  namespace  |  string  |  指定命名空间  |
|  allContainer  |  bool  |  采集指定命名空间下所有容器日志  |
|  containerNameMatch  |  []string  |  指定容器名，可指定多个  |
|  workloadType  |  string  |  指定工作负载类型，支持deployment、daemonset、statefulset、job、cronjob等  |
|  workloadName  |  string  |  指定工作负载名称  |
|  labelSelector  |  metav1.LabelSelector  |  指定label匹配到的Pod，参照示列，和[k8s的selector](https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/#label-selectors) 使用一致  |
|  path  |  []string  |  参照底下示列，支持通配符匹配路径  |
|  encoding  |  string  |  日志文件编码，默认utf-8  |
|  delimiter  |  string  |  日志分隔符，推荐默认值为 `\|`。启用 `filters` 时必须为单个字符；按列匹配时需与日志实际分隔符一致  |
|  filters  |  []Filter  |  日志内容保留规则；同一组 `conditions` 内为 AND，多组 `filters` 之间为 OR  |
|  filters[].conditions  |  []Condition  |  单组过滤条件，组内条件必须全部满足  |
|  filters[].conditions[].index  |  string  |  `"-1"` 表示匹配整条日志；正数表示按 `delimiter` 分割后的列，从 `"1"` 开始  |
|  filters[].conditions[].key  |  string  |  要匹配的文本或正则表达式  |
|  filters[].conditions[].op  |  string  |  支持 `eq`、`neq`、`include`、`exclude`、`regex`、`nregex`；历史配置 `=`、`!=` 仍兼容  |
|  multiline  |  MultilineConfig  |  多行日志采集，  |
|  extMeta  |  map[string][string]  |  额外上报信息，**注意key不要使用带点的符号**  |
|  addPodLabel  |  bool  |  是否上报 Pod 标签  |
|  addPodAnnotation  |  bool  |  是否上报 Pod 注解  |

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

## 三、采集原理

目前选用的方案是走DaemonSet的方式，也是业界比较主流的容器采集方式。运维比较简单，支持标准输出和容器文件、节点文件。后续如果某个业务有大的日志采集需求，可以将采集器绑定到业务容器下，走Sidercar的方式，做到隔离。  

> **架构说明**：每个节点上的 DaemonSet 采集器自动监听集群中带匹配标签的 Pod，按 `BkLogConfig` 规则采集日志并上报至蓝鲸日志平台。
