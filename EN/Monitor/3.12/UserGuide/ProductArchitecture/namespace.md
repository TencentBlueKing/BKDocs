# Monitoring spaces

The monitoring space capability has been introduced since version V3.8 to support the namespace capabilities of different platforms, such as CMDB business, container management platform projects, PaaS developers' SaaaS applications, CI-built projects, etc.

## Select a space

Open the space selector in the upper left. Search for the business, project or application that owns the resources. After switching spaces, check the current name and reselect the time range and target before you query the data.

<!-- FIGURE-PENDING EN-0060 -->


## Check the space configuration

Check which resources are associated with the selected space. For a container project, verify the project and cluster. For a business, verify its hosts in CMDB. If the expected resources are absent, check your permissions and the resource association.

<!-- FIGURE-PENDING EN-0061 -->


## Capabilities and relationships

What functions a space has are related to the resources it has.

* The business space has host resources and has all functions. The host cannot cross businesses.
* 1 business contains multiple container projects, so the container project can see all k8s resources and Node resources of itself, and all k8s resources of all related container projects can be seen under the business
* R&D projects and PaaS applications do not depend on host and container resources, so they only have the function of active PUSH reporting, such as custom indicators, events, logs, Trace and other functions
