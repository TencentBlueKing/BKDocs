# 监控计算平台的指标

本例需要安装蓝鲸计算平台。当原始数据难以直接采集、需要大量计算，或同一份数据要同时用于告警和运营分析时，可以先在计算平台处理数据，再将结果用于监控。

## 准备工作

数据接入、清洗、入库和计算由计算平台完成。设置告警策略和绘制仪表盘在监控平台进行。开始前，先确定哪些字段作为指标、哪些字段用于区分告警目标。

## 配置步骤

以下以示例服务 `ExampleAPI` 的统计指标为例。示例中的地址、业务标识和表名仅用于说明数据结构，实际配置时请使用自己的参数。

### 场景和数据格式

服务统计请求数和时延，按集群、业务、区服、数据表、主机和进程等维度分析。主机上的进程实例频繁变化，固定的采集任务不易覆盖全部实例。假设业务共采集 150 个指标，其中仅 30 个用于告警，其余用于运营分析。可通过 TCP 将数据统一上报到数据接入服务，再挑选用于监控的指标。

本例在 XML 中定义三类统计数据。

![XML 统计定义中的集群、业务和区服字段](../../assets/monitor-312/figures/xml-dimensions.png)

*原示例截取了三类统计数据共用的集群、业务和区服字段。*

| 数据源 | 统计范围 |
|---|---|
| `OverallRunStatus` | 服务整体 |
| `AccessStatistic` | 各接入点 |
| `TableStatistic` | 各数据表 |

API 实例每分钟统计并上报一次。以下是 `OverallRunStatus` 的部分字段，其他两类数据格式类似。

```html
dataId=10001&tm=1581397544622&dt=1581397544013&
cnt=1&NodeIP=192.0.2.1&rt=1581397544391&
m=5&messageId=192.0.2.1#1912#1581397544354&bid=example_service|__tablename=OverallRunStatus&
Timestamp=1581397544&Buzid=0&Logid=0&
AppID=1&ZoneID=2&iIP=192.0.2.2&
CalComplexReadAverageLatencyResCount=234&SimpleWriteRespSuccLatencyHighNumPerMin=0&SimpleWriteRespSuccLatencyCustomizedNumPerMin=0&
SimpleWriteTimeoutNumPerMin=0&ReqSucNumPerMin=247&ApiFieldNotExistErrNumPerMin=0&
ComplexReadRespSuccLatencyLowNumPerMin=234&TcapsvrSystemErrNumPerMin=0&WriteRespWarnNumPerMin=0&
ApiConnectTcaproxyCount=4&WriteReqErrNumPerMin=0&ReadRespWarnNumPerMin=0&
```

- `CalComplexReadAverageLatencyResCount` 和 `ApiConnectTcaproxyCount` 是指标示例。
- `SetID`、`AppID`、`ZoneID`、`ProcessInfo` 是自定义维度示例。
- `NodeIP`、`bid`、`iIP` 是默认维度示例。

### 数据接入

在计算平台创建或选择示例业务 `ExampleAPI`，确认上报的数据属于该业务。

![-w2021](media/15816617117290.jpg)

分别接入上述三个数据源。对照上报的表名，在数据源列表中核对三类数据是否齐全。

![-w2021](media/15816617832838.jpg)

### 数据清洗

分别为三个数据源配置清洗规则。以 `OverallRunStatus` 为例，将上报文本解析成独立字段，保留需要汇聚的指标和用于区分目标的维度。

![-w2021](media/15816618584419.jpg)

检查清洗结果。选择一条记录，核对原始报文中的指标值是否正确解析，维度字段是否完整。

![-w2021](media/15816619194681.jpg)

### 数据入库

为每张清洗表配置存储。本例使用监控可查询的 MySQL 或 TSpider 存储。

![-w2021](media/15816619757486.jpg)

打开入库详情，确认目标表和存储配置。

![-w2021](media/15816620239404.jpg)

在上报时段内查询入库结果，确认记录已写入且时间、指标、维度与清洗结果一致。

![-w2021](media/15816620879225.jpg)

### 数据计算

监控可以从清洗表或计算结果表识别指标和维度。

- **直接使用清洗表**。一般将数值字段作为指标、字符串字段作为维度。若已满足查询要求，可跳过计算步骤。索引会影响查询效率。
- **生成结果表**。需要先汇聚或对延迟数据进行窗口计算时，为各表分别配置计算任务。`GROUP BY` 中的字段默认作为维度。

为 `OverallRunStatus` 选择输入表，按预期的告警粒度定义汇聚字段，并指定输出结果表。

![-w2021](media/15816621529712.jpg)

核对计算窗口与统计频率。本例按 60 秒汇聚一次，监控周期也设为 60 秒。

![-w2021](media/15816622131979.jpg)

```SQL
select SetID, AppID, ZoneID, iIP, Pid,
  SUM(ApiMaxOnUpdateIntervalPerMin) as ApiMaxOnUpdateIntervalPerMin,
  SUM(AvailableTcapdirNum) as AvailableTcapdirNum,
  SUM(ApiConnectTcaproxyCount) as ApiConnectTcaproxyCount,
  SUM(ApiConnectTcaproxyErrNumPerMin) as ApiConnectTcaproxyErrNumPerMin,
  SUM(ReqSucNumPerMin) as ReqSucNumPerMin,
  SUM(RespSucNumPerMin) as RespSucNumPerMin,
  SUM(RespWarnNumPerMin) as RespWarnNumPerMin,
  SUM(RespErrNumPerMin) as RespErrNumPerMin
 from example_OverallRunStatus_Data
GROUP BY SetID, AppID, ZoneID, iIP, Pid
```

在本例中，`SetID`、`AppID`、`ZoneID`、`iIP`、`Pid` 是维度，`SUM` 计算出的字段是指标。按 MySQL 兼容语法检查 SQL，并确认结果表在预期时段内有数据。

![-w2021](media/15816623104340.jpg)

- 如果需要尽快查看最新数据，可将数据流处理起点设为尾部。大量历史数据积压时，最新数据可能延迟，图表和告警都会受影响。
- 选择能帮助定位问题的维度，例如区域或系统。时间戳、随机哈希值和无业务含义的自增 ID 不适合作为分组维度。
- 本例使用 `dtEventTime` 进行周期汇聚，不需要将原始报文中的 `TimeST` 加入分组。

![-w2021](media/15816691186957.jpg)

### 告警配置

进入「配置 → 告警策略」，新建策略。选择「其他」作为监控对象，添加监控指标，再从计算平台选择对应的结果表和指标。

![](media/16617402690601.jpg)

清洗表中的 `long` 字段出现在指标列表，其他字段出现在维度列表。使用计算结果表时，`GROUP BY` 字段默认作为维度。

按[告警策略配置](./rules.md)设置触发条件。策略触发后，进入[告警事件](../alarm-analysis/alerts.md)的「告警」页签，选择策略所属业务和触发时段，核对策略名、指标及维度值。若没有预期的告警，先确认结果表在该时段有数据，再检查策略的监控目标和启停状态。

当策略发送通知时，可以根据其中的维度定位目标。

![-w2021](media/15816844773497.jpg)

### 监控的仪表盘视图

通过计算后的结果表数据在监控仪表盘也可以进行图表的展示。

更多查看[仪表盘功能介绍](../data-visualization/dashboard.md)

![告警事件的四个页签、查询条件、总趋势、告警分析和列表表头](../../assets/monitor-312/alert-overview.png)
