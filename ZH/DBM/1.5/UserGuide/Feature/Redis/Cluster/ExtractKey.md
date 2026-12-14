---
docid: 4007982819
title: 提取key
synced_at: 2026-05-09 11:19:34
---

# 提取key

# 1.  功能介绍

本文介绍如何通过DBM平台提取Redis集群里的key

# 2. 前置条件
提取key集群的key必须满足下列条件
- **需要鉴权**：是，需要拥有集群所属业务权限，以操作集群

# 3. 单据参数说明

|**参数** |**是否必填** |**参数说明** |**备注** |
| --- | --- | --- | --- |
|`包含key` |Yes |需要提取的key   |可使用通配符进行提取 |
|`排除key` |No |不需要提取的key |可使用通配符进行过滤 |


#### 注意事项
**1、包含key和排除key不能同时为空**
**2、可使用通配符和模式匹配（多个规则匹配）提取key**



| 规则 | 解释 |
| ------ | ------ |
| Key 或 Key* | 提取以Key开头的key，包括Key |
| *Key$ | 提取以Key结尾的key，包括Key |
| ^Key$ | 提取精确匹配的Key |
| * | 提取所有key |
| a\* <br>  b\* | 同时提取a开头的key和b开头的key |



# 4. 操作步骤

## 1、点击提取key
![enter image description here](../../../../_images/7018533.png)

```
如上图所示：
1、登陆DBM，选择数据库管理
2、选择集群/业务所在业务
3、点击Redis 集群管理
4、选择对应集群操作下的提取key
```
## 2、填写单据
![enter image description here](../../../../_images/7018536.png)

```
如上图所示：提取正则匹配*test*的所有key，但是不需要*test3*这类key
1、包含key:希望提取正则匹配*test*的所有key
2、排出key:在前面正则匹配的基础上排除掉*test3*这类key

```

# 5. 成功
![image.png](../../../../_images/23061735.png)

![image.png](../../../../_images/23061760.png)
```
如上图：
1、查看结果文件
2、可以点下载，或者选择多个批量打包下载
```

# 6. 失败
![enter image description here](../../../../_images/7018537.png)
![enter image description here](../../../../_images/7018538.png)

```
如图：
1、失败后可以自助查看日志，或者联系dba处理
```