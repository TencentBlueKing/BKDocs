环境部署后，各个产品有些功能需要运维提前配置才能生效，主要用于给测试使用。

注意：下列配置项打开后，要同步给对应的测试。

# 后端环境

## 切换 https

如果 ssl 证书挂在 ingress 上，需要用户管理配置：
```yaml
bklogin:
  extraEnvs:
  - name: BK_LOGIN_REDIRECT_URL_REQUIRE_HTTPS
    value: "False"
bkuser:
  extraEnvs:
  - name: OPEN_WEB_API_REQUIRED_BROWSER_HEADERS
    value: HTTP_ACCEPT,HTTP_ACCEPT_LANGUAGE,HTTP_ACCEPT_ENCODING,HTTP_USER_AGENT,HTTP_SEC_FETCH_DEST,HTTP_SEC_FETCH_MODE,HTTP_SEC_FETCH_SITE
```

## 部署蓝鲸 API 测试工具

部署前与测试确认好版本号

### 获取公共变量

`sops` / `notice` / `cw_aitsm` 都是 SaaS 应用，应用密钥（`app_secret`）需要从 bkauth 读取。不同版本 bkauth 的子命令不一样，新版本是 `access-key list`，老版本是 `cli list_access_key`，下面的写法两者都兼容：

```bash
# 读取指定 app_code 的 app_secret：优先新版 access-key list，回退旧版 cli list_access_key
get_app_secret() {
  local app_code=$1 keys
  if kubectl -n blueking exec deploy/bkauth -c bkauth -- /app/bkauth access-key list --help >/dev/null 2>&1; then
    keys=$(kubectl -n blueking exec deploy/bkauth -c bkauth -- /app/bkauth access-key list --app-code "$app_code" -c /app/config.yaml)
  else
    keys=$(kubectl -n blueking exec deploy/bkauth -c bkauth -- /app/bkauth cli list_access_key --app_code="$app_code" -c /app/config.yaml)
  fi
  # 输出为多列文本，第 2 列是 app_code、第 3 列是 app_secret，按 app_code 精确匹配，避免误取到相似名字
  printf '%s\n' "$keys" | awk -v code="$app_code" '$2 == code {print $3; exit}'
}

sops_secret=$(get_app_secret bk_sops)
notice_secret=$(get_app_secret bk_notice)
cwaitsm_secret=$(get_app_secret cw_aitsm)

# 任一为空说明 bkauth 未就绪或 app_code 不匹配，先排查再继续
[ -n "$sops_secret" ] && [ -n "$notice_secret" ] && [ -n "$cwaitsm_secret" ] ||
  echo "ERROR: 有 app_secret 为空，请检查 bkauth 状态与 app_code" >&2
```

### 多租户

```bash
touch environments/default/bkapicheck-custom-values.yaml.gotmpl
# 用户与密码请根据环境配置
cat >> environments/default/bkapicheck-custom-values.yaml.gotmpl << EOF
config:
  envs:
    BK_PAAS_ADMIN_USERNAME: test
    BK_PAAS_ADMIN_PASSWORD: Bluking@2025
    BK_MULTI_TENANT_MODE: "true"
    BK_NOTICE_APP_SECRET: $notice_secret
    BK_SOPS_APP_SECRET: $sops_secret
    CW_AITSM_APP_SECRET: $cwaitsm_secret
EOF
```

# 基础套餐

## API 网关

API网关部署后，需要运维提前配置的：

【必须】
- 网关 sdk
- 可编程网关跳转 paas 地址
- 展示运营状态和健康检查
- 启用 MCP Prompt 功能以及 Mock 模式

【可选】
- 流水日志 （依赖日志平台部署+配置采集+配置日志清洗）
- 仪表盘 （依赖蓝鲸监控部署+配置servicemonitor 采集）
- 统计报表（同仪表盘【每日定时任务查的蓝鲸监控，入库，累计统计数据】）

可选部分可以问测试是否需要提前打开。

### 网关 sdk 配置

