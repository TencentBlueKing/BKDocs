# bk-mock

## Gateway Version

bk-apigateway >= 1.15.x

## Background

For certain interfaces that return a fixed response body, or during the integration phase before the backend has gone live, you can mock the response body of the corresponding interface.

When a caller sends a request to this gateway API, the response configured in the mocking plugin will be returned directly, and the request will not be forwarded to the backend service.

## Steps

### Select a Resource

Create a new [mocking] plugin on the resource.

Entry: [Resource Management] - [Resource Configuration] - Find the resource - Click the plugin name or plugin count - [Add Plugin]

![image.png](./media/bk-mock-01.png)

### Configure the [mocking] Plugin

- Response status code: A valid HTTP status code.
- Response body: The corresponding response body.
- Response headers: The corresponding response headers.

![image.png](./media/bk-mock-02.png)

### Verify that It Takes Effect

A resource version must be generated and published to the target environment.

Then use [Online Debugging] or a tool to send a request to this API, and confirm whether the response matches what is configured in the [mocking] plugin.
