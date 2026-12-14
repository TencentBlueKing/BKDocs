# 备份 MySQL 并确认结果

## 目标

对指定 MySQL 集群做一次库表备份或全库备份，并在单据中确认备份已经完成。

## 前置条件

- 目标集群状态正常。
- 操作人具备 MySQL 备份权限。业务如果要求审批，DBA 需要能处理单据待办。

## 流程

1. 打开 [库表备份](../Feature/MySQL/Toolbox/Backup/TableBackup.md) 或 [全库备份](../Feature/MySQL/Toolbox/Backup/FullBackup.md)。
2. 选择集群和备份对象，提交单据。
3. 在 [单据](../Feature/TicketCenter/Ticket.md) 查看状态。执行细节在 [历史任务](../Feature/TicketCenter/TaskHistory.md)。
4. 单据成功后，后续回档从 [定点构造](../Feature/MySQL/Toolbox/Rollback/PointInTimeRestore.md) 或 [闪回](../Feature/MySQL/Toolbox/Rollback/Flashback.md) 选择这次备份。

库表备份只覆盖选定的库表。需要整实例恢复时使用全库备份。
