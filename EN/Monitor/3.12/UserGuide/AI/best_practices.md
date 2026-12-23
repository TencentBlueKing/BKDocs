# AI best practices

## Where did the extra RPC latency come from?

### P99 rose by 600 ms at the gateway while downstream latency held steady

**User prompt**

> Between 14:10 and 14:25 today, P99 latency for order creation rose from 300 ms to 900 ms. The inventory service still reports a P99 of 180 ms. Use MCP to compare the same period yesterday. Where did the extra 600 ms go, and what evidence is still missing?

**MCP investigation · Simulated replay with anonymized data**

1. Compare request volume and traffic mix with `apm_mcp_calculate_by_range`. Both were stable. The caller measured a P99 increase from 180 ms to 780 ms for calls to inventory. On the inventory side, P99 processing time held steady at 180 ms.
2. Use `search_spans` to select a normal request and a slow one. Inspect each attempt in the [trace details](../ProductFeatures/data-visualization/explore_traces.md). For each request, match logs from both sides by trace ID and attempt number using `search_logs`.

| Time spent | Normal request | Slow request | Evidence |
| --- | ---: | ---: | --- |
| First attempt that timed out | — | 400 ms | Client timeout in the caller's logs |
| Backoff before retry | — | 200 ms | Retry delay in the caller's logs |
| Successful call | 180 ms | 180 ms | Receipt and completion logs from inventory |
| Remaining time at the gateway | 120 ms | 120 ms | Total duration minus the intervals above |
| Total | 300 ms | 900 ms | Entry span |

**Finding and next step.** The first timeout and the retry delay accounted for the extra 600 ms in the slow request. The two P99 values can represent different requests, so subtracting them cannot measure network latency. Inventory had a record of only the second attempt. Check the load balancer and ingress logs using the first attempt's request ID and timestamp to determine whether the request reached inventory or a log entry was missing.

### P99 rose from 120 ms to 290 ms with no slowdown in child calls

**User prompt**

> Compare the feed endpoint from 19:30–19:50 and 20:00–20:20. Downstream RPC latency was stable. Is there contention on the hosts, or is the new version doing more work?

**MCP investigation · Simulated replay with anonymized data**

1. Group requests by version and instance. Traffic was evenly distributed. P99 ranged from 280 to 310 ms across the 4 new instances and stayed at 120 ms on the old version.
2. Compare two sample requests with `get_trace_detail`. Counting overlapping intervals only once, child calls covered 75 ms in each request. Time outside those calls rose from 45 ms to 215 ms.
3. Check placement and CPU usage with `find_relations_range` and `execute_range_query`. The 4 affected pods ran on 4 different hosts. CPU usage was stable for other services on those hosts, but the new instances used twice as much CPU as the old ones. Change events showed that the canary deployment completed at 19:58.
4. Compare existing [CPU flame graphs](../ProductFeatures/data-visualization/explore_profiling.md) for the two periods with `query_graph_profile`. New response auditing code called `encoding/json.Marshal`. The share of CPU samples on that serialization path rose from 0% to 41%.

**Finding and next step.** The extra 170 ms in the sample fell outside the child calls. Review the new response serialization code and pause the rollout or consider rolling back. The 41% figure describes CPU samples across the entire period. Use code review or a load test to check the cost per request.

## Is it safe to increase traffic after scaling out?

### The dashboard showed 100% Ready while 2.8% of requests timed out

**User prompt**

> We added 4 pods to the checkout service at 15:00. Run a read-only check of the dashboard, traffic distribution and timeouts. Our team requires at least 5,000 business requests per group over the last 10 minutes, a timeout rate below 0.5% and P99 below 400 ms. Can we send more traffic to the new pods?

**MCP investigation · Anonymized example**

1. Inspect the [dashboard](../ProductFeatures/data-visualization/dashboard.md) PromQL with `get_dashboard_detail_by_uid`. Check the available values with `get_dashboard_variable_value`. The variable source worked as expected. Only the numerator used `pod=~"$pod"`. The denominator's `count(...)` ignored the pod selection.
2. Query `kube_pod_status_ready` directly for the 4 new pods and 8 existing pods. The new pods stayed ready from 15:02 onward across 4 nodes, with no moves or missing samples.
3. Group business requests by version for 15:05–15:15. Check the request paths on the new pods with `search_logs`. Only health checks appeared. Timeout traces from the existing pods showed requests queuing under heavy load and timing out while connecting to the payment service.

