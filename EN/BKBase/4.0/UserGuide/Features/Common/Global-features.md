## Global Features

The project selector is in the upper-left corner, global search is in the top navigation bar, and language settings, release notes, and account information are in the upper-right corner. These controls are available across projects.

### Project selector

Select the current project's avatar or name in the upper-left corner to open the project selector. View the projects you can access and search by project name or ID.

![Project selector](../media/Global-07-project-selector.png)

At the bottom of the selector, choose **`New Project`** or **`Project Management`**.

#### Create a project

Select **`New Project`** to open the creation form on the project management page.

![New project form](../media/Global-08-new-project.png)

| Setting | Required | Description |
| --- | --- | --- |
| Project ID | Yes | Unique project identifier. Start with a letter or an underscore, and use only letters, digits, and underscores. |
| Project name | Yes | Display name, up to 50 characters |
| Project description | No | Purpose, business scope, or intended users, up to 100 characters |
| Project administrators | Yes | Members responsible for maintaining the project. Saving grants the selected members this role's permissions. |
| Project observers | No | Members who need to view the project. Saving grants the selected members this role's permissions. |
| Service region | Yes | Region used by the project. Available regions depend on your environment. |
| Associated business | Yes | Business that owns the project or that the project serves |
| Associated organization | Yes | Organization associated with the project |

Select **`Me`** in the member picker to select your own account. Select **`Submit`** to create the project or **`Cancel`** to close the form.

Before creating a project, verify the project ID, administrators, associated business, and organization. The project ID identifies the project in API requests, permission scopes, and resource lookups. It is read-only after creation.

#### Manage projects

Select **`Project Management`** at the bottom of the project selector.

![Project management](../media/Global-09-project-management.png)

| View | Description |
| --- | --- |
| My projects | Projects you belong to |
| All projects | All projects visible to you |
| Archived | Projects that have been archived |

Search by project ID or name. The list shows the project name, ID, associated business, administrators, creator, and creation time.

Available project actions may include:

- **Open Project** to switch to the project and open its workspace.
- **Edit** to change the name, description, administrators, observers, service region, business, or organization.
- **Archive** to end active use of the project.

Before archiving, review ingestion, cleaning and loading tasks, Dataflows, datasets, resources, and member handover. Check the confirmation details for access, recovery, and data retention after archiving.

### Global search

Use the search box on the right side of the top navigation bar to find result tables. Click the box or press the displayed **`Cmd + /`** shortcut to focus it.

Enter all or part of the table name and press **`Enter`**.

![Global search results](../media/Global-02-global-search.png)

Results appear under **Result Tables** with a storage type icon and table name. A table backed by multiple storage systems has a separate entry for each one.

Select an entry to open the dataset details or preview for that storage type. Choose the intended storage, such as Doris, HDFS, or MySQL.

Search results depend on your data access permissions. If you cannot find a table, try a shorter search term and verify the table ID, project, and dataset viewing permissions.

### Controls in the upper-right corner

#### Switch languages

Select the language icon to switch between **`中文`** and **`English`**.

![Language switcher](../media/Global-03-language.png)

The setting changes interface text such as navigation items, buttons, field labels, and messages. Project names, table names, user-defined field names, and business data stay the same.

#### View release notes

Open the question mark menu and select **`Release Notes`**.

![Release Notes menu item](../media/Global-04-help.png)

The left pane lists release numbers and dates and identifies the current release. Select a release to see its changes in the right pane.

![Release notes](../media/Global-05-version-log.png)

Updates typically include:

- **Features** for newly released features or entry points.
- **Improvements** for usability, interaction, or performance changes.
- **Bug Fixes** for resolved issues.

After an upgrade, use the release notes for your environment to review changes to navigation, field rules, or workflows.

#### View account information

Select your user name in the upper-right corner to open the account menu.

![Account menu](../media/Global-06-account.png)

The menu shows your user account and enterprise workspace and offers the following options:

| Option | Description |
| --- | --- |
| Personal Settings | Open the BlueKing User Center to manage account settings |
| Permission Center | View or request platform permissions in the BlueKing Permission Center |
| Sign out | End your current session |

The enterprise workspace identifies your tenant context. If you cannot see data or a feature, check your account, enterprise workspace, current project, and role permissions.

Save forms, queries, and editor content before signing out. Sign in again to resume using BKBase.
