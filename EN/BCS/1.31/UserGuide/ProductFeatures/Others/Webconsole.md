# WebConsole

## Introduction

WebConsole is the online command-line service provided by BCS. It can be used in two ways:

- **Cluster WebConsole**: Opens a terminal with kubectl preinstalled, in which you can view and operate cluster resources with kubectl.
- **Container WebConsole**: Enters a container of a specified Pod directly, so that you can run commands in the container for debugging and troubleshooting.

## Use the Cluster WebConsole

Enter BCS, click the WebConsole icon in the lower right corner of the page, and select a cluster.

The platform starts a WebConsole Pod in the cluster. Once the terminal opens, you can operate the cluster with kubectl commands. In a shared cluster, WebConsole operations are limited to the namespaces of the current project.

## Use the Container WebConsole

In the Pod list or Pod details of the Dashboard, click **WebConsole** of a container to enter it.

Since version 1.31, **initContainers** can be entered: when a Pod is stuck in the initialization phase, select an initContainer to enter it and find out why initialization failed.

## Terminal Features

### Copy and Paste

- Version 1.31 adapts the shortcuts on Windows:
    - `Ctrl + C`: Copies the selected text when text is selected; otherwise it is sent to the terminal as an interrupt signal.
    - `Ctrl + V`: Pastes.
    - `Ctrl + Shift + C`: Copies the selected text (it no longer opens the browser developer tools).

### File Upload and Download

The container WebConsole supports transferring files between the browser and the container:

- **Upload**: Enter the upload path first, and then select the file. There is a size limit for uploaded files (see the prompt on the page). Uploading folders is not supported for now.
- **Download**: Enter the path of the file in the container and download it. Downloading folders is not supported for now.

> Note: File transfer relies on the `tar` command in the container. If the container image does not include `tar`, file transfer cannot be used, and the page shows a prompt.

## Permissions

- Using WebConsole requires the permissions of the cluster or namespace in BlueKing IAM.
- The use of WebConsole is recorded in the **operation records** of the project (with the object type WebConsole).

## Common kubectl Commands

### Query Cluster Information

```bash
kubectl cluster-info
```

### Kubectl Get

**Lists the resources of a Kubernetes cluster**, including Nodes, Namespaces, Pods, Deployments, and Services.

- Query node information

```bash
kubectl get nodes
```

- Get namespace information

```bash
kubectl get namespace
```

- Query the Pod list

```bash
kubectl get pods
```

- Output the details of a Pod in JSON format

```bash
kubectl get pod <podname> -o json
```

- Query and print DEBUG information

```bash
kubectl get pods -v=11
```

### Kubectl Describe

Gets **the details of a cluster resource**. It is very useful for troubleshooting, for example when a Pod cannot start.

```bash
kubectl describe pod <podname>
```

### Help

```bash
kubectl --help
```

The help information and examples of kubectl are detailed and easy to understand.

For more information about kubectl, see the [kubectl reference](https://kubernetes.io/docs/reference/generated/kubectl/kubectl-commands).
