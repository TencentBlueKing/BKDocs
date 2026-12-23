# 问题案例概述

这里收录蓝鲸社区版 7.3 全新部署中实际遇到的问题。先按失败阶段和报错定位案例，再对照其中的排查步骤和恢复判据。正常安装请按[部署指南](index.md)进行，不需要预先执行案例中的修复操作。

## 基础后台与节点管理

以下为部署基础后台和节点管理 3.0 阶段的常见故障与恢复入口（独立排查案例页将持续补充）：

- [制品库共享单节点读写卷出现 `Multi-Attach`](storage-services.md#bkrepo-rwo)：固定挂载同一 `ReadWriteOnce` 云盘的制品库组件到同一节点。
- [API 网关同步 Job 未完成导致权限中心或后续请求返回 `401`](manual-install-bkce.md#first-layer)：按当前 release 清单核对并等待 `dashboard-post-migrate` 与 `sync-builtin-gateway` Job 完成。
- [开发者中心 `bkpaas3-apiserver-init-data` 初始化超时或失败](manual-install-bkce.md#deploy-bkpaas)：按 Pod 创建时间定位最新尝试日志，核对 `ensure-smart-image` 与制品库连通性。
- [节点管理 3.0 丢失或需找回已注册的 GSE 消息槽](config-nodeman.md#recover-gse-slot)：从本地配置或 GSE ZooKeeper 只读查回原槽位 ID 和 token，不要重复注册。

## SaaS 部署

- [首次发布 SaaS 时拉取镜像失败](troubles/deploy-saas.md#saas-image-pull)：检查镜像仓库和令牌服务的节点侧解析，以及容器运行时的仓库协议。
- [标准运维 `pipeline` 首发未达到最小可用性](troubles/deploy-saas.md#sops-pipeline-minimum-availability)：区分 Kubernetes 工作负载就绪和开发者中心发布成功。
- [IT 服务管理中心初始化审批时报 `403 APP_NO_PERMISSION`](troubles/deploy-saas.md#aitsm-approval-permission)：按调用应用和实际失败资源补齐授权。
- [流程引擎已导入但配置第一个模块失败](troubles/deploy-saas.md#flow-engine-reserved-env)：核对平台保留变量和模块间令牌。
- [同一标签的副本运行了不同内容](troubles/deploy-saas.md#saas-cached-image)：按容器比对镜像摘要与拉取策略。

## 监控日志套餐部署

- [Doris BE 提示 `vm.max_map_count` 不足](troubles/deploy-monitor-suite.md#doris-max-map-count)：初始化容器已结束，但节点内核参数可能没有写入。
- [BKBase Webserver 因入口协议不一致启动失败](troubles/deploy-monitor-suite.md#bkbase-webserver-scheme)：核对渲染后的登录、网关、IAM 地址与实际入口协议。

提交问题时，建议提供部署版本、失败阶段、命名空间、资源名称及相关报错。请先移除日志或配置中的密码、令牌和应用密钥。
