# Monitoring Home Page

Use **Home** to search for a resource, resume recent work, or review recent alerts. Add charts for the rules you want to follow in the recent alerts section.

## Search from a known identifier

![Search by IP address, trace ID, cluster, alarm ID or rule name](../../assets/monitor-312/home.png)

| Enter | What to check in the results |
| --- | --- |
| Host IP address | Verify the business and host, then inspect [system metrics and processes](../scene-host/host_monitor.md). |
| Trace ID | Check the application and request time. Open the [trace](./explore_traces.md) to find slow operations. |
| Container cluster | Confirm the cluster and namespace in [Kubernetes monitoring](../scene-k8s/k8s_monitor_overview.md). |
| Alarm ID | Check the time, target, and status in the [alert details](../alarm-analysis/alerts.md). |
| Strategy name | For similar names, verify the business, monitored item, and target in [Alert Rules](../alarm-configurations/rules.md). |

If the expected result is missing, check the search text and your access to the business. After opening the destination page, verify the time range and filters.

## Resume recent work

Use recent items to return to a resource or shortcuts to open a frequently used feature. Review recent alerts, then open **Alarms** to check their current status and handling records.

## Track important alerts on the home page

1. Select a business in the recent alerts section. If the list is empty, add the business you want to monitor.
2. Select **Add Chart**, choose alert rules from the business, enter a descriptive chart name, and confirm.
3. Adjust the time range. Open the alert list from the chart and verify the business, rules, and time range before inspecting individual alerts.
4. Use the chart menu to change the selected rules or remove the chart. Removing a chart leaves the alert rules in place.
