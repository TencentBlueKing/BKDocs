# 段日志采集

## 一、段日志场景说明

在日常业务排障中，很多日志并非单行输出，而是**由连续多行共同构成一条完整日志记录**，典型场景包括：

**场景 1：多行格式化 JSON 日志**

```json
{
  "timestamp": "2026-12-14T10:12:03Z",
  "level": "ERROR",
  "service": "order-api",
  "trace_id": "4bf92f3577b34da6a3ce929d0e0e4736",
  "message": "failed to commit transaction"
}
```

**场景 2：Java / Python 异常堆栈日志**

```text
2026-12-14 10:15:22.104 ERROR [http-nio-8080-exec-12] c.e.order.OrderService - Create order failed
java.lang.NullPointerException: Cannot invoke "User.getId()" because "user" is null
    at com.example.order.OrderService.createOrder(OrderService.java:84)
    at com.example.order.OrderController.submit(OrderController.java:42)
    at java.base/jdk.internal.reflect.NativeMethodAccessorImpl.invoke0(Native Method)
```

如果按默认「行日志」采集，上述堆栈会被拆成多条零散日志，检索异常关键词时无法看到完整堆栈上下文。使用 **段日志采集** 即可通过 **行首正则** 自动将多行合并为一条完整日志入库。

## 二、段日志采集配置

1. 进入顶部导航 **管理 → 接入 → 日志采集**，点击 **+ 采集项**，在第 1 步选择 **主机日志**（或容器采集）并点击 **下一步**。
2. 在第 2 步 **采集配置 → 源日志信息** 中，将 **日志类型** 切换为 **段日志**。
3. 配置以下段日志核心参数：

    - **行首正则**：用于标识「一条新日志的起始行」。采集端匹配到该正则时开启新段落，后续不匹配行首正则的连续行都会归并到当前日志中。
    
        - 时间戳开头（如 `2026-12-14 10:15:22 ...`）：`^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}`
        - 方括号时间开头（如 `[2026-12-14 ...]`）：`^\[\d{4}-\d{2}-\d{2}`
        - 多行 JSON 起始花括号：`^\{`
        
    - **调试**：点击行首正则右侧的 **调试**，粘贴真实日志样例即可在线验证分段效果，确认合并边界准确无误。
    - **最多匹配（行）**：单条段日志允许合并的最大行数（默认 `50` 行），超出后自动截断开启下一条，避免异常超大堆栈占满内存。
    - **最大耗时（秒）**：等待下一行归并的超时时间（建议 `1s` ~ `2s`，过长会导致日志上报延迟或积压）。
    
4. 继续完成 **采集目标**、**日志路径**、**字符集** 及 **上报链路** 配置（详细说明参考 [行日志采集](simple_log_collection.md)），点击 **下一步** 下发配置。

![06_segment_config.png](media/90726204.png)

## 三、存储集群配置

完成采集下发与可选的 [字段清洗](../log-analysis/log_simple_format.md) 后，在第 4 步 **存储** 中为段日志选择目标集群：

- 体验或中小日志量场景可直接使用 **共享集群**。
- 生产核心业务或日增量较大的服务建议选择 **业务独享集群**，保障写入稳定性与独立存储配额（可在 **管理 → 集群管理** 中配置并切换业务独享集群）。

![07_storage_config.png](media/90726205.png)

## 四、检索段日志

提交完成后，在采集项列表点击 **检索** 进入 [日志检索](../data-visualization/query_log.md) 页面。多行日志已作为单条完整记录展示，配合关键词高亮、换行展示及上下文查看，可快速定位完整异常堆栈。

![01-retrieve-overview.png](media/90723112.png)
