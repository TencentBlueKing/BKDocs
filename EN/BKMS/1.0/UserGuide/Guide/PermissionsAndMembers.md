# Permissions and Members

Permissions are split by **workspace member role**. The same person can have different roles in different workspaces, and a role does not apply across workspaces.

Common entry points:

- Opening a workspace with no permission: the page offers a request entry directly.
- Viewing or changing members from inside a workspace: Workspace Settings → **Basic Information** → Member Management.

## Workspace Roles

The platform has four roles: Administrator, Developer, SRE, and Operator. One person can hold several roles at once. Permissions are the union of those roles.

| Role | Scope |
| --- | --- |
| Administrator | All permissions |
| Developer | Focused on application development and deployment. Can create and manage applications and deploy to environments, but cannot manage workspace or environment configuration |
| SRE | Responsible for environment operations. Can create, edit, and delete environments, and create and manage applications, but cannot delete applications or manage the workspace |
| Operator | Read-only. Can view workspace, application, and environment information, and cannot change anything |

## Request Access

When you open a workspace you are not a member of, the page offers **Request Administrator** and **Request Developer**. Either one opens IAM so you can request to join the user group. After approval, refresh the page to enter.

![Request workspace access](../assets/67167938.png)

For the SRE or Operator role, or to add a role in a workspace you already belong to, contact that workspace's administrator. They add members by role under **Workspace Settings → Basic Information → Member Management**.

## Common Restrictions

**Create or edit an environment, or install cluster components**

Creating, editing, and deleting environments belongs to SRE and Administrator. Send the request to the workspace SRE, or request an additional role.

**Run a deployment**

Operator is view-only. A Developer or SRE should release. If an Operator really needs to release, add the Developer role for that person.

**Package publish and the container terminal**

A workspace role is not the same as BCS cluster permission. Package publish, WebConsole, and other container interactions also need IAM permission on the target cluster. Grant the minimum permission for the environment and namespace, and revoke it on a schedule. Do not keep this permission for ordinary development debugging in production for a long time.

**Delete an application**

Deleting an application belongs to Administrator and Developer. To take an application offline, ask a workspace administrator or a developer of that application.

**The CLI reports Unauthorized, or the login session has expired**

Run `bkms-cli login` again. Installation and basic usage are in [CLI Quick Start](../CLI/QuickStart.md).

## FAQ

**Q: I added a teammate as a Developer, but they still cannot see an application.**

A: Confirm that you added them as a member of **this workspace**. Applications and member permissions do not cross workspaces.

**Q: Does a feature environment need extra authorization?**

A: No. A feature environment belongs to the application. Anyone who can open that application's deployment page can see its feature environments. They do not appear in the workspace environment list. See [Feature Environments](FeatureEnvironment.md).
