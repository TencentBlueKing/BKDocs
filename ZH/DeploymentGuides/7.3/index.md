# 蓝鲸社区版 7.3 部署指南

本文档适用于在 Kubernetes 上**全新部署**蓝鲸社区版 7.3。文档以 `bkce7.bktencent.com` 为示例主域名，部署时请替换为实际域名。部署后通过配置的协议和主域名访问蓝鲸桌面。

## 与 7.2 相比，7.3 全新部署有哪些变化

| 项目 | 7.2 | 7.3 |
| --- | --- | --- |
| 用户管理与权限中心 | 用户管理 2.5、权限中心 1.10 | 默认部署[用户管理 3.1](../../UserManage/3.1/UserGuide/Introduce/README.md)和[权限中心 4.0](../../IAM/4.0/UserGuide/Introduce/README.md)，API 网关对接新版登录和权限服务。 |
| 节点管理 | 节点管理 2.4 | 使用[节点管理 3.0](../../NodeMgr/3.0/UserGuide/Introduce/Overview.md)安装 Agent、管理 Proxy 和插件；旧版只保留监控平台所需的后端。 |
| IT 服务管理中心 | ITSM 2.7（`bk_itsm`） | 基础 SaaS 使用[IT 服务管理中心 4.11](../../AITSM/4.11/UserGuide/Introduce/README.md)（`cw_aitsm`），处理权限中心 4.0 和 API 网关的审批。 |
| 监控日志套餐 | 监控平台 3.9、日志平台 4.7；BKBase 文档对应 3.10 | 监控和日志平台均对应 8.0；[部署监控日志套餐](install-co-suite.md)时，先部署 BCS 和 BKBase 4.0，新增指标链路使用 VictoriaMetrics。 |
| 内置数据库与账号 | 默认使用 MySQL 8.0、MongoDB 4.4，平台管理员使用固定登录名 | 默认使用 MySQL 8.4、MongoDB 7.0；部署时分别生成平台管理员和服务虚拟用户的登录名。 |
| 基础 SaaS 安装 | 后台与 SaaS 分阶段部署，可按需准备 PaaS 运行时 | 快装只装基础后台；部署基础 SaaS 前须[下载并上传全部 PaaS 运行时](paas-upload-runtimes.md)，再用独立 SaaS 脚本发布。 |

