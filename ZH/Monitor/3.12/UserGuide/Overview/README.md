# 产品简介

蓝鲸监控帮助研发和运维人员了解业务运行状况，从一次告警、一个异常时间段或一条请求出发，找到受影响的应用、服务或主机。平台基于蓝鲸 PaaS，支持从开发集成、持续交付到线上运营各阶段的数据采集、查询、可视化、告警和处理。

## 了解常用数据

先确认业务、目标和时间范围。根据手上的线索选择入口，再用相同的范围对照其他数据。

| 数据 | 能帮助你回答的问题 | 常用入口 |
| --- | --- | --- |
| 指标（Metrics） | 响应从什么时候开始变慢？变化有多大？ | 数据探索 → [指标检索](../ProductFeatures/data-visualization/explore_metrics.md) |
| 日志（Logs） | 应用在那段时间记录了哪些错误？ | 数据探索 → [日志检索](../ProductFeatures/data-visualization/explore_logs.md) |
| 调用链（Traces） | 一次请求中的哪个服务或操作耗时较长？ | 数据探索 → [Tracing 检索](../ProductFeatures/data-visualization/explore_traces.md) |
| 事件（Events） | 发生了什么？涉及哪个目标？ | 数据探索 → [事件检索](../ProductFeatures/data-visualization/explore_events.md) |
| 性能剖析（Profiling） | 哪些函数或调用栈消耗了较多资源？ | 数据探索 → [Profiling 检索](../ProductFeatures/data-visualization/explore_profiling.md) |
| 告警（Alerts） | 哪些条件被触发？哪些告警尚未恢复？ | 告警事件 → [告警](../ProductFeatures/alarm-analysis/alerts.md) |

例如，应用写入一条错误日志后，可按关键字找到原文。若已配置日志关键字事件，可在「事件检索」查看相应记录。要确认这些事件是否触发了策略，以及告警是否恢复，请到「告警事件」查看。事件记录与告警之间没有固定的一一对应关系。

![](media/16905477946028.jpg)

![监控平台顶部的七个菜单及左上角业务选择器](../assets/monitor-312/navigation.png)

## 从发现问题到处理问题

1. 在[首页](../ProductFeatures/data-visualization/home.md)按主机 IP、Trace ID 或告警 ID 搜索，或从[仪表盘](../ProductFeatures/data-visualization/dashboard.md)找到波动时段。
2. 在[主机监控](../ProductFeatures/scene-host/host_monitor.md)、[容器监控](../ProductFeatures/scene-k8s/k8s_monitor_overview.md)或 [APM](../ProductFeatures/scene-apm/apm_monitor_overview.md) 中查看受影响的资源和上下游依赖。
3. 对需要持续关注的情况[配置告警策略](../ProductFeatures/alarm-configurations/rules.md)，安排通知和轮值。触发告警后，在[处理记录](../ProductFeatures/alarm-analysis/alert_recording.md)中检查通知和处理结果。

![](media/16905480672130.jpg)

## 与其他蓝鲸产品配合使用

- **资源和采集**。CMDB 管理业务、主机、进程和服务实例，节点管理负责 Agent 和采集插件，容器服务（BCS）提供集群和组件管理。
- **数据和分析**。日志平台提供日志采集与检索，计算平台提供可用于监控的结果表，并支持与智能监控平台协作。
- **告警处理**。故障自愈可通过处理套餐对接作业平台（JOB）、标准运维、流程服务（ITSM）等系统。

首次接入时，参见[快速入门](../QuickStart/README.md)。
