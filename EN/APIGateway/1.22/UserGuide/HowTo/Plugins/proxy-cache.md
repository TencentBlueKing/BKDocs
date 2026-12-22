# Proxy Cache

## Gateway Version

bk-apigateway >= 1.19.x

## Background

For certain interfaces where the backend performance is poor, you can consider enabling proxy caching. This will cache the corresponding interface at the gateway layer, and subsequent requests that hit the cache will be returned directly without being proxied to the backend service.

## Steps

### Select a Resource

Create a new [Circuit Breaker] plugin on the resource.

Entry: [Resource Management] - [Resource Configuration] - Find the resource - Click the plugin name or plugin count - [Add Plugin]

![image.png](./media/proxy-cache-01.png)

### Configure the [Proxy Cache] Plugin

![image.png](./media/proxy-cache-02.png)
