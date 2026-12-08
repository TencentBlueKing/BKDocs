# Plugin Management

Plugins are process services running on nodes, hosted by the GSE Agent or GSE Proxy. You can deploy and manage these plugins through the plugin management features, or import additional third-party plugins.

## Concepts

| Concept | Description |
| --- | --- |
| Plugin Package (Package) | A file package used to install and upgrade plugins, distinguished by package name, version, operating system, and CPU architecture. In multi-tenant mode, the `system` tenant can enable "Share Across All Tenants" when publishing a plugin package, allowing other tenants to sync and use it. |
| Plugin | A business concept, isolated per tenant, unique within the same tenant, and does not carry a version itself. |
| Process | A running instance of a plugin on a host, with a lifecycle; each plugin can have only one process instance per host. |

## Plugin Status Query

"Node Manager → Plugin" shows a list by plugin. Click the "Node Count" of a plugin to view its running status and version on each host.

![Plugin status](assets/feat-plugin-list.png)

## Plugin Maintenance

Click the "Node Count" of a target plugin in the plugin list to open the "Plugin Process List". You can run reinstall, upgrade, uninstall, start, restart, or stop on a target host's row, or select hosts and run an available action from the "Batch Operation" menu. The available actions depend on the plugin group and operation permissions.

![Plugin operation](assets/feat-plugin-ops.png)

## Plugin Deploy Policy

Go to "Policy Management → Plugin Deploy Policy" to view the policy list and enabled status. A deploy policy defines a target scope and the desired state of a plugin on those targets.

- **Scope**: The targets covered by the policy. Supports dynamic topology (topo), set templates (set_template), service templates (service_template), instances (instance), dynamic groups (dynamic_group), and more; target types include hosts (host) and service instances (service_instance).
- **Spec**: The state the targets are expected to reach, e.g. `specify_plugin` (ensure the plugin with the specified name and version is installed on target hosts — install if absent, upgrade if the version mismatches), specifying plugin sub-configurations / sub-configuration templates (configuration-only updates), and more.

When a policy runs, the system generates the corresponding deployment tasks based on the matched targets and desired state.

### Policy Conflicts and Suppression

When multiple policies impose conflicting deployment requirements on the same target, the policy created first takes priority. The same host can have policies deploying different plugins applied at the same time.

> For policies that specify a plugin version, if the plugin version on the target host does not match at execution time, the system submits a task to bring the plugin version in line with the policy.

## Install Plugins

Click "Install" at the top of the "Node Manager → Plugin" page to open the installation wizard.

1. In "Deployment Target", select the plugin, choose target hosts via "Static Topology" or "Manual Input", and confirm the target version by operating system and CPU architecture.
2. In "Parameter Configuration", fill in the configuration options provided by the selected plugin.
3. In "Execution Preview", check the target hosts, version, and parameters, then click "Submit" to confirm.

![Install plugins](assets/feat-plugin-install.png)

## Add a New Plugin Package to Node Manager

**Step 1: Obtain the plugin package**

Obtain the plugin package through the relevant channel.

**Step 2: Upload the plugin package**

Go to "Package Management → Plugin Package Management" and click "Upload Package". Select the plugin package type, then select or drag in the package file. Once parsing succeeds, click "Submit" to publish.

![Upload plugin package](assets/feat-plugin-import.png)

**Step 3: Enable the plugin package version**

A plugin package version has two independent attributes:

- **Enabled**: Controls whether the package can be used by install, reinstall, upgrade, and other workflows; only enabled versions can be deployed to hosts;

- **Visibility (Visible/Hidden)** determines whether the version appears in the selection list of the installation wizard.

Find the target version in the "Plugin Package Management" list; if it is disabled, click "Enable" in the operation column of that row. The installation wizard only lists versions that are both enabled and visible.
