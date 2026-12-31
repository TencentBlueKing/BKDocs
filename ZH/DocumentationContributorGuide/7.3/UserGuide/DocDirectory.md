# 文档目录与章节

## 文档内容说明

文档分为中文和英文，其中 `EN/` 下为英文文档，`ZH/` 下为中文文档。每个产品有三篇文章，分别为产品白皮书（UserGuide）、开发架构文档（Architecture）、应用运维文档（Operation），并通过 `SUMMARY.md` 定义导航菜单，目前需要更新的是中文和英文的部分。

文档为 MD 格式，渲染效果可参考[官网文档中心](https://bk.tencent.com/docs)。

各类文档的目录及章节命名须符合下文约定，以保持整个文档体系的一致性。

## 文档目录结构

文档按「语言 → 产品 → 版本 → 文档类型 → 一级章节」逐级组织，各级目录与文件名均使用英文命名。下文给出中英对照参考表，括号内的中文仅作对照说明，实际路径中不包含中文。

### 整体目录层级

```text
support-docs
├─ ZH（中文文档）
│  └─ <Product>（产品代号，如 CMDB、SOPS，注意用英文）
│     └─ <Version>（版本，如 7.3）
│        ├─ SUMMARY.md（导航菜单）
│        ├─ UserGuide（产品白皮书）
│        ├─ Architecture（开发架构文档）
│        ├─ Operation（应用运维文档）
│        ├─ APIDocs（API 文档）
│        ├─ IntegrateGuide（集成开发）
│        ├─ DevelopTools（开发者工具）
│        ├─ ErrorCode（错误码）
│        └─ assets（静态资源）
└─ EN（英文文档）
   └─ <Product>（产品代号，如 CMDB、SOPS，注意用英文）
      └─ <Version>（版本，如 7.3）
         ├─ SUMMARY.md（导航菜单）
         ├─ UserGuide（产品白皮书）
         ├─ Architecture（开发架构文档）
         ├─ Operation（应用运维文档）
         ├─ APIDocs（API 文档）
         ├─ IntegrateGuide（集成开发）
         ├─ DevelopTools（开发者工具）
         ├─ ErrorCode（错误码）
         └─ assets（静态资源）
```

### UserGuide（产品白皮书）一级目录

一级目录路径均使用英文命名，下表为对应中文对照；请保持**命名一致、顺序一致**。若不涉及 `集成开发`、`API 文档` 等章节，可直接省略，如需新增章节请放在合适的位置。

| 英文名称 | 中文名称 |
| --- | --- |
| News | 产品公告 |
| Overview | 产品简介 |
| Term | 术语解释 |
| Architecture | 产品架构 |
| Advantage | 特点及优势 |
| QuickStart | 快速入门 |
| ProductFeatures | 产品功能 |
| UserCase | 场景实践 |
| FAQ | 常见问题 |
| VideoTutorial | 视频教程 |
| IntegrateGuide | 集成开发 |
| DevelopTools | 开发者工具 |
| APIDocs | API 文档 |
| ErrorCode | 错误码 |
| ContributorGuide | 开源共建 |
| Download | 资源下载 |
| ContactUs | 联系我们 |
| Conclusion | 结语 |

### Architecture（开发架构文档）一级目录

一级目录路径均使用英文命名，下表为对应中文对照。

| 英文名称 | 中文名称 |
| --- | --- |
| Purpose | 编写目的 |
| Term | 术语解释 |
| Overview | 系统概述 |
| Design | 系统设计 |
| Function | 功能描述/子系统结构与功能 |
| UserCase | 业务流程 |
| Performance | 系统性能 |
| Reliability | 系统可用性/可持续性 |
| FAQ | 常见问题 |
| Appendix | 附录 |

### Operation（应用运维文档）一级目录

一级目录路径均使用英文命名，下表为对应中文对照。

| 英文名称 | 中文名称 |
| --- | --- |
| Purpose | 编写目的 |
| Term | 术语解释 |
| Overview | 系统概述 |
| Design | 系统设计 |
| InstallationGuide | 安装指南 |
| DirectoryGuide | 目录信息 |
| FAQ | 常见问题 |
| Appendix | 附录 |
| DeploymentDiagram | 部署结构图 |
| Introduce | 文档介绍 |

### SUMMARY.md（导航菜单）

在产品版本中，可以使用 `SUMMARY.md` 定义文档菜单，控制左侧导航栏的显示内容。它通过 Markdown 列表语法表示文件之间的父子关系。

以「标准运维」的整体 `SUMMARY.md` 为例（<font color=red>注意：需确保路径为英文路径</font>），可结合 [官网文档中心对应页面](https://bk.tencent.com/docs/markdown/ZH/SOPS/3.35/UserGuide/Overview/README.md) 左侧的目录进行参照：

```bash
# Summary

## 标准运维

* [产品公告](https://bk.tencent.com/s-mart/community/question/4058?type=answer)
* [产品简介](UserGuide/Overview/README.md)
* [产品架构图](UserGuide/ProductArchitecture/framework.md)
* [快速入门]()
    * [第一个流程](UserGuide/QuickStart/first_flow.md)
* [产品功能]()
    * [产品功能列表](UserGuide/ProductFeatures/features.md)
    * [首页](UserGuide/ProductFeatures/home.md)
    * [流程](UserGuide/ProductFeatures/flow.md)
    * [新建任务](UserGuide/ProductFeatures/new_task.md)
    * [任务记录](UserGuide/ProductFeatures/task.md)
    * [周期任务](UserGuide/ProductFeatures/cron_task.md)
    * [计划任务](UserGuide/ProductFeatures/scheduled_task.md)
    * [轻应用](UserGuide/ProductFeatures/mini-app.md)
    * [职能化](UserGuide/ProductFeatures/helper-team.md)
    * [项目管理](UserGuide/ProductFeatures/project_management.md)
    * [审计中心](UserGuide/ProductFeatures/audit.md)
    * [公共流程管理](UserGuide/ProductFeatures/common_flow.md)
    * [管理员入口](UserGuide/ProductFeatures/administrator_portal.md)
    * [AI 助手与 MCP 能力](UserGuide/ProductFeatures/ai_and_mcp.md)
    * [权限管理（IAM V4）](UserGuide/ProductFeatures/permission.md)
* [场景案例]()
    * [快速编辑流程的一些技巧](UserGuide/FAQ/flow-tips.md)
    * [如何正确的使用分支表达式](UserGuide/FAQ/condition-grammar.md)
    * [如何利用分支网关实现循环](UserGuide/FAQ/loop.md)
    * [如何实现在不同步骤间传递参数](UserGuide/FAQ/pass-variables.md)
* [集成开发](../DevelopTools/sops.md)
* [附录]()
    * [标准插件开发]()
        * [创建 Django APP 和目录结构](UserGuide/Appendix/Django.md)
        * [修改 settings 配置](UserGuide/Appendix/settings.md)
        * [接入 ESB API](UserGuide/Appendix/ESB.md)
        * [标准插件后台开发](UserGuide/Appendix/atomic.md)
        * [标准插件前端开发](UserGuide/Appendix/front.md)
        * [标准插件测试](UserGuide/Appendix/test.md)
        * [提交代码](UserGuide/Appendix/submit.md)
        * [标准插件开发规范](UserGuide/Appendix/specification.md)
* [开源共建](https://github.com/TencentBlueKing/bk-sops)
* [开发架构文档](Architecture/SUMMARY.md)
* [应用运维文档](Operation/SUMMARY.md)
```

上述模板对应标准运维白皮书渲染后的目录：`[]` 内为目录显示文字，`()` 内为该章节对应的 MD 文件路径。
