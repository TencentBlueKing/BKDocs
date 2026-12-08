# Package Management

Go to "Package Management" from the top navigation to manage Agent packages, Proxy packages, certificates, tools, plugin tools, and plugin packages. Each page provides the corresponding upload, download, version management, or delete operations, and operation records can be viewed in "Package Management → Operation Records".

## Package Types

| Package Type | Description |
| --- | --- |
| Agent Package | Provides the operating systems, architectures, and component versions covered by Agent nodes |
| Proxy Package | Provides the operating systems, architectures, and component versions covered by Proxy nodes. You can upload a complete Proxy package directly, or upload a Server package, which the system automatically merges with the matching Agent package of the same version |
| Certificate | Provides encrypted communication between GSE components; GSE Agent and GSE Proxy share the same certificate set |
| Tool | Provides operational support for GSE components, including startup scripts and troubleshooting tools |
| Plugin Tool | Provides unified operational support for plugins, including startup scripts and troubleshooting tools |
| Plugin Package | Provides the types of plugins that can be installed on nodes, along with the operating systems, architectures, and component versions they cover |

## Agent Package / Proxy Package Management

Go to "Package Management → Agent Package Management" or "Package Management → Proxy Package Management" to:

- **Upload**: Click "Upload Package" and select an Agent or Proxy installation package. After parsing completes, if the page indicates that the same version already exists on the same platform, you can choose "Overwrite Upload" or "Cancel Upload". Confirm and click "Submit" to publish. In multi-tenant mode, the `system` tenant can share the published package with other tenants via "Share Across All Tenants", which is enabled by default.
- **Quick Filter**: Quickly filter the package list by version, operating system/architecture, and other dimensions.
- **Set/Cancel Default Version**: Set an enabled default package for the corresponding operating system and architecture. When "Auto Select Version" is chosen during installation, the system uses the matching default version. If no enabled default package exists for a platform, the system cannot auto-select a version.
- **Enable/Disable**: Once disabled, the package can no longer be selected during Agent/Proxy install, reinstall, or upgrade.
- **Download/Delete**: Click the download icon to get the package file. Disabled, non-synced versions show "Delete" in the operation column.

![Agent/Proxy package management](assets/feat-pkg-agent-proxy-list.png)

## Certificate / Tool / Plugin Tool Management

Go to "Package Management → Certificate Management", "Package Management → Tool Management", or "Package Management → Plugin Tool Management" to upload, download, or delete the corresponding certificate or tool files. These operations are simpler and do not involve version enable/disable or default version settings.

![Certificate/Tool management](assets/feat-pkg-cert-bintool-list.png)

## Plugin Package Management

Go to "Package Management → Plugin Package Management" to maintain plugin packages.

- Click "Upload Package" and choose a standard plugin, V2 official plugin, or V2 external plugin. After the upload and parsing complete, click "Submit" to publish.
- The operation column provides "Enable", "Disable", "Set as Default Version", "Cancel Default Version", and "Delete"; the available actions depend on the version status, package source, and permissions. Disabled, non-synced versions can be deleted.
- The "Visibility" column shows "Visible" or "Hidden", and you can filter by this status. The installation wizard only shows versions that are both enabled and visible.
- In multi-tenant mode, versions synced from the `system` tenant are marked "Synced from system".

![Plugin package management](assets/feat-pkg-plugin-list.png)

## Operation Records

Go to "Package Management → Operation Records" to view actual operation records for all package types, including upload, publish, enable/disable, delete, and default version settings. You can filter by version, operating system, architecture, operation type, operator, package type, and date range. The date picker provides quick ranges such as the last 7, 15, and 30 days.

![Package management operation records](assets/feat-pkg-record-list.png)
