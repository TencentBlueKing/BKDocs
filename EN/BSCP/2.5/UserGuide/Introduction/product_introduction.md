# Product Introduction

This page matches community release v2.5.20-ce.

Blueking Service Configuration Provider provides service configuration management for a business and connects with other BlueKing products.

A business is the isolation boundary. The BlueKing Permission Center controls permissions at the service level. Configuration can be hosted for traditional hosts and for containers. File configuration and key-value (KV) configuration are supported.

Starting with 2.5, a business contains projects, and a project contains environments such as development, testing, staging, and production. A service is created in the project and environment selected in the console. Besides the business ID, a client can set the project key (`project_key`) and the environment name (`env_name`). When both are omitted, the server uses the business default project and that project's default environment, which is named `Default`. See [Project Management](../Function/project_management.md) and [Environment Management](../Function/environment_management.md).

## Product Usage Process

![product_usage_process](../Image/product_usage_process.png)

## Projects and environments

* A business contains projects. Each business has one protected default project named "默认项目"
* A project contains environments. Each project has one protected default environment named `Default`, with type production (`prod`)
* Environment types are development (`dev`), testing (`test`), staging (`staging`), and production (`prod`)
* After you switch the current project and environment at the top of the console, services, groups, templates, variables, and clients all show data for that scope

## Service Management

* A service is created in the current project and environment. Services in different businesses are isolated, and the BlueKing Permission Center controls permissions

* The service list is a table of services in the current project and environment. You can view all services or only services you created

* When creating a new service, you need to specify the data format of the configuration. Currently, only "file type" and "key-value type (KV)" configuration are supported. "Table type (Table)" and more data formats will be supported in the future

* The service can start and stop configuration data transmission encryption (data storage is encrypted by default), using RSA protocol encryption, allowing users to specify encryption keys

## Configuration Management
* Configuration is hosted under the service

* Configuration currently only supports "file type" and "key-value type (KV)" configuration. Subsequent versions will support "table type (Table)" and more data formats

* File type configuration supports text files and binary files

* File-based configuration supports user/user group/file permission configuration

* Version control of configuration files based on service levels

* Supports the use of configuration templates

* Supports the use of variables

* Supports pre-/post-scripts

* Supports grayscale release and full release

## Pre-/post-scripts
* Pre-scripts are supported during the service configuration launch process. Pre-scripts are scripts executed before pulling configuration files. Currently, bash and python scripts are supported. They are used in scenarios such as local backup of old version configuration

* Post-scripts are supported during the service configuration launch process. Pre-scripts are scripts executed after pulling configuration files. Currently, bash and python scripts are supported. They are used to determine whether the configuration file has been pulled into a group, place the configuration file from the temporary directory to the official directory, reload/restart the process to make the configuration file effective, etc.

* The scripts used by pre-/post-scripts are managed in the "Script Management" function item, supporting script version management and script version launch and launch operations

## Group management
* Grouping is mainly used for grayscale release of configuration files. If the business configuration does not require grayscale release, there is no need to use grouping

* Grouping is a grouping strategy based on the combination of tags. When the service configuration releases a version, a specific group is specified. At the same time, the corresponding tags are configured for the business client (sidecar/agent/sdk). When the client pulls the configuration file, it will pull the corresponding version of the configuration file according to the tags configured by the client

* Supports service visibility range configuration. By default, all services under the business are visible. After configuring the visibility range, only some services can use the group

## Configuration template
* Configuration templates are used in scenarios where multiple services under the business share configuration files. They are generally used in combination with variables

* To use configuration templates, you must first have a template space. The template space is used to isolate different functional modules of the business

* Configuration templates are added under the template space. There is not much difference from service configuration items. The difference is that a single configuration template file has version control capabilities, while service configuration items are based on overall service version control

* Depending on different scenarios, one or more configuration templates can be specified in the same template space to create template packages. Different template packages are used in different scenarios

* One or more template packages can be referenced in the service configuration item. Note: Service configuration items can only reference template packages, not configuration templates directly

* Supports service visibility range configuration. By default, all services under the business can use it. After configuring the visibility range, only some services can use the template package

## Variables
* Variables are used in scenarios where multiple services under the business share configuration files. They are generally used in combination with configuration templates

* Before generating the version, the backend will match the "bk_bscp_" or "BK_BSCP_" prefix string and automatically render the variable name as the variable value. The specific format is: {{ .bk_bscp_$variable name }} or {{ .BK_BSCP_$variable name }}

* Variable default values ​​can be pre-configured in variable management. When generating a service configuration version, if the variable value is found to be empty, the variable will be automatically filled with the pre-configured default value. If the variable has been used in the previous version of the service configuration, the variable value filled in the previous version will be used first

* Variable values ​​can be pre-set in the "Unnamed Version" of the service configuration, or they can be filled in when the version is generated

## Client Key
* The service key is configured in the business's BSCP client to provide authentication for the business to pull configurations through the BSCP client

* The service key can be controlled to a single file in file-based configurations and to a single configuration item (key) in key-value (KV) configurations

## Configuration storage
* BlueKing service configuration uses the BlueKing artifact library (bkrepo) as file-based configuration storage

* The BlueKing artifact library (bkrepo) is an important component in devops that connects development, construction, and deployment. The artifact library provides dependency management, build output management (binary packages, reports, container images), and deployment components (helm chart, oci chart, rpm package), providing data storage for these file packages

## Client configuration
* The container client runs as a sidecar in the same Pod as the business container
* The traditional host client is deployed as a BlueKing node-management plugin
* The CLI and SDKs pull file or key-value configuration on demand
* A client needs the business ID. Set `project_key` and `env_name` when pulling across projects or environments
* After a client connects, use Client Statistics and Client Search to check pull results. See [Client Statistics and Search](../Function/client_statistics_and_search.md)