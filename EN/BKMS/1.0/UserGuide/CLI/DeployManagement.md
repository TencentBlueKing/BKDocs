# CLI Deployment Management

## Introduction

`bkms-cli` can create the first release of an application, update it, and query deployment records.

Requirements:

- You are logged in.
- A default workspace is set.
- You know the target application's `appID`.

## Deploy

`bkms-cli app deploy create` deploys an application to an environment:

- `--app`: Application ID. Required.
- `--env`: Environment name. Required. Separate multiple environments with commas.
- `-f`: Deployment spec file. Required.

```shell
$ bkms-cli app deploy create -h
Create a new deploy for an application.

Supported application types: helm, trpc, taf.

Deploy file fields by type:

  [helm]
    imageTag:      Image tag (required)
    chartVersion:  Chart version
    valuesFile:    Values file ID
    trafficLane:   Traffic lane name

  [trpc]
    imageTag:      Image tag (required)
    replicas:      Number of replicas, >= 1 (required)

  [taf]
    imageTag:      Image tag (required)
    replicas:      Number of replicas, >= 1 (required)

Usage:
  bkms-cli app deploy create [flags]
```

A tRPC or TAF deployment file, `create.yaml`:

```yaml
# Replica count
replicas: 2

# Application image tag (the tag only; a full image address is not required)
imageTag: v1.0.5
```

Run the deployment:

```shell
$ bkms-cli app deploy create \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self \
  -f create.yaml
✓ Deploy created successfully
```

After it runs, check the new instance status under **Deployment Management → Instance List** on the platform.

## Query Deployments

`bkms-cli app deploy list` queries recent deployment records:

- `--app`: Application ID. Required.
- `--env`: Environment name. Required. Separate multiple environments with commas.
- `--keyword`: Keyword search. Optional.

1. Query deployment records:

```shell
bkms-cli app deploy list \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self
```

The result includes the deployment ID, cluster, namespace, image tag, replica count, status, operator, and time.

2. Filter by keyword:

```shell
$ bkms-cli app deploy list --app demo-trpc-helloworld-app-3tjjed --env self --keyword v1.0.5
```

## Update Modes

tRPC and TAF applications support four update modes. Each matches an update on the page:

| # | Name | What it does | Effect | When to use it |
| --- | --- | --- | --- | --- |
| 1 | Full update (`Full`) | Update the image version and the configuration together | Recreate the workload and Pods. New Pods receive traffic after they are ready | Code and configuration both changed; a full version iteration |
| 2 | Configuration-only update (`Config`) | Update application configuration only. The image version stays the same | Recreate the workload and Pods | Change environment variables, resource specs, volumes, or configuration-file content |
| 3 | Image-only update (`Image`) | Update the image only. Choose in-place update (`InplaceUpdate`) or rolling update (`RollingUpdate`) | `InplaceUpdate` restarts the container and keeps the Pod IP. `RollingUpdate` recreates the Pod | Code-only change, a hotfix, or keeping the Pod IP |
| 4 | Grayscale update (`Grayscale`) | Update the image of the specified Pod instances only (in-place by default) | Restart only those instances with the new image tag | Canary validation in production, or a small-traffic grayscale |

### Update Command

```shell
bkms-cli app deploy update --app <app-id> --env <env-name> -f <update-spec-file>
```

### 1. Full Update

`update-full.yaml`:

```yaml
updateMode: Full
imageTag: v1.0.6
```

Run:

```shell
$ bkms-cli app deploy update \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self \
  -f ./update-full.yaml
✓ Deploy updated successfully
```

### 2. Configuration-only Update

`update-config.yaml`:

```yaml
updateMode: Config
```

Run:

```shell
$ bkms-cli app deploy update \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self \
  -f ./update-config.yaml
✓ Deploy updated successfully
```

### 3. Image-only Update

In-place update:

```yaml
updateMode: Image
imageTag: v1.0.7
strategy: InplaceUpdate
```

Rolling update:

```yaml
updateMode: Image
imageTag: v1.0.7
strategy: RollingUpdate
```

Run:

```shell
$ bkms-cli app deploy update \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self \
  -f ./update-image.yaml
✓ Deploy updated successfully
```

### 4. Grayscale Update

`update-grayscale.yaml`:

```yaml
updateMode: Grayscale
imageTag: v1.0.8
instanceIDs: "my-app-pod-abc12;my-app-pod-def34"
```

Run:

```shell
$ bkms-cli app deploy update \
  --app demo-trpc-helloworld-app-3tjjed \
  --env self \
  -f ./update-grayscale.yaml
✓ Deploy updated successfully
```
