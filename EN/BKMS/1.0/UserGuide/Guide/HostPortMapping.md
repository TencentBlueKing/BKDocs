# HostPort Mapping

## Background

When an environment is bound to a federated cluster, a container is exposed through the HostPort of the node it runs on. After you declare a port, deployment allocates a node port and injects that port into the container environment.

Use it when:

- The application type is a model such as tRPC or TAF
- At least one environment is bound to a federated cluster
- A service inside the container must be reached from outside the cluster

## Declare Ports

Open the application details → **Network Access** on the left → **HostPort Mapping**.

1. On the left, enter the port the container listens on under **Container Port**. The right side generates **Environment variable for the node port**. The name is `BCS_RANDHOSTPORT_FOR_CONTAINER_PORT_<container port>`.
2. **Scope** lists every environment of this application that is bound to a federated cluster. **After you save, the same port declaration is written to all of those environments.** You do not configure them one by one.

![HostPort mapping](../assets/59587933.png)

## How Other Services Connect

After deployment, another service reaches this instance with **node IP + node port**. Read both from environment variables inside the container. Do not hard-code them.

| Value | Environment variable | Source |
| --- | --- | --- |
| Node IP | `BKMS_NODE_IP` | Built in by the platform |
| Reachable node port | `BCS_RANDHOSTPORT_FOR_CONTAINER_PORT_<container port>` | Injected by the platform after the port is declared |

For container port `8080`:

```go
package main

import (
	"fmt"
	"os"
)

func advertiseAddr() string {
	nodeIP := os.Getenv("BKMS_NODE_IP")
	nodePort := os.Getenv("BCS_RANDHOSTPORT_FOR_CONTAINER_PORT_8080")
	// Build the HostPort address reachable from outside the cluster
	return fmt.Sprintf("%s:%s", nodeIP, nodePort)
}
```

After you have `advertiseAddr()`, register it with service discovery. Other services can then reach this instance through the node IP and node port.

> **Security:** HostPort widens the network exposure of the node. Open only the ports the business needs, and restrict sources with a firewall, a security group, or an equivalent network policy. In production, prefer a shared Ingress or gateway. Do not expose node ports directly to the public internet.

## When It Takes Effect

- Saving only writes configuration. **Redeploy** the environments bound to a federated cluster before the change lands in the containers.
- In the view-mode **Scope**, an environment that has not been deployed is marked **Pending deployment**. Hover to see what changed, and jump to the deployment page.
- If some environments previously had different ports, saving unifies them into the same declaration.

## FAQ

**Q: Do I enter the container port or the node port?**

A: Enter the **container port** (the port the container process listens on). The platform allocates the node port at deploy time. Do not choose it yourself or hard-code it.

**Q: I changed the port, but production did not change.**

A: Saving only changes configuration. Deploy that environment again.

**Q: Can it apply to only some environments?**

A: The current product keeps one declaration per application. After you save, it is written to every environment bound to a federated cluster.
