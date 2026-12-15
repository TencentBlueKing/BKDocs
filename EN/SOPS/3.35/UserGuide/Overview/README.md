# Product Introduction

Standard OPS (SOPS) is a visual workflow orchestration and task execution SaaS platform within the Tencent BlueKing ecosystem. Built on the mature Bamboo Engine workflow scheduler, SOPS integrates operations across enterprise systems into standardized, reusable flow templates for release management, change execution, environment provisioning, scaling, and automated remediation.

SOPS provides the following core capabilities:

- **Cross-System Orchestration**: Connects to CMDB, JOB, Monitor, Node Management (Nodeman / NodeMgr), ITSM, and internal enterprise services via BlueKing API Gateway (APIGW). Supports visual drag-and-drop orchestration with parallel, exclusive, and conditional-parallel gateways, nested subflows, HTTP Webhook callbacks, and iframe embedding into external systems.
- **Plugin Ecosystem and Plugin Gateway**: Supports both built-in standard plugins and third-party plugins directly in flow orchestration, complete with global password variable auto-decryption and third-party plugin execution previews. Exposes a unified Plugin Gateway Uniform API V4 for external platforms to discover plugin catalogs and dispatch executions.
- **Self-Service and Collaborative Delivery**: Deeply integrated with BlueKing PaaS, SOPS offers Mini-Apps and the Helper Team (Function Center) so product, development, and support teams can safely execute routine operations, complemented by periodic tasks, one-time scheduled tasks, and execution schemes.
- **AI Assistance and Open MCP Services**: Embeds the AI BlueKing assistant for contextual Q&A, task failure troubleshooting, execution summaries, and script audits; supports template-level AI failure analysis and summary notifications, canvas AI auto-layout, and AI flow generation; and natively exposes 4 official MCP servers through BlueKing API Gateway.
- **Enterprise Access Control and Audit Governance**: Fully integrated with BlueKing IAM V4 (7 resource types, 42 fine-grained actions, and 9 built-in roles) with guided permission requests, BlueKing Audit (BK Audit) for end-to-end operation auditing, and a superuser Stuck Flow Diagnostics Console for operational resilience.

BlueKing Standard OPS is open source on GitHub: [https://github.com/TencentBlueKing/bk-sops](https://github.com/TencentBlueKing/bk-sops).
