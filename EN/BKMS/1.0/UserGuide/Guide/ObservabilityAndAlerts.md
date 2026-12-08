# Observability and Alerts

The **Observability** group on the left of the application details has three menus:

| Menu | Purpose |
| --- | --- |
| Observability Data | Call traces and application performance. Embeds the APM application bound to the selected environment |
| Dashboards | Metrics you report yourself. Embeds a Grafana dashboard from the monitoring platform into the application page |
| Monitoring Alerts | Container-resource alerts, and the alert records |

The three use different data. Separate them before you troubleshoot:

- **Observability data** depends on the application process reporting to the APM collector address and token.
- **Dashboards** depend on metric collection on the cluster side (for example a ServiceMonitor component) plus metrics the process exposes.
- **Alerts** fire on resource metrics of running containers (CPU, memory, and container restart count).

## Observability Data

Open the application details → **Observability** on the left → **Observability Data**.

![Observability data](../assets/66973363.png)

Trace data needs both of these: the environment is bound to an APM instance, and the application has observability turned on in the framework configuration. Fill in whichever is missing.

### The Environment Has No APM Instance

When the page says the current environment has not created an APM instance:

1. Click **Create**, which opens the **Observability Data** tab of the environment details.
2. Bind APM for that environment: create a dedicated instance, or link an existing instance in the same environment category (several environments share one set of data).
3. Come back to this page and select that environment again.

APM options at environment creation, and how to switch later, are in [Environment Management](EnvironmentManagement.md).

### The Application Has Not Enabled Observability

When the page says observability is not enabled, the environment already has APM, but the framework configuration file has no reporting configuration:

1. Click **View configuration guide** to open the onboarding document for the framework language this application uses.
2. Follow that document and add the observability configuration under **Application Configuration → Framework Configuration File**. Use the variables the platform injects for the collector address and token. Do not hard-code them: `BKMS_BKAPM_API` (gRPC collector address), `BKMS_BKAPM_HTTP_API` (HTTP collector address), and `BKMS_BKAPM_TOKEN` (collector token). Value rules are in [Built-in Environment Variables](BuiltinEnvVars.md).
3. Save the framework configuration file.
4. Redeploy that environment in **Deployment Management**. The configuration is delivered to the cluster only then.

### View the Data

1. Select an environment at the top. Feature environments are in the list too.
2. The page embeds the APM application bound to that environment. The upper right can open it full screen or in a new tab.

**Note:** The APM bound to an environment is viewed and switched on the **Observability Data** tab of the environment details. Switching APM replaces that environment's token variable. Historical data is not migrated. A running service reports to the new instance only after it is redeployed. When several environments share one APM instance, filter by environment or namespace when you view the data.

## Dashboards

Open the application details → **Observability** on the left → **Dashboards**.

![Dashboards](../assets/66973486.png)

Configuration flow:

1. Add a ServiceMonitor in the application's **Component Configuration**. Fill in the metrics port, path, and scrape interval, then redeploy so it takes effect.
2. Expose metrics in Prometheus format, and make sure the ServiceMonitor can reach that port and path.
3. Open the monitoring project from **Workspace Settings → Basic Information → Linked Projects**, and create a dashboard.
4. Back on the application, open **Dashboards → Configure dashboard** and select the dashboard you created.

## Monitoring Alerts

Open the application details → **Observability** on the left → **Monitoring Alerts**.

Alerts cover resource metrics of running containers: CPU utilization, memory utilization, and container restart count. If the environment has not been deployed, or the instances have stopped, there is nothing to collect and no alert is produced.

### Built-in Alert Policies

![Built-in alert policies](../assets/66974073.png)

After an application is created, the platform creates these three policies. They are **enabled by default, apply to all environments, and notify the workspace's default alert group**. In most cases you only change the threshold or the recipients:

| Policy | Metric | Condition | Trigger | Recovery | Level |
| --- | --- | --- | --- | --- | --- |
| CPU usage too high | CPU limits utilization | ≥ 80% | Met 3 times within 5 periods | 5 consecutive periods | Warning |
| Memory usage too high | Memory limits utilization | ≥ 80% | Met 2 times within 5 periods | 5 consecutive periods | Warning |
| Container restarted unexpectedly | Container restart count | ≥ 3 | Met 1 time within 5 periods | 10 consecutive periods | Warning |

