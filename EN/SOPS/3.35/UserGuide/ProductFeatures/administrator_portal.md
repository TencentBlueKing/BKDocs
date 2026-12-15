# Admin Portal

The **Admin Portal** is designed for platform administrators and comprises **Backend Management** and **Statistics**. Access requires the corresponding IAM V4 permissions (`admin_view`, `admin_edit`, or `statistics_view`), with guided permission requests when access is missing.

> Deprecation Notice: For security governance, legacy **Remote Plugin Package Source Management**, **Remote Plugin Sync**, and the sidebar **Develop Plugin (AtomDev)** entry have been retired. Use BlueKing third-party plugins and the Standard OPS Plugin Gateway for custom plugin extensions.

## Backend Management

Backend Management provides three tabs: **Search**, **Periodic Tasks**, and **Scheduled Tasks**:

### 1. Search

Search across all projects by project name, flow template ID, or task ID from an administrator perspective.

![Backend Search](image/admin/admin-search-3.35.png)

### 2. Periodic Tasks

Inspect periodic tasks and schedules across all projects.

![Periodic Tasks](../assets/image-20220921143111837.png)

### 3. Scheduled Tasks

Inspect one-time scheduled tasks, start times, and execution statuses across all projects.

![Backend Scheduled Tasks](image/admin/admin-clocked-3.35.png)

## Statistics

Provides operational analytics across four dimensions: **Flows**, **Tasks**, **Standard Plugins**, and **Mini-Apps** (requires `statistics_view`).

![Statistics](../assets/image-20220919181938724.png)

## Stuck Flow Diagnostics Console (Platform Superusers Only)

To handle stuck tasks that still appear **Running** in the UI without any live backend process, Standard OPS includes a built-in Stuck Flow Diagnostics Console for **platform superusers** (`/admin/diagnostics/cases/` and `/admin/diagnostics/task/`):

- **Scheduled Scanning & Case Management**: Periodically detects running tasks with missing heartbeats or dead processes, creates diagnostic cases, and displays full execution context.
- **Evidence Export & Recovery Actions**: Exports troubleshooting evidence bundles, supports dry-run verification and manual recovery actions, and emits structured diagnostic alert logs.
- **Safe-by-Default Switches**: All four core diagnostic flags (`BKAPP_DIAGNOSTICS_SCAN_ENABLED`, `BKAPP_DIAGNOSTICS_EVENT_ENABLED`, `BKAPP_DIAGNOSTICS_ALERT_ENABLED`, `BKAPP_DIAGNOSTICS_APPLY_ENABLED`) default to OFF and can be enabled gradually per the [Operations Documentation](../../Operation/InstallationGuide/Environment.md).
