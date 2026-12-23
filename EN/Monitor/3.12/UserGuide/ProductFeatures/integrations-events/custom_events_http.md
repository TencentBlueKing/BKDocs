# Report custom events over HTTP

Send a JSON payload to `bkmonitorproxy` to report a custom event from an application. The sender does not need a local agent. For metrics, use the [custom metrics format](../integrations-metrics/custom_metrics_http.md).

## Create an event group and select an endpoint

1. Open custom events in Integrations. Create or select an event group and obtain its data ID and reporting token. Keep each group's settings together.
2. Select the cloud area of the reporting host. Directly connected areas use a proxy deployed by the administrator. Other areas typically use a proxy on the GSE Proxy host. Configure the endpoint shown on the page and check that the reporting host can reach it.
3. Set `DATA_ID`, `ACCESS_TOKEN`, and `REPORT_URL` in the runtime environment. A typical endpoint is `http://<proxy-host>:10205/v2/push/`. Use the host and port provided by your deployment.

## JSON fields

| Field | Description |
|---|---|
| `data_id` | Numeric data ID shared by the events in one group. |
| `access_token` | Reporting token for this data ID. |
| `data` | Array of event objects. The following fields belong to each object. |
| `event_name` | Event identifier, such as `login_failed`. |
| `target` | Target where the event occurred. |
| `event.content` | String describing the event. |
| `dimension` | Custom dimensions with string values. |
| `timestamp` | Event time as a 13-digit Unix timestamp in milliseconds. |

## Send a test event

Choose one of the following methods. The examples use the current time. When backfilling events, use the original event timestamp. Use a test group to avoid triggering production alert rules.

### curl

Use `jq` to build the JSON payload and pipe it to curl.

```bash
jq -n '{
  data_id: (env.DATA_ID | tonumber),
  access_token: env.ACCESS_TOKEN,
  data: [{
    event_name: "login_failed",
    target: "example-host",
    event: {content: "Test login failed"},
    dimension: {module: "db", location: "test"},
    timestamp: (now * 1000 | floor)
  }]
}' | curl --request POST --header 'Content-Type: application/json' \
    --data-binary @- "$REPORT_URL"
```

### Python

This example uses `requests`.

```python
import os
import time

import requests

payload = {
    "data_id": int(os.environ["DATA_ID"]),
    "access_token": os.environ["ACCESS_TOKEN"],
    "data": [{
        "event_name": "login_failed",
        "target": "example-host",
        "event": {"content": "Test login failed"},
        "dimension": {"module": "db", "location": "test"},
        "timestamp": int(time.time() * 1000),
    }],
}
response = requests.post(os.environ["REPORT_URL"], json=payload, timeout=10)
response.raise_for_status()
result = response.json()
print(result.get("code"), result.get("result"), result.get("message"))
```

Check the HTTP response and its body. The original protocol example returns `"200"` for `code`, `"true"` for `result`, and `"success"` for `message`. Keep the `request_id` for troubleshooting and avoid logging the complete request payload.

## Verify delivery

1. In the same business, find the event group under custom events in Integrations. Note the data ID. Use the inspection view to check whether data is arriving.
2. Open [event search](../data-visualization/explore_events.md) in Data Exploration. Select custom reported events and the matching data ID. Set the time range to include the event timestamp.
3. Filter by the event name `login_failed` first. Narrow the results by target or dimension, then inspect the trend and verify the timestamp, event name, target, and content in the list. Available dimensions depend on the data source.

If the search returns no results, clear dimension filters and check the business, data ID, source, and timestamp units. A successful response confirms acceptance of the request. Verify the event separately in the search results.

The search example illustrates filtering and trends. Use the event name you reported.

![The total trend shows five events over seven days](../../assets/monitor-312/events.png)

## Limits and deployment

- The original deployment example allows 1,000 requests per minute with a 500 KB request body limit. Check your deployment's limits. For higher volumes, consider a collection plugin. A [command-line tool](./custom_report_tools.md) is also available.
- In a directly connected area, an administrator deploys `bkmonitorproxy` and makes its port reachable from the reporting hosts. The following example applies to installations with these deployment tools. The target host becomes the reporting endpoint for the directly connected area.

```bash
source /data/install/utils.fc
ssh "$BKMONITORV3_MONITOR_IP"
workon bkmonitorv3-monitor
./bin/manage.sh deploy_official_plugin --plugin_name bkmonitorproxy \
    --target_hosts "${target_ip}"
```

- In other cloud areas, creating the custom reporting configuration normally starts deployment on the GSE Proxy host. The original example took about five minutes. Check deployment status before reporting. Each area can also use its own DNS record for the proxy.
