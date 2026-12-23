# 快速接入案例

本例用一个 Typecho 博客说明如何从主机、进程和组件开始检查，再用日志、自定义指标和拨测确认网站能否正常提供服务。以下名称用于区分示例角色，操作时请选择自己的业务和主机。

## 确定网站的监控点

| 示例主机 | 进程 | 用途 |
| --- | --- | --- |
| web1 | `nginx`、`php-fpm` | 处理网站请求 |
| web2 | `nginx`、`php-fpm` | 与 web1 共同提供服务 |
| mysql-primary | `mysql`、`mysqld_safe` | 主数据库 |
| mysql-replica | `mysql`、`mysqld_safe` | 从数据库 |

为四台主机采集操作系统指标和进程数据，分别检查 Nginx、PHP-FPM 和 MySQL 的运行状态。采集网站访问日志用于检索和告警，选择关键页面做[综合拨测](../ProductFeatures/scene-synthetic/synthetic_monitor.md)，从网站外部检查可用性与响应时间。

## 在 CMDB 中准备资源

1. 核对[业务](../../../../CMDB/3.10/UserGuide/Feature/BusinessManagement.md)、[集群](../../../../CMDB/3.10/UserGuide/Feature/SetTemp.md)和[模块](../../../../CMDB/3.10/UserGuide/Feature/Model.md)。将 Web 主机和数据库主机分别归入对应模块。
2. 在 Web 服务实例中配置 `nginx` 和 `php-fpm`，在数据库服务实例中配置 MySQL 相关进程。进程名和端口应与主机实际运行情况一致。
3. 同类主机配置相同时，可使用服务模板和集群模板。配置不同时，参考[多实例采集](../ProductFeatures/integrations-metrics/multi_instance_monitor.md)与[进程配置案例](../ProductFeatures/scene-process/process_cases.md)。
4. 按[准备工作](./prepare.md)确认权限，并检查四台主机的 Agent 和采集插件。

## 演示一　检查主机和进程

1. 进入「观测场景 → 主机监控」，在拓扑中选择网站所在的集群，核对主机列表。确认四台主机的采集状态，查看 CPU、内存和磁盘空间使用率。
2. 若某台主机显示「无 Agent」或资源使用率为 `--`，先检查采集情况。点击主机名，选择服务运行时段，查看系统指标。
3. 在进程详情中对照 CMDB 配置的名称、实例数和监听端口。若同一台主机匹配到多个同名进程，检查启动参数匹配规则。

![主机列表的四张状态卡和资源使用率。示例同时包含「正常」与「无 Agent」的主机](../assets/monitor-312/host-list.png)

主机列表中的状态卡反映当前所选范围。实际主机数和使用率随业务、节点和时间变化。详细操作见[主机监控](../ProductFeatures/scene-host/host_monitor.md)和[进程监控](../ProductFeatures/scene-process/process_monitor_overview.md)。

### 配置和验证告警

先核对[内置策略](../ProductFeatures/scene-host/builtin_host_rules.md)是否已覆盖目标。需要新增进程端口告警时，进入「配置 → [告警策略](../ProductFeatures/alarm-configurations/rules.md)」，选择监控项、目标和通知对象。

选择已有异常的时段，到「告警事件 → [告警](../ProductFeatures/alarm-analysis/alerts.md)」按业务、策略和目标查找记录。将首次异常时间、主机和端口与采集数据对照，再检查处理记录。没有匹配项时，先核对时间范围、目标和是否满足触发条件。

![告警事件的四个页签、查询条件、总趋势、告警分析和列表表头](../assets/monitor-312/alert-overview.png)

## 演示二　检查业务运行情况

### 采集并检索网站日志

在日志平台创建采集配置，指定 Web 模块和访问日志路径，按日志格式提取时间、请求路径、状态码等字段。选择相应的索引集和时间范围，通过[日志检索](../ProductFeatures/data-visualization/explore_logs.md)核对原始记录与提取的字段，再按需要配置[日志告警](../ProductFeatures/alarm-configurations/log_monitor.md)。

### 通过自定义指标补充业务监控

1. 在「集成 → 自定义指标」新建数据源。确认上报地址、数据 ID 和鉴权信息，妥善保管凭证。
2. 按接入方式选择 SDK、命令行工具或 HTTP，使用相应的 HTTP JSON 或 Prometheus 指标格式上报。可从网站请求次数等业务指标开始。参见 [HTTP 自定义上报](../ProductFeatures/integrations-metrics/custom_metrics_http.md)和 [Prometheus SDK](../ProductFeatures/integrations-metrics/custom_sdk_push.md)。
3. 在检查视图或[指标检索](../ProductFeatures/data-visualization/explore_metrics.md)中选择上报时段，核对指标名、目标和最新数据点。对照同一时段的访问日志和拨测结果，判断异常发生在哪些请求或主机上。
