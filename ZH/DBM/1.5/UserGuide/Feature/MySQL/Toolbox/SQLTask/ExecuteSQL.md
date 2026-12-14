---
docid: 4007993550
title: 变更SQL执行
synced_at: 2026-05-09 10:13:46
---

# 变更SQL执行

## 变更SQL执行


**功能简介**：

本文介绍如何对在DBM平台部署的MySQL集群执行SQL变更语句

**应用场景**：
创建DB、变更表结构、更新表数据等

**前置条件** ：

无

**单据参数说明（带\*必填）**：

| **参数名称** | **参数说明** | **备注** |
| --- | --- | --- |
| 目标集群\* | 选择对应变更的DB集群 | 如果单据是多DB集群共同执行场景，可以多选 |
| 目标DB\* | 选择SQL变更的业务DB/忽略DB/执行SQL | 如果SQL变更内容是create database 或者是多库变更，则选择系统库test， 执行SQL可以执行手输和导入文件场景 |
| 字符集\* | 访问DB的字符集配置 | 默认是default，default是采用实例的字符集配置|
| 执行前备份 | 提供变更前生成备份单据接口 | |
| 执行模式\* |  提供手动执行场景/定时执行场景 | |

**操作示例**

比如给test789的DB集群创建test_database_2 的业务库：

A：选择【SQL任务】->【变更SQL执行】，根据需求填写SQL变更单据
![image.png](../../../../../_images/23002069.png)
B：点击【模拟执行】，则会拿提交的SQL语句和目标实例的表结构SQL文件进行模拟执行，看结果是否执行正常。
![enter image description here](../../../../../_images/1844564.png)
C：如果模拟执行正常，则系统会自动提单到审核环节；
![enter image description here](../../../../../_images/1844586.png)
如果模拟执行失败，则需要人为确认是否继续提单。
![enter image description here](../../../../../_images/1847299.png)
D：SQL单据确认提交后，根据选择单据会进入人工确认，或者定时执行（截图是人工确认执行示例）
![image.4.png](../../../../../_images/28618792.png)
![enter image description here](../../../../../_images/2178697.png)
![enter image description here](../../../../../_images/1844598.png)
