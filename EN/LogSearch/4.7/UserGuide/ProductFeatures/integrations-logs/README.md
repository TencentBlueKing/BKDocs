# Log Ingestion

This module brings together the complete BlueKing Log Platform (BKLog) onboarding guides covering host collection, container collection, third-party logs (BKBase / third-party ES), OTLP SDK reporting, and HTTP active reporting. For field extraction and governance, see [Log Parsing & Governance](../log-analysis/README.md); for long-term cold log retention, see [Log Archiving](../tools/log_archive.md).

## Navigation

| Category | Documentation | Applicable Scenarios |
| --- | --- | --- |
| **Ingestion Overview** | [Log Ingestion Overview](logs_overview.md) | Ingestion method selection, [Collection Best Practices](collection_best_practices.md), [Custom Reporting](custom_log_push.md) |
| **Collection & Index Set Management** | [Collection & Index Set Management](collection_and_index_set.md) | Console overview, [Line Log Collection](simple_log_collection.md), [Multiline Log Collection](fullregex_log_collection.md), [Index Set Management](index_set_management.md), [Wildcard Guide](wildcard.md) |
| **Host Log Ingestion (Plugin)** | [Host Log Ingestion (Plugin)](../integrations-host/README.md) | [Collector Installation](../integrations-host/bkunifylogbeat.md), [Windows Event Log](../integrations-host/win_event_log_collection.md), [Collector Benchmarks](../integrations-host/collector_benchmark.md) |
| **Container Log Ingestion (Plugin)** | [Container Log Collector Installation](../integrations-k8s/container_collector_install.md) | [Collector Installation](../integrations-k8s/container_collector_install.md), [Sidecar Mode](../integrations-k8s/container_sidecar.md), [Container Custom Reporting](../integrations-k8s/container_custom_report.md) |
| **OTLP SDK Reporting** | [OTLP SDK Reporting](../integrations-otlp/README.md) | [Go SDK](../integrations-otlp/go_sdk.md) / [Java SDK](../integrations-otlp/java_sdk.md) / [Python SDK](../integrations-otlp/python_sdk.md) / [C++ SDK](../integrations-otlp/cpp_sdk.md) |
| **HTTP Reporting** | [HTTP Reporting](../integrations-http/README.md) | [HTTP + JSON](../integrations-http/http_json.md) / [Plain Text](../integrations-http/plain_text.md) / [Python](../integrations-http/python_http.md) / [Java](../integrations-http/java_http.md) / [Go](../integrations-http/go_http.md) / [C++](../integrations-http/cpp_http.md) |

- Example code repository: [bkmonitor-ecosystem/examples/logs](https://github.com/TencentBlueKing/bkmonitor-ecosystem/tree/master/examples/logs)
