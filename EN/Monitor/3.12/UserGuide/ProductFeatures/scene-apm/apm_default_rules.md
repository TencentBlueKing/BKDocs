# APM alert rules

## No-data alerts

Open the APM application settings and enable no-data alerts if you need to detect a gap in reporting.

<!-- FIGURE-PENDING EN-0391 -->

## Apply a template to services in an application

Use an application template when several services need the same detection rules. A template defines the shared settings. Check the resulting alert rule on each service to verify what is in effect.

1. Select the application in the [APM application list](./apm_monitor_overview.md) and open **Alarm Template**. This action is unavailable while the application is connecting. If access is denied, review the permissions shown.
2. Find a built-in or cloned template. Review the associated services, detection rules, alarm team, and enabled status. To customize the settings separately, clone the template and edit the copy. Only enabled templates can be applied.
3. Open the deployment panel using **Download** in the template row. Search for services by name. Review both associated and unassociated services. Applying a template again synchronizes the service with the template. If differences appear, select **Difference comparison** to review the changes to the current rule.
4. Select the target services and verify the list in **Push object preview**. Select **Overwrite similar template strategies** only if you intend to replace rules from similar templates. Once you have verified the changes, select **Generate in one click**.
5. After deployment, open the rule for each associated service and verify the target, detection conditions, and alarm team. Check that the resulting rule is enabled in [Alert Rules](../alarm-configurations/rules.md).

**New services.** With **Auto Deploy** on, new services automatically receive the rule and it takes effect. Turn it off to stop automatic deployment to new services. To restrict the template to selected existing services, leave it off and check the rules already associated with each service.

## Choose the data for an alert rule

### Use pre-aggregated metrics

In the metric selector, choose the application and a [built-in APM metric](./apm_metrics.md). Select the dimensions to group by and use the resulting series for an alert rule or chart.
<!-- FIGURE-PENDING EN-0392 -->

These metrics are aggregated before sampling, which makes them fast to query and avoids losing observations to sampling. You can select only the built-in metrics and their available dimensions.

### Query raw data

Choose raw data when you need a metric or dimension that the built-in series does not include. Set the filters and aggregation to match the request population you want to monitor.

<!-- FIGURE-PENDING EN-0393 -->

This approach lets you use the fields available in stored records. Large queries can take longer, and the result covers only the data retained after sampling.
