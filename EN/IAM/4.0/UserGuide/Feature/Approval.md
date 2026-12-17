# Configure Approval Processes

BlueKing IAM attaches an approval process to each business scenario. A system administrator can set the system default and the process for a single role. A space administrator can choose the process for a user group inside the spaces they manage.

| Scope | Where to set it | What it does |
| --- | --- | --- |
| System default | System Management → System Information → Default Workflow | The process preselected when a role is created |
| Role application | System Management → Role Management → role details → Approval Process Configuration | Handles applications for that role |
| User group application | Management Space → User Group Management → Group Details → Approval Process | Handles applications to join that user group |

## Attach a process

1. Open the page you need to configure and edit the approval process.
2. Choose the process for that scenario from the list. If the process has a link, open the process service to see its nodes and handlers.
3. Confirm, then check the process shown on the page. When you change the system default, also check whether existing roles should be updated.

![Approval process configuration on the role details page](../assets/iam-role-approval.png)

The approvers come from the process you attach. For example, if approval follows the resource instance, the connected system must provide the instance approver, and the process must use that approver. People who have permission in the process service publish the process and maintain its nodes.
