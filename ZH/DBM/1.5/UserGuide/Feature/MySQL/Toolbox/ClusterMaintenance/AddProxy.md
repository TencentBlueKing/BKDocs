---
docid: 4007993652
title: 添加proxy
synced_at: 2026-05-09 10:26:32
---

# 添加proxy

## 添加PROXY


**功能说明**：

本文介绍对DBM系统的DB集群添加proxy节点。可批量发起

**前置条件** ：

- 只支持高可用集群发起，同时有集群至少存在一个健康的proxy实例
- 部署集群的新机器必须满足的条件：
    - 部署好 GSE Agent 进程
    - 操作系统目前只支持 centos 7 以上
    - 同时机器至少有一块物理盘（不包括系统盘）来存储数据，同时通过 ext4/xfs 文件系统格式化，挂在到 /data 目录下。

**单据参数说明（带\*必填）：**

| **参数名称** | **参数说明** | **备注** |
| --- | --- | --- |
| 目标集群\* | 选择对应变更的DB集群 | |
| 新 Proxy 主机\* | 填入待添加的PROXY IP |只能填单个IP|


**操作示例**

A：根据需求填写添加proxy的单据。
![enter image description here](../../../../../_images/1852347.png)
B：相关审核人员审核完成后，单据则立马进入执行状态。
![enter image description here](../../../../../_images/1852355.png)
C：单据执行完成之后，验证proxy是否替换完成
![enter image description here](../../../../../_images/1852362.png)