其他配套产品的文档版本也有调整，例如[开发者中心](../../PaaS/1.8/UserGuide/Overview/README.md) `1.5 → 1.8`、API 网关 `1.17 → 1.25`、作业平台 `3.9 → 3.12`、容器管理平台 `1.29 → 1.31`、标准运维 `3.33 → 3.35`、流程引擎 `1.8 → 1.12`。AIDev 和 BKFara 作为 [AIOps 套餐](#aiops-suite)按需部署，不随基础套餐安装。

蓝鲸产品的版本号用于查阅对应的产品文档，不是 Helm Chart 或镜像标签。部署请使用配套发布包。部署配置和默认行为见 [7.3 特性](features.md)，产品功能变化见[版本日志](../../VersionLog/7.3/v73.md)。

## 部署前须知

<!-- TODO(发布前): 切换为正式的 bkdl-7.3-stable.sh 后，更新本页的制品来源说明和部署顺序。 -->

- 当前使用内部 devel 通道的 7.3 制品进行部署验证，不是正式发布包。各章节按需下载物料，7.3 发行版的下载命令直接使用 `latest`。
- 蓝鲸后台与存储组件以 Kubernetes 工作负载运行，使用 Helmfile 分组安装。本文未特别说明时，命令均在 Linux 中控机执行；需要登录工作节点的步骤会单独标明。
- 基础后台装好后先验证蓝鲸桌面能正常登录，再部署基础 SaaS。需要采集主机或容器数据时，应先验证对应节点已上线。
- 开始前确定集群、平台域名、入口、存储类和制品库访问方式。快速安装和分步安装是两种后台安装方式，任选其一，不要对已部署的环境再执行快速安装。

## 部署顺序

1. **准备环境。** 先核对[资源及环境要求](prepare.md)，完成[中控机准备](prepare-bkctrl.md)，再按实际情况选择 Kubernetes 集群来源：
   - 已有符合要求的 Kubernetes 集群，可[导入现有集群](get-k8s-import-kubeconfig.md)，无需重建。
   - 需要新建集群，可选用蓝鲸提供的 [bcs-ops](get-k8s-create-bcsops.md)，也可[使用腾讯云 TKE 集群](get-k8s-purchase-tke.md)。

   集群就绪后，从中控机确认可以管理目标集群，并确认平台域名、入口和[默认存储类](storage-services.md#prepare-storageclass)可用。
2. **部署基础后台。** 先[下载并完整解压社区版后台部署包](custom-values.md#download-backend)，再选择[分步部署](custom-values.md)或运行包内的[快速部署脚本](install-bkce.md)。快速部署按以下顺序执行：
   1. 核对已解包的部署文件，准备配置和 GSE 证书。然后生成并校验部署凭据，配置平台入口和集群内 DNS，准备开发者中心使用的 Kubernetes 服务账号。
   2. [部署基础存储服务](storage-services.md)。
   3. 部署第一批（`seq=first`）：制品库、认证服务和 API 网关。
   4. 部署第二批（`seq=second`）：权限中心 4.0、应用凭据管理、蓝鲸桌面和用户管理。随后创建平台内部调用所用的服务身份，将 `bkapigateway.iamV4Enabled` 设为 `true` 以启用 API 网关与权限中心 4.0 的对接，并重新部署网关。
   5. 部署第三批（`seq=third`）：管控平台、配置平台后台、开发者中心及其配套组件。等待配置平台初始化任务完成后，部署第四批（`seq=fourth`）：作业平台。
   6. 初始化平台管理员并授权。脚本完成后，按[用户侧 DNS 配置](manual-install-bkce.md#hosts-in-user-pc)配置域名解析，再登录蓝鲸桌面验证。
3. **部署基础 SaaS。** 先[确认工作节点能拉取 SaaS 镜像](saas-node-pull-images.md)，并[下载和上传全部 PaaS 运行时](paas-upload-runtimes.md)，再按 [SaaS 部署指南](manual-install-saas.md)依次部署配置平台 SaaS、标准运维和 IT 服务管理中心。随后初始化审批资源、授权并添加桌面入口。
4. **部署节点管理并安装 Agent。** 按[节点管理指南](config-nodeman.md)部署节点管理、准备物料和配置接入，再到目标主机安装 Agent 并确认上线。

完成基础套餐后，按需部署[基础可选组件](#optional-base-components)、[扩展产品](#optional-products)和 [AIOps 套餐](#aiops-suite)。安装监控日志套餐前，先部署容器管理平台。

## 基础套餐包含哪些产品

| 安装阶段 | 产品或组件 | 用途 |
| --- | --- | --- |
| [基础后台](install-bkce.md) | 制品库 | 存储和分发容器镜像、应用运行时等部署制品。 |
| 基础后台 | API 网关 | 托管和发布 API，并对 API 调用执行认证和访问控制。 |
| 基础后台 | 权限中心 4.0 | 集中管理各产品的权限申请、审批与授权。 |
| 基础后台 | 蓝鲸桌面 | 登录后的统一入口，用于打开已部署的蓝鲸产品和应用。 |
| 基础后台 | 用户管理 | 维护用户、组织架构和用户目录，配置登录方式。 |
| 基础后台 | 管控平台（GSE） | 为其他产品提供主机指令执行、文件传输和采集数据上报的通道。 |
| 基础后台 | 配置平台（CMDB）后台 | 存储主机、业务拓扑等配置数据，并为其他产品提供查询接口。 |
| 基础后台 | 开发者中心（PaaS） | 创建、部署和管理蓝鲸应用。 |
| 基础后台 | 作业平台（JOB） | 在目标主机上批量执行脚本、分发文件，也可编排作业并定时执行。 |
| [基础 SaaS](manual-install-saas.md) | 配置平台 SaaS | 配置平台（CMDB）的前端，调用 CMDB 后台接口，提供主机、资源池和业务拓扑的管理界面。 |
| 基础 SaaS | 标准运维（SOPS） | 在页面上编排并执行跨系统的运维流程。 |
| 基础 SaaS | IT 服务管理中心 | 通过工单和审批流程处理服务请求、事件、问题和变更。 |
| [节点管理与 Agent](config-nodeman.md) | 节点管理 | 将主机纳入管控，集中安装和管理 GSE Agent、Proxy 及采集插件。 |
| 节点管理与 Agent | GSE Agent | 安装在目标主机上，接收并执行管控指令，传输文件和采集数据。 |

`setup_bkce7.sh -i base` 只安装基础后台，并用随机生成的登录名和初始密码初始化管理员，无需输入账号信息。基础 SaaS、节点管理和 Agent 仍需按不同阶段分别部署。

## <a id="optional-base-components"></a>基础可选组件

- [消息通知中心（`bk_notice`）](install-notice.md)：用于展示站内公告和个人消息，可按需开启各产品消息通知。
- [消息通知渠道（`bk-cmsi`）](install-notice-channel.md)：用于发送邮件、短信、语音或企业微信消息；部署后配置实际使用的渠道。
- [服务配置中心（BSCP）](install-bscp.md)：集中管理和发布文件型及键值型业务配置。
- [流程引擎服务（BKFlow）](install-flowengine.md)：提供通用流程编排能力，部署 BKFara 前需先部署并使用。

## <a id="optional-products"></a>扩展产品

| 扩展产品 | 部署入口 |
| --- | --- |
| 容器管理平台（BCS） | [部署容器管理平台](install-bcs.md) |
| 监控日志套餐：运维基础计算平台（BKBase）、监控平台、日志平台 | [部署监控日志套餐](install-co-suite.md) |
| 蓝鲸图表平台（BKVision） | [部署蓝鲸图表平台](install-bkvision.md) |

## <a id="aiops-suite"></a>AIOps 套餐

AIOps 套餐包含 AI 开发助手（AIDev）和分析处置平台（BKFara），按需部署，不包含在基础套餐中。部署 BKFara 前，先部署并验证 AIDev，并确认[流程引擎服务](install-flowengine.md)、配置平台和[监控平台](install-co-suite.md)可用。

| 套餐产品 | 部署入口 |
| --- | --- |
| AI 开发助手（AIDev） | [部署 AI 开发助手](install-bkaidev.md) |
| 分析处置平台（BKFara） | [部署分析处置平台](install-bkfara.md) |

> **7.3 文档首批覆盖范围说明**：本手册当前覆盖基础套餐、基础可选组件（消息通知中心/渠道、BSCP、BKFlow）、BCS、监控日志套餐（含 BKBase v4）、AIOps 套餐（AIDev、BKFara）及蓝鲸图表平台（BKVision）。持续集成套餐（BK-CI / CodeCC）、运维开发平台（LessCode）、API 自动化测试（apicheck）等暂未包含在当前 7.3 首批部署手册中。

## 部署后维护

[维护手册](maintenance.md)待补充。遇到部署报错，可按失败阶段查看[问题案例](troubles.md)。

