# Configuring Composite Alert Rules

Use a composite rule when one alert alone is insufficient to justify an action. For example, notify the on-call team only when two alerts on the same host are active at the same time.

## Find the source rules

Open **Management → Alert Rules**. Find the rules to combine and verify the business, targets, and status of each one.

![Enabled source rules with their monitored items and target scope](../../assets/monitor-312/figures/source-rules.png)


![Filter alert rules by status or search by field](../../assets/monitor-312/rules.png)

## Create a composite rule

1. Select **New**, choose the composite alert type, and add the alert rules or third-party alerts you want to combine.

![The Composite option under Monitoring Data](../../assets/monitor-312/figures/composite-source.png)

2. Select the dimensions for each alert and note its assigned alias. For third-party alerts, check that the event plugin is connected and verify the available alert names.

![Two source rules with aliases a and b, dimensions and an AND expression](../../assets/monitor-312/figures/composite-expression.png)

*The two sources have aliases `a` and `b`. The expression shown here is a configuration example.*

3. Use the aliases and Boolean operators to write an expression such as `a && b`. Check the actions to run when it becomes true. Save the rule and verify the result as described under the composite alert lifecycle below.

<!-- FIGURE-PENDING EN-0141 -->

## Supported sources

- **Monitoring platform rules.** Select any existing non-composite alert rule in the current business.
- **Third-party alerts.** Select a built-in alert name from the event plugin or an alert the plugin generated within the last seven days. For the latter, the alert must have occurred at least once. Allow five minutes for synchronization.

## Dimensions

Each alert can have its own dimensions. For any two alerts, their dimension sets must be identical or one must be a subset of the other. The platform evaluates the expression separately for each combination of shared dimension values.

Suppose alert `a` uses `ip` and `device_name`, while alert `b` uses only `ip`. The platform evaluates `a && b` for each IP address. For example, it checks `a[ip=192.0.2.1] && b[ip=192.0.2.1]` separately from `a[ip=192.0.2.2] && b[ip=192.0.2.2]`. If one host triggers only `a` and the other triggers only `b`, neither host meets the condition.

## How target dimensions are normalized

Rules and third-party alerts may use different fields to identify the same target. The platform normalizes target dimensions before matching the alerts.

| Target | Original fields | Normalized field |
|---|---|---|
| Host IP address | `bk_target_ip`, `ip` | `ip` |
| Cloud area | `bk_target_cloud_id`, `bk_cloud_id` | `bk_cloud_id` |
| Service instance | `bk_service_instance_id`, `bk_target_service_instance_id` | `bk_service_instance_id` |
| Topology node | `bk_obj_id`, `bk_inst_id` | `bk_topo_node` |

## Expressions

The platform assigns a lowercase letter such as `a`, `b`, or `c` to each alert. Expressions are case-insensitive, so `a && b` and `A && B` are equivalent. Combine aliases with AND (`&&`), OR (`||`), and NOT (`!`).

## Alias values

| Current status | Boolean value |
|---|---|
| Active (`ABNORMAL`) | `true` |
| Recovered (`RECOVERED`) | `false` |
| Closed (`CLOSED`) | `false` |
| Unknown (`UNKNOWN`) | `false` |

| Expression | When the expression is true |
|---|---|
| `a && b` | Both `a` and `b` are active. |
| `a \|\| b` | At least one of `a` and `b` is active. |
| `a && !b` | `a` is active and `b` evaluates to `false`. |
| `a && (b \|\| c)` | `a` is active and at least one of `b` and `c` is active. |

## When the platform evaluates a rule

1. **Status changes.** The platform reevaluates the expression when a source alert first fires, recovers, or closes.
2. **Periodic checks.** Every minute, the platform checks active alerts, finds the corresponding composite rules, and evaluates them again.

Missing-data alerts from source rules do not participate in correlation.

## Composite alert lifecycle

A composite alert has two states, active and closed. When the expression first evaluates to true, the platform creates an active composite alert and triggers the configured actions. The alert closes when the expression no longer holds.

Open [Alarms](../alarm-analysis/alerts.md), select the business and time range for the composite rule, and inspect the alert status and history. To check the result of each action, switch to **Handling Records**.
