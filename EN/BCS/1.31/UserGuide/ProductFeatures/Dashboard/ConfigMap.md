# ConfigMap

A ConfigMap stores non-sensitive configuration data that can be consumed by Pods as environment variables, command-line arguments, or mounted configuration files.

Entry: **Configuration > ConfigMaps** in the Dashboard.

## List and Details

The list shows the ConfigMaps in the scope of the selected view. Click a name to view the details, including the data, labels, annotations, and YAML.

## Create

Click **Create**. Form mode and YAML mode are supported:

- Form mode: Enter the name, namespace, labels, and annotations, and add data as key-value pairs.
- YAML mode: Edit the YAML directly.

## Update and Delete

- **Update**: Modify the data and submit. You can show the diff to confirm the changes. After a ConfigMap is updated, Pods that mount it as files pick up the new content automatically after a while, whereas Pods that reference it as environment variables must be restarted for the change to take effect.
- **Delete**: Before deleting, make sure no workload still references the ConfigMap.

## Related Resources

The **Configuration** category also provides **BscpConfigs**, which declare BlueKing Service Configuration Platform (BSCP) configurations in the cluster and can be edited in a form.
