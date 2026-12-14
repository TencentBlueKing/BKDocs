---
docid: 4007992119
title: KAFKA集群扩容
synced_at: 2026-05-09 11:12:30
---

# KAFKA集群扩容

## 功能简介
本文介绍Kafka的broker的扩容步骤

## 前置条件

- 扩容机器已经安装GSE Agent进程
- 一个已经部署的Kafka集群

## 操作路径
1. 打开【Kafka】集群管理页面，找到要扩容的集群，点击【扩容】按钮
![image.png](../../../_images/22931835.png)

2. 选择【资源池自动匹配】
填写容量，这里容量随意填个数值。
选择规格，以及要扩容的数量，点击【提交】
![image.png](../../../_images/22931881.png)

::: info 特别说明
这里扩容完成后，是不会自动均衡数据的。
如果需要均衡，请执行kafka-reassign-partitions.sh等工具来做。
:::
