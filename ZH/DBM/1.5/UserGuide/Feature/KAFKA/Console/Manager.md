---
docid: 4007992644
title: KAFKA manager
synced_at: 2026-05-09 11:25:00
---

# KAFKA manager

## 功能简介
本文介绍Kafka集群管理。
该功能会跳转到集群专属的Kafka Manager

## 操作路径 
1. 打开Kafka集群管理页面，找到对应的集群，点击【管理】，如图所示
![image.png](../../../../_images/22956847.png)
2. 在弹出的页面输入账号密码，账号密码在dbm的页面上查询，点击【获取访问方式】查询。
![image.png](../../../../_images/22938512.png)
3. 点击集群名称的链接，会跳转到集群视图，展示包括topic到数量、broker数量
![image.png](../../../../_images/22956903.png)
![image.png](../../../../_images/22956931.png)

## cmk使用说明

#### 创建topic
1. 点击Topic拦，在下拉菜单点击【Create】
![image.png](../../../../_images/22956955.png)
2. 在弹出的页面输入topic的名称，分区数量，副本数量。点击【Create】
如果需配置其他参数，在下面的输入框按需填入即可
![image.png](../../../../_images/22941048.png)
#### 修改topic配置
1. 进入到topic列表后，点击要修改配置的topic
例如，这里要修改的topics是dba-test
![image.png](../../../../_images/22957109.png)
![image.png](../../../../_images/22957131.png)
2. 增加分片数
![image.png](../../../../_images/22941320.png)
3. 修改topic的配置项
![image.png](../../../../_images/22957148.png)
4. 删除topic
![image.png](../../../../_images/22941344.png)
#### 查看消费者组的实时进度
1. 点击上方标签栏的【 Consumers】
![image.png](../../../../_images/22957192.png)
可以看到消费者组及其正在消费的topic，同时可以看到当前的lag
![image.png](../../../../_images/22957226.png)
点击消费者组，可以看到更详细的信息
包括topic各个分区的消费进度，以及消费来源
![image.png](../../../../_images/22957282.png)
![image.png](../../../../_images/22941466.png)
![image.png](../../../../_images/22941485.png)


更多cmk的使用说明，请参考
https://github.com/yahoo/CMAK
