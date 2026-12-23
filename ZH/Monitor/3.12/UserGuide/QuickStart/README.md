# 快速入门

## 第一次使用

先选择要查看的业务。如果找不到业务，请核对当前账号的访问范围，并按[权限申请](./perm.md)获取需要的权限。

- **已有数据**。进入「数据探索」，按[导航说明](./menu.md)选择检索入口。核对目标和时间范围，直接查找已有数据。
- **首次接入**。查看主机前检查 Agent 和采集插件，查看应用服务前完成 [APM 接入](../ProductFeatures/scene-apm/apm_monitor_overview.md)。使用自定义上报时，先在「集成」中确认数据源。

以主机 CPU 为例，在「数据探索 → 指标检索」选择 CPU 使用率，指定要查看的主机并调整时间范围。看到目标主机上报的曲线后，再配置仪表盘或告警。

![选择 CPU 使用率、汇聚方法与周期](../assets/monitor-312/cpu-query.png)

## 接入流程

![接入流程](media/15800415288588.jpg)

流程图中的「事件中心」对应当前的「告警事件 → 告警」。

1. **准备目标**。按[准备工作](./prepare.md)在 CMDB 中核对主机、服务实例和进程。使用 Agent 采集时，检查 Agent 的部署情况。
2. **接入数据**。选择[监控插件](../ProductFeatures/integrations-metric-plugins/plugins.md)并[配置采集](../ProductFeatures/integrations-metrics/collect_tasks.md)，或由应用[自定义上报](../ProductFeatures/integrations-metrics/custom_sdk_push.md)。已有[计算平台结果表](../ProductFeatures/alarm-configurations/bigdata_monitor.md)也可作为数据源。
3. **验证数据**。在采集任务的检查视图中核对主机或实例，或通过[指标检索](../ProductFeatures/data-visualization/explore_metrics.md)确认预期时段已有新数据。
4. **配置展示和告警**。将常用查询保存到[仪表盘](../ProductFeatures/data-visualization/dashboard.md)。先确定[告警组](../ProductFeatures/alarm-configurations/alarm_group.md)，再为需要持续关注的条件[配置策略](../ProductFeatures/alarm-configurations/rules.md)。
5. **处理告警**。策略触发后，进入「告警事件 → [告警](../ProductFeatures/alarm-analysis/alerts.md)」核对目标和状态，按需确认或[屏蔽](../ProductFeatures/alarm-handling/block.md)。在[处理记录](../ProductFeatures/alarm-analysis/alert_recording.md)中检查通知及处理结果。
6. **复用与管理**。通过[导入导出](../Appendix/import_export.md)复用配置。平台管理员可查看[全局配置](../Appendix/admin_config.md)。

## 监控的四个阶段

### 第一阶段　使用内置能力

- **主机与进程**。对 CMDB 已纳管且采集器正常的主机，查看[系统指标](../ProductFeatures/scene-host/host_metrics.md)、[系统事件](../ProductFeatures/scene-host/host_events.md)和[主机对比](../ProductFeatures/scene-host/host_monitor.md)。在 CMDB 配置进程后，按[进程监控](../ProductFeatures/scene-process/process_monitor_overview.md)检查进程和端口。
- **插件和告警**。使用[官方插件](../ProductFeatures/integrations-metric-plugins/builtin_plugins.md)和[内置策略](../ProductFeatures/scene-host/builtin_host_rules.md)。需要自定义条件时，按 IP、服务实例、集群或模块选目标，选择[检测算法](../ProductFeatures/alarm-configurations/algorithms.md)。
- **图表和拨测**。使用[数据可视化](../ProductFeatures/data-visualization/data_view_intro.md)对照监控、日志和计算平台数据。通过[综合拨测](../ProductFeatures/scene-synthetic/synthetic_monitor.md)检查网站可用性。
- **日志**。采集并提取日志字段，检索错误，按关键字或[日志指标配置告警](../ProductFeatures/alarm-configurations/log_monitor.md)。

### 第二阶段　扩展采集与自动处理

按需制作脚本、Exporter、JMX 或 BK-Pull 等插件。不方便部署 Agent 时，可检查插件是否支持远程采集，或通过 [HTTP 上报](../ProductFeatures/integrations-metrics/custom_metrics_http.md)业务指标。需要自动处理时，可设置 HTTP 回调或[故障自愈](../ProductFeatures/alarm-handling/what_fta.md)。

### 第三阶段　细化策略并分享配置

配置无数据告警、恢复条件、收敛与汇总，按接收人需要调整通知模板。检查不同范围的策略抑制关系，结合主机运营字段控制监控范围，在发布或故障处理期间排除无需关注的进程端口。通过批量导入导出复用插件、采集任务与策略。

### 第四阶段　管理平台与开发插件

缺少适用的插件时，可使用 Python 或 Go 开发插件。平台管理员可管理磁盘排除项、告警风暴阈值及通知渠道，通过[自监控](../Appendix/self_monitor.md)检查平台自身的运行情况。

完整的网站接入示例见[快速接入案例](./best_practices.md)。
