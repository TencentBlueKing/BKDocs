---
docid: 4007992133
title: KAFKA集群缩容
synced_at: 2026-05-09 11:14:00
---

# KAFKA集群缩容

 
## 功能简介
本文介绍Kafka集群的缩容步骤

## 操作路径
kafka缩容有两种方式：
1. 打开Kafka集群管理页面，找到要缩容的集群，点击【缩容】按钮，
  填写要缩容的容量，系统会自动匹配出要缩容的节点。

![enter image description here](../../../_images/1851923.png)

![image.png](../../../_images/22935421.png)

2. 点开【节点列表】视图，勾选要缩容的节点，点击缩容。
  系统会自动填写缩容信息
![image.png](../../../_images/22935478.png)
![image.png](../../../_images/22935567.png)

## 缩容流程解析
完整缩容流程图：
![完整缩容流程图](../../../_images/22936661.png)
关键步骤说明：
1. 数据搬迁。将缩容节点的数据往剩余节点搬迁。
数据搬迁调用的是`kafka-reassign-partitions.sh`脚本。首先会生成执行计划文件，路径为`/data/kafkaenv/plan.json`。然后，执行搬迁。这里搬迁的限制的速度30MB/s。如果需要增加搬迁的速度，需要上机器重新执行该搬迁计划。点开【数据搬迁】的flow，可以找到执行搬迁计划的命令。如下图所示：
![image.png](../../../_images/22937303.png)
假设要将搬迁速度调整为100MB/s，则执行
```
/data/kafkaenv/kafka/bin/kafka-reassign-partitions.sh --zookeeper zkip:2181 --reassignment-json-file /data/kafkaenv/plan.json --throttle 100000000 --execute
```
2. 检查数据搬迁进度
检查搬迁进度，调用的是`kafka-reassign-partitions.sh --verify`。
当该命令的执行结果输出为空时，表示数据搬迁完成。
检查会每隔5分钟执行一次，如果过了24小时，数据还没有搬迁完成，flow会失败。这时可以执行重试。
![image.png](../../../_images/22938109.png)