All three are in effect all day (`00:00:00`–`23:59:59`). If you do not want a notification, disable it in the list. You do not have to delete it. A deleted policy is not recreated automatically.

### Metrics You Can Configure

A policy's metric can be chosen only from the five preset by the platform. All of them are container resource metrics:

| Metric | Description | Threshold unit |
| --- | --- | --- |
| CPU requests utilization | Relative to requests in the resource spec | % |
| CPU limits utilization | Relative to limits. Close to CPU throttling | % |
| Memory requests utilization | Relative to requests in the resource spec | % |
| Memory limits utilization | Relative to limits. Close to an OOM kill | % |
| Container restart count | Restart increase inside the detection window, not a cumulative total | count |

Evaluation and notification follow fixed platform rules:

- One detection period is 1 minute. "5 periods" in a trigger is 5 minutes.
- The metric is aggregated **per Pod** (cluster + namespace + Pod name). An alert points at a specific instance and is not averaged across instances.
- The same alert notifies only once within 2 hours. It does not notify again while it is still firing. A recovery sends one more notification.
- The platform syncs the policy to BK Monitor when an environment is deployed or changed. An environment the application has never been deployed to does not produce alerts.

**Note:** The environments a policy covers decide where it applies. **All environments** also covers environments created later. **Specific environments** does not automatically include environments created later, including feature environments. Add them yourself. An environment that is not ready cannot be selected.

### Alert Groups

The platform creates a default alert group for the workspace: **[BKMS] {workspace ID} default alert group**. Members are the Developer and SRE members of that workspace, and the channel is in-site user notification. The three built-in policies notify this group by default.

An alert group is a workspace-level resource, shared by every application in the current workspace. Changing its members affects every policy that references it.

**Note:** An alert group that still has policies linked to it cannot be deleted. Remove the link in those policies first.

### Alert Records

Records of alerts produced by the current application. The time range defaults to today through the current time. **Details** opens the alert details page in BK Monitor for the full handling history.

![Alert records](../assets/67134458.png)

## Scope

Only a platform-managed application has the **Observability** group. An application deployed from a Chart does not. Use the monitoring project linked to the workspace directly, or ship collection and dashboards in the Chart.

---

## FAQ

**Q: Observability data is empty, but the dashboard has charts.**

A: They are two sets of data. Observability data depends on APM reporting in the framework configuration. Dashboards depend on the metric-collection component and metrics the process reports. If the framework configuration has no observability settings, the observability page stays empty until you follow **The Application Has Not Enabled Observability** above and redeploy. The metrics dashboard can still have data during that time.

**Q: I switched environments, but observability data still looks like another environment.**

A: Check whether the two environments are bound to the same APM instance. When they share one, data from several environments lands in the same APM application. Filter by environment name or namespace.

**Q: The policy exists. Why are there no alert records?**

A: Check, in order: the policy is enabled; the application has been deployed to that environment (the policy is synced to BK Monitor with the deployment); the target environment is inside the policy's **Environments**; the current time is inside the **Effective time window**; the metric actually reached the threshold and met the trigger (period count and hit count). Also, the same alert notifies only once within 2 hours, so a recent notification is not sent again.

**Q: I do not want the three policies the platform created.**

A: Disable them in the list, or delete them. The platform does not recreate a deleted policy. If only the threshold is wrong, click the policy name and edit it.

**Q: The alert went to people who should not receive it.**

A: Built-in policies notify the workspace default alert group. Its members come from the Developer and SRE roles of the workspace. An alert group is a workspace-level resource, so changing members affects every policy in the workspace that references it. To change recipients for this application only, create a new alert group and switch to it under the policy's **Notification settings**.

**Q: Why is there no alert when a deployment fails?**

A: Alerts cover resource metrics of running containers. For a failed deployment, look at deployment status, events, and instances in **Deployment Management**.
