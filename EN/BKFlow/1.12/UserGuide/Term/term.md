# Terminology

- **Integrated System**: Any platform or application that calls BKFlow APIs to create and manage workflows and tasks.

- **Integrated System Developer**: A developer who integrates their platform with BKFlow, manages space configurations, and builds extensions. Developers typically act as space administrators with full management permissions in their space.

- **End User**: A user of the integrated system who operates workflows and tasks directly through the integrated system's UI or embedded BKFlow canvas without needing to interact with BKFlow directly.

- **Space**: The fundamental unit of business isolation in BKFlow. Data is isolated across spaces. Each space is bound to an integrated system's `app_code`; one space per integrated system is recommended.

- **Space Administrator**: An administrator with full resource management permissions within a space. The space creator is added as a space administrator by default.

- **Space Configuration**: Space-level settings managed in the Space Config Center, organized into Permissions & Security, Workflow & Canvas Behavior, and API & Plugin Integration. Settings include space administrators, Token expiration and auto-renewal, API gateway credentials, workflow versioning, multiple-trigger control, gateway expression syntax, canvas mode, API plugins, and plugin visibility.

- **Workflow / Workflow Template**: A predefined orchestration blueprint for a business scenario. Tasks are instantiated from templates. Templates support drafts, auto-saved snapshots, version publishing, and rollback.

- **Stage Canvas**: A structured orchestration mode organized into Stages, Jobs, and Nodes, suited for deployment and pipeline workflows. Together with horizontal (`horizontal`) and vertical (`vertical`) modes, it defines how newly created workflows are laid out.

- **Subprocess and Looping Subcanvas**: Workflows can reference another template in the same space as a subprocess node (supporting version selection and execution by iteration count or loop parameters), or nest an inline looping subcanvas node with custom loop rules and aggregated outputs.

- **Task / Task Instance**: A concrete execution created from a workflow template or a template-free definition. Tasks support start, pause, resume, revoke, node retry, and node skip operations.

- **Debug Task and Mock**: Execution modes for verifying workflow logic during design, supporting global debugging, single-step debugging, conditional gateway branch verification, and mocked node outputs. Debug tasks are separated from normal task lists by default and excluded from operational statistics.

- **Sequence Flow**: A directed edge connecting two nodes to indicate execution order.

- **Node**: An execution unit in a workflow, classified into control nodes and task nodes. During execution, a node transitions across states such as ready, running, finished, and failed.

- **Control Node**: A structural node without business execution logic, including start nodes, end nodes, and gateway nodes.

- **Gateway Node**: Parallel, exclusive (branch), conditional parallel, and converge gateways that control branching and concurrency.
  - **Parallel Gateway**: Starts parallel branches; pair with a converge gateway to run branches concurrently.
  - **Branch Gateway**: Starts conditional branches; evaluates gateway expressions (`boolrule`, `FEEL`, or `MAKO`) to select the matching branch.
  - **Converge Gateway**: Ends parallel or conditional branches. Pair every parallel or branch gateway with a matching converge gateway without cross-nesting.

- **Task Node**: A concrete execution unit containing basic settings, input parameters, and output parameters. Inputs can reference global or space variables, and outputs can be promoted to global variables for downstream nodes.

- **Plugin**: Encapsulated business logic executed by a task node, categorized into built-in plugins, API plugins, and BlueKing plugins.

- **Built-in Plugin**: Default plugins provided by BKFlow, including Pause (`pause_node`), Timer (`sleep_timer`), Message Display (`bk_display`), Approval (`bk_approve`), Decision Table (`dmn_plugin`), HTTP Request (`bk_http_request`), Value Assignment (`value_assign`), Notification (`bk_notify`), Subprocess (`subprocess_plugin`), and Looping Subcanvas (`subcanvas_plugin`).

- **API Plugin (Uniform API / Open Plugin)**: Plugins generated from external interfaces that implement the BKFlow Uniform API protocol, supporting single-version V2/V3 protocols as well as the multi-version V4 open plugin protocol.

- **BlueKing Plugin**: Plugins developed via the BlueKing Developer Center and synced from the BlueKing Plugin Service, usable in BKFlow after administrator authorization.

- **Global Variable and Space Variable**: Global variables are shared parameters within a single template identified by unique keys. Space variables are shared across an entire space and support password variables with encrypted storage and masked display.

- **Credential**: Centrally managed authentication data within a space, supporting BlueKing App (`BK_APP`), Login Session (`BK_ACCESS_TOKEN`), Basic Auth (`BASIC_AUTH`), and Custom (`CUSTOM`) types, with scope-level visibility control (all, specific scopes, or none).

- **Label**: Hierarchical tags used to organize and filter templates and tasks, supporting multi-level label trees and reference counts.

- **Scheduled Trigger and Periodic Task**: Cron-based workflow scheduling with configurable timezones, maximum execution counts, and a space-level switch controlling whether a single workflow may bind multiple triggers.

- **Token and Composite Token**: Access tokens issued by an integrated system for embedded canvas users, granting `VIEW`, `EDIT`, `OPERATE`, or `MOCK` permissions on templates, tasks, or scopes. Composite Tokens allow granting multiple resource permissions in a single request via `grants`.

- **A2Flow Protocol**: A simplified JSON workflow definition protocol (v1 array format and recommended v2 object format) designed to make programmatic and AI Agent workflow generation and validation straightforward.
