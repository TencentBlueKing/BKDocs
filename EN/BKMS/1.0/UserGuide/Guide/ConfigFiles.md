# Configuration Files

Configuration files put files into the application container for the process to read at startup and at runtime. At deploy time the platform mounts them at the path and file name on the file, for example `/data/conf/app.properties`.

Two kinds are supported:

- **Framework configuration file**: The configuration the framework reads at runtime. YAML for tRPC, XML for TAF.
  - One per application. Created with the application, it cannot be deleted, and it is always mounted into every environment.
  - The tRPC file name cannot be changed. The TAF file name can.
- **Other configuration files**: Extra files the business puts into the container, such as an Nginx config or business `properties`.
  - Create them as needed, and mount them into every environment or into selected environments.

![Configuration files](../assets/68827602.png)

## Per-environment Configuration

When this is off, every environment uses the same content. When it is on, the two kinds of files are written differently, and changing the default has a different effect.

| | Framework configuration file | Other configuration files |
| --- | --- | --- |
| What the environment stores | The diff against the default (or content maintained independently for that environment) | The full file for that environment |
| What takes effect in the container | The default merged with that environment's diff | An environment configured on its own uses its own content. The others use the default |
| Effect of changing the default | Applies to every environment. An environment that already has a diff merges that diff onto the updated default | Applies only to environments that have not been configured on their own |

### Merge Rules for a Framework Configuration File

Default:

```yaml
server:
  app: demo
  service:
    - name: trpc.demo.hello
      ip: 127.0.0.1
      port: 8000
      protocol: trpc
    - name: trpc.demo.admin
      port: 9000
log:
  level: info
```

To change the log level to `debug` only in the test environment, the diff for that environment is only:

```yaml
log:
  level: debug
```

What takes effect in test is the default plus that one change. TAF works the same way: write only the items you want to change, for example one line inside the `<server>` section.

**Note:** In tRPC YAML, a list must be written in full. Take `service` above. However many items the diff contains, that environment ends up with only those items. Items you omit are not kept from the default. To change the port of `trpc.demo.hello` to `8001`, write both services:

```yaml
server:
  service:
    - name: trpc.demo.hello
      ip: 127.0.0.1
      port: 8001
      protocol: trpc
    - name: trpc.demo.admin
      port: 9000
```

Before you save, switch to **Full content** or open **Mount preview** and check the merged result for each environment.

## Use Environment Variables in Configuration

Variable layers and priority are in [Environment Variables](EnvironmentVariables.md). Variables provided by the platform are in [Built-in Environment Variables](BuiltinEnvVars.md).

| Syntax | How it is substituted | Files |
| --- | --- | --- |
| `${Key}` | Resolved by the tRPC framework when the process starts. The platform does not substitute it | tRPC framework configuration |
| `${{ env.Key }}` | Substituted by the platform with the real value before delivery | TAF framework configuration; other configuration files that have **Render environment variables** turned on |

A tRPC framework configuration also uses `${{ env.Key }}` when the real value must be written before delivery.

> **Security:** Do not render passwords, tokens, private keys, or other sensitive variables into a configuration file. The rendered result can be stored in a configuration version, a deployment snapshot, or a local export. Read secrets at runtime from environment variables or a Kubernetes Secret.

## FAQ

**Q: Save succeeded. Why did production not change?**

A: Saving only writes configuration. Redeploy that environment for the change to take effect.

**Q: I changed the default. Why did one environment not change?**

A: For other configuration files, an environment that has been configured on its own no longer follows the default. Change it in that environment, or make it follow the default again. For a framework file, check whether that environment's diff already sets the same item. If you changed a list, the diff must contain the full list.
