# Management Spaces

A management space delegates permission administration to a business owner. The space administrator assigns permissions to business members through user groups. What can be assigned is set by the permission scope and the user scope together.

| Scope | What it decides | Example |
| --- | --- | --- |
| Permission scope | Which system roles can be assigned, and on which resource instances | The **Business Operations** role of the configuration platform, with the resource **Sample Business** |
| User scope | Which users or organizations can receive those permissions | The operations team under **Sample Business** |
| Space administrator | Who can manage this space and its user groups | The operations owner of **Sample Business** |

## View a space

From **Personal Workbench**, open **My Management Spaces** and search by name, description, or creator. Click a space name to open **Space Information**. You can also switch to a space from **Management Space** in the top bar, then open **Space Information**.

![My Management Spaces and the apply-to-create entry](../assets/iam-space-list.png)

**Space Information** shows the space administrators, description, user scope, and permission scope. For a space created by a connected system or application, **Source** identifies who created it.

![User scope and permission scope on Space Information](../assets/iam-space-info.png)

## Change the scope

1. On **Space Information**, open **User Scope** or **Permission Scope** for editing.
2. Adjust users, organizations, or the role resource range. For example, add a business instance that the team will operate together, or narrow a previous **Unlimited** choice down to specific instances.
3. Confirm the change. When you add objects or widen the scope, submit the approval as prompted and follow it in **My Applications**. When you only narrow the scope, confirm directly if the page allows it.

![Editing the permission scope of a management space](../assets/iam-space-scope.png)

To request a new business permission range, see [Apply to Create a Management Space](UserApply.md). To assign permissions to a team already inside the scope, see [Manage User Groups](Groups.md).
