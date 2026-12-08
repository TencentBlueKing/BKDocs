# Polaris Configuration

## Introduction

The platform provides one Polaris management entry: **Application Management → Configuration → Polaris**.

![Polaris configuration](../../assets/39741162.png)

## When Changes Take Effect

When you add a configuration, choose one of the two modes. The choice cannot be changed after creation.

| Mode | When the instance is registered | Credentials and port | Redeploy after a change? |
| --- | --- | --- | --- |
| Take effect immediately | After save, the platform registers with Polaris directly. It does not depend on an application deployment | Not written into application environment variables. View the token in the Polaris console | No. Every change is synced on save |
| Take effect on next deployment | Registered only after that environment is redeployed | The service port and token are written into application environment variables | Yes, when you change the instance name, service port, or Polaris token, or when you add an environment to the available environments |

**Note:** With **Take effect on next deployment**, the platform writes credentials into application environment variables named `<instance name>_polarisToken` and `<instance name>_serviceport`. Check them under **View credentials**. With **Take effect immediately**, those two variables are not written. **View credentials** sends you to the Polaris console, and only the Polaris owner can see the token.

**Note:** In a **Take effect on next deployment** configuration, the instance name, service port, and Polaris token are delivered with the application deployment. Fields that only affect registration information, such as health checks and service tags, are delivered to the cluster on save when that environment has already been deployed and those three items have not changed. You do not need another release.

**Note:** With **Take effect on next deployment**, changes that some environments have not redeployed yet are listed together, and you can jump to that environment's deployment page.

**Note:** Either mode, when an instance is registered or removed, is also affected by the lifecycle and health probes. See [Lifecycle](Lifecycle.md).

## Health Check

After the health check is enabled, Polaris decides whether an instance is healthy from heartbeats. Unhealthy instances no longer receive traffic. Who reports the heartbeat depends on the effective mode:

- **Take effect on next deployment**: The platform appends service-registration information to the framework configuration file, and the tRPC framework reports heartbeats automatically.
- **Take effect immediately**: The platform does not change the framework configuration. The business must report heartbeats itself.

## Service Tags and Variable References

Service tags can reference an environment variable of the application in that environment with `${{ env.<Key> }}`, for example `${{ env.BKMS_ENV_NAME }}`. Variables you can reference are listed in the **Environment Variables** panel, per environment, and the expression can be copied. Tags can also be entered as text, one `key=value` per line.

![Service tags referencing variables](../../assets/67168783.png)

## Linked Environments and Weight

**Linked environments** adjusts instance weight per environment. Deployed environments and environments that are not deployed are handled separately.

Click **Adjust weight** to change it. **For a deployed environment, the save is synced to every instance in that environment immediately. A redeploy is not required.** For an environment that is not deployed, the value is the weight used the first time the instance registers.

If some instances were given their own weight in the instance list, the row shows **Some instances overridden**. Saving here sets every instance in that environment to the new weight.

**Dynamic weight** requires **Weight factor** to be turned on in the Polaris configuration first. Save, then go back to **Adjust weight** and turn on **Dynamic weight** for the environment. Polaris adjusts the actual weight from the baseline according to the instance machine type. Use it when machine types differ a lot. When machine types are similar and load is even, leave it off.

## FAQ

### The Service Is Healthy, but the Polaris Health Check Fails

A: Confirm that the service `name` in the tRPC configuration matches the Polaris service name, and that the listen `ip` and `port` are correct. For tRPC-C++, also set `registry_name: polaris` in the server configuration.

### Use Different Polaris Services for Test and Production

A: Choose the environments under **Polaris Configuration → Available Environments**. Only instances deployed in those environments are registered with the specified Polaris service.

![Choose environments](../../assets/39741363.png)

### Make Sure the Service Shuts Down Gracefully

A: Registration and deregistration follow the Kubernetes lifecycle by default. After the service starts and becomes Ready, the instance is registered with Polaris. When the service exits (Terminating) or fails, it is deregistered from Polaris automatically. See [Lifecycle](Lifecycle.md).

### Deleting a Polaris Service Created by the Platform Fails

A: Before Polaris deletes a service, it checks whether the service still has instances. Clear the registration on the Service Governance platform first:

1. Remove the available environments from the Polaris configuration and save.

![Clear available environments](../../assets/40361427.png)

2. Roll out a deployment in every environment that uses Polaris. After the rolling deployment, instances are removed from Polaris.

![Rolling deployment](../../assets/40361474.png)

3. Delete the Polaris configuration.

### Dynamic Weight Cannot Be Turned On

A: Dynamic weight depends on the weight factor. Edit the Polaris configuration, turn on **Weight factor**, save, then turn on **Dynamic weight** under **Linked environments → Adjust weight**. The weight factor can be enabled only for a Polaris service **generated by the platform**.

### Do I Need to Redeploy After Changing Polaris Configuration?

A: It depends on the effective mode.

**Take effect immediately**: Every change is synced on save. A redeploy is never required.

**Take effect on next deployment**:

| Change | Redeploy? |
| --- | --- |
| Instance name, service port, or Polaris token | Yes |
| An environment was added to the available environments | Yes. It is registered only after that environment's first deployment |
| Health check or service tags | Not required if that environment is already deployed and the three items above are unchanged. Otherwise it waits for the next deployment |
| Weight or dynamic weight of a deployed environment | No. Synced immediately on save |
| Weight of an environment that is not deployed | No separate release. It takes effect on the first deployment |
| Polaris owner | No |

When a redeploy is required, the Polaris page lists the environments that still need one. If you changed the workload itself (replica count, resource specs, environment variables, the run command, and so on), you still need to redeploy.
