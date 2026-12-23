# APM 指标说明

## Apdex

Apdex（Application Performance Index）将应用响应时间转换为 0 至 1 之间的满意度分数。先根据预期响应时间设置阈值 T，再按单次请求的响应耗时分类。

| 分类 | 响应耗时 | 阈值 T 为 1 秒时 |
| --- | --- | --- |
| 满意（Satisfied） | 小于或等于 T | 1 秒以内，含 1 秒 |
| 可容忍（Tolerating） | 大于 T 且小于或等于 4T | 超过 1 秒且不超过 4 秒 |
| 烦躁（Frustrated） | 超过 4T | 超过 4 秒 |

![](media/16618536365287.jpg)

## 请求、错误与耗时

- **调用次数**统计所选时段内的调用。主调从发起调用的一方观察，被调从接收请求的一方观察。比较不同服务时，请先核对调用方向。
- **错误数**统计所选业务范围和时段内的错误。错误可能来自服务、主机、HTTP 请求或网络。EPM 表示每分钟错误数。
- **错误率**为同一统计范围内的错误请求数除以总请求数。分子和分母应使用相同的时间范围和筛选条件。
- **响应耗时**指请求发出到收到响应经过的时间。排查单次操作时，查看对应 Span 的起止时间。

## 从 Trace 派生的服务指标

选择应用和服务后，先确定要查看每分钟的变化还是累计值。下表中的耗时单位为纳秒（ns）。图表可能换算显示单位，请先核对纵轴。

| 指标 | 类型或统计周期 | 统计内容 |
| --- | --- | --- |
| `bk_apm_count` | Gauge，每分钟 | 该分钟内的请求数。 |
| `bk_apm_total` | Counter，累计 | 接收端累计收到的请求数。接收端重启后清零。 |
| `bk_apm_duration_max` | 每分钟 | 该分钟内单个 Span 耗时的最大值。 |
| `bk_apm_duration_min` | 每分钟 | 该分钟内单个 Span 耗时的最小值。 |
| `bk_apm_duration_sum` | Counter，累计 | 请求耗时的累计总和。接收端重启后清零。 |
| `bk_apm_duration_delta` | 每分钟 | 该分钟内累计请求耗时的增量。 |
| `bk_apm_duration_bucket` | Histogram | 按耗时区间统计请求分布。请先在指标选择器中确认当前应用是否提供分桶数据。 |
| `bk_apm_duration` | 已废弃 | 原始单个 Span 的耗时。需要查看具体一次操作时，使用[调用链检索](../data-visualization/explore_traces.md)。 |

例如，要判断请求数增加是否伴随更多耗时，可在相同筛选条件下对照 `bk_apm_count` 与 `bk_apm_duration_delta`。要查找这一分钟内最慢的操作，可先查看 `bk_apm_duration_max`，再按同一时段检索 Span。父子 Span 的时间可能重叠，累计耗时不能直接用作单条调用链的端到端耗时。

### 常用维度

| 要区分的对象 | 维度 |
| --- | --- |
| 服务实例、服务名称和版本 | `resource.bk.instance.id`、`resource.service.name`、`resource.service.version` |
| 操作、调用类型和状态 | `span_name`、`kind`、`status.code` |
| SDK 名称、版本和语言 | `resource.telemetry.sdk.name`、`resource.telemetry.sdk.version`、`resource.telemetry.sdk.language` |
| 对端服务和 Apdex 分类 | `attributes.peer.service`、`attributes.apdex_type` |

分组前，请确认目标服务上报了所需字段，并检查指标选择器中可用的维度。

## 核对已有黄金指标查询

已有仪表盘或策略中可能还使用以下指标。调整查询前，请先核对当前应用的指标名、维度和统计方法。名称相似的指标可能采用不同的统计周期或累计方式。

| 原查询中的指标 | 统计方式或条件 |
| --- | --- |
| `bk_apm_max_duration`、`bk_apm_sum_duration` | 分别计算耗时最大值和总和。 |
| `bk_apm_error_count` | 对满足 `kind == 2` 且 `status.code == 2` 的记录计数。 |
| `bk_apm_satisfied_count`、`bk_apm_tolerating_count`、`bk_apm_frustrated_count` | 分别对 `apdex_type` 为 `satisfied`、`tolerating`、`frustrated` 的记录计数。 |
| `bk_apm_call_count` | 被调次数，统计 `kind` 为 2 或 4 的记录。 |
| `bk_apm_request_count` | 主调次数，统计 `kind` 为 3 或 5 的记录。 |

原查询还可能按 `span_name`、`service_name`、`kind`、`resource.bk.instance.id`、`attributes.peer.service`、`bk_app_name`、`bk_biz_id` 等维度筛选。修改前逐项确认字段，避免改变查询范围。
