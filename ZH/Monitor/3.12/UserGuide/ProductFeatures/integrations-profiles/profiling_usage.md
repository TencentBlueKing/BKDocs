# 接入并查看 Profiling 数据

要看一段时间内服务的资源消耗，使用 SDK 持续上报，在「应用服务」中查询。已有本地性能文件时，直接进入「文件分析」。

## 为 APM 应用启用 Profiling

- 新应用可在[创建 APM 应用](../scene-apm/apm_monitor_overview.md)时勾选 Profiling。
- 已有应用可在应用配置中打开 Profiling。按接入指引取得该应用的 Profiling 上报地址和 Token，确认服务能够访问该地址。

![创建应用时启用 Profiling](media/image-20240825221948772.png)

![应用配置中各类上报状态及性能分析开关](../../assets/monitor-312/figures/application-reporting.png)

## 使用 SDK 持续上报

按照 [Go](./go.md) 或 [Java](./java.md) 接入指引初始化 Pyroscope SDK。先在服务上产生请求，再按以下步骤确认数据。

1. 进入「数据探索 → Profiling 检索 → 应用服务」，选择业务、应用和服务，设置覆盖请求时段的时间范围。
2. 根据实际可选的数据类型和标签筛选样本。先看函数列表，再结合火焰图查看调用栈。如果页面提供对比模式，可选取相同服务的两个时段对照。
3. 如果没有结果，先清除额外的过滤条件，复核时间范围和服务名。列表里没有目标应用或服务时，检查接入配置和上报状态，再刷新列表。

![应用服务的内存分配对象数及趋势](../../assets/monitor-312/profileservice.png)

## 分析本地文件

进入「Profiling 检索 → 文件分析」，按页面提示选择 `pprof` 或 `perf_script` 文件。可批量上传，页面提示的单文件上限为 50 MB。使用 Linux perf 时，先用 [perf 接入指引](./perf.md)中的 `perf script` 命令把二进制采样文件转换为文本。

![上传 pprof 或 perf_script 文件](../../assets/monitor-312/profilefile.png)

文件上传后异步解析。解析完成后选择目标文件，根据文件中可用的数据类型查看函数列表或火焰图。上传或解析失败时，检查格式、文件大小和页面提示。

## 把性能数据关联到服务和 Span

### 按服务查看

让 Pyroscope 的 `ApplicationName` 与 OpenTelemetry Resource 的 `service.name` 一致。以下两段配置指向同一服务。

```go
cfg := pyroscope.Config{ApplicationName: "inventory"}
res := resource.NewSchemaless(attribute.String("service.name", "inventory"))
```

如果应用名需要单独保留，可以在 `Tags` 中设置服务名。显式服务标签优先于 `ApplicationName`。可使用 `serviceName`、`service_name`、`SERVICE_NAME`、`service` 或 `SERVICE`，同一份配置选一种即可。

```go
cfg := pyroscope.Config{
    ApplicationName: "store",
    Tags: map[string]string{"serviceName": "inventory"},
}
```

### 按单次调用查看

若要定位某次请求，需要让 SDK 为采样数据写入对应的 `span_id`。在结果中展开可用的 Trace 数据，选择要查看的 Span。也可从[调用链检索](../data-visualization/explore_traces.md)打开 Span 详情，在有匹配数据时查看 Profile 页签。

![在性能采样时间轴上核对采样时间和 Span ID](../../assets/monitor-312/figures/profile-spans.png)

*历史示例中，展开时间点可以核对采样时间和对应的 Span ID。*

![在 Span 的性能分析页查看匹配样本的调用栈](../../assets/monitor-312/figures/span-call-stack.png)

*另一条历史样本展示了性能分析页签中的调用栈。两张图来自不同请求。*

如果只能按服务查到数据，检查两端的服务名、采样时段和 `span_id`。服务名相同只说明可以按服务核对，仍需有匹配的样本才能定位到单次调用。
