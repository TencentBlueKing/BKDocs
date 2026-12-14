---
docid: 4012489117
title: DNS域名指向CLB
synced_at: 2026-05-09 11:28:55
---

# DNS域名指向CLB

## 入口路径
数据库管理-->Redis集群管理-->DNS域名指向CLB
![image.png](../../../../_images/23144245.png)


## 前置条件
集群必须先启用CLB功能，才可以开启DNS域名指向CLB

## DNS域名指向CLB功能
启用此功能，业务无需更改原域名，也可以实现负载均衡
CLB功能参考：https://cloud.tencent.com/document/product/214/524
**集群域名 -> CLB ip -> proxy ips， CLB域名-> CLB ip -> proxy ips;**

## 启用DNS域名指向CLB

![image.png](../../../../_images/23144591.png)

## 单据执行
![image.png](../../../../_images/23144765.png)

## 执行成功
![image.png](../../../../_images/23145230.png)

## 执行失败
![image.png](../../../../_images/23145260.png)
```
失败后可以自助查看日志，或者联系dba处理
```