# Request Validation

## Gateway Version

bk-apigateway >= 1.15.x

## Background

If the request body is JSON, you can add a pre-validation step at the gateway layer to check its validity. Invalid requests will be rejected directly without being forwarded to the upstream service.

This plugin is used to validate requests before they are forwarded to the upstream service. It uses the [JSON Schema](https://github.com/api7/jsonschema) mechanism for data validation, and can validate both the request body and headers.

It is recommended to refer to the official documentation of the apisix plugin [request-validation](https://apisix.apache.org/zh/docs/apisix/3.2/plugins/request-validation/) for more configuration details.

## Steps

### Select a Resource

Create a new [Request Validation] plugin on the resource.

Entry: [Resource Management] - [Resource Configuration] - Find the resource - Click the plugin name or plugin count - [Add Plugin]

![image.png](./media/request-validation-01.png)

### Configure the Plugin

- Request body JSON Schema: Used to validate the body.
- Request header JSON Schema: Used to validate the headers.
- Rejection status code / Rejection message: The response when validation fails.

![image.png](./media/request-validation-02.png)

## Configuration Examples

It is recommended to test the request body in [jsonschema validator](https://www.jsonschemavalidator.net/) before configuring it here.

### body_schema

```json
{
 "type": "object",
 "required": [
   "required_payload"
 ],
 "properties": {
   "required_payload": {
     "type": "string"
   },
   "boolean_payload": {
     "type": "boolean"
   }
 }
}
```

With the above configuration:

```bash
# Validation fails
curl -X POST -d '{}' http://xxxxx
{
    "result": false,
    "data": null,
    "code": 1640001,
    "code_name": "INVALID_ARGS",
    "message": "Parameters error [reason=\"property \"required_payload\" is required\"]"
}

# Validation passes
curl -X POST -d '{"required_payload": "abc"}' http://xxxxx
```

### header_schema

```json
{
 "type": "object",
 "required": [
   "required-payload"
 ],
 "properties": {
   "required-payload": {
     "type": "string"
   }
 }
}
```

Notes:

- Headers are converted to lowercase before matching (case-insensitive; it is recommended to use all lowercase).
- Both the key and value types of headers are strings; validating integer/boolean and other types is not supported.
- Do not include underscores `_` in header names; use `-` instead.

With the above configuration:

```bash
# Rejected, no required-payload header
curl -X GET -H  http://xxxxx

# OK
curl -X GET -H 'required-payload: abc' http://xxxxx
```
