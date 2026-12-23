# 问题案例概述

这里收录蓝鲸社区版 7.3 全新部署中实际遇到的问题。先按失败阶段和报错定位案例，再对照其中的排查步骤和恢复判据。正常安装请按[部署指南](index.md)进行，不需要预先执行案例中的修复操作。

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
