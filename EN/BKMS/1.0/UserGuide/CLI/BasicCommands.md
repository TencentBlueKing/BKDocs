# Basic Commands

This page lists common query and management commands for `bkms-cli`. [Log in](QuickStart.md) first.

## Workspace

List workspaces you can access:

```shell
bkms-cli workspace list
```

Set or clear the default workspace:

```shell
bkms-cli workspace set <workspace-id>
bkms-cli workspace unset
```

Most commands act on the current workspace. If none is set, pass `--workspace <workspace-id>`.

## Environment

List environments in the current workspace:

```shell
bkms-cli env list
```

The result includes the environment name, category, and the bound cluster and namespace. Environments can only be queried. Create and edit them on the platform.

## Application

### Create an Application

Create an application from a YAML file:

```shell
bkms-cli app create -f <spec-file> [--workspace <workspace-id>]
```

A minimal tRPC application:

```yaml
name: my-trpc-app
type: trpc
buildConfig:
  sourceType: imageRegistry
  imageBuildConfig:
    name: registry.example.com/my-team/my-trpc-app:v1.0.0
appModelSpec:
  command:
    - /app/bin/server
  trpcSpec:
    language: go
    fileName: trpc_go.yaml
    filePath: /app/conf
```

Supported application types are `trpc`, `taf`, `helm`, and `agones`. Build sources include an image registry, a code repository, and a pipeline. For a complex configuration, create the application on the platform first, then maintain it against that configuration.

> **Security:** Do not put a repository password, token, or private key in the YAML and commit it. Configure private-repository credentials in the platform credential store.

### Query Applications

```shell
bkms-cli app list
bkms-cli app list -o json
```

Filter by name with `jq`:

```shell
bkms-cli app list -o json | jq '.[] | select(.name == "demo-app")'
```

## Instance

List application instances in an environment:

```shell
bkms-cli app instance list --app <app-id> --env <env-name>
```

The result includes the instance name, IP, image, status, and health. Deploy, update, and grayscale commands are in [CLI Deployment Management](DeployManagement.md).

## Build

Trigger an image build:

```shell
bkms-cli app build create \
  --app <app-id> \
  --branch <branch> \
  --image-tag <tag>
```

Query build records:

```shell
bkms-cli app build list --app <app-id>
bkms-cli app build list --app <app-id> --keyword <keyword>
```

## Image

Query application images:

```shell
bkms-cli app image list --app <app-id>
bkms-cli app image list --app <app-id> --keyword <tag>
```

Before you deploy to a production environment, promote the image in **Artifact Management** on the platform.

## Configuration and Version

Show the CLI version:

```shell
bkms-cli version
```

Show the current configuration:

```shell
bkms-cli config view
```

The output shows the configuration file path, platform address, current user, and default workspace. The token should always be masked.

> **Security:** CLI configuration is usually at `~/.bkms/config.yaml`. Make sure the file is readable and writable only by the current user. Do not copy its contents into logs, screenshots, tickets, or a code repository.

## Output Format

Query commands can print JSON with `-o json`, then pass it to `jq`:

```shell
bkms-cli app list -o json | jq
```

## FAQ

### Get the Application ID

Run `bkms-cli app list` and copy the application's `ID`. You can also find it on the **Basic Information** page of the application details on the platform.

![View the application ID on the page](../assets/39896068.png)

### `required flag(s) "workspace" not set`

Run `bkms-cli workspace set <workspace-id>` first, or pass the workspace with `--workspace`.
