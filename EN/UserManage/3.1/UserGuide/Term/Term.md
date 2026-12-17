# Terms

| Term | Description |
| --- | --- |
| Tenant | The boundary for users, organizations, and related settings. When the deployment runs in multi-tenant mode, data and settings inside a tenant are managed with that tenant. |
| Data source | Where user and organization data comes from. An administrator can maintain a local data source, or sync external data through a general HTTP or LDAP data source. |
| Organization | A hierarchical node that groups users. The organization tree is shown by data source. |
| Username | The identifier of a user account. If the data source has a username generation rule, sign-in uses the generated username. |
| User display name | The name shown for a user in the product. It can combine fields such as username and full name. |
| Identity source | One login method, including whether it is enabled and which data sources it covers. A third-party identity source can also set login authentication matching. |
| Effective scope | The set of data sources that an identity source applies to. |
| Login authentication matching | Finds the BlueKing user from a field in the third-party identity. For example, match the third-party email field to the email field in User Management. |
| Sync | Updates users, organizations, and related data in User Management from an external data source. Administrators can review the sync result. |
| Virtual account | An account used by an application or a similar scenario. It can record the owning application and the account owner. The entry is shown when the deployment enables it. |
