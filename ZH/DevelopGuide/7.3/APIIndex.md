## API 文档

### 一、API 概述

蓝鲸智云各产品将开放能力以 RESTful API 的形式接入 API 网关。详细的 API 信息以当前部署环境中的 API 网关文档为准，社区文档不再收录各产品的网关 API 明细。

V7.3 起，平台产品接口统一经 API 网关访问，不再提供 ESB 产品服务的更新与维护。

### 二、查看 API 文档

私有化部署环境中，可在 API 网关查看网关 API 文档和组件 API 文档。网关文档与当前部署版本、已接入网关和环境配置相关，请以实际部署环境为准。

访问入口：`apigw.{domain}/docs/api-docs`

![网关 API 文档](./media/api-docs.png)

API 网关自身的接口说明见 [蓝鲸 APIGateway API](../../APIGateway/1.25/APIDocs/README.md)，域名参考 `http://apigw.{domain}/docs/api-docs/bk-apigateway`。

### 三、调用说明

调用网关 API 前，需要准备蓝鲸应用身份和用户身份，详见 [调用网关 API](../../APIGateway/1.25/UserGuide/HowTo/call-gateway-api.md)。

如需通过命令行发现蓝鲸体系内公开 API，并支持跨网关调用，可使用 bkcli。
