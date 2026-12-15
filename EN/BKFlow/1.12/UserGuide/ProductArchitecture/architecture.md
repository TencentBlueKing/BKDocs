# Product Architecture

BKFlow is a BlueKing SaaS platform built with Python and Django. It separates the **Interface module** (access and management plane) from the **Engine module** (execution plane), integrates with BlueKing foundational services and middleware components, and packages its core engines as open-source SDKs.

![Product Architecture Diagram](assets/bkflow_arc.png)

## Core Services

- **Service Access**
  - **BKFlow Gateway**: Open APIs and SDK APIs published via BlueKing APIGW for spaces, templates, A2Flow, plugins, tasks, labels, variables, credentials, Tokens, and Webhooks.
  - **Admin Console**: Management portal for integrated system developers and space administrators, covering the Space Config Center, templates, tasks, decision tables, credentials, labels, operational statistics, and system/engine administration.
  - **Canvas Embedding**: Supports embedding orchestration, debugging, and task execution views into external applications via iframes with single-resource or composite Token authorization.
- **Orchestration and Design**
  - **Multi-Mode Canvas**: Supports horizontal, vertical, and Stage canvases, subprocess references and loops, looping subcanvases, and automatic layout.
  - **Node and Variable Configuration**: Configures node parameters, global variables, space variables (including password variables), and remote-data dropdowns.
  - **Version Management**: Supports drafts, auto-saved snapshots, version publishing, and rollback.
  - **Decision Rule Management**: Defines, imports/exports, and binds DMN decision tables to workflow nodes.
  - **Workflow Debugging**: Supports global debugging, single-step debugging, conditional gateway branch verification, node mocking, and isolated debug snapshots.
- **Resource Management and Governance**
  - Space management and grouped Space Config Center
  - Template management, label trees, and scheduled triggers / periodic tasks
  - Task management, HTTP callback records, and debug task isolation
  - Decision table management
  - Credential management (`BK_APP`, `BK_ACCESS_TOKEN`, `BASIC_AUTH`, `CUSTOM`) with scope visibility control
  - Access control (single-resource / composite Tokens and application-side Token issuance)
  - Plugin governance (BlueKing plugin secondary authorization and scopes, open plugin catalog sync, space plugin visibility)
  - Operational statistics (workflow, task, and plugin metrics with BK-Vision dashboards)
  - System administration and engine control panel
- **Task Execution**
  - **Plugin Services**
    - **Built-in Plugins**: Default plugins including Pause, Timer, Message Display, Approval, Decision Table, HTTP Request, Value Assignment, Notification, Subprocess, and Looping Subcanvas.
    - **API Plugins**: Custom business plugins integrated via the Uniform API protocol (V2/V3 and V4 open plugin protocol) supporting synchronous execution, polling, callbacks, and cancellation.
    - **BlueKing Plugins**: Standard plugins synced from the BlueKing Plugin Service and enabled after administrator authorization.
  - **Execution and Reliability**
    - **Variable Rendering**: Renders global and space variables into node inputs with Mako root-identifier whitelist protection.
    - **Asynchronous Execution and Decisioning**: Schedules node and decision table execution across dedicated Celery queues with OpenTelemetry tracing and node timeout tracking.
    - **Stuck-Workflow Governance**: Provides periodic detection scanners, duplicate-execution fencing, and controlled automatic/manual recovery.

## Open-Source SDKs

- [bkflow-engine](https://github.com/TencentBlueKing/bamboo-engine): Event-driven workflow engine for asynchronous task orchestration and execution.
- [bkflow-dmn](https://github.com/TencentBlueKing/bkflow-dmn): Python DMN (Decision Model Notation) decision engine powered by FEEL.
- [bkflow-feel](https://github.com/TencentBlueKing/bkflow-feel): Python parser and evaluator for FEEL (Friendly Enough Expression Language).
- [bkflow-django-webhook](https://pypi.org/project/bkflow-django-webhook/): Django app for event-driven Webhook subscriptions and delivery.

## Dependent Systems

- **Required Dependencies**
  - BlueKing Unified Login
  - BlueKing APIGW
  - BlueKing PaaS Platform
- **Optional Dependencies**
  - BlueKing Plugin Service (for BlueKing plugins)
  - BlueKing Monitor (for APM distributed tracing)
  - BlueKing BK-Vision (for operational statistics dashboards)
  - BlueKing BKNotice (for platform announcements)
  - BlueKing PaaS KMS (for startup envelope decryption of sensitive configuration)

## Infrastructure Components

- **MySQL**: Persists spaces, templates, tasks, credentials, labels, triggers, Tokens, and operational statistics (supports an isolated statistics database).
- **RabbitMQ**: Message broker for Celery task scheduling, node execution, and callbacks.
- **Redis**: Distributed cache, engine state cache, and distributed locking.
