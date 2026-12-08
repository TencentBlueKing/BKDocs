# Topology Management (Network Area)

A network area is the network scope of a group of server units that can communicate directly with each other, such as an enterprise LAN or a public cloud VPC (Virtual Private Cloud). It corresponds to the network area (cloud area) in CMDB.

BlueKing includes the default network area (ID 0) after initial deployment. When hosts have direct network connectivity with the BlueKing management plane, use a direct network unit under the default area. If the enterprise network is segmented (e.g. office network isolated from production, headquarters isolated from branches, domestic isolated from overseas), you can plan and create multiple network areas based on actual network connectivity.

## Concept Relationships

| Concept | Question it answers |
| --- | --- |
| Network Area | Which network scope does a host belong to? |
| Network Unit | Through what path are these nodes managed: direct to GSE, or via a Proxy? |
| Access Point | Through which addresses do other network units connect here? |

**Areas describe network ownership, units describe management paths, and access points describe connection addresses between units.** A network area can contain multiple network units. Dividing multiple units within the same area does not solve the problem of duplicate internal IPs among hosts.

## View Network Areas

Go to "Topology Management → Network Area" to view the list of network areas. Click a network area's name to open its details and view the network units and access points under it.

![Network areas](assets/feat-topo-area.png)

## Create a Network Area

On the "Network Area" page, click "New", fill in the network area name, cloud service provider, and other information, and submit. Node Manager first creates the network area in CMDB, then saves the network area record. Existing network areas can be managed via "Edit" or "Delete" in the list row.

> Creating an area only establishes ownership information; it does not automatically set up a Proxy, configure access points, or connect networks. Before installation, you still need to prepare the services and network connectivity required by the network unit.

## Create a Network Unit

Open the network area details, click the "+" next to the network unit tab, fill in a name, and select a unit type.

| Network Unit Type | Agent connection path | Required configuration | Proxy requirement |
| --- | --- | --- | --- |
| Direct unit | Agents connect directly to GSE. | The cluster, file, and data GSE addresses in the direct configuration. | No Proxy is used, and Proxies cannot be installed in it. |
| Non-direct unit | Agents connect to the unit's Proxy, which then connects to the upstream node. | Select the upstream network area, upstream network unit, and access point. | Requires a healthy Proxy providing control, file, and data channels. |

After a unit is created, its area and direct type cannot be changed by editing.

## Install Proxy

Open the network area details, select the target network unit, and click "Install Proxy". The page offers three methods: "Remote Installation", "Manual Installation", and "Offline Installation".

Proxy installation parameters are as follows.

- Internal IP is used to communicate with Agents in the unit. **The first internal IP must be a real internal address reachable by Agents and Proxies in the same unit**, and is used for the Relay service's listening and callback.
- Export IP is used to communicate with upstream GSE services, common in public network or NAT scenarios.
- Service IP is used to communicate with Agents, common in NAT scenarios; fill in the IP address that Agents can reach after NAT mapping.
- Login IP is the address the installation source uses to access the target host. For remote installation, fill in an address reachable from the installation source.
- The operating system must be Linux.
- Login port, login account, and authentication method are used for remote installation; credentials can be a password or a key.
- Business ownership determines which business the Proxy host is registered under in CMDB; the corresponding business permission is required.

### Remote Installation

Applies when the installation source can SSH into the target host. If the installation source is a direct network unit, the Node Manager backend initiates the installation. If the installation source is a non-direct network unit, the Proxy responsible for installation in that unit initiates it.

1. In "Install Proxy", select "Remote Installation" and fill in the host information, owning business, and SSH login information.
2. To adjust the default installation source or installation version, expand "Advanced Options" and set the "Installation Source" or "Proxy Version". Click "Installation Requirements" and follow the page instructions to check SSH connectivity from the installation source to the target host, as well as the network access policy from the target Proxy to the upstream access point.
3. Click "Go to Install", check the target hosts in the installation preview, and resolve any validation prompts. Once validation passes, click "Execute Install on All Nodes" to have Node Manager perform the installation remotely.
4. View installation progress in the task details. If a failure occurs, click "View Log" in the corresponding host's row to locate the issue. Once the task succeeds, confirm the node status in "Node Manager → Proxy".

![Remote installation of Proxy](assets/feat-topo-proxy.png)

### Manual Installation

Applies when you can log in to the target host yourself, and the target host can access the download and callback addresses in the installation instructions.

1. In "Install Proxy", select "Manual Installation" and fill in the host information and owning business. Manual installation does not require remote login credentials in the form.

   ![Manual installation of Proxy](assets/feat-topo-proxy-manually.png)

2. Click "Go to Install" and check the installation preview. Once validation passes, click "Execute Install on All Nodes" to enter the task details.

3. When the target host shows "Awaiting Manual Operation", click "Operation Guide" in that row.

   ![Manual installation guide for Proxy](assets/feat-topo-proxy-manually-guideline.png)

   In the panel that opens, click "Copy" to copy the installation command, then run it on the target host.

   ![Copy the manual installation command for Proxy](assets/feat-topo-proxy-manually-copy-command.png)

4. Return to the task details to check the execution status. Once the task succeeds, confirm the node status in "Node Manager → Proxy".

### Offline Installation

When the target host cannot access the download or callback addresses used for installation during the installation period, choose "Offline Installation".

1. In "Install Proxy", select "Offline Installation", fill in the host information and owning business, and select the target host's CPU architecture. Click "Go to Install", check the preview, and click "Execute Install on All Nodes".

   ![Offline installation of Proxy](assets/feat-topo-proxy-offline.png)

2. When the target host shows "Awaiting Offline Installation Result", click "Offline Installation Guide" in that row to download the offline installation package for the host.

   ![Offline installation guide for Proxy](assets/feat-topo-proxy-offline-command.png)

   ![Download offline installation package for Proxy](assets/feat-topo-proxy-offline-download.png)

3. Transfer the installation package to the target host, extract it, and run the installation script as `root` following the instructions.

4. Paste the JSON content printed by `installer.data.json` after the script succeeds into the result input box in the instructions, and click "Submit Result". The workflow will continue, and you can view the result in the task details.

   ![Submit offline installation result for Proxy](assets/feat-topo-proxy-offline-update-result.png)

> The offline installation package is generated per host and contains that host's dedicated configuration. After installation, the Proxy must still be able to connect to the upstream GSE access point configured for its network unit.

Multiple Proxies can be installed in one network unit for higher availability and load balancing.

## Access Point Management

An access point is a named set of GSE access addresses (cluster signaling, file, and data channels) configured on a network unit, for Proxies of other network units to connect to. When the same unit faces different networks, multiple access points can be configured, and downstream units choose the one they can reach.

> An access point only records the connection address. After changing an access point or upstream configuration, if you need to apply the change to existing nodes, click "Restart" on the corresponding status page. "Reload Configuration" is checked by default in the restart dialog; uncheck it if you don't need to reload the configuration.

## Topology Graph

"Topology Management → Topology Graph" shows the links between network units, giving an overall view of the management paths across areas.

![Topology graph](assets/feat-topo.png)

## Uninstall Proxy and Delete Network Area

- To uninstall a Proxy, go to "Node Manager → Proxy", select the target node, and click "Uninstall". In the Proxy list of a network unit, if the unit still has Agent hosts and only one Proxy remains, the "Uninstall" action for that Proxy is disabled on the page.
- To delete a network area, go to "Topology Management → Network Area", click "Delete" in the target area's row, and confirm.
