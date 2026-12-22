## Supported load balancing algorithms

Currently, the gateway supports the following load balancing algorithms when configuring the backend service:

- `roundrobin`: Round-robin
- `weight-roundrobin`: Weighted round-robin
- `chash`: Consistent hashing.
- `ewma`: Select the node with the smallest delay, refer to [EWMA_chart](https://en.wikipedia.org/wiki/EWMA_chart)
- `least_conn`: Select the node with the smallest `(active_conn + 1) / weight`. The concept of `active connection` here is the same as in NGINX, it is the connection currently being requested.

## Consistent hashing configuration

### hash_on = vars

When set to `vars`, `key` is a required parameter.

Currently supported NGINX built-in variables:

- `uri`
- `server_name`
- `server_addr`
- `request_uri`
- `remote_port`
- `remote_addr`
- `query_string`
- `host`
- `hostname`
- `arg_***`, where `arg_***` is the request parameter from the URL. For detailed information, please refer to the NGINX variable list.

### hash_on = header

When set to `header`, `key` is a required parameter.

Its value is the custom header name. For example, `content-type`.

### hash_on = cookie

When set to cookie, `key` is a required parameter.

Its value is the custom cookie name. For example, `bk_token`.

Please note that cookie name is case-sensitive. For example, x_foo and X_Foo represent different cookies.

## reference

- [apisix upstream](https://apisix.apache.org/zh/docs/apisix/admin-api/#upstream-body-request-methods)