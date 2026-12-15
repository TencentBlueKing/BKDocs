## Underlying dependency

The gateway uses the APISIX solution.

- Underlying dependency: [lua-resty-radixtre](https://github.com/api7/lua-resty-radixtree)
- Related document: [Routing RadixTree](https://apisix.apache.org/zh/docs/apisix/router-radixtree/)

## Shared gateway configuration

Supports matching based on path parameters.

```yaml
apisix:
  router:
    http: 'radixtree_uri_with_parameter'
```

## Current matching rules

### 1. Static paths and parameterized paths coexist

A complete static path and a parameterized path coexist => the static path takes precedence

```text
DELETE /sets/batch    => this path is matched first
DELETE /sets/{set_id}
```

### 2. Both are parameterized paths

Both paths contain parameters => the longer path takes precedence

```text
DELETE /api/v3/set/{bk_biz_id}/batch
DELETE /api/v3/set/{bk_biz_id}/{bk_set_id}  => this path is matched first
```

### 3. Both are parameterized paths with the same length

When the lengths are the same, registration order takes precedence => whichever is registered first is matched

```text
DELETE /api/v3/set/{bk_biz_id}/batch
DELETE /api/v3/set/{bk_biz_id}/{bks}
```

## Known issue

#### 1. Symptom

If the following two URLs are configured on the page:

```text
# Gateway page configuration
DELETE /api/v3/set/{bk_biz_id}/batch
DELETE /api/v3/set/{bk_biz_id}/{bk_set_id}
```

In this case, [lua-resty-radixtree](https://github.com/api7/lua-resty-radixtree/pull/145/changes) gives the highest priority to the longest path.

```text
# lua radixtree
DELETE /api/v3/set/:bk_biz_id/batch
DELETE /api/v3/set/:bk_biz_id/:bk_set_id  # Longer
```

When a request for /api/v3/set/6/batch arrives, it always matches the longer path.

This behavior may differ from the route matching rules in golang or other frameworks.

#### 2. Solution

The gateway uses lua-resty-radixtree, whose matching rules differ from implementations in other languages.

- Frameworks such as gin: literal values have higher priority than parameters
- django: depends on the order of URL configurations in the code

Changing the default behavior to be consistent with golang would have a significant impact and is currently under investigation.

Current solution: change the parameter name to shorten the lower-priority path. **Developers control the priority by adjusting the path length.**

```text
# Gateway page configuration
DELETE /api/v3/set/{bk_biz_id}/batch
DELETE /api/v3/set/{bk_biz_id}/{sid}
```

```text
# lua radixtree
DELETE /api/v3/set/:bk_biz_id/batch  # Longer
DELETE /api/v3/set/:bk_biz_id/:sid
```

![](./media/route-matching-01.png)
