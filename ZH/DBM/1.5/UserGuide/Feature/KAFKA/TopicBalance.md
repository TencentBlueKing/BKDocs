---
docid: 4015870609
title: Topic均衡
synced_at: 2026-05-09 11:26:30
---

# Topic均衡

## 介绍
Topic均衡，用于kafka集群的数据均衡，可以全局均衡，也可以指定topic均衡。
## 操作路径 
【...】->【Topic均衡】
![image.png](../../../_images/34235704.png)
## 使用说明
![image.3.png](../../../_images/34236862.png)
- Topic：填入需要均衡的topic，支持通配符。默认`*`表示全部的topic。aaa\*, \*bbb, a\*b\*这种都是支持的。
- 速率：单位 bytes/s。默认50000000，即50MB/s。
如果执行过程，需要修改速率，修改2个地方：
1. 修改当前执行topic的速率，查看dbactuaor的日志，找到类似这样的日志，修改下面的数字，然后再次执行。
```
data/kafkaenv/kafka/bin/kafka-reassign-partitions.sh --execute --reassignment-json-file reassign-__consumer_offsets.json --throttle 500000 --zookeeper
```
2. 修改`/data/install/dbactuator-xxx`目录下的
`throttle_rate.txt`文件，这样后面的topic就会以新的速率执行。
- Broker 列表: 需要分配的broker，默认全选。
