# Quick Start

This guide walks through the complete flow from creating a project to running an application, using an Nginx application as the example.

## Prerequisites

- You have logged in to BlueKing and can access BCS.
- You own a business in BlueKing CMDB and are a **business maintainer** of it.
- To create a native Kubernetes cluster, the business must have available servers with the GSE Agent installed.

## Step 1: Create a Project

1. If you enter the platform for the first time and have no project permissions, click **Create Project** on the welcome page. If you already have projects, click **Project Management** in the project selector, and then click **Create Project**.
2. Enter the project name, project code, and description, and then submit.
3. Enter the project, select and bind the CMDB business associated with the project, and enable the container service.

For more information, see [Project Management Overview](./ProductFeatures/ProjectManager/ProjectManager.md).

## Step 2: Add a Cluster

Select **Clusters** in the top navigation bar, click **Add Cluster**, and choose one of the following:

- **Create a cluster**: a [native Kubernetes cluster](./ProductFeatures/ClusterManager/CreateK8S.md) or a [public cloud cluster](./ProductFeatures/ClusterManager/CreateCloudCluster.md).
- **Import an external cluster**: [import an existing cluster](./ProductFeatures/ClusterManager/ImportCluster.md) with cloud credentials, a kubeconfig file, or its control plane servers.

After the creation or import task is submitted, click **Show log** in the cluster list to follow its progress. The cluster is ready to use when its status becomes **Normal**.

## Step 3: Create a Namespace

1. Click the cluster name in the cluster list to open the cluster details, and switch to the **Namespaces** tab.
2. Click **Create Namespace**, enter the namespace name, set quotas as needed, and submit.

> Note: A namespace cannot be renamed after it is created.

## Step 4: Deploy the Application

Choose either of the following methods.

### Method 1: Deploy with Helm

1. Prepare a chart and push it to the project chart repository. See [Push Helm Charts](./ProductFeatures/DeployManager/HelmCharts.md). You can also use a chart from the public repository directly.
2. Go to **Deploy > Helm > Charts**, find the chart, and click **Deploy**.
3. Enter the release name, select the version, cluster, and namespace, and modify the values file as needed.
4. Click **Preview** to check the Kubernetes resources that will be generated, and then click **Deploy**.

### Method 2: Deploy with a Template File

1. Go to **Deploy > TemplateFile**, create a folder, and click **Create Template File**.
2. Enter the following content in YAML mode, save it, and create a version (for example, `1.0.0`).

    ```yaml
    apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: nginx
      labels:
        app: nginx
    spec:
      replicas: 2
      selector:
        matchLabels:
          app: nginx
      template:
        metadata:
          labels:
            app: nginx
        spec:
          containers:
            - name: nginx
              image: nginx:latest
              ports:
                - containerPort: 80
    ---
    apiVersion: v1
    kind: Service
    metadata:
      name: nginx
    spec:
      type: ClusterIP
      selector:
        app: nginx
      ports:
        - port: 80
          targetPort: 80
    ```

3. In the template file list, click **Deploy Now**, and select the template file version, cluster, and namespace.
4. Click **Preview and deploy**, review the differences in the deployment preview, and then click **Confirm Deployment**.

## Step 5: View the Application

1. Select **Dashboard** in the top navigation bar, and select the cluster and namespace.
2. `nginx` appears under **Workload > Deployments**. Click its name to open the details and check Pod status, events, monitoring, and logs.
3. For debugging, open [WebConsole](./ProductFeatures/Others/Webconsole.md) on the page and operate the cluster with kubectl.

## What to Do Next

- Adjust the number of replicas: use the scale operation on the workload details page.
- Update the application: update the Helm release, or create a new template file version and deploy it again.
- Expose the service: create a [Service](./ProductFeatures/Dashboard/Service.md) and an [Ingress](./ProductFeatures/Dashboard/Ingress.md).
