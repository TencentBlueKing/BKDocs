# 日志数据接入

本模块汇总蓝鲸日志平台（BKLog）的主机采集、容器采集、第三方日志（计算平台 / 第三方 ES）、OTLP SDK 与 HTTP 主动上报全套接入指南。如需配置字段清洗与数据治理，请前往 [日志清洗与治理](../log-analysis/README.md)；如需归档长期冷数据，请前往 [日志归档](../tools/log_archive.md)。

## 目录导航

| 类别 | 文档 | 适用场景 |
| --- | --- | --- |
| **接入概述** | [日志数据接入概述](logs_overview.md) | 接入方式选型、[采集介绍与最佳实践](collection_best_practices.md)、[自定义上报](custom_log_push.md) |
| **采集配置与索引集管理** | [采集配置与索引集管理](collection_and_index_set.md) | 工作台全览、[行日志采集](simple_log_collection.md)、[段日志采集](fullregex_log_collection.md)、[索引集管理](index_set_management.md)、[通配符说明](wildcard.md) |
| **主机日志接入（插件采集）** | [主机日志接入（插件采集）](../integrations-host/README.md) | [日志采集器安装](../integrations-host/bkunifylogbeat.md)、[Windows Event Log 接入](../integrations-host/win_event_log_collection.md)、[采集器压测数据](../integrations-host/collector_benchmark.md) |
| **容器日志接入（插件采集）** | [容器日志采集器安装](../integrations-k8s/container_collector_install.md) | [容器日志采集器安装](../integrations-k8s/container_collector_install.md)、[容器日志采集（Sidecar 模式）](../integrations-k8s/container_sidecar.md)、[容器日志-自定义上报使用文档](../integrations-k8s/container_custom_report.md) |
| **OTLP SDK 上报** | [OTLP SDK 上报](../integrations-otlp/README.md) | [Go SDK](../integrations-otlp/go_sdk.md) / [Java SDK](../integrations-otlp/java_sdk.md) / [Python SDK](../integrations-otlp/python_sdk.md) / [C++ SDK](../integrations-otlp/cpp_sdk.md) |
| **HTTP 上报** | [HTTP 上报](../integrations-http/README.md) | [HTTP + JSON 上报](../integrations-http/http_json.md) / [日志文本上报](../integrations-http/plain_text.md) / [Python](../integrations-http/python_http.md) / [Java](../integrations-http/java_http.md) / [Go](../integrations-http/go_http.md) / [C++](../integrations-http/cpp_http.md) |

- 示例代码仓：[bkmonitor-ecosystem/examples/logs](https://github.com/TencentBlueKing/bkmonitor-ecosystem/tree/master/examples/logs)
