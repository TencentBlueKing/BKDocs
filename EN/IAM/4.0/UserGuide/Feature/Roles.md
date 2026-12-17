# Manage System Roles

A role is a set of actions that can be requested together. A system administrator groups actions by business responsibility and sets the deepest resource level an applicant can choose. For example, **Business Operations** can include view and edit actions for hosts. The business or host range is chosen when the role is granted.

## View roles

This flow applies to connected systems that authorize through roles. Open **System Management**, select the system, and click **Role Management**. Search by role name or description. Click a role name to see its basic information, permission configuration, and approval process.

![System role list and the enable or disable switch](../assets/iam-role-list.png)

## Create a role

1. On **Role Management**, click **Create New**. Enter the role name, role ID, and description.
2. Click **Add Permissions** and select the actions by resource type. For actions that are not tied to a resource, select them in the matching group.
3. Under **Maximum Configurable Resource Levels When Applying**, set the deepest level an applicant can specify. That level can include more than one resource type. The choices come from the resource relationships registered by the connected system. You can also choose which of those levels is **Shown by Default**.
4. Click **Preview Application** and check the resource types, resource selection, and permission content that an applicant will see.
5. Confirm the approval process for the role, then click **Submit**.

![Create role form](../assets/iam-role-create.png)

![Adding actions by resource type while creating a role](../assets/iam-role-permission.png)

## Check the permission configuration and disable a role

On the role detail page, **Permission Configuration** shows the actions and resource levels. To change the approval process, see [Configure Approval Processes](Approval.md).

To stop new applications for a role, use **Enable/Disable** on **Role Management** and confirm. After the role is disabled, users cannot apply for permissions through it. Grants that already exist keep their original scope and validity period.
