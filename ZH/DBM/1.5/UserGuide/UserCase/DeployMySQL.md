# 部署一套 MySQL 主从集群

## 目标

部署一套带 Proxy 的 MySQL 主从集群，并确认应用可以连上域名。

## 前置条件

- 业务下已有 MySQL 模块和可用版本。
- 操作人具备 MySQL 部署权限。需要审批时，业务 DBA 可以处理单据待办。

## 流程

1. 按 [MySQL 高可用部署](../Feature/MySQL/HADeploy.md) 提交部署申请，选择主从形态和模块。
2. 在 [单据](../Feature/TicketCenter/Ticket.md) 中跟踪审批和执行。审批人从 [单据待办](../Feature/Workbench/TicketTodo.md) 进入。
3. 单据成功后，用交付结果中的域名连接。再到 [集群视图](../Feature/MySQL/Cluster/ClusterView.md) 确认集群状态。

页面没有可用资源时，由资源管理员补充资源池。不要在部署页填写资源池以外的 IP。
