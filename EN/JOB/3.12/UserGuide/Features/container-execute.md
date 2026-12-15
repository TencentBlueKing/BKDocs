# Container Execution

Job can run scripts and transfer files to containers on cluster nodes where GSE is installed. Quick execution has supported containers since 3.9. Starting with 3.12, script and file steps in a job template or execution plan can also target containers.

Select containers by the BlueKing Container Service (BCS) topology: `Cluster - Namespace - Workload - Pod - Container`.

![image-20240806120536707](media/image-20240806120536707.png)

## Workloads you can select

Besides common workloads, CRD (Custom Resource) is supported:

- Deployment
- StatefulSet
- DaemonSet
- CronJob
- Job
- **CRD / custom resource**, including custom workloads managed in CMDB such as GameStatefulSet and GameDeployment

You can also filter by container attributes (such as container name or UID), or copy the container ID in the selector.

## Where to use it

- Quick script execution / quick file transfer: switch the target selector to containers
- Script and file steps in a job template or execution plan: the execution target can be a container
- Global variable type `execution target`: save a set of containers and reuse them across steps

Business sets and tenant sets cannot select containers.

The feature is controlled by `job.features.containerExecution`. When it is off, the selector has no container tab.

## Execution result

The container result page shows the Pod, cluster, and namespace of the Container so you can locate the target. The container ID can also be copied in the selector.

![image-20240806120721564](media/image-20240806120721564.png)