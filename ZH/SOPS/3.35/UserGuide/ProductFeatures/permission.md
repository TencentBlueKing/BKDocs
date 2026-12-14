# 权限管理（IAM V4）

标准运维已全面接入蓝鲸权限中心新版本（IAM V4），对项目、流程模板、公共流程、任务实例、轻应用、周期任务和计划任务实施全链路细粒度鉴权，并提供预置角色、创建者自动授权、审批人联动与无权限一键申请体验。

- **系统 ID**：`bk_sops`（标准运维）
- **资源回调接口**：`/iam/resource/api/v4/`

## 1. 资源类型与层级

标准运维在 IAM V4 中定义了 **7 类资源类型**：

| 资源类型 ID | 中文名称 | 父级资源（Ancestors） | 说明 |
| --- | --- | --- | --- |
| `project` | 项目 | 无 | 对应业务或独立项目空间，是项目内各类资源的归属容器 |
| `flow` | 流程模板 | `project` | 项目下的标准流程模板 |
| `task` | 任务实例 | `project` | 基于流程实例化生成的任务记录 |
| `common_flow` | 公共流程 | 无 | 跨项目共享复用的公共流程模板 |
| `mini_app` | 轻应用 | `project` | 基于流程模板发布的快捷应用入口 |
| `periodic_task` | 周期任务 | `project` | 按 Crontab 周期执行的定时任务策略 |
| `clocked_task` | 计划任务 | `project` | 在指定时间点单次执行的计划任务 |

## 2. 操作权限（共 42 项）

| 归属维度 | 操作 ID 与中文名称 |
| --- | --- |
| 系统级（无资源，7 项） | `project_create`（创建项目）、`common_flow_create`（新建公共流程）、`admin_view`（后台管理查看）、`admin_edit`（后台管理编辑）、`audit_view`（查看审计中心）、`function_view`（查看职能化中心）、`statistics_view`（查看数据统计） |
| 项目（`project`，7 项） | `project_view`（查看项目）、`project_edit`（编辑项目）、`flow_create`（创建流程）、`project_fast_create_task`（快速新建一次性任务）、`project_common_create_task`（在项目中使用公共流程新建任务）、`project_common_create_periodic`（在项目中使用公共流程新建周期任务）、`function_task_view`（查看业务职能化任务） |
| 流程模板（`flow`，7 项） | `flow_view`（查看流程）、`flow_edit`（编辑流程）、`flow_delete`（删除流程）、`flow_create_task`（使用流程新建任务）、`flow_create_mini_app`（新建轻应用）、`flow_create_periodic_task`（新建周期任务）、`flow_create_clocked_task`（新建计划任务） |
| 任务实例（`task`，6 项） | `task_view`（查看任务）、`task_edit`（编辑任务）、`task_operate`（操作任务）、`task_claim`（认领任务）、`task_delete`（删除任务）、`task_clone`（克隆任务） |
| 公共流程（`common_flow`，5 项） | `common_flow_view`（查看公共流程）、`common_flow_edit`（编辑公共流程）、`common_flow_delete`（删除公共流程）、`common_flow_create_task`（使用公共流程新建任务）、`common_flow_create_periodic_task`（使用公共流程新建周期任务） |
| 轻应用（`mini_app`，4 项） | `mini_app_view`（查看轻应用）、`mini_app_edit`（编辑轻应用）、`mini_app_delete`（删除轻应用）、`mini_app_create_task`（使用轻应用创建任务） |
| 周期任务（`periodic_task`，3 项） | `periodic_task_view`（查看周期任务）、`periodic_task_edit`（编辑周期任务）、`periodic_task_delete`（删除周期任务） |
| 计划任务（`clocked_task`，3 项） | `clocked_task_view`（查看计划任务）、`clocked_task_edit`（编辑计划任务）、`clocked_task_delete`（删除计划任务） |

## 3. 内置角色（共 9 个）

部署升级时，标准运维会自动将以下 9 个预置角色同步至权限中心，便于管理员按岗位快速授权：

| 角色 ID | 角色名称 | 权限定位说明 |
| --- | --- | --- |
| `biz_operator` | 业务运维 | 业务项目内最高操作权限，覆盖流程、任务、轻应用、周期/计划任务与项目配置 |
| `biz_flow_executor` | 业务流程执行者 | 仅可使用指定流程模板创建和执行任务 |
| `mini_app_user` | 轻应用使用者 | 仅可通过已授权轻应用发起和查看任务 |
| `biz_viewer` | 业务查看者 | 项目内业务资源只读权限 |
| `common_flow_developer` | 公共流程开发者 | 支持创建、查看与编辑公共流程（不包含删除权限） |
| `biz_function_executor` | 业务职能化执行者 | 支持查看、认领和操作指定项目的职能化任务 |
| `platform_admin` | 平台管理员 | 拥有标准运维全平台全部 42 项操作权限 |
| `vendor_flow_executor` | 外部开发商执行者 | 面向外部协作人员的最小流程执行权限集合 |
| `platform_auditor` | 平台审计员 | 全平台资源与审计数据只读权限（不含后台管理与任何写操作） |

## 4. 授权、审批与无权限引导机制

- **创建者自动授权**：用户新建流程模板、任务实例、公共流程、轻应用、周期任务或计划任务后，系统会自动授予创建者该资源的查看、编辑、删除等管理权限（项目创建与系统级操作除外）。
- **资源审批人联动**：在权限中心申请具体资源权限时，审批人动态取自资源的业务负责人：
  - 流程模板 / 公共流程 / 轻应用 / 周期任务 / 计划任务：**创建人 + 最后修改人**（如两人均已离职，需联系管理员处理）。
  - 任务实例：**创建人 + 执行人**。
  - 项目：**创建人**。
- **无权限引导申请**：当用户访问页面或执行操作缺少权限时，接口会返回结构化缺失权限信息，前端弹出无权限提示并自动生成权限中心 IAM V4 申请链接，点击「去申请」即可一键跳转提交申请单。

![IAM V4 无权限引导申请](image/permission/permission-apply-v4.png)
