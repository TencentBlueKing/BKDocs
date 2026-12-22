# Username Required

## Gateway Version

bk-apigateway >= 1.17.1x

## Background

In the BlueKing authentication system, if an interface is an application-level interface, user authentication is not performed and it is not possible to obtain the username.

However, many systems need the username to perform further permission checks. Therefore, it is necessary to require the caller to pass `bk_username` mandatorily.

Once the plugin is enabled:

- The caller will be **required** to pass the `X-Bk-Username` **header**, while remaining **backward compatible** with the previous way of passing `bk_username` via `X-Bkapi-Authorization`.

- When a request with this plugin enabled reaches the backend service, the request headers will always contain `X-Bk-Username`.

Note: This plugin only guarantees that the caller has passed `bk_username`, but this `bk_username` is **not authenticated** — the caller can **specify any value**, such as `admin`. If user authentication is required, please enable user authentication (user-level interface).

## Steps

### Select a Resource

Create a new [Force caller to pass X-Bk-Username header] plugin on the resource.

Entry: [Resource Management] - [Resource Configuration] - Find the resource - Click the plugin name or plugin count - [Add Plugin]

![image.png](./media/bk-username-required-01.png)

### Configure the [Force caller to pass X-Bk-Username header] Plugin

![image.png](./media/bk-username-required-02.png)

No parameters need to be configured.

### Verify that It Takes Effect

- If the plugin is created on an environment, it takes effect immediately.
- If the plugin is created on a resource, a resource version must be generated and published to the target environment.

Call example:

```bash
# Recommended
curl -H 'X-Bk-Username: tom' https://example.com/...

# Additionally, the legacy method of passing bk_username via `X-Bkapi-Authorization` will also work.
# Legacy, not recommended for new usage.
curl -H 'X-Bkapi-Authorization: {"bk_username": "tom"}' https://example.com/...
```

The backend service can retrieve the header from the request:

X-Bk-Username: tom

Additionally, if the backend service wants to maintain forward compatibility, it can:

1. Retrieve the `X-Bk-Username` header from the request.

2. If not found, fall back to the original logic and parse `user.bk_username` from the JWT.

3. If still not found, return an error.

## Other

### Presence and Non-Empty Validation

Once this plugin is enabled, it will check whether the source header exists and is non-empty. If absent, a 400 error is returned directly.

Not passed:

```json
{
  "message": "Parameters error [reason=\"No `X-Bk-Username` header or no `bk_username` in the `X-Bkapi-Authorization` header\"]",
  "code": 1640001,
  "data": null,
  "result": false,
  "code_name": "INVALID_ARGS"
}
```

Empty value:

```json
{
  "message": "Parameters error [reason=\"The `X-Bk-Username` header is empty\"]",
  "code": 1640001,
  "data": null,
  "result": false,
  "code_name": "INVALID_ARGS"
}
```

#### If Both Headers Are Passed Simultaneously, X-Bk-Username Takes Precedence

```bash
curl 
  --H 'X-Bk-Username: tom' \ 
  --H 'X-Bkapi-Authorization: {"bk_usernmae": "jerry"}' 
```

The backend service will receive `X-Bk-Username: tom`.

## Related Documentation

- [Application-level Interface vs User-level Interface](../../Explanation/app-and-user-state-api.md)

- [Migration: Standardized Use of Application-level and User-level Interfaces](../Connect/standardized-use-app-and-user-state-api.md)

- [Authentication](../../Explanation/authorization.md)

- [X-Bkapi-JWT](../../Explanation/jwt.md)
