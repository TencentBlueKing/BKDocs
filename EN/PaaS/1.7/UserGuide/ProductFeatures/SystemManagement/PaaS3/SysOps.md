# System Maintenance

PaaS3.0 platform provides basic maintenance methods, allowing administrators to perform simple maintenance operations via the WEB page.

Developer Center Navigation Bar - Platform Management

Note:
1. Initially, only the `admin` account can access the management backend.
2. You must first open and log in to the PaaS3.0 Developer Center before you can normally open and access the backend management.

![-w2020](../../../assets/paas3/plat-mgt01.png)

If you have integrated custom login and the current user does not have `admin` privileges, you can use the `admin` account to enter Platform Management and add other administrator accounts:

![-w2020](../../../assets/paas3/admin_config.png)

## 1. Overview
**Function Entry**: `Platform Management` -> `Overview`

![-w2020](../../../assets/paas3/overview01.png)

On this page, you can view the infrastructure configuration status of all tenants.
*   **Tenant Search**: The top search box supports quick search by tenant name.
*   **Status Legend**:
    *   **Configured**: Indicates that the service is enabled.
    *   **Not Configured**: Indicates that the service is not enabled.
*   **Tenant List**:
    *   **App Cluster**: Shows whether the tenant has been assigned an application cluster. Click "Go to Configure" to jump to cluster management.
    *   **Add-ons**: Shows the enablement status of add-ons (such as MySQL, Redis, etc.) under the tenant. Click "Go to Configure" to jump to service configuration.

## 2. Platform Management
### 2.1 App Cluster
**Function Entry**: `Platform Management` -> `App Cluster`

![-w2020](../../../assets/paas3/app_clusters01.png)

Manage container cluster resources required for application operation.
*   **Cluster List**: View current connected cluster information.
*   **Configuration**: Supports adding new clusters or editing connection information and scheduling policies of existing clusters.

### 2.2 Add-ons
**Function Entry**: `Platform Management` -> `Add-ons`

![-w2020](../../../assets/paas3/add_ons01.png)

Manage various add-ons provided by the platform.
*   **Service Configuration**: Enable or disable specific add-ons for different tenants.
*   **Service Plans**: Define specifications packages for add-ons (e.g., 512M Memory/1G Storage) for developers to choose when applying for services.

## 3. Operations
### 3.1 App List
**Function Entry**: `Platform Management` -> `App List`

![-w2020](../../../assets/paas3/app_list01.png)

Full platform application query and management center.
*   **Filter**:
    *   **Tenant**: Dropdown to select a specific tenant to view their applications.
    *   **Search**: Supports fuzzy search by inputting App ID or App Name.
*   **App Information**:
    *   Displays App Logo, Name, App ID (Code).
    *   **Tenant Mode**: Identifies whether the application is in "Single Tenant" or "All Tenants" mode.
    *   **Category**: The business category the application belongs to.
    *   **Status**: Normal / Offline (Delisted).
    *   **Owner**: The creator or administrator of the application.
*   **Hard Delete**: For applications that have been soft-deleted (delisted), you can perform a **Hard Delete** operation on this page to clear all data.

## 4. Configuration
### 4.1 Resource Quota Management
**Function Entry**: `Platform Management` -> `Resource Quota Management`

![-w2020](../../../assets/paas3/resource_quota01.png)

Define CPU and memory quota schemes that application containers can apply for.
*   **Add Scheme**: Create a new resource specification template (e.g., Standard 1C2G).
*   **Scheme Management**:
    *   **Enable/Disable**: Control whether the scheme is visible to developers.
    *   **Edit/Delete**: Modify or remove custom schemes (built-in schemes cannot be deleted).

### 4.2 Code Repository Config
**Function Entry**: `Platform Management` -> `Code Repository Config`

![-w2020](../../../assets/paas3/code_repository01.png)

Configure platform-connected code repository information, supporting Git and SVN.
*   **Function**: Add code repository authentication information (Token/Account Password) and API address to ensure that the application can pull code normally during build.

### 4.3 Template Config
**Function Entry**: `Platform Management` -> `Template Config`

Manage initialization templates available when creating an application.
*   **Function**: Define the name, source repository, and applicable scenarios of the template.

### 4.4 Built-in Environment Variables
**Function Entry**: `Platform Management` -> `Built-in Environment Variables`

![-w2020](../../../assets/paas3/env_var01.png)

Manage global variables injected into the application runtime environment.
*   **Priority**: Platform Management Custom > System Built-in > Application Custom.
*   **Operation**: Add Key-Value pairs, these variables will take effect during application build and runtime.

## 5. User Management
### 5.1 User Management
**Function Entry**: `Platform Management` -> `User Management`

![-w2020](../../../assets/paas3/user_management01.png)

Contains three sub-functional modules:
1.  **Platform Admin**:
    *   View administrator list.
    *   **Add Admin**: Promote a normal user to a platform administrator, granting platform management permissions.
2.  **Authorized App**:
    *   Manage internal applications granted special permissions (such as applications capable of calling non-public APIs).
3.  **User Feature**:
    *   **Feature Flags**: Enable or disable experimental features (Feature Flags) for specific users.

### 5.2 Operation Audit
**Function Entry**: `Platform Management` -> `Operation Audit`

View operation logs related to platform management.
*   **Search**: Supports filtering by operator.
*   **Time Filter**: Supports querying by time range.
*   **List Fields**: Operation Object, Operation Type, Object Attribute, Status, Operator, Operation Time.
*   **View Details**: Click "View" to display detailed differences before and after the operation.
