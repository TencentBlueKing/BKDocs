---
docid: 4014591606
title: Webconsole
synced_at: 2026-05-09 11:46:11
---

# Webconsole

#  1.功能介绍

webconsole是平台提供集群数据查询的快速入口，方便用户查询集群的数据，提高工作效率，注意只允许执行查询类的命令。

# 2. 前置条件

用户查询需要有对应webconsole权限。

# 3. 单据参数说明

无。

# 4. 操作说明

## 4.1 操作步骤

进入到Redis工具箱，选择webconsole，选择链接集群，连接成功后即可执行查询命令。

![image.png](../../../../../_images/30630953.png)

 

## 4.2 操作示例

从redis集群中查询key：“testkey”。

1. 可以先查询key的数据类型；
2. 根据key的数据类型执行相应的查询命令。

- string数据类型

![image.png](../../../../../_images/30631782.png)

 

- hash数据类型

![image.png](../../../../../_images/30631928.png)

 

- list数据类型

![image.png](../../../../../_images/30632059.png)

 

- set数据类型

![image.png](../../../../../_images/30632158.png)

 

- zset数据类型

![image.png](../../../../../_images/30632240.png)

 