| Group | Ready | Business requests | Timeout rate | P99 |
| --- | ---: | ---: | ---: | ---: |
| Existing | 8/8 | 28,400 | 2.8% | 680 ms |
| New | 4/4 | 0 | No samples | No samples |

**Finding and next step.** Pause the rollout. The existing pods still served all business traffic, leaving no requests to evaluate on the new pods. Check the Kubernetes Service selector and canary routing rules. Once traffic reaches the new pods, repeat the 10-minute check. Review the proposed change to apply the same pod filter to both parts of the dashboard query before saving it.

### Two pods were ready and returned logs. Is that enough?

**User prompt**

> Run a read-only check on two pods with the same name prefix in one cluster and namespace. Were they ready from 17:28–17:42 Beijing time? Which nodes were they on, and can we retrieve their logs? Is that enough to increase traffic?

**MCP investigation · Anonymized results from an actual read-only query**

1. `execute_range_query` returned 8 readiness series for the namespace. All 15 samples in each series had a value of 1.
2. At the last sample in the window, `find_relations` placed the two target pods on different nodes.
3. Using the same cluster, namespace and time range, a scenario-based `search_logs` query returned container logs for each pod.

**Finding and next step.** Hold the rollout. Without the deployment's pod list, it was unclear whether these two pods represented the entire new group. The logs could contain only internal activity. Obtain the pod list and the application route, then compare request volume, timeout rate and P99 for both groups using APM data and access logs.

## Why did the on-call group miss the alert?

### Timeouts continued, but the group received no individual notification

**User prompt**

> The gateway just triggered a timeout alert. Our on-call chat is quiet. First check whether users are still affected. Then find out who should have received this alert and how far the notification got. Use read-only queries and leave the rule unchanged.

**MCP investigation · Simulated replay with anonymized data**

1. Use `get_alert_info` and `get_strategy_snapshot` to identify the trigger time, gateway service, downstream method and notification settings. Of 1,000 requests in the last 5 minutes, 80 timed out, a rate of 8%. Report the ongoing impact to the on-call team immediately.
2. Use `get_alert_traces` to locate two timeout traces. Both gateway replicas were waiting for inventory. The inventory logs for both request IDs showed timeouts while waiting for a database connection from the pool.
3. The rule snapshot named the gateway on-call group as the default recipient. Conditional routing was disabled. `search_alarm_shields` found no active mute, and `search_alarm_notice_groups` with `with_detail=true` confirmed that the chat bot and the day's on-call contact were configured. The alert history showed a [notification aggregation](../ProductFeatures/alarm-configurations/coverge.md) ID for frequent alerts from this rule. The platform sent no separate message for this alert.

**Finding and next step.** Ask the gateway and inventory teams to check the database and connection pool first. Two traces alone cannot establish the cause of all 80 timeouts. The gateway team remained the intended recipient. The query returned no delivery receipt. Use the aggregation ID and expected send time to check the summary message's send record and channel receipt.

### The alert cleared, but the namespace team received no notification

**User prompt**

> A pod error-rate alert fired at 02:15 and showed as recovered at 02:25. Has the service actually recovered? Why did the second-line team responsible for that namespace receive nothing?

**MCP investigation · Simulated replay with anonymized data**

1. Compare 02:00–02:15, 02:15–02:25 and 02:25–02:35. After 02:25, the observed request count fell from 4,200 to 0. Traffic may have been diverted upstream, or telemetry may have stopped arriving.
2. Identify the affected pod's node with `get_alert_k8s_target` and `find_relations`. Events and metrics showed a disk I/O spike at 02:14. Latency also fluctuated for two other services on that node.
3. Use `get_alert_info` to inspect the original dimensions, `get_strategy_snapshot` to check the rule at trigger time, and `search_alarm_assign_groups` to compare the [routing rules](../ProductFeatures/alarm-configurations/alarm_routing.md) with the alert history at that time. The alert contained only `bcs_cluster_id` and `pod`. Without `namespace`, it could not match the second-line team's rule. Routing fell back to the default group. A search with `search_alarm_shields` followed by `get_alarm_shield` confirmed that the alert matched a [maintenance mute](../ProductFeatures/alarm-handling/block.md) in effect from 02:00–03:00.

**Finding and next step.** With no observed requests, recovery remains unconfirmed. Check incoming traffic and telemetry first, then investigate disk I/O on the node. Once the service recovers, include `namespace` in the alert rule's aggregation dimensions if routing still depends on it. Review the scope of the maintenance mute.
