---
docid: 4015730263
title: Redis错误返回
synced_at: 2026-05-09 11:20:00
---

# Redis错误返回


---

## 📌 后端节点异常时各代理与存储组合的错误信息对比表

redis6默认（安装完仅做了必要的集群设置，而没有设置其他）不会进行故障转移，kill掉一个主节点后集群就down了（所以在redis6处会有`CLUSTERDOWN The cluster is down`的信息）

### 一、后端节点失联时（以 set 命令为例）

| 代理 + 存储后端 | 错误信息 | 说明 |
| - | - | - |
| Twemproxy + Redis4      | &#96;ERR Connection refused&#96;      | 直接报连接拒绝            |
| Twemproxy + TendisSSD   | &#96;ERR Connection refused&#96;      | 直接报连接拒绝            |
| Twemproxy + TendisPlus  | &#96;ERR Connection refused&#96;      | 直接报连接拒绝            |
| Predixy + Redis6        | &#96;ERR server connection close&#96;（刚 kill）<br/><br/>&#96;ERR no server connection available&#96;（一段时间后）<br/><br/>其他节点：&#96;CLUSTERDOWN The cluster is down&#96;  | 刚 kill 时连接关闭，稍后无可用连接，其他节点因集群问题报错  |
| Predixy + TendisPlus    | &#96;ERR server connection close&#96;（刚 kill）<br/><br/>&#96;ERR no server connection available&#96;（一段时间后）  | 连接刚断开时报关闭，随后无可用连接  |

---

### 二、部分后端节点失联时（以 mset 命令为例）

> 注：对于存活节点可正常执行，但 mset **不保证原子性**

| 代理 + 存储后端 | 错误信息 | 说明 |
| - | - | - |
| Twemproxy + Redis4      | &#96;ERR Connection refused&#96;      | 失联节点报连接拒绝        |
| Twemproxy + TendisSSD   | &#96;ERR Connection refused&#96;      | 失联节点报连接拒绝        |
| Twemproxy + TendisPlus  | &#96;ERR Connection refused&#96;      | 失联节点报连接拒绝        |
| Predixy + Redis6        | &#96;ERR server connection close&#96;（刚 kill）<br/><br/>&#96;ERR no server connection available&#96;（一段时间后）<br/><br/>其他节点：&#96;CLUSTERDOWN The cluster is down&#96;  | 刚 kill 报连接关闭，随后无连接，其他节点集群报错  |
| Predixy + TendisPlus    | &#96;ERR no server connection available&#96;（未捕捉到 connection close）  | 失联节点报无可用连接      |

---

### 三、后端节点失联时（以 eval 命令为例）

> 注：eval 以第一个 key 所在节点为主，若该节点失联，则该 key 对应操作失败；若该节点存活，则执行成功（但注意跨 slot 限制）

| 代理 + 存储后端 | 错误信息 | 说明 |
| - | - | - |
| Twemproxy + Redis4      | &#96;ERR Connection refused&#96;                                       | 失联节点连接拒绝                                                      |
| Twemproxy + TendisSSD   | &#96;ERR Connection refused&#96;                                       | 失联节点连接拒绝                                                      |
| Twemproxy + TendisPlus  | &#96;ERR Connection refused&#96;                                       | 失联节点连接拒绝                                                      |
| Predixy + Redis6        | 若第一个 key 节点失联：<br/><br/>&#96;ERR server connection close&#96;（刚 kill）<br/><br/>&#96;ERR no server connection available&#96;（一段时间后）<br/><br/>若第一个 key 节点存活但key跨 slot：<br/><br/>&#96;CROSSSLOT Keys in request don't hash to the same slot&#96;  | 第一个 key 所在节点失联则连接报错；若 key 不在同一 slot 则报跨 slot 错误  |
| Predixy + TendisPlus    | 若第一个 key 节点失联：<br/><br/>&#96;ERR no server connection available&#96;<br/><br/>若第一个 key 节点存活但key跨 slot：<br/><br/>&#96;CROSSSLOT Keys in request don't hash to the same slot&#96; | 失联节点报无可用连接                                                  |

---

### 四、后端节点在命令执行时故障（以 set 为例，gdb 调试，proxy 已发送命令后 kill 节点）

