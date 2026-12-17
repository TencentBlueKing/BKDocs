# Permission Application

On **Personal Workbench → Permission Application**, choose how you want to apply.

| Application | When to use it |
| --- | --- |
| [Apply for Role Permissions](../QuickStart/ApplyToRole.md) | You need a set of actions defined by a connected system, and you will choose the resource scope for those actions. |
| [Apply to Join a User Group](../QuickStart/ApplyToGroups.md) | The team already has a user group whose roles, policies, and resource scope match what you need. |
| [Apply for Policy Permissions](#apply-for-policy-permissions) | The scope should follow resource attributes, for example viewing only hosts at a given service level. |

![Role, user group, and policy entries on Permission Application](../assets/iam-apply-entry.png)

## Apply for Role Permissions

After you select a system and a role, **Permissions** shows what the role contains and where you choose resources. The connected system decides the available resource types, topology, and role configuration. Some actions have no related resource. Some roles can be configured for more than one resource type.

Select the instances you need. When the page offers **Unlimited**, that choice lets the role cover every instance of the resource type. Use it only when the business requires it. When you add several rows for the same resource type in one system, you can use **Copy**, **Paste**, or **Apply Current Value to All** on the resource cell, and check each row.

If a connected system sends you here because you lack permission, BlueKing IAM recommends roles from the action and resource passed in. Check the recommended role and the resources already filled in, then complete the application. If the recommendation does not cover what you need, select a role yourself.

## Apply to Join a User Group

Search by management space and user-group keyword, or filter by included system, role, or resource. After you check the group permissions, select the group, enter the recipients and reason, and submit. See [Apply to Join a User Group](../QuickStart/ApplyToGroups.md).

## Apply for Policy Permissions

1. Choose **Apply for Policy Permissions**. Under **Select Policy**, choose a system that supports policy permissions. You can narrow the list by resource type.

   ![System and resource type filters for a policy permission request](../assets/iam-apply-policy.png)

2. Expand the policy conditions and check the resource type, actions, and attribute conditions. If the policy has parameters, fill in the values for this request.
3. If none of the listed policies fit, click **Create Custom**. Choose the system, resource type, and actions, then set the attribute conditions. Every condition must match. A custom policy is used only for this application.
4. Select the policy and fill in **Permission Holder**, **Application Duration**, and **Application Reason**. Check the attribute conditions, then submit.

After you submit, follow progress in [My Applications](MyApply.md). After approval, review the permission in [My Permissions](MyPermissions.md).
