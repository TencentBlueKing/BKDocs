# How to implement multi-instance collection

Multiple instances refer to the same service deployed in different configurations on the same server or different servers. For example: redis has deployed two instances 6379 and 6380 on the same server, and the passwords of the two instances are different.

Configuration method:

* 1) CMDB configures multiple service instances
* 2) Collection configuration uses CMDB variables

## CMDB configures multiple service instances

<!-- FIGURE-PENDING EN-0666 -->

**Configuration path**: Navigation → Business → Business Topology → Module Settings → Service Instance Settings → Process Settings → Label Settings (optional)

Locate the module in the CMDB business topology and open its service instances.

> **Note**: For this example with two instances in the same module, configure each instance individually rather than using a shared template.

Create two Redis service instances with ports 6379 and 6380. For the role of each instance, see [the glossary](../../Term/glossary.md).

Check the labels for each instance separately. The example refers to the label key `redis_password`.

> **Note**: From a security perspective, it is generally not recommended to store passwords in tags.

## Collection configuration uses variable parameters

<!-- FIGURE-PENDING EN-0667 -->

* Identification 1: The variables filled in the running parameters can be viewed `Click to view recommended variables`
* Identification 2: Choose a different binding IP and port. `{{target.process["redis-server"].bind_ip}}` `{{target.process["redis-server"].port}}`

> Note: redis-server is the process name.

* Identification 3: Get the corresponding password and use the label function `{{target.service.labels['redis_password']}}`

For more variable lists, see [Variable List](../functions/addenda/variables.md).

## Dynamic collection and monitoring

The collection target is selected dynamically, based on a certain service module or even any node.

The monitoring target also chooses a dynamic method.
