---
docid: 4019521943
title: 常见问题解答
synced_at: 2026-05-09 11:29:00
---

# 常见问题解答

### 1、kafka支持SASL_SSL(加密+认证)、PLAINTEXT(网络传输不加密)鉴权吗

使用SASL_PLAINTEXT(明文认证) +SCRAM-SHA-512，不支持SASL_SSL跟PLAINTEXT


### 2、kafka集群部署规模参考

新建 kafka 集群，业务方需提供预估的入流量（假如为 A）Gib/s、出流量（假如为 B）Gib/s。以部署机器为 IT5.4XLARGE64 为例，单机内网带宽能力（出+入）为 6Gib/s。

假如数据写2份：此时Kafka集群broker的总流量=生产+同步+消费，同步=生产*2。 (A*3+B)/6 ，另需要1.5-2倍的集群容量冗余

假如数据写3份：此时Kafka集群broker的总流量=生产+同步+消费，同步=生产*4。 (A*5+B)/6 ，另需要1.5-2倍的集群容量冗余


### 3、kafka 2.4.bkbase相比2.4.0做了哪些定制化改造

只修改了 Log append time

###   
### 4.kafka部署集群，对于不同的使用场景(日志、实时消息流)等，Broker 节点应该如何选择，容量如何评估，例如2台100GB的broker，如果写两份，大概能存多少数据

日志场景一般选择本地盘机型

