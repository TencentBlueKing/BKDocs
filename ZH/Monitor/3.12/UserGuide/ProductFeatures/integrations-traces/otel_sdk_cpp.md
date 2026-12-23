# 使用 OpenTelemetry 接入 C++ 服务

先用样例验证上报地址和应用配置，再将相同的配置用于实际服务。下文以一次库存查询为例，说明如何识别慢调用、无库存和查询失败。

## 准备应用和服务信息

1. 在目标业务下[创建或选择 APM 应用](../scene-apm/apm_monitor_overview.md)，确认调用链上报已开启。
2. 从应用接入指引获取应用 Token（SecureKey）和 OTLP 上报地址。选择与导出器一致的 HTTP 或 gRPC 地址。
3. 为服务指定稳定的 `service.name`。同一应用的不同服务用不同名称。将 Token 作为 `bk.data.token` 传入 Resource，通过部署环境注入，避免写入源码、日志和截图。

## 运行接入样例

如果接入指引提供了 `bkmonitor-ecosystem` 样例，先用 Git 取得指引中的仓库，在仓库根目录运行以下命令。需要 Docker 或兼容的容器工具。

样例从环境变量 `TOKEN`、`SERVICE_NAME` 和 `OTLP_ENDPOINT` 读取应用 Token、服务名和 OTLP **HTTP** 上报地址。先设置这三个变量。只验证链路时开启 `ENABLE_TRACES`，其余信号按需启用。

```bash
cd examples/cpp-examples/helloworld
docker build -t helloworld-cpp:local .
docker run --rm -e TOKEN -e SERVICE_NAME -e OTLP_ENDPOINT \
  -e ENABLE_TRACES=true -e ENABLE_METRICS=false \
  -e ENABLE_LOGS=false helloworld-cpp:local
```

样例会定时发起请求。记录运行时段和服务名，稍后用它们查找链路。如果指引没有提供样例仓库，可直接给自己的服务埋点并触发一次测试请求。

## 为现有 C++ 服务添加埋点

### 构建与初始化

- 按 [OpenTelemetry C++ 文档](https://opentelemetry.io/docs/languages/cpp/instrumentation/)配置项目的头文件和依赖。构建时启用所需的 OTLP 导出器，并将 SDK 和对应导出器链接到服务。
- 在进程启动时创建 Resource，设置 `service.name` 和 `bk.data.token`。用应用给出的地址配置导出器，将导出器交给 Span 处理器，再使用处理器和 Resource 初始化 TracerProvider。
- 在处理请求前注册 TracerProvider。关闭服务前，等待正在处理的请求结束，再刷新并关闭导出链路。

### 记录一次操作

以下函数接收已初始化的 Tracer 和一个查询函数。查询返回 `0` 表示无库存，抛出异常表示查询失败。

```cpp
#include <opentelemetry/trace/tracer.h>

namespace trace = opentelemetry::trace;

int check_stock(trace::Tracer &tracer, int (*lookup)()) {
    auto span = tracer.StartSpan("inventory.lookup");
    auto scope = trace::Tracer::WithActiveSpan(span);
    span->SetAttribute("inventory.operation", "read");
    try {
        const int count = lookup();
        span->SetAttribute("inventory.available", count > 0);
        if (count == 0) {
            span->AddEvent("out_of_stock");
        }
        span->End();
        return count;
    } catch (...) {
        span->AddEvent("lookup_failed");
        span->SetStatus(trace::StatusCode::kError, "lookup failed");
        span->End();
        throw;
    }
}
```

在业务请求的上下文中调用这个函数。检查 `inventory.lookup` 的耗时，并用 `out_of_stock` 事件区分库存不足与技术故障。异常路径会标记错误并继续抛出异常，调用方仍可按原有逻辑处理。

## 验证上报结果

1. 进入[调用链检索](../data-visualization/explore_traces.md)，选择刚才的业务、应用和请求时段。在 Span 视角按服务名过滤，检查操作名和耗时。
2. 打开一条结果的 Trace ID，核对上下游关系、属性、事件和状态。服务拓扑需要汇总数据，可以先从单条链路验证。
3. 查不到结果时，先确认请求实际执行、Span 已结束，再检查采样设置、上报协议、地址和应用 Token 是否匹配。短时进程退出前应完成导出。

![Span 视角的筛选条件与操作列表](../../assets/monitor-312/span.png)

如需验证其他信号，在应用中启用对应接入并配置各自的导出器，再开启样例的 `ENABLE_METRICS` 或 `ENABLE_LOGS`。在[指标检索](../data-visualization/explore_metrics.md)查看计数器、直方图等指标，在[日志检索](../data-visualization/explore_logs.md)按时段和服务标识核对日志。每种信号都需要单独确认。
