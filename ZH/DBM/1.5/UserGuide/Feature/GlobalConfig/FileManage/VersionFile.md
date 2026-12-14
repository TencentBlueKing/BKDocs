---
docid: 4007993810
title: 版本文件
synced_at: 2026-05-09 11:20:56
---

# 版本文件

版本文件 是对平台安装 DB 组件需要的安装介质进行管理

每种不同的 DB 类型 会有不同的介质，比如 MySQL 除了有 MySQL  安装包，还有备份程序、监控程序、校验程序等，在这些程序需要更新的时候，请在【版本文件】管理这里进行上传。

![enter image description here](../../../../_images/1848005.png)

## 更新版本文件
比如更新 mysql dbactuator 任务执行器：
![enter image description here](../../../../_images/1848013.png)

更新之后，后续的集群部署会自动使用新的版本文件

## 各 DB 介质文件说明

### MySQL
- MySQL
  mysql 安装包，可以上传不同的版本。注意上传全新的版本，是需要平台配套能力提供，比如新建 MySQL-9.0，对应的配置、周边组件可能也需要更新。
  这里上层一般是对介质包的小版本更新
- MySQL-Proxy
 mysql HA 架构的 mysql-proxy 接入层
- 任务执行器
 dbactuator，mysql 任务的原子命令
 ```
 ./dbactuator mysql --help
MySQL Operation Command Line Interface

Usage:
  dbactuator mysql [mysql operation] [flags]
  dbactuator mysql [command]

Available Commands:
  backup-database-table    备库库表
  backup-truncate-database 备份清档库
  change-master            建立主从关系
  clean-mysql              清空实例
  clear-inst-config        清理实例级别的周边配置
  clone-client-grant       克隆客户端权限
  deploy                   部署MySQL实例
  deploy-dbbackup          部署GO版本备份程序
  deploy-mysql-crond       部署 mysql-crond
  deploy-rotatebinlog      部署 rotate_binlog
  find-local-backup        查找本地备份
  flashback-binlog         导入binlog
  full-backup              全库备份
  grant-repl               新增repl账户
  import-partitionsql      分区
  import-sqlfile           SQL导入
  install-checksum         安装mysql校验
  install-dbatoolkit       部署 rotate_binlog
  install-monitor          安装mysql监控
  mycnf-change             修改mysql配置
  mycnf-clone              克隆mysql配置
  parse-binlog-time        获取 binlog 起止时间
  pt-table-checksum        数据校验
  pt-table-sync            数据修复
  recover-binlog           导入binlog
  restore-dr               备份恢复
  semantic-check           运行语义检查
  semantic-dumpschema      运行导出表结构
  set-backend-toward-slave 切换Proxy后端指向Slave
  start                    启动MySQL实例
  uninstall                下架MySQL
 ```
- 备份工具
 mysql 逻辑和物理备份会覆盖工具
- 校验工具
 封装的 pt-table-checksum 主从一致性校验工具
- Binlog 滚动备份工具
  rotate binlog 以及增量备份的工具
- DBA 工具集
- MySQL 监控
 mysql 本地时间监控程序
- MySQL Crond
 mysql 本地定时任务管理程序

### Redis
类似MySQL

### ES
类似MySQL

### Kafka
类似MySQL

### HDFS
类似MySQL
