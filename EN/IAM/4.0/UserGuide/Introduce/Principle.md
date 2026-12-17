# How It Works

1. A connected system defines the actions it needs to control and the resource types those actions use. For example, **Edit Host** is tied to **Host**. The connected system supplies the actual instances, such as hosts and businesses.
2. A system administrator groups actions that belong to the same scenario into a role, and sets the resource level at which those actions can be granted. A policy permission describes its scope with an action and resource attribute conditions.
3. A user can apply for a role, join a user group, or apply for a policy. The request follows the matching approval process. A space administrator can also maintain user-group members and group permissions inside the space's scope.
4. After a permission takes effect, the user can see the result in **My Permissions**. When the user opens a connected system, that system checks the current subject, action, and resource.

For example, a project operator applies for the **Host Operations** role and selects **Sample Project**. After approval, that person can operate hosts in the granted scope. The actions, resource scope, and validity period follow the authorization result.
