# Product Architecture

![BlueKing IAM 4.0 product function map. The system permission model supports permission requests and approval. A management space grants permissions through user groups inside its scope, and users review the result in My Permissions.](assert/product-function-map.png)

- **System permission model.** A connected system defines actions and resource types. Roles group those actions. When role permissions are assigned, the resource scope follows the role configuration. Policy permissions limit the resources they cover with attribute conditions.
- **Permission requests and approval.** Users can apply for role permissions, join a user group, or apply for policy permissions, and they follow progress in **My Applications**. Approvers handle the tasks assigned to them from **My To-Dos**.
- **Management spaces and user groups.** A space administrator manages user groups inside the user scope and permission scope, including members and group permissions. The roles, user groups, and policy permissions a user receives are listed in **My Permissions**.
