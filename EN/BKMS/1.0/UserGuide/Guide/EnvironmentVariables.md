# Environment Variables

Environment variables are how an application reads configuration at runtime. BlueKing Service Governance Platform manages them in layers. Shared variables can be defined once and applied in many places, while an environment can still make an exception and an application can still override a value.

## Layers and Priority

Variables with the same name are overridden from highest to lowest:

| Priority | Source | Where it is defined |
| --- | --- | --- |
| 1 | Application variable | Application Configuration → Environment Variables |
| 2 | Service dependency and Polaris-injected variables | The matching service configuration |
| 3 | Environment-specific variable | Environment Management → Environment Configuration |
| 4 | Shared variable for selected environment categories | Environment Management → Shared Environment Variables |
| 5 | Shared variable for every environment | Environment Management → Shared Environment Variables |
| 6 | Built-in system variable | Injected by the platform. Read-only |

**Override example:** If a shared variable defines `DB_HOST=mysql-dev.example.com` (scope: development), and a development environment also defines `DB_HOST=localhost`, applications in that environment receive `localhost`. If the application itself also defines `DB_HOST=127.0.0.1`, that application receives `127.0.0.1`.

---

## Shared Environment Variables

Shared environment variables hold configuration used by more than one environment, so it is not maintained repeatedly.

Open Environment Management → Shared Environment Variables.

![Shared environment variables](../assets/45608622.png)

Every shared variable must declare a scope. Two modes are supported:

- **All**: Every environment inherits the variable.
- **Selected categories**: Check one or more environment categories (development, test, staging, production). Only environments in those categories inherit it.

## Environment-specific Variables

An environment-specific variable applies in a single environment. Use it for configuration that belongs only to that environment, or to override a shared variable.

In the top navigation, click **Environment Management**, select the target environment, and open the **Environment Configuration** tab.

![Environment-specific variables](../assets/45608676.png)

> The variables that finally take effect in an environment are the shared variables plus the custom variables. Custom variables configured here have higher priority and override a shared variable with the same name.

---

## Application Variables

Application variables are the highest layer, and they apply only to the current application. Use them when each application needs its own setting, for example when different applications connect to different backends.

Open the application page, choose **Application Configuration** in the left navigation, and open the **Environment Variables** tab.

![Application variables](../assets/45608690.png)

> Application variables have the highest priority. A name collision overrides the environment-level variable the application inherited.

### View Environment-level Variables

On the application's environment-variables page, **View environment-level variables** opens a side panel with every effective variable the application inherits from the environment, including shared variables and environment-specific variables.

![View environment-level variables](../assets/45608708.png)

The panel can switch by environment tab (production, staging, integration, test, and so on), so you can compare variables across environments.

---

## Best Practices

### Which Layer to Use

| Case | Recommended layer | Example |
| --- | --- | --- |
| A gateway address shared by every environment | Shared variable (all) | `GATEWAY_DOMAIN=https://gw.example.com` |
| Different database hosts per environment category | Shared variable (selected categories) | Development `DB_HOST=mysql-dev.example.com`, production `DB_HOST=mysql.example.com` |
| One environment needs debug turned on temporarily | Environment-specific variable | `LOG_LEVEL=DEBUG` |
| One application connects to a specific backend | Application variable | `APP_SERVER_NAME=trpc1` |

### Reference Environment Variables in Application Configuration

There are two ways to reference an environment variable under **Application Configuration → Configuration Files**. Per-environment configuration of files is in [Configuration Files](ConfigFiles.md).

| Syntax | How it is substituted | Files |
| --- | --- | --- |
| `${Key}` | Resolved by the tRPC framework when the process starts. The platform does not substitute it | tRPC framework configuration |
| `${{ env.Key }}` | Substituted by the platform with the real value before delivery | TAF framework configuration; other configuration files that have **Render environment variables** turned on |

A tRPC framework configuration uses `${Key}`:

```yaml
server:
  app: ${BKMS_ENV_NAME}
  server: ${APP_SERVER_NAME}
```

When the real value must be written before delivery, a tRPC framework configuration also uses `${{ env.Key }}`.

A TAF framework configuration uses `${{ env.Key }}`. The platform substitutes the real value before delivery.

Other configuration files need **Render environment variables** turned on in the file information. After that, `${{ env.Key }}` in the file is replaced with the real value before delivery.

> **Security:** Do not use `${{ env.Key }}` to render passwords, tokens, private keys, or other sensitive variables into a configuration file. The rendered plaintext can appear in a configuration version, a deployment snapshot, or an exported file. Read secrets at runtime from container environment variables or a Kubernetes Secret.

### If a Variable Does Not Take Effect

1. Open Application Configuration > Environment Variables, and click **View environment-level variables** to see the full list.
2. Check whether the same name is overridden at another layer.
3. Confirm that the shared variable's **environment categories** include the target environment.

## FAQ

**Q: After I change a shared variable, do deployed applications pick it up automatically?**

A: No. An environment-variable change takes effect only after the application is redeployed.

**Q: If the same key has different values for different environment categories in shared variables, is that a conflict?**

A: No. Shared variables are isolated by **environment category**. The same name under different categories does not interfere. For example, `DB_HOST` can be `mysql-dev.example.com` for development and `mysql.example.com` for production.

**Q: What is the difference between an application variable and an environment-specific variable?**

A: An environment-specific variable applies to every application in that environment. An application variable applies to a single application. When both define the same name, the application variable wins.
