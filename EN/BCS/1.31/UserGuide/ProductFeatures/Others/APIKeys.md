# API Tokens

## Use Cases

An API token is the identity credential for calling BCS APIs. It is bound to a personal account, and permissions are controlled by BlueKing IAM. The main use cases are:

- As the token in the kubeconfig file used by kubectl
- Calling native Kubernetes APIs
- Calling BCS APIs

> For the security of your applications, keep your API token safe. Do not upload or share your API token in any way.

## Create an API Token

1. Click your username in the upper right corner of the page and select **API token** to open the API token management page.
2. Click **New API Token**.
3. Select the **application period**: select "Permanent" for long-term use, or select the period you need for temporary use. The token cannot be used after it expires.
4. After the token is created, you can view and copy it in the list.

After a token expires, its status shows **expired**, and you can click **Renewal** to extend its validity. A token that is no longer used can be deleted. Deletion cannot be undone, and all APIs and kubeconfig files that use the API token stop working.

## Apply for Permissions

An API token carries no permissions of its own. Its permissions are the same as those that the owner of the token has in BlueKing IAM.

1. Click the IAM link on the API token page.
2. Click to apply for permissions, choose to apply for custom permissions, and select "BCS" as the system.
3. Select the operation permissions you need:
    - To only view resources in clusters (read-only): the "cluster resource view" permissions are recommended;
    - To operate resources in clusters (read-write): the "cluster resource manage" permissions are recommended;
    - For finer-grained permissions: expand the categories and select as needed.
4. Select the **associated resource instances**: you can edit the clusters or namespaces associated with each operation one by one. When there are many instances, turn on batch editing to apply for the permissions of the whole project.
5. Submit the application and wait for approval.

## Use Through a kubeconfig File

In version 1.31 you can copy a kubeconfig with the token already filled in directly from the cluster details. See [Copy the Cluster kubeconfig](../ClusterManager/ClusterOps.md#copy-the-cluster-kubeconfig). You can also configure it manually as follows:

1. Prepare kubectl: if kubectl is not available on the server, download the binary for your environment from the [Kubernetes website](https://kubernetes.io/docs/tasks/tools/) to `/usr/bin/` and make it executable: `chmod +x /usr/bin/kubectl`.
2. Create a kubeconfig file: save the sample content given in the instructions on the API token page to a file, for example `/root/.kube/demo_config`, and replace the cluster ID and API token in it with the actual values. The sample content for self-deployed clusters, managed clusters, and vClusters differs from that for shared clusters; choose according to the cluster type.
3. Access the cluster with kubectl:

    ```bash
    kubectl --kubeconfig=/root/.kube/demo_config get node
    ```

For more information about kubeconfig, see [Organizing Cluster Access Using kubeconfig Files](https://kubernetes.io/docs/concepts/configuration/organize-cluster-access-kubeconfig/).

## Use Through Native Kubernetes APIs

In applications that cannot use kubectl, you can call the Kubernetes API with an API token to manage clusters. In the following examples, `${bcs_api_gateway}` is the address of the BCS API gateway, `${cluster_id}` is the cluster ID (for example, `BCS-K8S-40001`), and `${token}` is the API token.

- Get the cluster version

    ```bash
    # kubectl version
    curl -X GET -H "Authorization: Bearer ${token}" -H "accept: application/json" "https://${bcs_api_gateway}/clusters/${cluster_id}/version"
    ```

- Get the namespace list

    ```bash
    # kubectl get ns
    curl -X GET -H "Authorization: Bearer ${token}" -H "accept: application/json" "https://${bcs_api_gateway}/clusters/${cluster_id}/api/v1/namespaces"
    ```

- Get node metrics

    ```bash
    # kubectl top node
    curl -X GET -H "Authorization: Bearer ${token}" -H "accept: application/json" "https://${bcs_api_gateway}/clusters/${cluster_id}/apis/metrics.k8s.io/v1beta1/nodes"
    ```

For more Kubernetes APIs, see the [Kubernetes API reference](https://kubernetes.io/docs/reference/kubernetes-api/).

## FAQ

1. How do I apply for an API token used by a platform (rather than a person)?

    API tokens are currently bound to personal accounts, and permissions are controlled through personal permissions in BlueKing IAM. If a platform or system needs an API token, apply with a personal account first.

2. What should I do if an API call returns a permission error?

    Confirm that the token has not expired, and confirm in BlueKing IAM that the owner of the token has the resource permissions of the cluster and namespace.
