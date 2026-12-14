# 常见问题

## 1. 标准运维插件支持接入企业内部 IT 系统吗？

支持。可以通过蓝鲸第三方插件体系接入并在流程编排中直接使用，或参考[标准插件开发](../Appendix/Django.md)进行内置插件扩展。

## 2. 点击开始执行任务后报错 `node(...) does not exist, may not have been executed`，且任务列表显示状态为「未知」，可能是什么原因？

标准运维执行引擎依赖于 RabbitMQ 消息队列及 `pipeline` 模块的 Celery Worker 进程。请确认 RabbitMQ 服务与各 Celery Worker 进程运行正常，并检查对应 Worker 日志排查消费异常。

## 3. 任务可以启动，但插件节点报错 `TypeError: int() argument must be a string or a number, not 'NoneType'`，可能是什么原因？

标准运维任务执行状态与插件输入输出缓存依赖 Redis 服务。请参考[部署与初始化指南](../../Operation/InstallationGuide/Environment.md)，确认 Redis 增强服务及环境变量配置正常后重新部署。
