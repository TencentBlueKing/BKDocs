# Importing and Exporting Configurations

Open **Integrations → Import / Export** to reuse configurations across businesses or environments. **Exported files do not include monitoring targets.** Before exporting, record the targets of each configuration in the source business. Identify the corresponding hosts, service instances, or topology nodes in the destination business.

| Action | Where to start | What it does |
|---|---|---|
| Export | Source business | Exports collection configurations, alert rules, and their dependencies in a batch |
| Import | Destination business | Imports plugins, collection configurations, and alert rules so that you can assign monitoring targets |

![Batch import and export of monitoring configurations](../assets/monitor-312/export.png)

## Export from the source business

1. Check that you are in the source business and select **Export**.
2. Search for the configurations you want to reuse, or use the available filters for nodes, service classifications, and data objects.
3. Select the collection configurations and alert rules. Check which plugins they depend on. If the export list includes dashboards, select any that you need.
4. Review your selection and export the file. Group configurations that will share the same monitoring targets into one batch so that you can assign those targets together after import.

## Import into the destination business

1. Switch to the destination business. Open **Integrations → Import / Export**, select **Import**, and upload the exported file.
2. Review the configurations and dependencies. If a name conflicts with an existing configuration, check which items you intend to keep or overwrite before proceeding.
3. Check the result for each item. If the configurations monitor the same type of object and share the same targets, you can assign the targets together. Otherwise, assign them individually. If prompted to overwrite existing targets, compare the proposed changes with the original settings first.

## Check import history

For a long-running import, you can leave the page and return later. Select **Import History** below the import and export options to see task details. **The history covers only the last 30 days.** If you see **No import records found**, check the destination business and the date of the import.

![Empty import history and the 30-day retention notice](../assets/monitor-312/history.png)

## Verify the imported configurations

Import history shows how the task ran. Check the actual configuration in the destination business to verify the monitoring scope.

- In **Integrations → [Data Collection](../ProductFeatures/integrations-metrics/collect_tasks.md)**, verify the collection targets and task status.
- In **Management → [Alert Rules](../ProductFeatures/alarm-configurations/rules.md)**, verify the monitored items, targets, and whether the rules are enabled.
- If you imported a [dashboard](../ProductFeatures/data-visualization/dashboard.md), open it and check the data source and query scope.
