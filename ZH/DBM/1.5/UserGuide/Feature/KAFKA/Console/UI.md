---
docid: 4015825238
title: KAFKA UI
synced_at: 2026-05-09 11:25:30
---

# KAFKA UI

## 介绍
UI for Apache Kafka 是一个免费的开源 Web 界面，用于监控和管理 Apache Kafka 集群。
 UI for Apache Kafka 是一个简单的工具，可以让你的数据流变得可观测，帮助你更快地发现和排查问题，并实现最佳性能。它轻量级的仪表盘让你可以轻松跟踪 Kafka 集群的关键指标——包括 Broker、Topic、分区、生产和消费等。相较于cmak，它的优势在于能够实时查看消息流。
 
 ## 访问路径
 ![image.png](../../../../_images/34032891.png)
 
 ## 界面总览
 ![Interface](https://github.com/provectus/kafka-ui/raw/master/documentation/images/Interface.gif)
 
 ## Topic操作
KafkaUI 让您可以轻松地在浏览器中通过几次单击创建topic，粘贴您自己的参数，并在列表中查看topic。
![Create Topic](https://github.com/provectus/kafka-ui/raw/master/documentation/images/Create_topic_kafka-ui.gif)
从连接器视图跳转到相应的topic，从topic跳转到消费者（来回），以实现更方便的导航。
![Connector_Topic_Consumer](https://github.com/provectus/kafka-ui/raw/master/documentation/images/Connector_Topic_Consumer.gif)

 
 ## 消息
 假设我们要为topic生成消息。借助 kafkaui，我们只需指定参数并在列表中查看消息，即可轻松地向 Kafka  topic发送或写入数据/消息。
 ![Produce Message](https://github.com/provectus/kafka-ui/raw/master/documentation/images/Create_message_kafka-ui.gif)
