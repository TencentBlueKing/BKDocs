# Container Log Collector Installation

## Install via BCS (BlueKing Container Service)

Open BCS (BlueKing Container Service) and navigate to:

**Deployments -> Chart List -> Public Repository -> Search `bk-log-collector` -> Deploy `bk-log-collector`**

![](media/90762655.png)

Deployment options:
Name: `bk-log-collector`
Version: Install the latest version (for example, `0.0.16`).

Cluster: Select your business cluster.

Namespace: `kube-system`

![](media/90762654.png)

Afterward, you can view the deployed collector on the **Releases** page. A healthy status indicates that the deployment succeeded.

![](media/2003821.png)
