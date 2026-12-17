# Manage User Groups

A user group grants the same permissions to a set of users or organizations. One group can include role permissions from more than one system. A space administrator maintains groups inside the user scope and permission scope of the [management space](GradingManager.md).

## View user groups

Open **Management Space**, select the target space, and click **User Group Management**. Search by group name or description. Click a group name to open **Group Details** or **Group Permissions**.

![User group list](../assets/iam-group-list.png)

To create a group, see [Create a User Group](../QuickStart/CreateGroups.md).

## Add and remove members

1. Open **Group Details** for the group and click **Add Members** under **User Group Members**.
2. Select users or organizations in the selector, check the selection, and confirm.
3. Switch the member table between **User** and **Organization**, and check the name, organization, how they joined, and when they joined.

![Choosing users or organizations while adding group members](../assets/iam-group-members.png)

Use **Remove** on a member row, or select several rows and click **Batch Remove**. After you confirm, those members lose the group permissions they inherited from this membership.

## Configure group permissions

1. Open **Group Permissions** and check the bound roles and resources. You can filter by system.
2. Click **Edit Permissions** to add a role or change the resource instances of a role that is already there. The permission scope of the space decides which roles and resources you can choose. To cover a wider range, request a scope change from **Space Information** first.
3. Check the role and each resource row, then click **Save**. Return to **Group Permissions** and confirm the change.

![Roles and resource permissions of a user group](../assets/iam-group-permissions.png)

![Editing the roles and resource scope of a user group](../assets/iam-group-permission-edit.png)

## Change basic information and the approval process

On **Group Details** you can change the group name, description, and whether users can apply. Under **Approval Process**, select the process used when someone applies to join this group. After you select **Applications Disabled**, an administrator has to add users to the group. See [Configure Approval Processes](Approval.md) for how processes are attached.

## Delete a user group

Find the group in **User Group Management** and choose **Delete** from its action menu. Before you delete it, confirm which members and permissions are affected. After deletion, members lose the permissions they received through this group.
