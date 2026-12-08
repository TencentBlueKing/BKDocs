# Application Configuration Files

`bkms-cli app app-cfg-file` views and updates application configuration files:

- `view`: View the configuration content and metadata.
- `edit`: Update the configuration content.

Configuration is split into the default `content` and the environment override `overlayContent`. With `--env`, the command operates on the environment overlay. The content that finally takes effect is the merged `compiledContent`.

## View Configuration

```shell
bkms-cli app app-cfg-file view \
  --app <app-id> \
  [--env <env-name>] \
  [--name <file-name>] \
  [-o json|yaml|jq=<expr>]
```

If there is more than one configuration file, select it with `--name`.

Examples:

```shell
# View the default configuration
bkms-cli app app-cfg-file view --app my-trpc-app

# View the override for an environment
bkms-cli app app-cfg-file view --app my-trpc-app --env test -o json

# Export the configuration content
bkms-cli app app-cfg-file view \
  --app my-trpc-app \
  -o 'jq=.content' > trpc_go.yaml
```

## Edit Configuration

```shell
bkms-cli app app-cfg-file edit \
  --app <app-id> \
  [--env <env-name>] \
  [--name <file-name>] \
  (-f <file-path> | --file-content <content>) \
  [--description <desc>] \
  [--view-compiled-content]
```

| Flag | Description |
| --- | --- |
| `--app` | Application ID |
| `--env` | Environment name. Omit it to edit the default configuration |
| `--name` | Configuration file name. Required when there is more than one file |
| `-f` | Read the content from a local file |
| `--file-content` | Pass the configuration content directly. Use this or `-f`, not both |
| `--description` | Version note for this change |
| `--view-compiled-content` | Print the merged result after the update |

Example:

```shell
bkms-cli app app-cfg-file edit \
  --app my-trpc-app \
  --env test \
  -f trpc_go_test.yaml \
  --description "Adjust the test-environment port" \
  --view-compiled-content
```

> **Security:** An exported file and `compiledContent` may contain rendered configuration. Do not render passwords, tokens, private keys, or other sensitive variables into a configuration file. Delete local files securely after use. Do not commit them or upload them to a ticket.

## FAQ

### `no app config file found`

Confirm the application ID and environment name, and that the application has initialized its configuration files.

### `multiple app config files found`

Pass `--name` with one of the file names listed in the error.

### `app config file is not editable`

The configuration is managed by an external system such as BSCP. Change it in that system.

### `only one of --file or --file-content can be specified`

Use only one of `-f` and `--file-content`.
