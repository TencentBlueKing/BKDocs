# Fault Injection

## Gateway Version

bk-apigateway >= 1.15.x

## Background

In certain situations, it is necessary to perform fault injection — returning a specific response body or delaying the response by a specific amount of time when certain conditions are met — in order to test whether the caller handles the corresponding responses correctly.

It is recommended to refer to the official documentation of the apisix plugin [plugin: fault-injection](https://apisix.apache.org/docs/apisix/3.13/plugins/fault-injection/) for more configuration details.

## Steps

### Select a Resource

Create a new [Fault Injection] plugin on the resource.

Entry: [Resource Management] - [Resource Configuration] - Find the resource - Click the plugin name or plugin count - [Add Plugin]

![image.png](./media/fault-injection-01.png)

### Configure the Plugin

There are two configuration types: abort and delay. At least one of them must be configured; both can also be used simultaneously.

- Abort: Abort requests by a specified percentage, or execute fault injection abort when a rule is matched; directly returns the specified response code to the client and terminates the execution of other plugins.
  - Abort status code / Abort response body: The response when an abort occurs.
  - Abort request percentage: 0–100, aborts requests by this percentage.
  - Abort rules: Execute injection when a rule is matched.

- Delay: Delay requests by a specified amount of time based on a percentage; will delay a certain request but will still execute other configured plugins.
  - Delay duration: Can be specified as a decimal number.
  - Delay request percentage: 0–100, delays requests by this percentage.
  - Delay rules: Execute delay when a rule is matched.

![image.png](./media/fault-injection-02.png)

## Configuration Examples

### An Example

```json
{
  "abort": {
    "http_status": 403,
    "body": "Fault Injection!\n",
    "vars": [
      [
        [
          "arg_name",
          "==",
          "jack"
        ]
      ]
    ]
  },
  "delay": {
    "duration": 2,
    "vars": [
      [
        [
          "http_age",
          "==",
          "18"
        ]
      ]
    ]
  }
}
```

- When the query string contains `name=jack`, a 403 is returned with `response body = Fault Injection!\n`.
- When the request header contains `age=18`, the response is delayed by 2 seconds.

### vars Expressions

Single condition:

```json
[
    [
        [ "arg_name","==","jack" ]
    ]
]
```

AND and OR:

```json
[
    [
        [ "arg_name","==","jack" ],
        [ "arg_age","==",18 ]
    ],
    [
        [ "arg_name2","==","allen" ]
    ]
]
```

The above example shows that the relationship between the first two expressions is `AND`, while the relationship between the first two and the third expression is `OR`.
