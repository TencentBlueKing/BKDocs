# 使用 Go SDK 上报 Profiling 数据

下面的示例持续上报 CPU 采样。先在应用服务中确认数据可查，再按需把性能样本关联到具体的 Span。

## 准备工作

1. 在 [APM 应用中启用 Profiling](./profiling_usage.md)，获取应用 Token 和 Profiling 上报地址。
2. 通过环境提供 `TOKEN`、`SERVICE_NAME` 和 `PROFILING_ENDPOINT`。地址应为接入指引中的完整 HTTP 上报地址。若已包含 `/pyroscope`，无需重复追加。服务名与 Trace 的 `service.name` 保持一致。
3. 在 Go 模块目录安装 [Pyroscope SDK](https://pkg.go.dev/github.com/grafana/pyroscope-go)。示例使用蓝鲸接入指引中的 `AuthToken` 字段，选择仍支持该字段的 SDK 版本。

```bash
go get github.com/grafana/pyroscope-go
```

## 运行示例

将以下内容保存为 `main.go`。示例周期性执行一小段计算，便于在函数列表中查找 `main.work`。集成到实际服务时，保留启动和停止逻辑，由实际业务请求产生样本。

```go
package main

import (
    "context"
    "log"
    "os"
    "os/signal"
    "time"

    "github.com/grafana/pyroscope-go"
)

func work() uint64 {
    var result uint64
    for i := uint64(1); i <= 2_000_000; i++ {
        result += i * i
    }
    return result
}

func main() {
    service := os.Getenv("SERVICE_NAME")
    endpoint := os.Getenv("PROFILING_ENDPOINT")
    token := os.Getenv("TOKEN")
    if service == "" || endpoint == "" || token == "" {
        log.Fatal("set SERVICE_NAME, PROFILING_ENDPOINT and TOKEN")
    }
    profiler, err := pyroscope.Start(pyroscope.Config{
        ApplicationName: service,
        ServerAddress:   endpoint,
        AuthToken:       token,
        Tags:            map[string]string{"serviceName": service},
        Logger:          pyroscope.StandardLogger,
        ProfileTypes:    []pyroscope.ProfileType{pyroscope.ProfileCPU},
    })
    if err != nil {
        log.Fatal(err)
    }
    defer profiler.Stop()
    ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt)
    defer stop()
    ticker := time.NewTicker(100 * time.Millisecond)
    defer ticker.Stop()
    var total uint64
    for {
        select {
        case <-ticker.C:
            total += work()
        case <-ctx.Done():
            log.Printf("checksum: %d", total)
            return
        }
    }
}
```

```bash
go mod tidy
go run .
```

让程序运行多个上报周期，再用 Ctrl+C 退出。实际周期以 SDK 配置为准。

## 查看样本

在「数据探索 → Profiling 检索 → 应用服务」选择对应的应用和服务，时间范围覆盖程序运行时段。选择 CPU 类型，在函数列表中搜索 `work`，再查看火焰图。无结果时，检查服务名、上报地址、Token 所属应用、样本类型及时间范围。

![应用服务的内存分配对象数及趋势](../../assets/monitor-312/profileservice.png)

## 关联调用链

先按 [Go OpenTelemetry 接入指引](../integrations-traces/otel_sdk_golang.md)配置向平台导出 Span 的 TracerProvider，并确认能查到真实请求。然后安装 [otel-profiling-go](https://pkg.go.dev/github.com/grafana/otel-profiling-go)。

```bash
go get github.com/grafana/otel-profiling-go
```

在原服务中用下面的函数包装现有的 `tp`。在创建 Tracer 和注册 HTTP 中间件前调用 `registerTracing(tp)`，保留原有的上下文传播和 `tp.Shutdown`。

```go
package main

import (
    otelpyroscope "github.com/grafana/otel-profiling-go"
    "go.opentelemetry.io/otel"
    sdktrace "go.opentelemetry.io/otel/sdk/trace"
)

func registerTracing(tp *sdktrace.TracerProvider) {
    otel.SetTracerProvider(otelpyroscope.NewTracerProvider(tp))
}
```

重新启动服务并发出请求。在调用链详情中找到该请求的 Span，检查 Profile 页签是否有对应样本。前面的独立 CPU 示例没有创建 Span，仅用于验证服务上报。要关联单次调用，还需在采样期间执行被跟踪的操作，并保留匹配的 `span_id`。
