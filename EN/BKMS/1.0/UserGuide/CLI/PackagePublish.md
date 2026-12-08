# Package Publish

Package publish uploads a locally built binary to the target Pod and restarts the business process. Use it in non-production environments such as development and test. **Do not use it in production.**

## Requirements

1. The machine that runs the command can reach the target cluster API server or the BCS gateway.
2. [Development mode](../Guide/TrpcDevMode.md) is enabled on the target environment, and the application has been redeployed so the configuration is in effect.
3. `bkms-cli` is logged in, and a default workspace is set.
4. The account has project view, cluster view, and namespace-scoped resource permissions on the target BCS cluster.
5. The file to upload is a binary that can run on the target container's operating system and CPU architecture.

> **Security:** Package publish writes and executes code in a running container. Grant it only to people who need to debug. When you are done, turn off development mode and redeploy. Do not use it to bypass image build, artifact promotion, or the production release process.

## Command

```shell
bkms-cli app publish \
  --app <app-id> \
  --env <env-name> \
  --instance-ids <pod-name-1>,<pod-name-2> \
  -f /absolute/path/to/binary
```

| Flag | Description |
| --- | --- |
| `--app` | Application ID |
| `--env` | Target environment name |
| `--instance-ids` | Target Pod names, separated by commas |
| `-f` | Absolute path of the local binary |

Publish handles the target Pods one by one. After it finishes, **Deployment Management → Instance List** shows the hot-update status, operator, and time.

## Set the Binary Path

If the application name and the binary name inside the container differ, set an application environment variable:

```text
BKMS_DEVMODE_BINARY_PATH=/usr/local/app/bin/server
```

Redeploy the application after you set it. Both tRPC and TAF applications then use this path first and no longer look up the binary automatically.

If it is not set, tRPC looks in the conventional directory for an executable with the same name as the application. TAF identifies the executable from the running business process, so that process must be running when you publish.

## FAQ

### `cannot execute binary file`

The binary platform does not match the target container. To publish a Go binary to Linux amd64:

```shell
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o <binary-name> .
```

### `Unauthorized: lost user`

The user token has expired. Run `bkms-cli login` again.

### Binary Not Found

Confirm that the application name matches the binary name, or set the path inside the container with `BKMS_DEVMODE_BINARY_PATH`, then redeploy the application.
