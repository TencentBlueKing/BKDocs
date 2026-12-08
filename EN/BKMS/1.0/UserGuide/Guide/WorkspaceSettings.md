# Workspace Settings

After a workspace is created, its name, members, linked projects, default application configuration, and operation log are viewed and maintained in **Workspace Settings**.

![Workspace settings](../assets/67166651.png)

Changing basic information, disabling the workspace, and managing members require the **Administrator** role. Other roles can only view **Workspace Settings**.

## Before You Disable a Workspace

Before you disable a workspace, remove every application deployment in it. Disable is rejected while any application is still deployed.

- Disable only marks the workspace as disabled. **It does not touch resources in the cluster.** A remaining deployment means instances are still running.
- A disabled workspace can be enabled again. Disable is not delete.

## Workspace Name and Identifier

The display name and description can be changed. The display name is 2–24 characters. **The workspace ID cannot be changed after creation.** The CLI and many configurations use it to locate the workspace.

If the workspace status is not normal (for example, it is still being created), the display name and description cannot be edited. Wait until the workspace is ready.

## Default Application Configuration

These values are the defaults used **when a new application is created** in this workspace.

Two kinds of settings:

| Setting | Description |
| --- | --- |
| Resource specs | Instance count, CPU, memory, and similar values. Rules are defined by environment category. One category can be covered by only one rule |
| Development mode | Upload a binary with `bkms-cli` to hot-update the service. Production environments do not support development mode |

Items you have not configured keep the platform defaults: 1 replica, CPU requests 1 core / limits 2 cores, memory requests 2Gi / limits 4Gi, and rolling-update `maxUnavailable` and `maxSurge` both 25%.

![Default application configuration](../assets/67167750.png)

**Note:** Creating an application copies the defaults at that moment. Later changes to the workspace defaults are not synced to existing applications. Change resource specs of an existing application in that application's **Application Configuration**.

## Image Registry and Linked Projects

The image registry and linked projects **are fixed when the workspace is created and cannot be replaced later**.

- If no external image registry was specified at creation, the platform built-in registry is used. The image push account is assigned per workspace.
- Under **Linked Projects**, the BK-CI, container project, and monitoring entries jump to the matching external product. The monitoring entry opens the APM home page of the linked monitoring business. APM instances are created automatically, or an existing instance is linked, when an environment is created.

## FAQ

**Q: Disable says deployments still exist. What should I do?**

A: Remove every application deployment in every environment. Disable is allowed only when none remain. **Environment Management** shows how many applications are deployed in each environment.

**Q: I changed the default application configuration. Why are existing applications unchanged?**

A: Defaults are copied as a snapshot only when an application is created. They do not apply to applications that already exist. Change each existing application in its **Application Configuration**.

**Q: Can one environment category have multiple resource-spec rules?**

A: No. One environment category can be covered by only one rule. Merge the settings into a single rule.

**Q: The Monitoring link opens an empty page.**

A: The workspace is linked to a monitoring business. APM instances are created automatically, or an existing instance is linked, when an environment is created. On the environment details page, open **Observability Data** and confirm which APM instance that environment is bound to.
