# 自定义指标-SDK PUSH上报

自定义指标上报，通过Prometheus SDK进行PUSH，类似Pushgateway的方式，只需要两步就可以完成

## 接入步骤

* 第一步：创建Token保证安全。 在监控平台上 ， 集成→ 自定义指标→选择Prometheus ，提交后就会创建好token 并且附带相应的文档说明。

* 第二步：加载SDK 应用Token。 将Token放到Header头或者URL参数中完成鉴权即可。

强烈建议token或者dataid这类配置的加载尽量使用配置化不要硬编码。

![](media/16613213624173.jpg)


## 查看数据

确认 SDK 推送请求成功后，打开数据源的「管理」页面，核对平台是否已发现指标和标签。返回自定义上报列表点击「可视化」，或在指标管理页点击「查看数据」。选择目标、标签和包含推送时间的查询范围，核对最新样本的时间和值。

![自定义指标操作列中的可视化和管理入口](../../assets/monitor-312/figures/custom-metric-visualize.png)


生成丰富的仪表盘 数据查询及可视化

![](media/16613213858987.jpg)


## 配置告警及管理

![](media/16613213974835.jpg)

## 各类SDK接入

[SDK接入说明](../../QuickStart/sdk_list.md)
