# 快速入门

本文以部署一个 Nginx 应用为例，介绍从创建项目到应用运行的完整流程。

## 前提条件

- 已登录蓝鲸平台，并可以访问容器管理平台。
- 已在蓝鲸配置平台（CMDB）中拥有一个业务，且当前用户是该业务的 **业务运维**。
- 如果需要新建 K8S 原生集群，业务下需要有可用的服务器，并已安装 GSE Agent。

## 步骤一：创建项目

1. 首次进入平台且没有任何项目权限时，在欢迎页点击 **创建项目**；已有项目时，在项目选择器中点击 **项目管理**，再点击 **创建项目**。
2. 填写项目名称、项目英文名和项目说明后提交。
3. 进入项目，选择并绑定项目关联的 CMDB 业务，启用容器服务。

更多说明请参考 [项目管理概述](./ProductFeatures/ProjectManager/ProjectManager.md)。

## 步骤二：添加集群

在顶部导航选择 **集群管理**，点击 **添加集群**，按实际情况选择一种方式：

- **新建集群**：[K8S 原生集群](./ProductFeatures/ClusterManager/CreateK8S.md) 或 [公有云集群](./ProductFeatures/ClusterManager/CreateCloudCluster.md)。
- **导入外部集群**：通过云凭证、kubeconfig 或控制面服务器 [导入已有集群](./ProductFeatures/ClusterManager/ImportCluster.md)。

集群创建或导入任务提交后，可以在集群列表点击 **查看日志** 关注进度，集群状态变为 **正常** 后即可使用。

## 步骤三：创建命名空间

1. 在集群列表点击集群名称进入集群详情，切换到 **命名空间** 页签。
2. 点击 **新建命名空间**，填写命名空间名称，按需设置配额后提交。

> 注意：命名空间创建后名称不允许修改。

## 步骤四：部署应用

以下两种方式任选其一。

### 方式一：使用 Helm 部署

1. 准备 Chart 并推送到项目的 Chart 仓库，参考 [推送 Helm Charts 制品](./ProductFeatures/DeployManager/HelmCharts.md)。也可以直接使用公共仓库中的 Chart。
2. 在 **部署管理 > Helm > Chart 列表** 中找到目标 Chart，点击 **部署**。
3. 填写 Release 名称，选择版本、所属集群和命名空间，按需修改 Values 文件内容。
4. 点击 **预览** 确认将要生成的 K8S 资源，无误后点击 **部署**。

### 方式二：使用模板文件部署

1. 在 **部署管理 > 模板文件** 中新建文件夹，点击 **新建模板文件**。
2. 在 YAML 模式下填入以下内容并保存，创建版本（例如 `1.0.0`）。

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

3. 在模板文件列表点击 **去部署**，选择模板文件版本、集群和命名空间。
4. 点击 **预览并部署**，在部署预览中确认差异后点击 **确认部署**。

## 步骤五：查看应用

1. 在顶部导航选择 **资源视图**，选择对应的集群和命名空间。
2. 在 **工作负载 > Deployments** 中可以看到 `nginx`，点击名称进入详情，查看 Pod 状态、事件、监控和日志。
3. 需要调试时，可以在页面中打开 [WebConsole](./ProductFeatures/Others/Webconsole.md) 使用 kubectl 操作集群。

## 后续操作

- 调整副本数：在工作负载详情页使用扩缩容操作。
- 更新应用：更新 Helm Release，或创建模板文件新版本后重新部署。
- 对外暴露服务：创建 [Service](./ProductFeatures/Dashboard/Service.md) 与 [Ingress](./ProductFeatures/Dashboard/Ingress.md)。
