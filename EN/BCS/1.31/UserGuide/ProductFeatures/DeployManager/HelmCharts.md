# Push Helm Charts

This page briefly introduces Helm and then describes how to push a Helm chart to the chart repository provided by BCS.

## What Is Helm

Helm is a package manager for Kubernetes that simplifies the deployment and management of applications. You can think of Helm as the equivalent of yum on CentOS.

With Helm you can:

- Manage Kubernetes manifest files
- Manage Helm packages (charts)
- Distribute Kubernetes applications based on charts

For more information, see the [Helm documentation](https://helm.sh/docs/intro/).

## Helm Chart Repositories

The platform assigns a Helm chart repository to each project to store the charts of the project. Both reading from and writing to the repository require a password. In addition, all projects share a read-only public repository for common resources, such as deployment solutions for popular open source components.

If a chart needs to be pushed to the public repository, manage it in the `public-charts` repository of the `blueking` project on the artifact repository page.

## Push a Helm Chart to the Repository

If the helm and helm-push command-line tools are not installed in your environment, install them first. Choose the installation method that suits your environment.

1. Install the helm command-line tool (skip this step if it is already installed)

   ```bash
   # Install from the command line. This downloads the binary for your operating system from github.com and installs it automatically.
   # If your network cannot reach github.com, install it manually instead.
   curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

   # Manual installation
   # Open https://github.com/helm/helm/releases and download the latest version for your platform.

   # Distribute the downloaded package helm-v3.xx.xx-xxx-xxx.tar.gz to the target environment and run:
   tar xf helm-v3.xx.xx-xxx-xxx.tar.gz
   cp -a {platform directory}/helm /usr/bin/
   ```

2. Install the helm-push plugin (skip this step if it is already installed)

   ```bash
   # Install with helm plugin. This downloads the binary for your operating system from github.com and installs it automatically.
   # If your network cannot reach github.com, install it manually instead.
   helm plugin install https://github.com/chartmuseum/helm-push

   # Manual installation
   # Open https://github.com/chartmuseum/helm-push/releases in a browser and download the latest version for your platform.

   # Distribute the downloaded package helm-push_0.xx.xx_linux_xxx.tar.gz to the target environment.

   # Install the push plugin
   helm_push_plugin_dir=$(helm env HELM_PLUGINS)/cm-push
   mkdir -p ${helm_push_plugin_dir}
   tar xf helm-push_0.xx.xx_linux_xxx.tar.gz -C ${helm_push_plugin_dir}

   # Check that the plugin is installed
   helm plugin list
   ```

3. Get the information of the project chart repository

   On the **Deploy > Helm > Charts** page, view the repository information to obtain the repository address, username, and password.

4. Add the project chart repository

   ```bash
   # Command for adding the project repository
   helm repo add {repo name} {repository address} --username={username} --password={password}

   # Example
   helm repo add example-project-name http://helm.bkrepo.example.com/example-project-name/example-project-name/ --username=admin-xxx --password=xxxx

   # example-project-name: the repo name, which is the same as the project code here
   # http://helm.bkrepo.example.com/example-project-name/example-project-name/: the repository address
   # admin-xxx: the username
   # xxxx: the password

   # Check that the repo is added
   helm repo list
   ```

5. Create a Helm chart package

   To create a chart package, refer to the following document. Skip this step if you already have one.

   https://helm.sh/docs/chart_template_guide/getting_started/

6. Push the Helm chart to the project repository

   ```bash
   # Download a sample chart package
   helm repo add bitnami https://charts.bitnami.com/bitnami
   helm pull bitnami/nginx

   # Extract the sample chart package
   tar xf nginx-xx.x.xx.tgz

   # Check the version of the push plugin
   helm plugin list

   # If the push plugin version is 0.10.0 or later, push the chart with the following command
   helm cm-push nginx/ {example-project-name}
   # nginx/: the chart directory after extraction
   # {example-project-name}: the repo name

   # If the push plugin version is earlier than 0.10.0, push the chart with the following command
   helm push nginx/ {example-project-name}

   # After the chart is pushed, output similar to the following is displayed
   Pushing nginx-xx.x.xx.tgz to {example-project-name}...
   Done.
   ```

## FAQ

1. The repository was added successfully, but pushing the chart fails with error code 411 and an HTML page is returned. Disable the proxy and try again.

   ```html
   Error: 411: could not properly parse response JSON:
   <!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
   <HTML><HEAD>
   <META HTTP-EQUIV="Content-Type" CONTENT="text/html; charset=gb2312">
   ...
   ```

2. The chart version already exists. If the following 409 error appears, change the chart version and try again. To protect your data, pushing the same version repeatedly is not allowed.

   ```plain
   Pushing rumpetroll-0.1.22.tgz to blueking...
   Error: 409: rumpetroll-0.1.22.tgz already exists
   Error: plugin "push" exited with error
   ```
