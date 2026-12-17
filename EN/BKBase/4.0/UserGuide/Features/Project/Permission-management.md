## Permission Management

**Permission Management** organizes project access by role. Each role has members and operation permissions, and each grant has an object scope. Operation permissions determine what members can do. Object scope determines which resources they can act on.

In the top navigation bar, select **Project**, then select **Permission Management** in the sidebar.

### Explore roles

![Roles and member management](../media/Project-permission-01-role-overview.png)

Search roles by name or description and filter by all or built-in roles. Select a role to see its description and counts of members and operation permissions.

| Built-in role | Responsibilities |
| --- | --- |
| Data administrator | Manage project data settings and tasks |
| Data cleaning operator | Manage project cleaning tasks |
| Data observer | View project data settings and tasks |
| Data developer | Process project data |
| Dashboard observer | View project dashboards |
| Data analyst | Query and analyze project data |
| Function administrator | Manage project custom functions (UDFs) |
| Function developer | Design and develop project custom functions (UDFs) |
| Resource administrator | Manage project storage and compute resources |

Assign the role closest to the member's responsibilities. The **Project administrators** and **Project observers** fields in **Project Details** grant their corresponding roles when saved. Manage other roles and object scopes here.

For built-in roles, **Delete**, **+ Operation Permission**, and **Remove** are disabled because the platform maintains the permission templates. Change a member's role or narrow their object scope to adjust access.

### Manage role members

| Column | Description |
| --- | --- |
| Member | Person assigned to the role |
| Department | Organizational department |
| Objects | Number of objects the member can act on in this role. Select it to view details. |
| Status | Active, frozen, or another grant status |
| Actions | Renew, transfer, and other member controls |

**Member Management** separates **Individual Members** and **Organizational Units**. If organizational units are disabled, grant access to individuals.

### Add members and set an expiration date

Select **+ Member** to open the two-step wizard.

![User selection and grant expiration](../media/Project-permission-05-add-member-step1.png)

In **Select Users**:

1. Expand the organization tree or search by user or organization name.
2. Select users and check their names and organizations in **Results Preview**.
3. Set the grant duration.

Choose a duration (30 days, 90 days, six months, one year, or a custom number of days) or select a specific expiration date. The form shows the resulting expiration. Match the duration to the work, especially for temporary collaboration, incidents, or reviews.

### Configure object scope

Select **Next** to open **Configure Object Scope**.

![Object scope configuration](../media/Project-permission-06-add-member-step2.png)

The form groups the role's actions by object type. Data administrators can have permissions for resources, custom functions, cleaning tasks, connections, loading tasks, computation tasks, data sources, and datasets.

- **Unrestricted** covers all objects of that type, including objects created during the grant.
- Use the picker to grant access only to selected objects, such as for individual assignments or external collaboration.
- **Set All to Unrestricted** applies to multiple types at once. Use it only for genuine project-wide administration.

Create permissions do not require selecting existing objects. Specify a scope for viewing, editing, running, starting or stopping, and deleting existing objects.

Before submitting, verify the role, duration, unrestricted settings, high-impact actions, and the match between selected objects and the member's responsibilities.

### View operation permissions

Open **Operation Permissions** to search actions by name and view permission labels and identifiers.

![Operation permissions by object type](../media/Project-permission-02-operation-top.png)

![Operation permissions for data and tasks](../media/Project-permission-03-operation-bottom.png)

![Additional operation permissions](../media/Project-permission-04-operation-data.png)

The following table lists 28 example permissions for a data administrator. See the role page for the current full set.

| Object type | Operation permission | Permission ID |
| --- | --- | --- |
| Resource | View resource | `view_resource` |
| Custom function | Use UDF | `use_udf` |
| Custom function | View UDF | `view_udf` |
| Custom function | Edit UDF | `edit_udf` |
| Custom function | Delete UDF | `delete_udf` |
| Cleaning task | View cleaning task | `view_cleaning_task` |
| Cleaning task | Run cleaning task | `launch_cleaning_task` |
| Cleaning task | Edit cleaning task | `edit_cleaning_task` |
| Cleaning task | Delete cleaning task | `delete_cleaning_task` |
| Data connection | View connection | `view_connect_item` |
| Data connection | Edit connection | `edit_connect_item` |
| Data connection | Delete connection | `delete_connect_item` |
| Loading task | View loading task | `view_loading_task` |
| Loading task | Run loading task | `launch_loading_task` |
| Loading task | Edit loading task | `edit_loading_task` |
| Loading task | Delete loading task | `delete_loading_task` |
| Computation task | View computation task | `view_flow` |
| Computation task | Run computation task | `launch_flow` |
| Computation task | Edit computation task | `edit_flow` |
| Computation task | Delete computation task | `delete_flow` |
| Data source | View data source | `view_datasource` |
| Data source | Edit data source | `edit_datasource` |
| Data source | Delete data source | `delete_datasource` |
| Data source | Enable or disable data source | `launch_datasource` |
| Dataset | View dataset | `view_dataset` |
| Dataset | Edit dataset | `edit_dataset` |
| Dataset | Delete dataset | `delete_dataset` |
| Dataset | Query dataset | `query_dataset` |

Use identifiers for troubleshooting, integrations, or communicating with administrators. Effective access depends on the role and scope. Other built-in roles have their own combinations.

### View a member's object scope

Select the **Objects** count to see the objects covered by each permission in the member's role.

![Member object scope](../media/Project-permission-10-operation-object.png)

Check whether scopes differ across actions for the same object type, whether edit, run, enable or disable, and delete are narrower than view, how the platform interprets `--`, empty, or unrestricted settings, and whether access is still needed when responsibilities change.

### Renew a grant

Select **Renew** on the member's row.

![Member access renewal](../media/Project-permission-07-renew.png)

Extend by 30 days, 90 days, six months, one year, or a custom duration, or set an expiration date. Recheck responsibilities and scope before renewing.

### Transfer access

Select **Transfer** and choose the recipient.

![Transfer a member's permissions](../media/Project-permission-08-transfer.png)

Verify identity, responsibilities, duration, and scope. Coordinate handover with the project administrators. After submitting, review both accounts for duplicate or missing access.

### Freeze or remove a member

The **More** menu offers **Freeze** and **Remove**, depending on the role, membership, and platform policy.

![Freeze and Remove actions](../media/Project-permission-09-member-more.png)

- **Freeze** suspends access through this role. Follow the confirmation details for recovery and impact.
- **Remove** revokes the member's grant for this role and can affect their object scope.

Before removing anyone, check their responsibilities for sources, cleaning and loading, Dataflow, UDFs, resources, and queries. Transfer access first if needed. For temporary restrictions, consider freezing access or shortening its validity.

### Permission guidelines

- Assign roles by responsibilities.
- Specify objects wherever possible and limit unrestricted grants.
- Grant viewing, editing, and high-impact actions separately.
- Set expiration dates for temporary access and review renewals.
- Transfer responsibilities before freezing or removing access when people change roles or leave.
- Review member status, role counts, object scopes, and high-impact permissions regularly.
