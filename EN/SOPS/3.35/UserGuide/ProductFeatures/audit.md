# Audit Center

The **Audit Center** provides a unified view of task execution records across all projects in Standard OPS.

- **Permission Requirements (IAM V4)**: Requires **View Audit Center** (`audit_view`) permission. Auditors can be assigned the built-in **Platform Auditor (`platform_auditor`)** role, which grants read-only access to platform resources and audit data without admin management or write permissions.
- **BlueKing Audit (BK Audit) Operation Logging**: Standard OPS reports structured audit events to BlueKing Audit for operations on projects, flow templates, common flows, tasks, periodic tasks, Mini-Apps, execution proxies, and Webhook configurations. When requests are delegated by external systems or run via an execution proxy, both the delegated operator (`X-Bksops-Audit-Operator`) and proxy user (`proxy_username`) are recorded for full traceability.

![Audit Center](../assets/image-20220913195840300.png)
