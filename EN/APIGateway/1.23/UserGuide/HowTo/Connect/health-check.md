# Health Check

> The API Gateway console does not currently expose a health-check configuration entry.

Health checks allow requests to be proxied to healthy upstream nodes when a node fails or is migrated, minimizing service unavailability.

BlueKing Shared Gateway supports the complete [Apache APISIX health-check functionality](https://apisix.apache.org/docs/apisix/tutorials/health-check/).

## Concepts

### Active health checks

With active health checks, APISIX uses a configured probe type to actively check whether upstream nodes are available. APISIX supports HTTP, HTTPS, and TCP probes.

If N consecutive probes sent to a healthy node A fail, depending on the configured thresholds, the node is marked unhealthy. The APISIX load balancer then ignores the node, so it no longer receives requests. If M consecutive probes to an unhealthy node succeed, the node is marked healthy again and can receive proxied requests.

### Passive health checks

With passive health checks, APISIX determines whether an upstream node is healthy from the responses to requests forwarded to that node. Passive checks do not generate extra probes, but they cannot detect a failed node before traffic reaches it, so some requests may fail.

If N consecutive requests to a healthy node A are considered failures, depending on the configured thresholds, the node is marked unhealthy.

> Note: Because unhealthy nodes no longer receive requests, passive health checks alone cannot mark them healthy again. In most cases, configure passive checks together with active checks.

## Usage

Open the backend service editor and select **Advanced Settings > Health Check**.

### Prerequisite

Health checks can be enabled only when the backend service has multiple addresses.

![Health checks can be configured when the backend service has multiple addresses](./media/health-check-01.png)

### Configuration

- For an HTTP backend address, select the `http` or `tcp` check type.
- For an HTTPS backend address, select the `https` or `tcp` check type.
- For details about each field, see [Apache APISIX Health Check](https://apisix.apache.org/docs/apisix/tutorials/health-check/).

> Note: If you configure passive health checks, you must also configure active health checks.

![Active health-check configuration](./media/health-check-02.png)

![Passive health-check configuration](./media/health-check-03.png)
