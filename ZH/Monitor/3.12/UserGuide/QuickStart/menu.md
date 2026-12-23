# 导航说明

先从顶部选择要使用的功能，再核对当前业务。多数页面的业务选择器位于左上角。查询告警时，请在条件栏中核对业务和时间范围。

![监控平台顶部的七个菜单及左上角业务选择器](../assets/monitor-312/navigation.png)

## 首页

已知主机 IP、Trace ID、容器集群、告警 ID 或策略名时，从[首页搜索](../ProductFeatures/data-visualization/home.md)开始。也可通过最近使用、快捷入口和最近告警事件继续之前的排查。

## 仪表盘

打开[仪表盘](../ProductFeatures/data-visualization/dashboard.md)，按名称搜索或展开目录。选择要查看的面板，调整时间范围。需要定期查看结果时，可使用[邮件订阅](../ProductFeatures/data-visualization/report_email.md)。

## 数据探索

| 已有线索 | 选择入口 | 第一步 |
| --- | --- | --- |
| 指标名、主机 IP 或 PromQL | [指标检索](../ProductFeatures/data-visualization/explore_metrics.md) | 选指标或切换到 PromQL，再设定时间、目标和过滤条件。 |
| 日志关键字或错误文本 | [日志检索](../ProductFeatures/data-visualization/explore_logs.md) | 选择索引集和时间范围，再查原始文本。 |
| 事件名、数据 ID 或日志关键字事件 | [事件检索](../ProductFeatures/data-visualization/explore_events.md) | 选择事件来源和数据 ID，按维度查找目标。 |
| Trace ID、Span ID、服务或接口 | [Tracing 检索](../ProductFeatures/data-visualization/explore_traces.md) | 选定应用。用 Trace 视角找一次请求，用 Span 视角查具体操作。 |
| 应用性能数据或已有剖析文件 | [Profiling 检索](../ProductFeatures/data-visualization/explore_profiling.md) | 选择应用服务或文件分析，核对服务和数据范围。 |

## 告警事件

在[告警](../ProductFeatures/alarm-analysis/alerts.md)中查找未恢复告警，查看详情，按需确认或屏蔽。需要了解影响范围时，在「故障」中确认当前空间已开启相关功能。待跟进的问题归入「Issues」。在[处理记录](../ProductFeatures/alarm-analysis/alert_recording.md)中核对通知或处理套餐的执行结果。

## 观测场景

- [综合拨测](../ProductFeatures/scene-synthetic/synthetic_monitor.md)从指定节点发起请求，验证服务的可用性。
- [APM](../ProductFeatures/scene-apm/apm_monitor_overview.md)从应用进入服务，检查调用拓扑、请求量、错误和耗时。
- [容器监控](../ProductFeatures/scene-k8s/k8s_monitor_overview.md)查看集群、工作负载和 Pod 的状态。
- [主机监控](../ProductFeatures/scene-host/host_monitor.md)查看主机资源、进程和端口。排查 CPU 异常时，先用系统指标定位时段，再到「告警事件」核对相同主机和时段内的告警。

## 配置

| 任务 | 菜单 |
| --- | --- |
| 选择监控项和检测算法，设置目标与触发条件 | [告警策略](../ProductFeatures/alarm-configurations/rules.md) |
| 按告警维度设置路由和升级规则 | [告警分派](../ProductFeatures/alarm-configurations/alarm_routing.md) |
| 管理接收人、通知方式和值班安排 | [告警组和轮值](../ProductFeatures/alarm-configurations/alarm_group.md) |
| 按范围、策略或事件暂停通知 | [告警屏蔽](../ProductFeatures/alarm-handling/block.md) |
| 调用作业平台、标准运维、流程服务或 HTTP 回调 | [处理套餐](../ProductFeatures/alarm-handling/what_fta.md) |

## 集成

- 从[指标插件](../ProductFeatures/integrations-metric-plugins/plugins.md)选择内置或自定义插件，确认插件适用的操作系统、使用范围和本地或远程采集方式。
- 在[数据采集](../ProductFeatures/integrations-metrics/collect_tasks.md)中选择动态或静态目标，创建任务并查看采集情况。
- 需要主动上报时，选择[自定义指标](../ProductFeatures/integrations-metrics/custom_sdk_push.md)或[自定义事件](../ProductFeatures/integrations-events/custom_events_http.md)。接入其他系统的告警时，选择[告警源](../ProductFeatures/integrations-alerts/custom_alerts_source.md)。
- 使用查询模板复用常用查询，或通过[导入导出](../Appendix/import_export.md)批量迁移配置。

## 平台设置

系统租户（`system`）中，有权限的管理员可通过[全局设置](../Appendix/admin_config.md)管理数据留存、水印和消息队列等设置，通过[自监控](../Appendix/self_monitor.md)检查平台运行状况。其他租户的设置菜单隐藏这两个入口。按日期控制策略生效时，参见[日历服务](../ProductFeatures/alarm-configurations/calendar_rules.md)。