“或”的左：在收到命令后准备执行的时候被打断点  
“或”的右：在收到命令前被打断点

| 代理 + 存储后端 | 错误信息 | 说明 |
| - | - | - |
| Twemproxy + Redis4      | &#96;ERR unknown&#96; 或 &#96;ERR Connection reset by peer&#96;  | 执行阶段被中断或连接重置  |
| Twemproxy + TendisSSD   | &#96;ERR unknown&#96; 或 &#96;ERR Connection reset by peer&#96;  | 执行阶段被中断或连接重置  |
| Twemproxy + TendisPlus  | &#96;ERR unknown&#96; 或 &#96;ERR Connection reset by peer&#96;  | 执行阶段被中断或连接重置  |
| Predixy + Redis6        | &#96;ERR server connection close&#96;  | 连接被关闭                |
| Predixy + TendisPlus    | &#96;ERR server connection close&#96;  | 连接被关闭                |

---

### 五、部分后端节点在命令执行时故障（以 mset 为例，gdb 调试，proxy 发送后 kill 节点）

“或”的左：在收到命令后准备执行的时候被打断点  
“或”的右：在收到命令前被打断点

| 代理 + 存储后端 | 错误信息 | 说明 |
| - | - | - |
| Twemproxy + Redis4      | &#96;ERR unknown&#96; 或 &#96;ERR Connection reset by peer&#96;  | 执行阶段异常              |
| Twemproxy + TendisSSD   | &#96;ERR unknown&#96; 或 &#96;ERR Connection reset by peer&#96;  | 执行阶段异常              |
| Twemproxy + TendisPlus  | &#96;ERR unknown&#96; 或 &#96;ERR Connection reset by peer&#96;  | 执行阶段异常              |
| Predixy + Redis6        | &#96;ERR server connection close&#96;  | 连接被关闭                |
| Predixy + TendisPlus    | &#96;ERR server connection close&#96;  | 连接被关闭                |

---

### 六、后端节点在命令执行时故障（以 eval 为例，两个不同节点的 key，gdb 调试后 kill）

> 注：该命令因涉及多个节点，且 key 不在同一 slot，通常会被限制
>
> “或”的左：在收到命令后准备执行的时候被打断点  
> “或”的右：在收到命令前被打断点

| 代理 + 存储后端 | 错误信息 | 说明 |
| - | - | - |
| Twemproxy + Redis4      | &#96;ERR unknown&#96; 或 &#96;ERR Connection reset by peer&#96;                | 执行阶段异常或连接中断                                                |
| Twemproxy + TendisSSD   | &#96;ERR unknown&#96; 或 &#96;ERR Connection reset by peer&#96;                | 执行阶段异常或连接中断                                                |
| Twemproxy + TendisPlus  | &#96;ERR unknown&#96; 或 &#96;ERR Connection reset by peer&#96;                | 执行阶段异常或连接中断                                                |
| Predixy + Redis6        | &#96;CROSSSLOT Keys in request don't hash to the same slot&#96;        | 未进入调试，直接因跨 slot 报错                                        |
| Predixy + TendisPlus    | &#96;CROSSSLOT Keys in request don't hash to the same slot&#96;        | 未进入调试，直接因跨 slot 报错                                        |

---

### 七、多 key 命令场景（以 sdiff 为例，两个 key 分别落在不同节点上）

> 注：sdiff 涉及多个 key，且不在同一节点/slot 上，行为因代理而异

| 代理 + 存储后端 | 错误信息 / 返回结果 | 说明 |
| - | - | - |
| Twemproxy + Redis4      | 返回第一个 set 的集合（看不到另一个节点上的 key）             | 仅返回第一个节点的数据                                                |
| Twemproxy + TendisSSD   | &#96;(empty array)&#96;                                               | 返回空数组                                                            |
| Twemproxy + TendisPlus  | 返回第一个 set 的集合（看不到另一个节点上的 key）             | 仅返回第一个节点的数据                                                |
| Predixy + Redis6        | &#96;CROSSSLOT Keys in request don't hash to the same slot&#96;       | 因跨 slot 直接报错                                                    |
| Predixy + TendisPlus    | &#96;CROSSSLOT Keys in request don't hash to the same slot&#96;       | 因跨 slot 直接报错                                                    |

---
