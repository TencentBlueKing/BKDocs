# Report custom data with bkmonitorbeat

Use `bkmonitorbeat` to send custom events and time series through the local GSE Agent or the `bkmonitorproxy` HTTP endpoint. The tool checks the JSON structure before sending. The examples below report a failed login using either transport.

## Prepare the data ID and command options

Under Integrations, create or select the appropriate custom event or metric source. Set the `DATA_ID` environment variable to its data ID. Use a test data source for the examples.

Run the following command in the installation directory to check which reporting flags your version supports.

```bash
./bkmonitorbeat -h
```

| Option | Purpose |
|---|---|
| `-report` | Enable reporting mode. |
| `-report.bk_data_id` | Data ID for the submission. |
| `-report.type` | Use `agent` for the local agent or `http` for the proxy. |
| `-report.agent.address` | Agent IPC address. The original default is `/var/run/ipc.state.report`. |
| `-report.http.server`, `-report.http.token` | Proxy host and port, and the data source's reporting token. |
| `-report.message.kind` | Use `event` for events and `timeseries` for time series. |
| `-report.message.body` | JSON payload in the format expected by the data source. |
| `-report.event.name`, `-report.event.target`, `-report.event.content` | Event name, target, and description. |
| `-report.event.timestamp` | Event time in milliseconds. Omit to use the default time. |

## Option 1. Send through the GSE Agent

Check that the local agent is running. Supply the fields individually to avoid constructing JSON by hand.

```bash
./bkmonitorbeat -report -report.type agent \
  -report.message.kind event -report.bk_data_id "$DATA_ID" \
  -report.event.name login_failed -report.event.target example-host \
  -report.event.content 'Test login failed'
```

To set the event time, append `-report.event.timestamp "$EVENT_TIME_MS"` to the same command. Set the variable to the 13-digit timestamp of the event in milliseconds. Agent mode may print no response. Verify the event in search.

## Option 2. Send through the HTTP proxy

Set `REPORT_SERVER` to the proxy address for your cloud area in `host:port` format, for example `<proxy-host>:10205`. Set `ACCESS_TOKEN` to the token for the selected data ID. Command arguments may be visible to other processes on the host. Run in a controlled environment and keep tokens out of shell history and logs.

```bash
./bkmonitorbeat -report -report.type http \
  -report.http.server "$REPORT_SERVER" -report.http.token "$ACCESS_TOKEN" \
  -report.message.kind event -report.bk_data_id "$DATA_ID" \
  -report.event.name login_failed -report.event.target example-host \
  -report.event.content 'Test login failed'
```

For HTTP submissions, inspect `code`, `result`, and `message` in the response. For direct HTTP requests, see [Report custom events over HTTP](./custom_events_http.md) for the full URL format and JSON fields.

## Supply dimensions or a batch in JSON

Use `-report.message.body` for custom dimensions. The example uses `jq` to construct the payload and keeps its `DATA_ID` consistent with the command-line option. Choose one of the two send commands below.

```bash
BODY=$(jq -n '{
  data_id: (env.DATA_ID | tonumber),
  access_token: env.ACCESS_TOKEN,
  data: [{
    event_name: "login_failed",
    target: "example-host",
    event: {content: "Test login failed"},
    dimension: {module: "db"},
    timestamp: (now * 1000 | floor)
  }]
}')
```

**GSE Agent**

```bash
./bkmonitorbeat -report -report.type agent -report.bk_data_id "$DATA_ID" \
  -report.message.kind event -report.message.body "$BODY"
```

**HTTP**

```bash
./bkmonitorbeat -report -report.type http -report.bk_data_id "$DATA_ID" \
  -report.http.server "$REPORT_SERVER" -report.http.token "$ACCESS_TOKEN" \
  -report.message.kind event -report.message.body "$BODY"
```

For time series, set `-report.message.kind` to `timeseries` and use the metric data ID. Follow the [custom metrics format](../integrations-metrics/custom_metrics_http.md) to build a payload containing `metrics`. Verify the result in [metric search](../data-visualization/explore_metrics.md).

## Verify delivery

1. In the same business, find the event group under custom events in Integrations. Note the data ID. Use the inspection view to check whether data is arriving.
2. Open [event search](../data-visualization/explore_events.md) in Data Exploration. Select custom reported events and the matching data ID. Set the time range to include the event timestamp.
3. Filter by the event name `login_failed` first. Narrow the results by target or dimension, then inspect the trend and verify the timestamp, event name, target, and content in the list. Available dimensions depend on the data source.

If the search returns no results, clear dimension filters and check the business, data ID, source, and timestamp units. A successful response confirms acceptance of the request. Verify the event separately in the search results.

![Five events named oom with their occurrence times](../../assets/monitor-312/eventdetail.png)
