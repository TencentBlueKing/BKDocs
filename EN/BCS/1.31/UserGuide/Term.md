# Glossary

The following concepts are used throughout BCS:

- **Container orchestration engine**: A tool or platform that automates the deployment, scaling, and management of containerized applications. Kubernetes is the mainstream engine in the industry.
- **Project**: The top-level management entry of BCS. Clusters, namespaces, Helm releases, template files, and other resources belong to a project. A project must be associated with a CMDB business.
- **Cluster**: A collection of physical or virtual machines on which containers run. By origin, clusters are either created by the platform (native Kubernetes clusters and public cloud clusters) or imported from outside.
- **Shared cluster**: A cluster that its owner project opens up to other projects. Consumer projects do not provide hosts; they use resources in the shared cluster at the namespace level.
- **Node**: A server registered to a cluster that provides computing resources for the cluster.
- **Node template**: A reusable set of node initialization settings, including labels, taints, annotations, kubelet parameters, and pre/post-initialization scripts or SOPS flows. It can be selected when adding nodes.
- **Node pool**: A group of nodes with the same configuration. It is the basic unit that Cluster Autoscaler scales out and in.
- **Application**: A set of containers and services that represents a business or a region of a business. In Kubernetes, an application usually consists of workloads, services (Service and Ingress), and configuration (ConfigMap and Secret).
- **Helm release**: An instance of a chart running in a Kubernetes cluster. A chart can be installed multiple times in the same cluster, and each installation creates a new release.
- **Template file**: A Kubernetes resource manifest maintained in Deployment Management. Template files can be edited in form mode or YAML mode, are versioned, are organized in folders, and can be deployed to a namespace of a specified cluster. Template files replace template sets, which will be removed soon.
- **View**: A combination of query conditions (clusters, namespaces, creator, labels, and so on) in the Dashboard. The platform provides built-in cluster views, and users can save custom views to see resources across clusters.
- **Network**: Mainly the definition and management of **services** and **load balancers**. A service is a microservice made up of several identically configured containers and the rules for accessing them; a load balancer implements those access rules.
- **Cloud credential**: The key information required to call public cloud APIs. It is used to create and import public cloud clusters and to manage cloud node resources.
- **API token**: An access credential bound to a personal account. It is used to call BCS APIs or as the token in a kubeconfig file to access clusters.
