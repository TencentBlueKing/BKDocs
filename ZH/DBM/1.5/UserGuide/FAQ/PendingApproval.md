# 单据为什么一直待审批

单据提交后，如果该单据类型配置了审批，状态会停在待审批。当前处理人是该业务、该数据库的主 DBA。

处理方式：

1. 审批人打开 [单据待办](../Feature/Workbench/TicketTodo.md)，在「待我处理」中审批。
2. 提单人在 [单据](../Feature/TicketCenter/Ticket.md) 中查看当前处理人，确认单据没有提交到别的业务。
3. 如果这类单据不需要审批，由业务 DBA 在 [单据免审批](../Feature/BusinessConfig/TicketAutoApproval.md) 中调整。已经提交的单据仍按提交时的流程走完。

待审批和待执行不是同一状态。审批通过后，还可能需要提单人确认执行。
