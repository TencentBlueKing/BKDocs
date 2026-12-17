# Overview

BlueKing User Management (BKUSER) keeps enterprise users, organizations, and login methods in one place, and supplies user data and authentication settings for BlueKing unified login.

- **Organization**: view organizations and users by tenant and data source. In a local data source you can maintain organizations, enter or import users, and manage account status.
- **Data Source Configuration**: maintain users locally, or sync organizations and users from an external service such as general HTTP or LDAP. The types you can use depend on the deployment.
- **Login Settings**: configure how users of a data source sign in. For a third-party login, field matching links the authenticated identity to a BlueKing user.
- **Operations History**: query change records for users, organizations, data sources, identity sources, and related objects.

## Where to start

- To maintain local users for the first time, [create a local data source](../QuickStart/AddLocalDirectory.md), then [add local users](../QuickStart/AddLocalUsers.md).
- If the enterprise already has a directory, see [Configure an LDAP Data Source](../QuickStart/AddLdapDirectory.md) or [Configure a General HTTP Data Source](../QuickStart/AddHttpDirectory.md).
- If user data is already in place, configure how those users sign in in [Login Settings](../Feature/LoginSettings.md).
