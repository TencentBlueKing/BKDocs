# 云凭证

容器管理平台支持新建和导入多家云厂商的容器集群。用户需要先在项目中配置对应云厂商的云凭证，后续新建集群、导入集群、管理云上节点时会使用该凭证访问云 API。

目前支持的云厂商及凭证内容如下：

| 云厂商 | 菜单 | 凭证内容 |
| --- | --- | --- |
| 腾讯云 | Tencent Cloud | SecretID、SecretKey |
| 亚马逊云 | Aws Cloud | SecretID（Access Key ID）、SecretKey（Secret Access Key） |
| 谷歌云 | Google Cloud | 服务账号密钥文件（JSON 格式） |
| 微软云 | Azure Cloud | SubscriptionID、TenantID、ClientID、ClientSecret |
| 华为云 | Huawei Cloud | SecretID（Access Key ID）、SecretKey（Secret Access Key） |

> 说明：云凭证菜单及各云厂商子菜单是否展示，由平台功能开关决定。

## 新建凭证

### 前提条件

在新建云凭证之前，请确保已完成以下准备工作：

- 登录蓝鲸平台
- 确认当前用户已在权限中心获得容器管理平台（bk_bcs_app）中相应项目的**云账号创建**权限
- 在对应的云平台上准备好服务密钥或服务账号。不同云厂商的云凭证申请方式、格式及配置方法略有差异，请参考下方[服务账号申请指引](#附服务账号申请指引)

### 操作步骤

1. 进入 **项目管理 > 云凭证**，选择对应的云厂商。
2. 点击 **新建凭证**，填写以下信息：
    - **名称**：为凭证设置易于识别的名称，仅支持英文、数字和字符（-）
    - **描述**：填写凭证相关的描述，便于日后管理和区分
    - **凭证内容**：按上表填写对应云厂商的密钥信息
3. 点击 **校验**，平台会使用填写的密钥访问云 API 验证其可用性。
4. 校验通过后保存。

## 云凭证管理

### 前提条件

- 登录蓝鲸平台
- 确认当前用户已在权限中心获得容器管理平台（bk_bcs_app）中相应项目的**云账号管理**权限

### 管理云凭证

- 已添加的云凭证无法查看密钥内容，也无法编辑，仅支持删除。
- 已被集群关联的云凭证，请先确认关联集群不再使用后再删除。

凭证列表展示以下信息：

- **腾讯云、亚马逊云、华为云**：ID、名称、描述、SecretID、关联集群、创建时间
- **谷歌云**：Google 项目 ID、凭证名称、描述、密钥 ID、OAuth2 客户端 ID、关联集群、创建时间、创建人
- **微软云**：ID、名称、描述、SubscriptionID、TenantID、ClientID、ClientSecret（脱敏展示）、关联集群、创建时间

## 附：服务账号申请指引

### 腾讯云

1. 登录腾讯云控制台，进入 [API 密钥管理页面](https://console.cloud.tencent.com/cam/capi)，点击“新建密钥”，生成 SecretID 和 SecretKey。
2. 进入 [访问管理 CAM](https://console.cloud.tencent.com/cam) 页面，找到相应用户或角色，点击“添加策略”，选择 `QcloudKubernetesAdmin` 策略，确保 API 密钥具备容器集群管理权限。如需使用弹性伸缩，还需要具备云服务器、私有网络、弹性伸缩的相关权限，详见 [集群弹性伸缩](../ClusterManager/CA.md)。
3. 在容器管理平台中填写生成的 SecretID 和 SecretKey。

### 亚马逊云

1. 登录 [AWS 管理控制台](https://console.aws.amazon.com/)，进入 IAM 服务。
2. 创建 IAM 用户，并授予管理 EKS 集群及节点组所需的权限（例如 EKS、EC2、VPC、Auto Scaling 等服务的相关权限）。
3. 为该用户创建访问密钥，得到 Access Key ID 和 Secret Access Key，分别填入 SecretID 和 SecretKey。

### 谷歌云

1. 使用 Google 账户登录 [Google Cloud Console](https://console.cloud.google.com/)。
2. 进入 [IAM & Admin](https://console.cloud.google.com/iam-admin) 页面，创建服务账号，并为其分配 `Kubernetes Engine Admin` 角色。
3. 为服务账号创建密钥，下载生成的 JSON 格式密钥文件。
4. 在容器管理平台中上传该 JSON 密钥文件。

### 微软云

1. 登录 [Azure 门户](https://portal.azure.com/)，在 Microsoft Entra ID 中注册应用，记录 **应用程序（客户端）ID** 与 **目录（租户）ID**，分别对应 ClientID 与 TenantID。
2. 为该应用创建客户端密码，得到 ClientSecret。
3. 在目标订阅的访问控制（IAM）中，为该应用分配管理 AKS 集群及相关网络、计算资源所需的角色，并记录订阅 ID 作为 SubscriptionID。

### 华为云

1. 登录华为云控制台，进入“我的凭证 > 访问密钥”。
2. 新增访问密钥，得到 Access Key ID 和 Secret Access Key，分别填入 SecretID 和 SecretKey。
3. 确认该账号具备云容器引擎 CCE 的管理权限。

> 更多详细信息，请参考各云厂商官方文档：
> - [腾讯云 API 密钥管理文档](https://cloud.tencent.com/document/product/598/37140)
> - [Google Cloud 服务账号文档](https://cloud.google.com/iam/docs/creating-managing-service-accounts)
