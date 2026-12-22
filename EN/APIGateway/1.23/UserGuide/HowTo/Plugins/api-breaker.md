# API Breaker

## Gateway Version

bk-apigateway >= 1.15.x

## Background

In certain scenarios, when the upstream is in an unhealthy state, continuously incoming requests may cause the service to degrade until it crashes. In this case, we can configure the circuit breaker plugin to trigger a circuit break when unhealthy responses occur, thereby protecting the upstream service.

It is recommended to refer to the official documentation of the apisix plugin [api-breaker](https://apisix.apache.org/zh/docs/apisix/3.2/plugins/api-breaker/) for more configuration details.

## Steps

### Select a Resource

Create a new [Circuit Breaker] plugin on the resource.

Entry: [Resource Management] - [Resource Configuration] - Find the resource - Click the plugin name or plugin count - [Add Plugin]

![image.png](./media/api-breaker-01.png)

### Configure the [Circuit Breaker] Plugin

- Breaker response status code / Breaker response body / Breaker response headers: Configure the response information received by the caller when a circuit break occurs.
- Maximum breaker duration: Default is 300s. The first circuit break lasts 2 seconds; subsequent triggers will incrementally increase to 4s / 8s / 16s, up to the maximum breaker duration.
- Unhealthy status codes / Unhealthy count: What response is considered to indicate an unhealthy upstream service, and how many times it must occur to trigger a circuit break.
- Healthy status codes / Healthy count: What response is considered to indicate a healthy upstream service, and how many times it must occur to clear the circuit break.

![image.png](./media/api-breaker-02.png)

### Verify that It Takes Effect

- Continuously send requests.
- Actively make the backend service unavailable / have the backend interface return status codes related to circuit breaker unhealthy conditions.
- Observe the responses to confirm whether the circuit break has taken effect.
- Restore the backend service to healthy / have the interface return status codes related to circuit breaker healthy conditions.
- Confirm the circuit break has been cleared.

## Best Practices

1. Configure unhealthy status codes as [503, 504] and healthy status codes as [200, 201, 204].

## FAQ

### Maximum Duration of a Circuit Break

When the unhealthy state is triggered for the first time, the circuit break lasts 2 seconds.

After the circuit break duration expires, requests will be forwarded to the upstream service again. If the upstream continues to return `unhealthy.http_statuses` codes and the count reaches `unhealthy.failures` again, the circuit break lasts 4 seconds. This continues to double (2, 4, 8, 16, ...) until the preset `max_breaker_sec` value is reached.

### The Key for Circuit Breaking

Currently, the URI is used as the key for circuit breaker health/unhealthy counting.

This may lead to potential issues:

1. If the same URL has both GET and POST APIs, the circuit breaker counter is shared between the two APIs.

2. If the URL contains path parameters, the circuit breaker count is based on the rendered URL.

### Why Is the Circuit Break Not Triggered Immediately After the Threshold Is Reached?

Circuit breaking is at the instance level. Traffic is load-balanced across the 12 instances in the gateway production environment, meaning each instance must individually reach the threshold before the circuit break triggers and the backend completely stops receiving proxied requests.
