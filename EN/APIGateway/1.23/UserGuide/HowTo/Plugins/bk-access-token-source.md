# Access Token Source

## Gateway Version

bk-apigateway >= 1.17.1x

## Background

In the BlueKing authentication system, it is required to include the `X-Bkapi-Authorization` header ([Authentication](../../Explanation/authorization.md)).

However, in certain scenarios — such as AI Agents — when configuring calls to BlueKing API Gateway services like an MCP Server, it may not be possible to generate this header. Only a Bearer Token or X-API-KEY can be configured.

This plugin supports converting a Bearer token or X-API-KEY into an `X-Bkapi-Authorization` header for use by the authentication service.

Plugin functionality: Retrieve `Authorization: Bearer {access_token}` or `X-API-KEY: {access_token}` from the request header and convert it to `X-Bkapi-Authorization: {"access_token": "{access_token}"}`.

## Steps

### Select a Resource

Create a new [access_token source] plugin on the resource.
Entry: [Resource Management] - [Resource Configuration] - Find the resource - Click the plugin name or plugin count - [Add Plugin]

![image.png](./media/bk-access-token-source-01.png)

### Configure the [access_token source] Plugin

![image.png](./media/bk-access-token-source-02.png)

Note: The default conversion type is Bearer Token.

Version 1.19.3 supports the `allow_fallback` parameter, which defaults to `True`.

- `allow_fallback=True`: If this plugin is configured on an interface and the user does not pass the corresponding header according to the source, it will fall back to `X-Bkapi-Authorization`.
- `allow_fallback=False`: If the user does not pass the corresponding header according to the source, an error will be returned.

### Verify that It Takes Effect

- If the plugin is created on an environment, it takes effect immediately.
- If the plugin is created on a resource, a resource version must be generated and published to the target environment.

Original call example:

```bash
curl -H 'X-Bkapi-Authorization: {"access_token": "yBnxr6qWvk35FikZMWz2LEkatnxyiL"}' https://example.com/...
```

New call example:

```bash
curl -H 'Authorization: Bearer yBnxr6qWvk35FikZMWz2LEkatnxyiL' https://example.com/...
```

If the conversion type is set to X-API-KEY, the new call example would be:

```bash
curl -H 'X-API-KEY: yBnxr6qWvk35FikZMWz2LEkatnxyiL' https://example.com/...
```

### Other

### Presence and Non-Empty Validation

Once this plugin is enabled, it will check whether the source header exists and is non-empty. If it is absent, a 400 error is returned directly.

```json
{
  "message": "Parameters error [reason=\"No `Authorization` header found in the request\"]",
  "code": 1640001,
  "data": null,
  "result": false,
  "code_name": "INVALID_ARGS"
}
```

#### If Both Headers Are Passed Simultaneously, X-Bkapi-Authorization Will Be Overwritten

```bash
curl 
  --H 'Authorization: Bearer abc' \ 
  --H 'X-Bkapi-Authorization: {"access_token": "def"}' 
```

The effective access_token will be `abc`.
