# Permission Management (IAM V4)

Standard OPS is fully integrated with BlueKing IAM V4, enforcing fine-grained authorization across projects, flow templates, common flows, task instances, Mini-Apps, periodic tasks, and scheduled tasks, complete with built-in roles, automatic creator grants, dynamic approvers, and guided permission requests.

- **System ID**: `bk_sops` (Standard OPS)
- **Resource Callback Endpoint**: `/iam/resource/api/v4/`

## 1. Resource Types and Hierarchy

Standard OPS defines **7 resource types** in IAM V4:

| Resource Type ID | Name | Ancestors | Description |
| --- | --- | --- | --- |
| `project` | Project | None | Business or standalone project container |
| `flow` | Flow | `project` | Project-level workflow template |
| `task` | Task | `project` | Executed or pending task instance |
| `common_flow` | Common Flow | None | Cross-project shared workflow template |
| `mini_app` | Mini-App | `project` | Lightweight task shortcut published from a flow |
| `periodic_task` | Periodic Task | `project` | Recurring Crontab schedule |
| `clocked_task` | Scheduled Task | `project` | One-time scheduled execution |

## 2. Actions (42 Total)

| Scope | Action IDs |
| --- | --- |
| System-level (no resource, 7) | `project_create`, `common_flow_create`, `admin_view`, `admin_edit`, `audit_view`, `function_view`, `statistics_view` |
| Project (`project`, 7) | `project_view`, `project_edit`, `flow_create`, `project_fast_create_task`, `project_common_create_task`, `project_common_create_periodic`, `function_task_view` |
| Flow (`flow`, 7) | `flow_view`, `flow_edit`, `flow_delete`, `flow_create_task`, `flow_create_mini_app`, `flow_create_periodic_task`, `flow_create_clocked_task` |
| Task (`task`, 6) | `task_view`, `task_edit`, `task_operate`, `task_claim`, `task_delete`, `task_clone` |
| Common Flow (`common_flow`, 5) | `common_flow_view`, `common_flow_edit`, `common_flow_delete`, `common_flow_create_task`, `common_flow_create_periodic_task` |
| Mini-App (`mini_app`, 4) | `mini_app_view`, `mini_app_edit`, `mini_app_delete`, `mini_app_create_task` |
| Periodic Task (`periodic_task`, 3) | `periodic_task_view`, `periodic_task_edit`, `periodic_task_delete` |
| Scheduled Task (`clocked_task`, 3) | `clocked_task_view`, `clocked_task_edit`, `clocked_task_delete` |

## 3. Built-in Roles (9 Total)

During deployment and upgrades, Standard OPS automatically registers 9 built-in roles in IAM V4 for rapid role-based assignment:

| Role ID | Role Name | Scope & Purpose |
| --- | --- | --- |
| `biz_operator` | Business Operator | Full operational control within a business project (flows, tasks, Mini-Apps, periodic/scheduled tasks, and project config) |
| `biz_flow_executor` | Business Flow Executor | Restricted to creating and executing tasks from specified flow templates |
| `mini_app_user` | Mini-App User | Restricted to launching and viewing tasks via authorized Mini-Apps |
| `biz_viewer` | Business Viewer | Read-only access to resources within a project |
| `common_flow_developer` | Common Flow Developer | Create, view, and edit common flows (excludes deletion) |
| `biz_function_executor` | Business Function Executor | View, claim, and operate Helper Team tasks for designated projects |
| `platform_admin` | Platform Administrator | Full platform access across all 42 actions |
| `vendor_flow_executor` | Vendor Flow Executor | Minimal flow execution permissions for external collaborators |
| `platform_auditor` | Platform Auditor | Platform-wide read-only access to resources and audit data (excludes `admin_view` and all write actions) |

## 4. Creator Grants, Dynamic Approvers, and Permission Requests

- **Automatic Creator Grants**: Creating a `flow`, `task`, `common_flow`, `mini_app`, `periodic_task`, or `clocked_task` automatically grants management permissions to its creator (excluding `project` and system-level actions).
- **Dynamic Resource Approvers**: Permission requests in IAM V4 route dynamically to resource owners:
  - Flow / Common Flow / Mini-App / Periodic Task / Scheduled Task: **Creator + Last Editor** (if both have left the organization, contact an administrator).
  - Task Instance: **Creator + Executor**.
  - Project: **Creator**.
- **Guided Permission Requests**: When a user lacks required permissions, the backend returns structured missing-permission metadata and the frontend opens a direct IAM V4 apply URL via one-click **Apply**.

![IAM V4 Guided Permission Request](image/permission/permission-apply-v4.png)
