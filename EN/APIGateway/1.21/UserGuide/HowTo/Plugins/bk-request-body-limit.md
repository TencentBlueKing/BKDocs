# Request Body Size Limit

## Gateway Version

bk-apigateway >= 1.18

## Background

The BlueKing shared gateway limits the request body size to 40MB by default. In certain scenarios, users may need to restrict the request body size of an interface to a smaller value.

## Steps

### Select a Resource

Create a new [Limit Request Body Size] plugin on the resource.

Entry: [Resource Management] - [Resource Configuration] - Find the resource - Click the plugin name or plugin count - [Add Plugin]

![image.png](./media/bk-request-body-limit-01.png)

### Configure the [Limit Request Body Size] Plugin

![image.png](./media/bk-request-body-limit-02.png)

### Verify that It Takes Effect

- If the plugin is created on an environment, it takes effect immediately.
- If the plugin is created on a resource, a resource version must be generated and published to the target environment.
