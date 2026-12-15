# Custom Resources

The Dashboard supports viewing and managing the CustomResourceDefinitions (CRDs) in a cluster and their custom objects.

## CRD List

Entry: **CRD** in the Dashboard.

Since version 1.31, the CRD list supports all **APIResources** in the cluster: in addition to resources registered through a CustomResourceDefinition, other resource types discoverable in the cluster API can be found and viewed here, without a dedicated page for each resource type.

After a CRD is selected, the page shows the list of custom objects of that type, with custom fields from the additional columns (additionalPrinterColumns) defined in the CRD.

## Manage Custom Objects

- **Create**: Click **Create** and create a custom object in YAML.
- **View**: Click a name to view the details and YAML of the object.
- **Update / Delete**: Modify the YAML and submit, or delete the object.

> Note: Some cluster-scoped resources cannot be created in a shared cluster. The page shows a message that shared clusters do not support the creation of this resource.

## Associated Pod List

Since version 1.31, the details page of specific types of custom resources (for example, workload-like CRDs that manage Pods) shows the associated **Pod list**, so you can check Pod status, logs, and monitoring just as with native workloads.

## CRDs for Game Scenarios

The platform provides dedicated menus and enhanced management pages for the following custom resources commonly used in game scenarios:

- **GameDeployments** and **GameStatefulSets**: Enhanced workloads for game scenarios. Scaling, updating, viewing Pods, and other operations are supported. See [GameWorkload](./GameWorkload.md).
- **HookTemplates**: The hook templates used in the GameWorkload release process.

## Data Synchronization

Since version 1.31, CRD resources are supported when the platform synchronizes container data to BlueKing CMDB, so that custom workloads can be viewed in CMDB in one place.
