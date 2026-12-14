# 为应用开通 MySQL 访问

## 目标

让一个应用通过固定账号和来源 IP 访问已有 MySQL 集群。

## 前置条件

- 目标集群已部署，并且能在集群列表中打开。
- 操作人具备 MySQL 授权权限。
- 已经确定账号名、需要访问的库表、来源 IP。

## 流程

1. 在 [集群视图](../Feature/MySQL/Cluster/ClusterView.md) 中对目标集群执行「获取访问方式」，确认域名。
2. 打开 [授权规则](../Feature/MySQL/Privilege/AuthorizationRule.md)。没有账号时先建账号；已有账号则新增或复用授权规则。
3. 把应用所在 IP 写入授权白名单，并将授权规则应用到目标集群。
4. 用 [权限查询](../Feature/MySQL/Privilege/PrivilegeQuery.md) 核对这个账号在目标集群上的权限。
5. 应用使用访问方式中的域名、账号自行保管的密码连接。

同一业务下相同用户名共用一个密码。密码创建后不能从平台再查出来。
