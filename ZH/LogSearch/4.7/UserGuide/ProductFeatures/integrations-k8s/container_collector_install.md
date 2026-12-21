# 容器日志采集器安装

## 通过BCS容器管理平台安装

打开容器管理平台:

部署管理-->Chart列表-->公共仓库-->搜索bk-log-collector→部署bk-log-collector

![](media/90762655.png)

部署配置选项：  
名称：bk-log-collector  
版本：建议安装最新版本，如：0.0.16

所属集群：选择业务的集群

命名空间：kube-system

![](media/90762654.png)

接着在 Release 页面就能看到采集器已经部署了，正常代表部署成功。

![](media/2003821.png)
