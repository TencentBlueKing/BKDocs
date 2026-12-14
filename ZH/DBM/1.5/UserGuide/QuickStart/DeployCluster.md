# 部署第一个集群

## 目标

用资源池中的主机部署一个新集群，并拿到可连接的访问入口。

## 准备工作

1. 已选择业务，并具备该数据库的部署权限。
2. 已有可用版本。部署 MySQL 时，业务下还要有可用模块。Redis、Kafka、ElasticSearch 不选择模块。

## 操作步骤

1. 打开「数据库管理 > 数据库部署 > 部署申请」。
2. 选择数据库类型和集群形态。MySQL 选择主从或单节点；Redis 选择集群或主从。
3. 选择规格和资源标签。部署 MySQL 时还要选择模块。页面展示匹配到的可用资源。
4. 提交单据。需要审批时，由业务 DBA 在「个人工作台 > 单据待办」中审批。
5. 审批通过后，在「单据中心」查看执行进度。执行失败时，从失败节点查看原因，处理后重试或终止。
6. 单据成功后，打开交付结果，使用其中的域名和账号连接集群。再到对应数据库的集群列表确认集群状态。

## 完成标志

集群列表中出现新集群，交付结果中的访问入口可以连接。

MySQL 的字段说明见 [MySQL 单节点部署](../Feature/MySQL/SingleDeploy.md) 和 [MySQL 高可用部署](../Feature/MySQL/HADeploy.md)。Redis 见 [Redis 集群部署](../Feature/Redis/Cluster/Deploy.md) 和 [Redis 主从全新部署](../Feature/Redis/Cluster/MasterSlaveDeploy/NewDeploy.md)。
