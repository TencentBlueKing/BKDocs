# Response Rewrite

## Gateway Version

bk-apigateway >= 1.16.x

## Background

In certain scenarios, it is necessary to modify the response body.

It is recommended to refer to the official documentation of the apisix plugin [plugin: response-rewrite](https://apisix.apache.org/docs/apisix/3.13/plugins/response-rewrite/) for more configuration details. (Only a subset of fields are exposed for configuration.)

## Steps

### Select a Resource

Create a new [Response Rewrite] plugin on the resource.

Entry: [Resource Management] - [Resource Configuration] - Find the resource - Click the plugin name or plugin count - [Add Plugin]

![image.png](./media/response-rewrite-01.png)

### Configure the Plugin

![image.png](./media/response-rewrite-02.png)

### Effect

![image.png](./media/response-rewrite-03.png)

![image.png](./media/response-rewrite-04.png)

## Practical Use Cases

### 1. Using response-rewrite to Support Streaming

If the interface needs to support:

- [WebSocket support](../Connect/support-websocket.md)

If the called backend service interface is under your control, you can support streaming by modifying the response headers.

client <- nginx <- [X-Accel-Buffering:no] apisix <- [X-Accel-Buffering:no] backend service

1. Add the following response headers to the corresponding backend service interface:

   X-Accel-Buffering: no

   Cache-Control: no-store [Optional, but recommended to add together]

2. Add the `response-rewrite` plugin to the corresponding interface in the BlueKing API Gateway. Add the `X-Accel-Buffering: no` and `Cache-Control: no-store` headers to the response returned to the ingress nginx.

![image.png](./media/response-rewrite-05.png)

Related documentation: [nginx: X-Accel-Buffering](https://nginx.org/en/docs/http/ngx_http_proxy_module.html#proxy_ignore_headers)
