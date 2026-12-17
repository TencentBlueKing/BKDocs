# Product Architecture

![BlueKing User Management 3.1 product function map. Inside a tenant, data sources maintain users and organizations, login is configured by data source, and operations history can be queried.](assert/product-function-map.png)

- **Data sources and organization.** A local data source can maintain users and organizations directly. General HTTP and LDAP data sources can sync organizations and people from outside. Administrators can configure user fields and see where people belong in **Organization**.
- **Login and accounts.** Administrators set login methods and the data sources they apply to. **Account Settings** and the personal center maintain tenant account settings and personal settings separately.
- **Tenants and operations history.** A tenant is the management boundary for users, organizations, and settings. Administrators can query change records by operator, object, operation type, or time. Entries for creating a tenant, cross-tenant collaboration, and virtual accounts depend on the deployment and the current permissions.
