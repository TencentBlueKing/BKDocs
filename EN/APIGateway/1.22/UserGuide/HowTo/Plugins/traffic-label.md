# traffic-label Plugin

## Gateway Version

bk-apigateway >= 1.21.x

## Background

In scenarios such as canary releases and full-chain canary deployments, it is necessary to color traffic by adding request headers based on request characteristics.

## Supported Match Rules

- `arg_name=jack` indicates GET request query string parameter `name=jack`

- `post_arg_name=jack` indicates POST request form data `name=jack`

- `http_user-id=123` indicates request header `user-id=123`

- `cookie_bk_username=tom` indicates `bk_username=tom` in the request cookie

- Supports nginx/apisix built-in variables [Alphabetical index of variables](https://nginx.org/en/docs/varindex.html) / [Built-In Variables | API7 Docs](https://docs.api7.ai/apisix/reference/built-in-variables)
  - `scheme==http`
  - `uri~~^/[a-z]+$`

## actions Processing Rules

- Currently only the `set_headers` operation is supported.

- If `weight` is not configured, the default value is 1.

- All action weights are aggregated and normalized:
  - If there is only one action with `action.weight=100`.
  - If there are multiple actions with weights of 3/2/5, the normalized weights will be 30/20/50.
  - If the total after normalization is not 100, the difference is added to the last operation's weight; for example, weights of 1/1/1 will be normalized to 33/33/34.

- If only `weight` is specified without `set_headers`, requests distributed under that weight will have no action performed on them (they match the branch but nothing is done).

## Configuration Examples

One match condition:

```json
 "bk-traffic-label": {
       "rules": [
         {
           "match": [
             ["uri", "==", "/headers"]
           ],
           "actions": [
             {
               "set_headers": {
                 "X-Server-Id": 100
               }
             }
           ]
         }
       ]
     }
```

One match with multiple conditions and logical relationships:

```json
"bk-traffic-label": {
       "rules": [
         {
           "match": [
             "OR",
             ["arg_version", "==", "v1"],
             ["arg_env", "==", "dev"]
           ],
           "actions": [
             {
               "set_headers": {
                 "X-Server-Id": 100
               }
             }
           ]
         }
       ]
     }
```

One match with multiple actions and weights:

30% of the requests should have the `X-Server-Id: 100` request header.

20% of the requests should have the `X-API-Version: v2` request header.

50% of the requests should not have any action performed on them.

```bash
"bk-traffic-label": {
       "rules": [
         {
           "match": [
             ["uri", "==", "/headers"]
           ],
           "actions": [
             {
               "set_headers": {
                 "X-Server-Id": 100
               },
               "weight": 3
             },
             {
               "set_headers": {
                 "X-API-Version": "v2"
               },
               "weight": 2
             },
             {
               "weight": 5
             }
           ]
         }
       ]
     }
```

Multiple matches => executed sequentially:

```json
"bk-traffic-label": {
       "rules": [
         {
           "match": [
             ["arg_version", "==", "v1"]
           ],
           "actions": [
             {
               "set_headers": {
                 "X-Server-Id": 100
               }
             }
           ]
         },
         {
           "match": [
             ["arg_version", "==", "v2"]
           ],
           "actions": [
             {
               "set_headers": {
                 "X-Server-Id": 200
               }
             }
           ]
         }
       ]
     }
```
