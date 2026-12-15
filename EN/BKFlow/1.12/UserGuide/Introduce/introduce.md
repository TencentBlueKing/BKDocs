# Product Introduction

BKFlow is a platform-oriented, flexible workflow engine designed to help integrated systems quickly acquire workflow orchestration, debugging, and task execution capabilities.

![Business Overview Diagram](assets/biz_view.png)

## Three Core Services

- **Workflow Orchestration and Canvas Embedding**: Supports horizontal, vertical, and Stage-based canvases, subprocess references with looping, looping subcanvases, version management, and global/single-step debugging. The canvas can be securely embedded into external systems with Token-based access control.
- **Workflow Task Execution**: Provides BlueKing APIGW APIs for creating, executing, controlling, and querying workflows and tasks. Supports scheduled triggers and periodic tasks, Webhook subscriptions, workflow HTTP callbacks, and the simplified JSON (A2Flow) protocol for AI Agents and lightweight integrations.
- **Rule Decision Engine**: Provides built-in DMN and FEEL decision tables with online debugging and import/export capabilities to simplify complex branching workflows.

## Multiple Integration Modes

![Access Scenario Diagram](assets/cases.png)

To fit different integration needs, BKFlow supports multiple usage scenarios and integration approaches:

- **Usage Scenarios**
  - Personal exploration
  - SaaS integration
  - SaaS customization
- **Integration Approaches**
  - Web service integration (APIGW + embedded canvas / A2Flow protocol)
  - SDK integration (open-source workflow engine, decision engine, and Webhook component)

## Extensibility and Space Governance

BKFlow provides comprehensive extension and governance capabilities for integrated systems:

- **Extensible Plugin Ecosystem**: Supports built-in plugins, API plugins (V2/V3 protocols and the V4 open plugin protocol), and BlueKing plugins, with secondary authorization, usage scope control, and per-space plugin visibility settings.
- **Space Data and Governance Console**: Offers an Admin console where space administrators manage the grouped Space Config Center, workflows, tasks, decision tables, credentials, labels, and operational statistics dashboards.
- **Fine-Grained Authorization and Credential Security**: Supports single-resource and composite Tokens, application-side Token issuance for designated users, encrypted credential storage (AES and SM4-GCM), and BlueKing PaaS KMS integration.
- **Webhook Subscriptions and HTTP Callbacks**: Covers workflow and task lifecycle events and delivers HTTP callbacks when tasks succeed or fail.
- **Compute and Storage Resource Isolation**: Supports per-space compute isolation or combined compute + storage isolation to protect high-traffic workloads.
