# Query String Rewrite

> Supported version: bk-apigateway >= 1.23.x

## Background

After a gateway backend is upgraded, an API is migrated, or a parameter contract changes, request query parameters may need backward-compatible transformation. For example, an existing API may use `app_code` while the new API expects `bk_app_code`. You might also need to add fixed query parameters, overwrite existing parameters, or remove parameters that are no longer supported.

To reduce client-side changes and keep backend parameter changes from disrupting existing callers, the gateway provides the `bk-query-string-rewrite` plugin. The plugin rewrites query parameters before forwarding a request to the backend. It supports `add`, `set`, and `remove` operations for adding parameters, setting parameter values, and deleting parameters.

## Configuration

### 1. Select a resource

Add the **Query Parameter Transformation** plugin to a resource.

Navigation: **Resource Management > Resource Configuration > Select a resource > Click the plugin name or plugin count > Add Plugin**.

![Add the Query Parameter Transformation plugin to a resource](./media/query-string-rewrite-01.png)

### 2. Configure the plugin

Configure the `Add`, `Set`, and `Remove` operations.

![Configure query-parameter transformation rules](./media/query-string-rewrite-02.png)

Assume the original request is:

```http
GET /users?name=tom&debug=true
```

After the plugin applies the configuration shown above, the request becomes:

```http
GET /users?name=tom&version=v2&bk_app_code=demo
```
