# Product Architecture

Standard OPS uses Python 3.11 and Django 4.2 on the backend, Vue on the frontend for visual canvas orchestration and task monitoring, and deploys on BlueKing PaaS (`specVersion: 3`) across four dedicated modules: `default`, `callback`, `api`, and `pipeline`.

The overall product architecture of Standard OPS is illustrated below:

![Standard OPS 3.35 Product Architecture](../assets/sops-product-architecture-3.35.png)

- **Access and Governance Layer**: Covers the web workbench and iframe-embedded views, BlueKing API Gateway (APIGW) open APIs and official MCP servers, IAM V4 authorization and resource callbacks, BlueKing Audit (BK Audit) logging, BlueKing Notice (BKNotice), and operational statistics.
- **Orchestration and Task Management Layer**: Manages project and common flow templates, execution schemes, variable management (including global password variables and Mako subprocess sandbox rendering), Mini-Apps, Helper Team, periodic and scheduled tasks, HTTP Webhook callbacks, AI BlueKing assistant and template AI notifications, as well as task lifecycle controls (start, pause, resume, retry, skip, and revoke).
- **Plugin and Extension Layer**: Unifies built-in standard plugins and third-party plugins (supporting native plugin form protocols, automatic password decryption, and streaming/Markdown execution previews), and provides the Plugin Gateway for external scheduling platforms to query catalogs, dispatch plugin runs, and receive callbacks.
- **Workflow Engine and Infrastructure Layer**: Powered by Bamboo Pipeline / Bamboo Engine V2, parses workflow topologies and contexts, dispatches high-concurrency workloads via Celery + RabbitMQ and Redis state caching, instruments end-to-end plugin tracing with OpenTelemetry, persists data and artifacts in MySQL and BKRepo, and provides stuck-flow diagnostics and task history cleanup for platform administrators.
