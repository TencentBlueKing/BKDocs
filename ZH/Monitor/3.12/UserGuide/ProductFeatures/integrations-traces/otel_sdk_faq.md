# 接入 OpenTelemetry 后查不到调用链怎么办？

先记录业务、应用、服务名、请求时间和时区。有 Trace ID 时，用它核对同一次请求。请保留应用上报令牌的私密性，排障时无需把令牌发给他人。

## 先确认请求是否产生了 Span

确认目标代码实际执行、Span 已结束且 SDK 已初始化。若示例使用 `stdout`，终端打印出 Span 只能说明本地生成了数据。要在平台检索，需切换到 OTLP 导出器，配置目标地址和应用令牌，再发起一次请求。可参考 [Go 示例](./otel_sdk_golang.md)中的两次运行。

## 用应用接入样例验证上报

在[目标 APM 应用](../scene-apm/apm_monitor_overview.md)中确认已开启调用链上报。打开「接入服务 → Quick Start」，填写服务名，选择 Python 和服务所在环境可访问的上报地址。

如果希望用 Trace ID 逐条核对，可运行 [Python 单次请求示例](./otel_sdk_python.md)，它会打印本次请求的 ID。如果需要持续产生测试请求，可使用接入指引提供的容器样例。

1. 按「Quick Start」提供的地址获取 `bkmonitor-ecosystem` 仓库，进入仓库根目录。下列命令需要 Docker。
2. 在本地受控环境中注入 `TOKEN`、`SERVICE_NAME` 和 `OTLP_ENDPOINT`，分别使用当前应用的上报令牌、填写的服务名和指引提供的 OTLP **HTTP** 地址。请勿将带令牌的命令粘贴到共享终端或工单。
3. 运行下列命令，仅开启调用链上报。容器会定时产生请求，完成验证后按 Ctrl+C 停止。

```bash
cd examples/python-examples/helloworld
docker build -t helloworld-python:local .
docker run --rm -e TOKEN -e SERVICE_NAME -e OTLP_ENDPOINT \
  -e ENABLE_TRACES=true -e ENABLE_METRICS=false \
  -e ENABLE_LOGS=false -e ENABLE_PROFILING=false \
  helloworld-python:local
```

## 按上报过程定位问题

| 检查点 | 如何判断 | 下一步 |
| --- | --- | --- |
| SDK 导出 | 检查导出超时、鉴权错误或协议错误。 | 核对 `service.name`、`bk.data.token`、HTTP 或 gRPC 地址和端口。短时进程退出前应完成导出。 |
| Collector 接收 | 用请求时间、服务名和可用的 Trace ID 核对接收记录。没有查看权限时，请管理员协助。 | 若未确认接收，先检查网络连通性、上报地址和令牌配置。若已接收但仍查不到，继续核对采样和存储。 |
| 目标应用检索 | 在[数据探索 → Tracing 检索](../data-visualization/explore_traces.md)中选定业务、应用和请求时段，按 Trace ID 查询。 | 没有 ID 时，先在 Span 视角按服务名和时间定位请求。打开一条记录，检查操作名和父子关系。 |

**如果只缺少部分 Span**，检查上下游是否传递了相同的 Trace 上下文，逐个服务核对 SDK 采样与实际导出情况。再进入「应用配置 → 基础配置 → 采样配置」核对随机采样比例或尾部采样的必采规则。「不采样」表示平台在该环节全量保留。只有已接入计算平台并配置了尾部采样项目的环境，才可能显示尾部采样选项。详见 [APM 采样说明](../scene-apm/apm_monitor_overview.md)。

## 如何核对检索结果

下图展示了一次请求的瀑布列表。展开根 Span，核实预期操作是否位于同一条链路中。不同示例的服务名、调用层级和 Span 数量会有所不同。

![展开根 Span 核对上下游操作和时间关系](../../assets/monitor-312/waterfall.png)

再切换到 Span 视角核对操作列表。实际排查时，请按自己的 Trace ID 和请求时间核对结果。

![Span 视角的筛选条件与操作列表](../../assets/monitor-312/span.png)
