# How to implement multi-instance collection

Multiple instances refer to the same service deployed in different configurations on the same server or different servers. For example: redis has deployed two instances 6379 and 6380 on the same server, and the passwords of the two instances are different.

Configuration method:

* 1) CMDB configures multiple service instances
* 2) Collection configuration uses CMDB variables

## CMDB configures multiple service instances

<!-- FIGURE-PENDING EN-0372 -->

**Configuration path**: Navigation → Business → Business Topology → Module Settings → Service Instance Settings → Process Settings → Label Settings (optional)

Open the module in the CMDB business topology and select the service instances on the host.

> For this configuration, use free configuration mode when multiple instances under one module require different settings.

Create two Redis service instances on the same host. Set one instance to port `6379` and the other to `6380`. Verify that each instance has a distinct process binding. See [Glossary](../../Term/glossary.md).

Labels can supply values that differ by service instance. The example uses the label key `redis_password` to illustrate variable lookup.

> **Note**: From a security perspective, it is generally not recommended to store passwords in tags.

## Collection configuration uses variable parameters

<!-- FIGURE-PENDING EN-0373 -->

* Open the recommended variables for the plugin’s runtime parameters. Select the variables associated with the service instance.
* Bind the Redis address and port to the corresponding process attributes. The following expressions resolve the address and the first configured port for each instance.

   `{{target.process["redis-server"].bind_ip}}`
   `{{target.process["redis-server"].bind_info[0].port}}` #The first port of the service instance

> Note: `redis-server` is the process name, and the plug-in classification must be the type of `service instance`

* Use a service label variable if the plugin needs a non-sensitive value specific to the instance. The legacy example uses the following key for illustration only.
   `{{target.service.labels['redis_password']}}`

For more variable lists, see [Variable List](../integrations-metrics/variables.md).

## Dynamic collection and monitoring

The collection target is selected dynamically, based on a certain service module or even any node.

The monitoring target also chooses a dynamic method.
