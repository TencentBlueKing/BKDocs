# Configure an HTTP callback for alert handling

Use a reusable callback action to send alert data to an external service. If several rules use the same callback, update the action when the destination changes.

<!-- FIGURE-PENDING EN-0184 -->

## Create the callback action

Open alert handling, add a new action, and select HTTP callback. Check the endpoint, method, and required authentication with the receiving service.

### Method and query parameters

Add the query parameters required by the endpoint. For example, a parameter named `username` with value `example` adds `?username=example` to the URL. Parameter values can reference action variables.

The default request method is GET.

For a POST endpoint that accepts JSON, configure the following settings according to the receiver’s requirements.

- Choose the authentication method required by the receiver.
- Add the header `Content-Type: application/json`.
- Build the JSON body from the required fields and [available variables](./solutions_parameters_all.md).
- The example uses a 10-second timeout, two retries, and a two-second interval between attempts.

<!-- FIGURE-PENDING EN-0185 -->

### Authentication

Choose the method expected by the endpoint under **Authorization**.

- **No Auth** is the default for endpoints that require no authentication.
- **Bearer Token** sends the configured access token. Keep the token private.
- **Basic Auth** uses the supplied user name and password.

<!-- FIGURE-PENDING EN-0186 -->

### Request headers

Set the headers required by the receiving service. For POST requests, match the body format to the content type.

Body format | Content-Type | Example
---|---|---
Form | `application/x-www-form-urlencoded` | `status=warning`
JSON | `application/json` | `{"status":"warning"}`
XML | `text/xml` | `<alert><status>warning</status></alert>`

<!-- FIGURE-PENDING EN-0187 -->

### Request body

For POST requests, enter the body in the format the receiver expects. Check that variables produce valid values for the selected format.

<!-- FIGURE-PENDING EN-0188 -->

### Timeout and retry settings

Set the timeout, retry interval, and number of retries. When testing a callback, check the response at the receiving service and the action status in the handling records.

<!-- FIGURE-PENDING EN-0189 -->

## Example

See [Send alert callbacks to a WeChat group bot](./solutions_http_callback_case1.md).
