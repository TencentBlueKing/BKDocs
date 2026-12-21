# Windows Event Log 接入

蓝鲸日志平台-支持采集windows event log啦~

下面简单介绍下如何接入针对windows event log类型的日志采集功能

下文介绍如何接入 Windows Event Log 日志采集功能并创建事件监控。

- 蓝鲸主页：前往蓝鲸平台

- 日志平台：前往蓝鲸日志平台

- 节点管理：前往蓝鲸节点管理平台

- 流程管理：前往蓝鲸流程服务平台（ITSM）

## 操作步骤
前置步骤：  
①首先到蓝鲸节点管理平台上安装采集器 bkunifylogbeat

前往蓝鲸节点管理平台：

![](media/90762630.jpg)

点击下一步

![](media/90762631.jpg)

点击下一步

![](media/90762628.jpg)

点击立即执行

![](media/90762619.jpg)

开始安装插件

![](media/90762626.jpg)

确认插件安装结果

![](media/90762625.jpg)

日志采集的接入：

按如下步骤填写相关信息即可

![](media/90762633.jpg)

下一步采集下发

![](media/90762613.jpg)

采集运行下发状态成功后，点击下一步

![](media/90762632.jpg)

日志平台下发采集策略到目标机，此时再次从日志采集列表找到未完成接入的采集任务列表

![](media/90762621.jpg)

可以根据采集的日志格式进行字段清洗

![](media/90762629.jpg)

设置存储相关信息，此处选择存储集群时，如果业务有独立的存储集群，可在此处选择该集群。

![](media/90762614.jpg)

日志脱敏步骤，此步骤可以跳过

![](media/90762615.jpg)

完成接入

![](media/90762616.jpg)

过一会儿就可以检索到日志啦

![](media/90762623.jpg)

# 附：常见window event ID信息，仅供大家参考

![](media/90762634.png)

# 另外，还可以到这个网站上输入eventid查询id具体含义

[Microsoft Learn - 需监视的 Windows 事件 ID 列表](https://learn.microsoft.com/zh-cn/windows-server/identity/ad-ds/plan/appendix-l--events-to-monitor)

![](media/90762618.png)