网关 sdk 生成时，需要提前配置好上传 sdk 包所需的路径以及账号信息，配置如下：


```yaml
bkrepoConfig:
  genericBucket: generic
  mavenRepositoryID: system.bkpaas-maven
  mavenRepositoryPassword: "" # 制品库创建个人令牌
  mavenRepositoryURL: "{{ .Values.bkDomainScheme }}://bkrepo.{{ .Values.domain.bkDomain }}/maven/system.bkpaas/maven/"
  mavenRepositoryUsername: "" # 创建个人令牌的用户
  apigatewayPassword: blueking
  apigatewayProject: system.bkpaas
  apigatewayUsername: bkpaas3
```

### 可编程网关跳转 paas 平台地址
```bash
bkPaas3Url: {{ .Values.bkDomainScheme }}://bkpaas.{{ .Values.domain.bkDomain }}
```

### 网关流水日志

需要确保已经部署了日志平台并且打开容器日志采集功能 [蓝鲸各平台容器日志上报](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/install-co-suite.md#%E8%93%9D%E9%B2%B8%E5%90%84%E5%B9%B3%E5%8F%B0%E5%AE%B9%E5%99%A8%E6%97%A5%E5%BF%97%E4%B8%8A%E6%8A%A5) 。

**配置清洗规则**：

容器化版本，API 网关请求流水日志、ESB 组件请求流水日志采集到 bklog 后，需要配置清洗规则后，才能在网关管理端查询。

**如何配置清洗规则**：

前往日志平台，【管理】 -> 【 清洗列表】，点击 【新增】，并关联对应的采集项：

- 采集项：选择 apigateway、esb 对应的采集项，如 bkapigateway_apigateway_container、bkapigateway_esb_container 
- 原始日志：如当前有请求记录，原始日志应该有默认填充值；如无默认填充值，构造一个 ESB 组件请求实际请求下
- 模式选择：JSON
- 调试字段设置：参考 bkapigateway_apigateway_api_log.json, bkapigateway_esb_api_log.json 中字段属性，为字段设置类型
	- 类型已初始设置为 string 的，一般不用改
	- integer: 类型可设置为 int，或者 long，timestamp 建议设置为 long
	- text：设置为 string
	- timestamp 字段：重命名设置为 _timestamp(官方不允许使用 timestamp), 设置为 `时间` 字段
	- 部分字段配置是否分词（一般为类型是 text 的部分字段），如网关字段：backend_addr, backend_host, backend_path, body, http_path, http_host, response_body 等，仅影响日志这些字段值的模糊查询

### 仪表盘与统计报表

依赖监控平台 + 配置 servicemonitor 采集，参考 [蓝鲸服务 SLI 看板](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/install-co-suite.md#%E8%93%9D%E9%B2%B8%E6%9C%8D%E5%8A%A1%20SLI%20%E7%9C%8B%E6%9D%BF)

### 展示运营状态和健康检查

```yaml
dashboard:
  extraEnvVars:
    - name: FEATURE_FLAG_ENABLE_GATEWAY_OPERATION_STATUS
      value: "true"
    - name: FEATURE_FLAG_ENABLE_HEALTH_CHECK
      value: "true"
```

### MCP 相关配置

启用 MCP Prompt 功能以及 Mock 模式

[【部署指南】网关开启 MCP Server 可观测](https://github.com/TencentBlueKing/blueking-apigateway/issues/3424)

#### bkauth 依赖

1. 要给 bk_auth 这个AppCode 初始化 Secert
2. bkauth-values 新配置项：
```yaml
appCode: bk_auth
appSecret: {{ .Values.appSecret.bk_auth }}
bkAuthUrl: "{{ .Values.bkDomainScheme }}://bkauth.{{ .Values.domain.bkDomain }}"
bkApiUrlTmpl: "{{ .Values.bkDomainScheme }}://bkapi.{{ .Values.domain.bkDomain }}/api/{api_name}"
bkLoginUrl: "{{ .Values.bkDomainScheme }}://{{ .Values.domain.bkDomain }}/login/"
bkLoginApiViaGateway: true
oauth:
  # 开启 MCP 功能，内网服务开启，外网要做好安全措施
  dcrEnabled: true
```

3. 登录 API 是否通过网关调用：false（默认，直连登录服务）或 true（通过 API 网关）
4. 多租户必须为 true，即只能用网关
5. API 网关 values 配置项：
```yaml
dashboard:
  extraEnvVars:
    - name: FEATURE_FLAG_ENABLE_MCP_SERVER_PROMPT
      value: "true"
    - name: BKAIDEV_USE_MOCK
      value: "true"
    - name: FEATURE_FLAG_ENABLE_MCP_SERVER_OBSERVABILITY
      value: "true"
```

### bk-cli

```yaml
dashboard:
  extraEnvVars:
    # enable bk-cli
    - name: "FEATURE_FLAG_ENABLE_BK_CLI"
      value: "true"
    - name: "CLI_DETAIL_URL"
      value: ""
    - name: "CLI_GIT_REPO_URL"
      value: ""
    - name: "CLI_NPM_INSTALL_CMD"
      value: ""
    - name: "CLI_SKILL_NPM_INSTALL_CMD"
      value: ""
```


### 汇总

```yaml
dashboard:
  extraEnvVars:
    - name: FEATURE_FLAG_ENABLE_MCP_SERVER_PROMPT
      value: "true"
    - name: BKAIDEV_USE_MOCK
      value: "true"
    - name: FEATURE_FLAG_ENABLE_GATEWAY_OPERATION_STATUS
      value: "true"
    - name: FEATURE_FLAG_ENABLE_HEALTH_CHECK
      value: "true"
    # enable bk-cli
    - name: "FEATURE_FLAG_ENABLE_BK_CLI"
      value: "true"
    - name: "CLI_DETAIL_URL"
      value: ""
    - name: "CLI_GIT_REPO_URL"
      value: ""
    - name: "CLI_NPM_INSTALL_CMD"
      value: ""
    - name: "CLI_SKILL_NPM_INSTALL_CMD"
      value: ""
bkrepoConfig:
  genericBucket: generic
  mavenRepositoryID: system.bkpaas-maven
  mavenRepositoryPassword: "" # 制品库创建个人令牌
  mavenRepositoryURL: "{{ .Values.bkDomainScheme }}://bkrepo.{{ .Values.domain.bkDomain }}/maven/system.bkpaas/maven/"
  mavenRepositoryUsername: "" # 创建个人令牌的用户
  apigatewayPassword: blueking
  apigatewayProject: system.bkpaas
  apigatewayUsername: bkpaas3
bkPaas3Url: {{ .Values.bkDomainScheme }}://bkpaas.{{ .Values.domain.bkDomain }}
```

> 注意：`dashboard.extraEnvVars` 会整体覆盖模板默认值。如果按本页自定义该数组，需同时保留 `BK_IAM_V4_ENABLED` 项（开启后值为字符串 `"true"`），或不要在网关自定义文件中覆盖该数组，否则会丢失 API 网关与权限中心 4.0 的对接配置。

### 变量解释说明

| 环境变量 | 用途说明 |
|---|---|
| `AI_MODEL` | Dashboard AI 辅助功能调用的模型名称。这里指定 `deepseek-v3`，用于错误日志分析、资源文档翻译等。 |
| `AI_API_KEY` | Dashboard 调用上述模型服务的 API Key。 |
| `AI_OPEN_API_BASE_URL` | 模型服务的 OpenAI 兼容 API 基础地址。配置为非空时，也会开启前端 `ENABLE_AI_COMPLETION` 功能标记，展示 AI 分析、翻译入口。 |
| `FEATURE_FLAG_ENABLE_GATEWAY_OPERATION_STATUS` | 开启网关列表的运营状态展示，根据网关启停状态、创建时间及近 **180 天**调用统计判断活跃／不活跃。 |
| `FEATURE_FLAG_ENABLE_HEALTH_CHECK` | 展示后端服务、环境配置中的健康检查配置入口。实际探测行为取决于保存并发布的健康检查配置。 |
| `FEATURE_FLAG_ENABLE_MCP_SERVER_PROMPT` | 开启 MCP Server 的 Prompt 相关配置和展示，包括创建／编辑时选择 Prompt、详情及市场中的 Prompt 展示。 |
| `BKAIDEV_USE_MOCK` | BKAIDev Prompt 接口的模拟数据开关。设为 `true` 后，Prompt 列表、详情和更新时间查询返回模拟数据。 |
| `FEATURE_FLAG_GATEWAY_APP_BINDING_ENABLED` | 开启网关创建、编辑及基本信息中的“关联蓝鲸应用”字段，用于维护网关关联的应用。 |
| `FEATURE_FLAG_ENABLE_RUN_DATA` | 展示网关下的“运行数据”菜单，其中包含流水日志、仪表盘、统计报表入口。 |
| `FEATURE_FLAG_ENABLE_RUN_DATA_METRICS` | 展示“运行数据”下的仪表盘、统计报表，以及环境卡片中的指标；同时注册后台每日调用统计、应用资源权限续期任务。 |
| `FEATURE_FLAG_ENABLE_BK_CLI` | 开启前端 BK CLI 入口及相关介绍、接入指引页面。 |
| `CLI_DETAIL_URL` | BK CLI 页面“了解详情”的跳转地址。这里指向内部 iWiki 文档。 |
| `CLI_GIT_REPO_URL` | BK CLI 快速开始页面中，源码安装示例使用的 Git 仓库地址。 |
| `CLI_NPM_INSTALL_CMD` | BK CLI 快速开始页面展示、供用户复制的 npm 安装命令。 |
| `CLI_SKILL_NPM_INSTALL_CMD` | BK CLI 快速开始页面展示、供用户复制的配套 Skill 安装命令。 |
| `FEATURE_FLAG_ENABLE_MONITOR` | 展示“监控告警”菜单，包括告警策略、告警记录。实际使用依赖监控服务对接。 |
| `BK_ITSM4_TICKET_URL_TEMPLATE` | ITSM 工单详情页的浏览器地址模板。Dashboard 将 `{ticket_id}` 替换为实际工单 ID，用于权限申请记录等位置的工单跳转。 |
| `BK_ITSM4_PERMISSION_APPLY_ENABLED` | 控制权限申请时是否创建 ITSM 工单，同时向前端提供 `ENABLE_ITSM4_PERMISSION_APPLY` 开关。实际创建还依赖 ITSM 系统注册、流程映射等配置。 |
| `BK_APIGW_MCP_SERVER_LOG_ES_INDEX` | Dashboard 查询 MCP Server 访问日志及调用链时使用的 ES 索引匹配表达式，数据来自 mcp-proxy 日志。 |
| `BK_APIGW_API_LOG_ES_INDEX` | Dashboard 查询网关 API 流水日志使用的 ES 索引匹配表达式。 |
| `BCS_CLUSTER_BK_BIZ_ID` | 网关部署集群所属的蓝鲸业务 ID，查询蓝鲸监控中的 API、MCP Prometheus 指标时作为 `bk_biz_id` 传入。 |
| `FEATURE_FLAG_ENABLE_MCP_SERVER_OBSERVABILITY` | 开启 MCP“可观测”菜单及相关入口，提供 MCP 流水日志、指标仪表盘等页面。 |
| `BK_IAM_V4_ENABLED` | 是否启用 API 网关与权限中心 4.0 的对接，由全局 `bkapigateway.iamV4Enabled` 渲染到模板；默认 `false`，在权限中心 4.0 与服务虚拟用户就绪后开启。 |

## 开发者中心

【必须】
- 集群出口 ip （访问管理-域名解析）
- 可观测性

### 集群入口 ip

paas 的集群配置上虽然有个 “出口IP” 的设置，但是它其实是 “入口IP” 的含义。

前端配置路径：开发者中心-平台管理-应用集群-集群列表-编辑-集群访问入口 IP 。

后端配置：
```yaml
apiserver:
  initialCluster:
    ingressConfig:
      frontend_ingress_ip: "" # 此处填访问蓝鲸域名的外网 ip
```

### 可观测性

相关配置：
```yaml
global:
  bkOtel:
    # enabled 为 true 时才会在给应用创建 otel 增强服务实例
    enabled: true
    # 蓝鲸监控平台提供的 Grpc push url
    bkOtelGrpcUrl: "http://bk-collect-ip:4317" # 监控平台自定义上报 ip
  bkMonitor:
    enabled: true
    apiGateWay:
      enabled: true
    bkMonitorV3Url: '{{ .Values.bkDomainScheme }}://bkmonitor.{{ .Values.domain.bkDomain }}'
  # 蓝鲸日志相关配置
  bkLog:
    enabled: true
    apiGateWay:
      enabled: true
    config:
      timeZone: 8
      storageClusterID: "3" # 日志平台默认 ES 集群 ID
apiserver:
  initialCluster:
    featureFlags:
      #应用部署后会往监控下发告警策略
      ENABLE_BK_MONITOR: true
      #应用的日志走日志平台采集
      ENABLE_BK_LOG_COLLECTOR: true
```

## 消息通知中心

参考 [部署消息通知中心](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/install-notice.md)

## 消息通知渠道

参考 [初始化通知渠道](https://github.com/TencentBlueKing/support-docs/blob/master/ZH/DeploymentGuides/7.3/install-bkce-tenant.md#%E5%88%9D%E5%A7%8B%E5%8C%96%E9%80%9A%E7%9F%A5%E6%B8%A0%E9%81%93%E5%8F%AF%E9%80%89)

### 开启企业微信消息通知

企业微信消息通知需要两步：先在用户管理开启企业微信通知能力，再为租户配置企业微信通知渠道。

#### 第 1 步：用户管理开启企业微信通知

将以下配置写入全局 `custom.yaml`（`environments/default/custom.yaml`）：

```yaml
bkuser:
  extraEnvs:
  - name: ENABLE_WEIXIN_NOTIFICATION
    value: 'True'
```

> **提示**
>
> 如果 `custom.yaml` 中已有 `bkuser` 段，请把 `extraEnvs` 合并进去，不要重复定义 `bkuser`。

写入后重新部署用户管理使其生效：

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录
helmfile -f base-blueking.yaml.gotmpl -l name=bk-user sync
```

#### 第 2 步：配置企业微信通知渠道

先在企业微信管理后台创建自建应用，获取企业 ID（`corp_id`）、应用 `AgentId` 和 `Secret`（`corp_secret`）。

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录

# 多租户：需要指定租户 ID，例如 system、demo
./scripts/bk-tenant-admin.sh cmsi <TENANT_ID> weixin '{"corp_id": "", "to_user": "", "wx_type": "", "agent_id": "", "wx_token": "", "wx_app_id": "", "wx_secret": "", "corp_secret": "", "wx_template_id": ""}'

# 单租户：无需指定租户 ID（固定为 default）
./scripts/bk-admin.sh cmsi weixin '{"corp_id": "", "to_user": "", "wx_type": "", "agent_id": "", "wx_token": "", "wx_app_id": "", "wx_secret": "", "corp_secret": "", "wx_template_id": ""}'
```

> **注意**
>
> `SETTINGS` 是一段 JSON，只需修改各项的值，**不要删减模板中的键**。

字段说明：

| 字段 | 说明 |
|--|--|
| `corp_id` | 企业微信的企业 ID（管理后台「我的企业 → 企业信息」） |
| `corp_secret` | 自建应用的 Secret（「应用管理 → 应用详情」） |
| `agent_id` | 自建应用的 AgentId，企业微信内部应用必填 |
| `wx_type` | 渠道类型，企业微信填 `qy` |
| `to_user` | 默认接收人，多个用 `\|` 分隔；留空表示按消息实际接收人发送 |
| `wx_token`、`wx_app_id`、`wx_secret`、`wx_template_id` | 微信公众号相关配置，仅接企业微信时可留空 |

#### 验证配置

```bash
cd $INSTALL_DIR/blueking/  # 进入工作目录

# 多租户
./scripts/bk-tenant-admin.sh cmsi <TENANT_ID> weixin
# 单租户
./scripts/bk-admin.sh cmsi weixin
```

输出中能看到 `weixin` 渠道且状态为启用，即表示配置成功。

# 监控日志套餐

## 监控平台

### APM

#### 安装 bk-collect 插件

任意选择一台目前环境管控的机器，前往节点管理安装 bk-collect 插件。

#### 监控平台填写配置自定义上报服务

路径：监控平台-全局设置-自定义上报默认服务器(|域名显示)

填写安装bk-collect插件的主机IP

#### bkpaas 配置 otel 增强服务

bkOtelGrpcUrl 为 安装了 `bk-collect 所在的机器 IP` 。端口默认为 `4317`

```yaml
global:
## OpenTelemetry 增强服务
  bkOtel:
    # enabled 为 true 时才会在给应用创建 otel 增强服务实例
    enabled: true
    # 蓝鲸监控平台提供的 Grpc push url
    bkOtelGrpcUrl: "http://<bk-collect-ip>:4317"
```

配置之后需要重新 sync bkpaas

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-paas sync

# 检查输出
helm get values -n blueking bk-paas | yq e '.global.bkOtel' -
```

删除 redis 缓存

```bash
redis_pass=$(kubectl get secrets -n blueking bk-redis -o go-template='{{index .data "redis-password" | base64decode }}{{"\n"}}')

kubectl exec -i -n blueking bk-redis-master-0 -- redis-cli -h bk-redis-master -p 6379 -a "$redis_pass" -n 0 del "1remote:service:config:a31e476d-5ec0-29b0-564e-5f81b5a5ef32"

kubectl exec -i -n blueking deploy/bkpaas3-apiserver-web -- python manage.py shell <<< 'from paasng.platform.scheduler.jobs import update_remote_services; update_remote_services()'
```

如果在配置之前就已经分配了 OTEL 的相关实例信息，此时可能 `OTEL_GRPC_URL` 为空。如果有这种情况需要前往开发者中心平台管理删掉原来分配的实例。然后重装对应 SaaS。这里以标准运维为例，

`注意`：请在删除前，仔细确认需要删除的是预发布还是正式环境。

#### 等待数据上报

前往监控平台-观测场景，左侧导航栏搜索 `sops/itsm`，数据已经归纳至对应的空间项目下。

如果 10 分钟左右还是无数据上报，需要登陆到对应的 pod，看下渲染 OTEL 环境变量与 bkpaas 分配的是否一致。

## 日志平台

### 日志提取链路

授权管理员用户为 django_admin 即可：
```bash
source ~/.config/blueking/env.sh  # 读取管理员 BK_USERNAME（新开终端时需要）
./scripts/bk-tenant-admin.sh su $BK_SYSTEM_SUPERUSER_BK_USERNAME log
```

授权后，日志平台管理页面会出现日志提取链路管理。也可通过 url 访问 `bklog.${BK_DOMAIN}/#/manage/extract-link-manage/` 。

# 持续集成套餐

## 持续集成平台

Github 信息找测试要

### 关联github代码库

```yaml
config:
  bkCiRepositoryGithubApp: zhangsan****
  bkCiRepositoryGithubAppname: zhangsan**** # 同上
  bkCiRepositoryGithubClientId: Iv23****
  bkCiRepositoryGithubClientSecret: 0ce9bd7*********
```

部署
```bash
helmfile -f 03-bkci.yaml.gotmpl apply
```

重启 repository 模块
```bash
kubectl rollout restart deployment bk-ci-bk-ci-repository
```