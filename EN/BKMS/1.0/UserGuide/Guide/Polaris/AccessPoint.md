# Polaris Access Point

Register a Tencent Cloud Polaris instance under **Workspace Settings → Polaris Access Point**, bind clusters to it, and install `bcs-polaris-operator`. Environments on a bound cluster use that instance for service registration and discovery.

An unbound cluster cannot use Polaris. One cluster can be bound to only one access point.

## Before You Register

On the Tencent Cloud Polaris instance, prepare the console address, the client address, and a token. Addresses are on the instance information page. See [View instance information](https://cloud.tencent.com/document/product/1364/65866).

### Addresses

| Field | What to enter |
| --- | --- |
| Console URL | IP or domain of the Polaris console. A protocol, port, and path are allowed. If the protocol is omitted, the platform uses `http://` |
| Client address | IP or domain only, with no protocol and no port. Enter 1 to 10 addresses. Duplicates are dropped. Use an intranet address when you have one |

Ports are fixed. Do not enter them. You can enter more than one client address. The first item under **Client address** is used to manage services and register instances. Every item you enter is used for service discovery.

| Port | Purpose | Description |
| --- | --- | --- |
| 8090 | Manage services and register instances | The platform, and `bcs-polaris-operator` in the cluster, use the first item under **Client address**: `http://<address>:8090` |
| 8091 | Service discovery | The Polaris SDK in the application uses every **Client address** you enter: `<address>:8091` |

### Token

In the Polaris console, under **Users** or **User groups**, create a user or user group for BKMS and copy its token. Under **Policies**, grant that user or user group read and write on the namespaces the business will use.

**Note:** The connectivity test only checks that Polaris accepts the token. It queries the user list and does not check namespace write permission. A sub-account that cannot query users fails the test. If the test passes but creating a service is rejected, add write permission under **Policies**.

**Note:** Fill in the token. With console authentication on and no token, services created by the platform are not protected. Client authentication on port 8091 is separate: the platform does not check it and does not pass a token to the application. Turn it off for an instance used here. See [Configure authentication](https://cloud.tencent.com/document/product/1364/70436).

## Register an Access Point

Open **Workspace Settings → Polaris Access Point** and click **Create**.

### Fill In the Connection

1. **Name**. Unique in the workspace, up to 32 characters. For example, `Tencent Cloud Polaris - Guangzhou`.
2. **Console URL**, **Client address**, and **Token**. A pasted client address that includes a protocol or a port is reduced to the IP or domain.
3. Click **Test connection**. When the address or the token has changed, save stays blocked until the test passes. A successful test lists the namespaces on this instance. The system namespace `Polaris` is left out, and the result shows whether console authentication is on.
4. **Bind clusters**. A cluster already bound to another access point is moved to this one on save. Existing environments on the cluster, and environments created later, use this instance.

**Note:** A shared cluster can be bound. The component on a shared cluster is maintained by the platform. The workspace cannot install it.

### Install the Component

Install `bcs-polaris-operator` on each bound cluster. Without it, instances are not registered. The namespace is `bcs-system`. Choose a chart version.

The platform sets the Polaris connection from the access point and leaves the other install values unchanged:

| Parameter | Value |
| --- | --- |
| `polaris_api_type` | `HTTP_ADMIN` |
| `BK_BCS_polaris_api_path` | The first item under **Client address**, port 8090 |
| `BK_BCS_polaris_api_version` | `v2` |
| `BK_BCS_polaris_auth_mode` | `X-Polaris-Token` |

The token is not in this list.

After a client address changes, update the component on clusters where it is already installed. Changing only the token does not require an update. The new token is used on the next deployment. See [Cluster Components](../ClusterComponents.md).

## Using the Access Point

A Polaris configuration can include only environments on the same access point. An environment whose cluster is not bound cannot be selected. Two environments on different access points cannot be put in one configuration.

Namespaces are read from the Polaris instance. They are not the fixed list used by the platform Polaris (`Test`, `Production`, `Development`, `Pre-release`). If the name does not exist yet, Polaris creates the namespace when the service is created.

Importing an existing Polaris service does not ask for that service's own token. The access-point token is used.

Weight factor and dynamic weight are not available on a Tencent Cloud instance registered here. See [Polaris Configuration](Overview.md) for the platform Polaris.

## Change, Unbind, and Delete

Changing the client address or the token runs the connectivity test again. Save is allowed only after it passes. Changing the name or the console URL does not run the test.

After a token is replaced, the platform calls Polaris with the new token immediately. Configurations already delivered to the cluster pick up the new token on the next deployment. Disable the old token in the Polaris console after nothing is still calling with it.

| Action | When it is refused |
| --- | --- |
| Unbind a cluster, or bind it to another access point | An environment on the cluster is still an available environment of a Polaris configuration. Remove it from that configuration first |
| Delete the access point | A cluster is still bound, or a Polaris configuration still points at this access point. Clearing the available environments does not release the configuration. Remove those configurations first |
| Remove the cluster from the workspace | The cluster is still bound to an access point. Unbind it first |

## FAQ

**Q: The connectivity test reports a network failure.**

A: The platform could not reach port 8090 on the first **Client address** within 10 seconds. If the platform and Polaris are not in the same VPC, turn on public client access and add the platform egress IP to the allowlist. The failure message lists that IP.

**Q: The test says the token is invalid, but I just copied it.**

A: Copy it again from **Users** or **User groups**. The test queries the user list. A sub-account with only namespace permission, and no permission to query users, fails this check.

**Q: The test passed, but creating a service or registering an instance fails.**

A: The test does not check write permission. Under **Policies**, grant read and write on the namespaces you use.

**Q: The service exists in Polaris, but instances never appear.**

A: Install `bcs-polaris-operator` on the cluster, and confirm the cluster can reach port 8090 on the first **Client address**.

**Q: Instances are registered, but callers cannot discover them.**

A: Allow port 8091 from the cluster to every client address. If client authentication is enabled on the Polaris instance, turn it off. The platform does not send a token for port 8091.

**Q: An environment cannot be selected in a Polaris configuration.**

A: Bind the environment's cluster to an access point first. If other environments are already selected, they must be on the same access point.
