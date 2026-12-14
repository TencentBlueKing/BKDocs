# Redis 主从切换

## 目标

在计划内把 Redis 主从的主节点切换到从节点，并确认集群仍然可以访问。

## 前置条件

- 集群是 Redis 主从，主从复制正常。
- 操作人具备 Redis 运维权限。
- 已通知业务会有短暂切换。

## 流程

1. 在 [集群视图](../Feature/Redis/Cluster/ClusterView.md) 确认集群状态和访问方式。
2. 打开 [主从切换](../Feature/Redis/Toolbox/GeneralMaintenance/Switchover.md)。
3. 选择目标集群并提交单据。需要确认执行时，在单据或 [单据待办](../Feature/Workbench/TicketTodo.md) 中确认。
4. 单据成功后，再次获取访问方式，确认域名仍然可连接。
5. 如果切换由故障自动触发，到 [DBHA 切换事件](../Feature/Observability/DBHASwitchEvent.md) 核对切换记录，不要再提交一次计划内的主从切换。
