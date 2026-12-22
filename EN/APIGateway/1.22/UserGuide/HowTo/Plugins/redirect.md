# Redirect

## Gateway Version

bk-apigateway >= 1.16.x

## Background

In certain scenarios, an interface has been taken offline or migrated, and it is necessary to configure existing interfaces to redirect to the new interface.

It is recommended to refer to the official documentation of the apisix plugin [plugin: redirect](https://apisix.apache.org/docs/apisix/3.13/plugins/redirect/) for more configuration details. (Only a subset of fields are exposed for configuration.)

## Steps

### Select a Resource

Create a new [Redirect] plugin on the resource.

Entry: [Resource Management] - [Resource Configuration] - Find the resource - Click the plugin name or plugin count - [Add Plugin]

![image.png](./media/redirect-01.png)

### Configure the Plugin

Only the redirect URI and response status code can be configured.

![image.png](./media/redirect-02.png)
