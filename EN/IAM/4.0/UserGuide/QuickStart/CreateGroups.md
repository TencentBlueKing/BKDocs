# Create a User Group

A space administrator can create a user group and assign one set of role permissions to users or organizations that share the same responsibility. This example creates a group for the operations team of **Sample Business**.

## Before you start

- You can manage the target space. Its permission scope includes the operations role for Sample Business and the related resources.
- You know which users or organizations should join, the validity period, and whether the group should accept applications.

## Steps

1. Select the management space in the top bar, switch to the target space, open **User Group Management**, and click **Create New**.
2. Under **Basics**, enter the **User Group Name** and description. To stop users from applying, select **Disable applications (only administrators can grant access to this group)**. The group list then shows **Applications Disabled**.
3. Under **Roles**, click **Add Roles**, choose the business operations role, and then select the resource instances under **Sample Business**. **Add Policy** adds a policy permission to the same group.
4. Under **Members**, click **Add** and add at least one user or organization. Under **Validity**, choose **End date** or **Duration**. Under **Workflow**, select the approval process.
5. Check the group, members, and resource scope, then click **Submit**. After the group is created, open it from the list and review **Group Details** and **Group Permissions**.

![Create user group form](../assets/iam-group-create.png)

To change members, permissions, or application settings later, see [Manage User Groups](../Feature/Groups.md).
