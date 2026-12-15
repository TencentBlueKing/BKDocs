# How to request permission by topology node for an execution

Starting with 3.11, execution operations such as script execution, file transfer, and starting a job can request and check permission on a **business topology node** in CMDB. You no longer have to request the whole business or each host.

## How to use it

1. In the IP selector, use topology node selection and check clusters, modules, and other nodes
2. If the current account lacks execution permission on those nodes, submit opens a permission request. The scope is the selected nodes and the hosts under them
3. After approval, script execution and file transfer to hosts under that node pass the permission check

Hosts selected by IP / Host ID are still authorized per host. Dynamic groups keep their existing authorization.

## Notes

- Business sets and tenant sets do not support dynamic groups or containers. Topology permission follows the host topology that can actually be selected in that scope
- Permission policies are managed by the permission center. Job only consumes the topology scope that has already been granted
- Selecting every node in the business asks for confirmation, so a task is not sent to every host by mistake
