# Agent Management

Agent is BlueKing's basic managed node, and can be installed on hosts such as physical machines, cloud servers, and rich containers. Target hosts can connect directly to the BlueKing management plane, or access it via the Proxy of the network unit they belong to.

## Agent Status Query

Go to "Node Manager → Agent" to view the Agent status of hosts within the selected business scope, including Normal, Abnormal, and Not Installed. You can filter by network area, network unit, operating system, Agent version, and status, or quickly search by entering an IP, a network area ID:IP, or an Agent ID. After selecting hosts, you can use the "Batch" and "Copy" entries at the top.

![Agent status](assets/feat-agent-list.png)

## Install Agent

Click "Install Agent", choose "Remote Installation" or "Manual Installation", and fill in the owning business, network area, network unit, and host information. You can also add hosts via "Import". Remote installation requires login information; manual installation follows the instructions generated on the page. After filling everything in, click "Go to Install" and check and confirm the target hosts in the installation preview.

![Install Agent](assets/feat-agent-install.png)

For detailed steps, see the following quick starts.

- [Install Agent (Direct Network Unit)](../QuickStart/DirectUnitInstallAgent.md)
- [Install Agent (Custom Network Area)](../QuickStart/CustomCloudAreaInstallAgent.md)

> The installation pre-check matches existing hosts by network area and internal IPv4 or IPv6 address. If an existing host is matched and passes validation, the installation preview will prompt for confirmation. Once confirmed, the Agent is reinstalled using the existing host record. The host's CMDB network area must match the area of the selected network unit.

## Agent Maintenance

After the Agent is installed, routine maintenance operations include:

| Operation | Description |
| --- | --- |
| Reinstall | Reinstall the Agent on the target host. |
| Upgrade | Upgrade the Agent to a specified version. Upgrade packages are pushed via the GSE file channel and commands are issued via GSE, without SSH login to the target machine. |
| Restart | Restart the Agent service. The restart dialog has "Reload Configuration" checked by default; this re-renders the configuration and restarts the service. Uncheck it if you don't need to reload the configuration. The dialog also offers "Force Restart" or "Graceful Restart" (the default option, with a configurable timeout). |
| Uninstall | Uninstall the Agent from the target host. |
| Assign Network Unit | Assign a host that has not yet been assigned a network unit to a unit within the same network area. |
| Out-of-Band Management | Maintain the host's out-of-band management information. |

A single host can use the "Reinstall" action and more operations in its row menu. After selecting multiple hosts, you can run available actions from the "Batch" menu at the top. The progress of install, reinstall, upgrade, restart, and uninstall tasks can be viewed in "Node Manager → History".

![Agent maintenance](assets/feat-agent-ops.png)

## Proxy Status

Go to "Node Manager → Proxy" to view Proxy node information for each network unit. Click "Edit" in a target node's row to maintain node information, or use the operation menu to run upgrade, restart, and uninstall. To reload the configuration, click "Restart" and check "Reload Configuration".

> In the Proxy list of a network unit, if the unit still has Agent hosts and only one Proxy remains, the "Uninstall" action for that Proxy is disabled on the page.
