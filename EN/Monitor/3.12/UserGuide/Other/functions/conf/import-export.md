# Import and Export

Export collection configurations, alert rules, and their dependencies from the source business. Import them into the destination business and assign monitoring targets there.

## Preliminary steps

Open **Integrations → Import / Export**.

## List of main functions

* Export function
* import
* Import history

## Function Description

### Export

Search the export list or use its filters for nodes, service classifications, and data objects.

<!-- FIGURE-PENDING EN-0517 -->

Review the required plugins along with the selected configurations. The export excludes monitoring targets.

<!-- FIGURE-PENDING EN-0518 -->

### Import

In the destination business, upload the exported file, review the configurations and dependencies, and check each item’s import result.

<!-- FIGURE-PENDING EN-0519 -->

> If several configurations share the same monitoring targets, assign those targets together. If their targets differ, set them individually.

For a long-running task, return to **Import History** to check the results.

<!-- FIGURE-PENDING EN-0520 -->

> The history covers the last 30 days. To verify the imported targets, check the collection tasks and alert rules in the destination business. See [Importing and Exporting Configurations](../../../Appendix/import_export.md).
