# 蓝鲸 V7.3 - 7.2 到 7.3 升级部署

> 本文用于 7.2 原地升级到 7.3。
>
> 参考：《蓝鲸 V7.3 部署》《蓝鲸 V7.3 监控日志套餐部署》，以及 [2026-07-06] 7.2-7.3 升级方案。
>
> 文中 `$NEW_INSTALL_DIR` 为 7.3 安装目录，`$OLD_INSTALL_DIR` 为 7.2 安装目录，命令均在中控机执行。

## 本次升级的关键变化

| 变化               | 说明                                                                                                                                       |
| ---------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| 用户管理 V3          | 保留 7.2 的 `bk-user`，另部署 `bk-user-v3`，先并行迁移用户数据，再切换管理 SaaS、登录和 API 后端，不原地覆盖 V2                                                             |
| MongoDB          | **不做原地升级**。老的 `bk-mongodb`（4.4.10）保留，继续给 gse / job / bkrepo 用；另外新部署一个 `bk-mongodb7`（7.0）给 cmdb / bknodemgr 用。只有 CMDB 需要把数据搬到新实例          |
| 业务 ID            | 7.3 **新装的默认值变了**：蓝鲸业务 ID 由 `2` 变成 `1`，业务集由 `9991001` 变成 `1`。升级上来的环境**必须继续用 7.2 的 `2` / `9991001`**，照抄 7.3 默认值会导致监控日志落错业务、BCS 迁移业务 ID 不一致 |
| CMDB             | 升级至 7.3 配套版本（接入 IAM V4），需要先迁移 MongoDB 数据、再迁移 CMDB 数据结构                                                                                |
| 新增产品             | `bk_iam_v4`（权限中心 4.0）、`bk-nodemgr`（节点管理3.0）、`bk-aidev`、`bkfara`、`cw_aitsm`（SaaS）、`bk-cmsi`（消息通知渠道）、`bk_bkdata`（即 bkbase-v4，监控指标新链路）      |
| 节点管理（bk-nodeman） | `bk-nodeman` 2.4 → 2.5，且新增 `bk-nodemgr` 3.0，两者**并存**；组件包上传改用 `nodemgr_packages`，不再用 `nm_gse_full`                                        |
| 中控机工具（可选）        | 仅**部署 `bkfara` 时**需要：helm 由 `3.12.3` 升到 `3.22.1`（`bkdl-7-devel.sh -ur latest helm_cmd`），helmfile / helm-diff 不变。不部署 `bkfara` 可跳过         |
| BKAuth 安全修复      | bkauth `1.0.2 → 1.5.1`，修复 AppSecret 加密的 nonce 复用缺陷。**升级后必须执行 `secret-encryption migrate` 重新加密存量数据**，否则风险未消除，见「重新加密存量 AppSecret」          |
| esb              | 7.3 **不会下线 esb，仍保留**。除 `bk_itsm` 外的产品升级后从 esb 切到 apigw，但 apigateway 的 `legacyEsb.enabled`、`bkEsb.enabled` 两个开关要打开，见「配置 ESB 和升级期间的登录兼容」   |

> **提单过渡期：**`cw_aitsm` 紧跟在权限中心 4.0 升级完成后单独部署（见「部署 cw_aitsm（IT 服务管理中心）」一节），不再拖到 SaaS 章节才装，这段过渡期已经很短；期间如仍需授权，可暂时通过权限中心 4.0 的空间管理主动授权，`cw_aitsm` 部署后再验证提单流程。

> 资源提醒：`bk_bkdata`（bkbase-v4）会拉起 Doris / HDFS / VictoriaMetrics，磁盘和内存开销都不小，建议升级前**新增 2 台 node**。

# 升级期间对未升级产品的已知影响

本方案是逐产品滚动升级，某个产品升级完成后、它依赖的其他产品还没升级的这段窗口里，可能影响未升级产品的部分功能。下表汇总正文各章节已经提到的已知影响（按"已升级的产品"归类），以便提前评估和排查；具体原因与处理以正文对应章节为准，没有列到的功能默认不受影响。

| 已升级的产品 / 步骤 | 受影响的未升级产品或功能 | 现象 | 持续到 | 处理 / 说明 |
| --- | --- | --- | --- | --- |
| bkauth 升级 | 开发者中心（PaaS）获取 SaaS 的 `app_secret` | 页面获取 `app_secret` 报错（旧版 PaaS 读不了 bkauth 新格式的加密数据） | 升级到新版 PaaS | 临时可到 bkauth 用 `access-key list` 命令查，见「升级蓝鲸基础套餐」一节 |
| 用户管理 V3 切流 | 开发者中心（PaaS）登录、BCS 登录 | PaaS 登录可能失败（登录 API 仍指向旧 Service），BCS 登录可能跳转异常 | 对应产品升级到 7.3 | 仅在登录异常时按「可选：临时修复未跟上升级组件的登录地址」一节处理，不影响其它升级步骤 |
| 权限中心 V3 → V4 升级 | 权限中心 4.0 产品发起提单 | 这段"提单过渡期"权限中心 4.0 产品发起提单会失败 | 部署 `cw_aitsm` 完成 | 过渡期很短（`cw_aitsm` 紧跟在权限中心升级完成后部署）；期间如仍需授权，可暂时通过权限中心 4.0 的空间管理主动授权 |
| 权限中心 V3 → V4 升级 | `bk-console`（桌面） | 桌面还没升级（旧版）时，用户点桌面图标访问权限中心 4.0 可能受影响而不准 | 升级 Console（桌面）完成 | 临时让用户直接访问 IAM V4 域名，见「升级权限中心 V3 → V4」末尾 |
| 权限中心 V3 → V4 升级 | 8 个系统的权限（`bk_cmdb`、`bk_notice`、`bk_bcs_app`、`bk_job`、`bk-bscp`、`bk_log_search`、`bk_monitorv3`、`bk_sops`） | 是一次性迁移、没有增量追平；这些系统还没逐个升级接入 V4 前仍走 V3 | 对应系统部署接入 V4 的新版本 | 切换窗口需要冻结 V3 的申请、授权及用户组／成员调整，直到对应系统切换、验收完成 |
| PaaS 升级 | 开发者中心「平台管理」中的集群相关功能（如添加集群） | 依赖新版 BCS 的网关接口，旧版 BCS 尚不支持 | BCS 升级完成且相关网关接口可用 | 窗口期内暂不使用或验收这些操作 |
| PaaS 升级并迁移开发者中心权限 | 监控、日志平台的管理空间权限范围 | PaaS 迁移默认加 `--skip-observability-scope` 跳过这两部分 | 监控、日志平台升级后补迁并核对 | 迁移成功不代表这两部分权限已迁移完成，见「升级监控平台」一节的待办 |
| PaaS 升级（开启 `global.bkMonitor.enabled: true` 时） | 开发者中心页面查询监控告警 | 页面报"查询告警失败: an unexpected error when request bkmonitor apigw" | 监控平台升级完成 | 可选动作：升级 PaaS 前把 `global.bkMonitor.enabled` 临时设为 `false`，监控平台升级后再改回 `true`；不关也不影响其它功能 |
| PaaS 升级（启用 `global.bkOtel.enabled` 时） | 部署绑定 APM（OpenTelemetry）增强服务的 SaaS | 创建 `otel` 资源实例时依赖新版监控网关接口，可能报 `unable to provision instance for services<otel>` | 监控平台升级完成且相关网关接口可用 | 如需在此期间部署 SaaS，可按「升级 PaaS」一节临时关闭 `global.bkOtel.enabled` 并同步 `bk-paas` |
| GSE 升级 | 节点管理（nodeman 2.x）安装 Agent/Proxy 功能 | 新版 GSE 下线部分接口（旧版 nodeman 仍依赖），nodeman 的「安装 Agent/Proxy」不可用 | 升级节点管理（bk-nodeman）完成 | 窗口期内不要在 nodeman 里执行安装 Agent/Proxy 的操作 |
| CMDB 升级 | 旧版 bscp 中与业务相关的功能 | 未启用兼容服务时，查询业务、依赖业务权限的功能不可用或报错（`RESOURCE_PROVIDER_UNAUTHORIZED`，401） | bscp 升级到新版本 | 升级 CMDB 时已启用 IAM V3 回调兼容服务（`bk-cmdb-iamv3server`）并切换回调地址兜底，正常不出现；若 bscp 升级前仍出现，先检查兼容服务 Ready 与回调地址，不要据此排查或回滚 CMDB / IAM V4，见「升级 CMDB（停服后迁移至 MongoDB 7.0）」一节；bscp 本身为可选升级，见后文「可选：升级服务配置中心（bk-bscp）」 |
| CMDB 后端升级（`sync` 成功） | CMDB Web 前端 `bk_cmdb_saas` | 只升级了后端、旧版前端还没跟上时，访问 CC 页面会报错 | 升级 `bk_cmdb_saas` 完成 | CMDB 后端 `sync` 成功后应立即执行 `setup_bkce7.sh -i bk_cmdb_saas -f` |

# 前置：先把环境升级到 7.2.22

> **请先按《7.2 升级》文档将环境升级到 7.2.22，并完成验证，再开始本文的 7.3 升级操作。**
>
> 7.2.22 正式发布前，「更新前」清单暂按原基线和 7.2 单产品补丁记录整理；正式发布后，以 7.2.22 发行清单及部署包为准。仅核对已部署的可选产品，不为匹配参考表而降级。

升级前逐项核对，任一不一致先补齐：

```bash
helm list -n blueking
helmfile -f base-blueking.yaml.gotmpl list 2>/dev/null || true
helm version --short && helmfile --version && yq --version && jq --version
```

## 注意：7.2 升级过程中有配置与凭证更新

7.2 的部分版本不只是换 Chart，还引入了**新的配置项或凭证**（加密密钥、JWT 密钥、网关证书等）。这些配置必须**在升级到对应版本之前**写进 custom-values，否则升级后服务报错或存量数据读不出来：

- 漏配 `bk-job` 加密项 → 报 `Unable to calculate signature using RSA PrivateKey. Could not sign data`
- 漏配 `bk-ci` 的 aesKey → 存量敏感数据（凭据、证书、环境变量）无法解密
- 漏配 `bkrepo` 的 `jwt.secretKey` → 制品库鉴权异常

如果环境是从更早版本逐级升上来的，逐条确认下表；如果已经按 7.2 各月更新文档做全，直接跑下面的自查脚本即可。

| 产品               | 引入版本           | 配置 / 凭证更新内容                                                                                                               | 官方文档                                                                                                                                 |
| ---------------- | -------------- | ------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| 作业平台 `bk-job`    | 0.7.4-beta.4   | 配置加密：`job.encrypt.password`、SM2 公私钥、service RSA 公私钥、actuator 密码、artifactory 密码，共 7 项，缺一项都会导致签名失败或持久化数据不可用                 | [202605 · bk-job-0.7.4-beta.4](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/updates/202605.md#bk-job-0.7.4-beta.4)   |
| 作业平台 `bk-job`    | 0.7.5-beta.3   | 生成网关 TLS 证书（`gatewayConfig.server.ssl.*`），需重新生成并写入 `bkjob-custom-values.yaml.gotmpl`                                      | [202609 · bk-job-0.7.5-beta.3](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/updates/202609.md#bk-job-0.7.5-beta.3)   |
| 持续集成 `bk-ci`     | 3.0.15-alpha.4 | 启用 JWT（`bkCiJwtEnable` + RSA 公私钥），构建容器 namespace 改为 `bkci-build`                                                          | [202508](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/updates/202508.md)                                             |
| 持续集成 `bk-ci`     | 3.0.15-beta.13 | 7 个 aesKey 配置加密，存量数据在服务启动 5~10 分钟后自动用新密钥重加密；升级前需备份 `devops_ci_*` 相关表                                                      | [202605 · bk-ci-3.0.15-beta.13](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/updates/202605.md#bk-ci-3.0.15-beta.13) |
| 制品库 `bkrepo`     | 3.3.1-beta.1   | 配置网关地址 `gateway.bkApigwUrl`。7.2.21 的 `bkrepo-values.yaml.gotmpl` 默认已带该地址，**无需再写 custom-values**；仅当从更早版本升上来、或要指向其它地址时才需要覆盖 | [202605 · bkrepo-3.3.1-beta.1](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/updates/202605.md#bkrepo-3.3.1-beta.1)   |
| 制品库 `bkrepo`     | 配置更新（20260824） | 安全更新：生成并写入 `common.config.security.auth.jwt.secretKey`，需 `apply` 并重启 bkrepo                                               | [202608 · bkrepo 配置更新](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/updates/202608.md)                               |
| 消息通知 `bk_notice` | 1.5.12 系列      | 有跨域访问需求时需要配置环境变量                                                                                                          | [install-notice · 配置环境变量](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/install-notice.md)                            |

> 上表只列**配置 / 凭证**类变更。纯版本升级（如 `bk-monitor`、`bcs-services-stack`、`bkpaas` 的安全更新）不在此表，按 7.2 各月更新文档正常升级即可。
>
> 全部单产品更新记录：<https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/SUMMARY.md>

### 升级前自查

在 7.2 安装目录执行。脚本读的是**已发布 release 的实际 values**——helmfile 传入的默认 values 与 custom-values 都会体现在里面，所以不需要关心某一项是默认带的还是自己加的：

```bash
# 后文「配置安装目录变量」会设置这个变量；本节先用 7.2 的 .bashrc 里已有的 INSTALL_DIR。
OLD_INSTALL_DIR="${OLD_INSTALL_DIR:-$INSTALL_DIR}"
cd "$OLD_INSTALL_DIR/blueking"
miss=0
chk () {
  # 未部署的产品直接跳过，避免把"没装"误报成"漏配"。
  if ! helm -n blueking status "$1" >/dev/null 2>&1; then
    echo "[skip] 未部署 $1，跳过 $3"
    return 0
  fi
  helm -n blueking get values "$1" 2>/dev/null | yq -e "$2" >/dev/null 2>&1 || { echo "[miss] $3"; miss=1; }
}

# 作业平台：配置加密（7 项）
chk bk-job '.job.encrypt.password | length > 0'                        "bk-job job.encrypt.password"
chk bk-job '.job.encrypt.sm2PrivateKey | length > 0'                   "bk-job job.encrypt.sm2PrivateKey"
chk bk-job '.job.encrypt.sm2PublicKey | length > 0'                    "bk-job job.encrypt.sm2PublicKey"
chk bk-job '.job.security.privateKeyBase64 | length > 0'               "bk-job job.security.privateKeyBase64"
chk bk-job '.job.security.publicKeyBase64 | length > 0'                "bk-job job.security.publicKeyBase64"
chk bk-job '.job.security.actuator.user.password | length > 0'         "bk-job actuator 密码"
chk bk-job '.artifactory.job.password | length > 0'                    "bk-job artifactory 密码"
# 作业平台：网关 TLS 证书
chk bk-job '.gatewayConfig.server.ssl.p12.base64Content | length > 0'  "bk-job 网关证书"

# 持续集成：JWT 与 aesKey
chk bk-ci '.config.bkCiJwtRsaPrivateKey | length > 0'                  "bk-ci JWT 私钥"
chk bk-ci '.config.bkCiStoreAesKey | length > 0'                       "bk-ci aesKey"

# 制品库：网关地址在 bkrepo-values.yaml.gotmpl 里已有默认值，只需确认生效值存在
chk bk-repo '.gateway.bkApigwUrl | length > 0'                         "bkrepo 网关地址"
chk bk-repo '.common.config.security.auth.jwt.secretKey | length > 0'  "bkrepo jwt.secretKey"

[ "$miss" = 0 ] && echo "[ok] 7.2 配置与凭证均已就位" || echo "[error] 存在缺失项，按上表补齐后再升级"
```

输出 `[skip]` 的产品表示本环境没有部署，不计入失败。例如未部署蓝盾（`bk-ci`）时，不会检查 `bk-ciJwtRsaPrivateKey` 和 `bk-ciStoreAesKey`；同理未部署作业平台、制品库也不会影响结论。

再单独确认没有沿用默认密钥（默认值能让服务跑起来，但等于凭证没更新）：

```bash
helm -n blueking get values bk-job | yq '.job.encrypt.password, .job.encrypt.sm2PrivateKey'
```

- `job.encrypt.password` 输出 `job#2021` → 仍是默认值，按 [202605 文档](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/updates/202605.md#bk-job-0.7.4-beta.4)重新生成并写入 `bkjob-custom-values.yaml.gotmpl`
- `sm2PrivateKey` 输出默认那串（`AzwWtq+m8E8...`）→ 同上
- `bkrepo` 的 `gateway.bkApigwUrl` 默认就是 `bk-apigateway-bkapi.<namespace>.svc.cluster.local`，**不需要**写进 custom-values，只有要指向其它地址时才覆盖

> 小结：已部署的 `bkjob`、`bkci` 默认 values 里带的是"能用但不安全"的默认密钥，必须替换；未部署的产品不涉及。`bkrepo` 的网关地址属于合理默认值，不是凭证，不用动。

### 处理顺序建议

1. 先备份数据库（已部署蓝盾时含 `bk-ci-mysql` 全量；涉及 aesKey 的表见上表链接）
2. 按上表逐项补齐 custom-values，再对该 release 执行 `sync`
3. 每补一项，用 `chk` 或官方文档里的校验命令确认非空
4. 全部就位后，再按《7.2 升级》升级到 7.2.22
5. 7.2.22 验证通过后，再回到本文继续 7.3 升级

# 版本列表

## 更新前（7.2.22）

> 本表是 7.2.22 发布前的参考清单：按 7.2 单产品补丁记录（`patches.tsv`）更新有新版的条目，其余沿用原基线。`bk-cmdb`、`bk_cmdb_saas` 和 `bk-apicheck` 在补丁记录中没有比原基线更新的版本，暂保留原表，待 7.2.22 正式制品确认。

| 名称 (NAME)                | Chart 版本 (CHART)                  | 应用版本 (APP VERSION) |
| ------------------------ | --------------------------------- | ------------------ |
| **bk-repo**              | bkrepo-3.7.4-beta.1               | v3.7.4-beta.1      |
| **bk-auth**              | bkauth-1.0.2                      | 1.0.2              |
| **bk-apigateway**        | bk-apigateway-1.13.28             | 1.13.28            |
| **bk-iam**               | bkiam-0.2.21                      | v1.12.21           |
| **bk-ssm**               | bkssm-1.0.9                       | 1.0.12             |
| **bk-console**           | bk-console-0.1.5-beta.8           | v0.1.5-beta.8      |
| **bk-user**              | bk-user-1.4.14-beta.36            | v2.5.4-beta.36     |
| **bk-iam-saas**          | bkiam-saas-0.2.61                 | v1.10.61           |
| **bk-iam-search-engine** | bkiam-search-engine-0.1.4         | v1.1.4             |
| **bk-gse**               | bk-gse-ce-v2.1.6-beta.65          | v2.1.6-beta.65     |
| **bk-cmdb**              | bk-cmdb-3.15.9-alpha2             | 3.14.9-alpha2      |
| **bk-paas**              | bkpaas3-1.6.0-beta.35             | v1.6.0-beta.35     |
| **bkpaas-app-operator**  | bkpaas-app-operator-1.6.0-beta.35 | v1.6.0-beta.35     |
| **bk-applog**            | bkapp-log-collection-1.1.16       | 1.1.16             |
| **bk-ingress-nginx**     | bk-ingress-nginx-1.3.5            | 1.3.1-patch.1      |
| **bk-ingress-rule**      | bk-ingress-rule-0.0.4             | 0.0.4              |
| **bk-job**               | bk-job-0.7.5-beta.9               | 3.10.5-beta.9      |
| **bk-nodeman**           | bk-nodeman-2.4.12-rc.2208         | 2.4.12-rc.2208     |
| **bcs-services-stack**   | bcs-services-stack-1.29.18        | v1.29.18           |
| **bk-monitor**           | bk-monitor-3.9.1-beta.7           | 3.9.1-beta.7       |
| **bk-log-search**        | bk-log-search-4.7.5-rc.1          | 4.7.5-rc.1         |
| **bklog-collector**      | bk-log-collector-0.4.4            | 7.7.2-rc.107       |
| **bk-ci**                | bk-ci-3.0.15-beta.13              | 3.0.15-beta.13     |
| **bk-codecc**            | bk-codecc-3.1.3-beta.2            | 2.1.3-beta.2       |
| **bk-apicheck**          | bk-apicheck-2.1.8                 | 2.1.8              |
| **bk-bscp**              | bk-bscp-stack-1.30.0-beta.12      | 2.4.25-ce          |
| **bkmonitor-operator**   | bkmonitor-operator-stack-3.6.158  | 3.62.3267          |
| **localpv**              | provisioner-2.4.0                 | 2.4.0              |
| bk_cmdb_saas             |                                   | 3.14.9-alpha2      |
| bk_sops                  |                                   | 3.34.21            |
| bk_itsm                  |                                   | 2.8.2              |
| bk_flow_engine           |                                   | 1.9.8              |
| bk_notice                |                                   | 1.5.12-beta.1      |
| ingress-nginx            | ingress-nginx-4.2.5               | 1.3.1              |
| bk-influxdb              | influxdb-4.10.0                   | 1.8.6              |
| bk-zookeeper             | zookeeper-9.0.4                   | 3.8.0              |
| bk-mysql8                | mysql-10.3.0                      | 8.0.37             |
| bk-elastic               | elasticsearch-17.5.4              | 7.16.2             |
| bk-rabbitmq              | rabbitmq-10.3.9                   | 3.10.8             |
| bk-mongodb               | mongodb-10.30.6                   | 4.4.10             |
| bk-kafka                 | kafka-21.4.6                      | 3.4.0              |
| bk-consul                | consul-11.3.19                    | 1.20.1             |
| bk-redis                 | redis-16.13.2                     | 6.2.7              |
| bk-redis-cluster         | redis-cluster-7.6.4               | 6.2.7              |
| bk-etcd                  | etcd-8.5.0                        | 3.5.4              |

### 中控机工具版本

| 工具         | 7.2.22（升级前） |        7.3（升级后）        | 是否升级 | 用途                                      |
| ---------- | :---------: | :--------------------: | :--: | --------------------------------------- |
| bkhelmfile |    7.2.22   | 7.3.0-tenant-alpha.111 |   √  | 部署包版本                                   |
| helm       |    3.12.3   |         3.22.1         |  可选  | 仅部署 `bkfara` 时需要，`bkdl ... helm_cmd` 提供 |
| helmfile   |   0.142.0   |         0.142.0        |      |                                         |
| helm-diff  |    3.1.3    |          3.1.3         |      | `helmfile diff` 依赖                      |
| yq         |    4.30.6   |         4.30.6         |      |                                         |
| jq         |     1.6     |           1.6          |      |                                         |

> `helm` 是否需要升级到 `3.22.1` 取决于是否部署 `bkfara`，见「准备工作 → 可选：升级中控机 helm」。`helmfile`、`helm-diff` 版本不变。

### 组件包版本（7.2.22 → 7.3）

| 包名             | 升级前版本（7.2.22） | 升级后版本（7.3）   |
| -------------- | ------------- | ------------ |
| gse_agent      | 2.1.6-beta.65 | 2.2.0-beta.3 |
| gse_proxy      | 2.1.6-beta.65 | 2.2.0-beta.3 |
| bkmonitorbeat  | 3.62.3267     | 3.73.4941    |
| bkunifylogbeat | 7.7.2-rc.107  | 7.8.1-rc.12  |
| bk-collector   | 0.77.2871     | 0.107.4957   |

## 升级后

> 对照表中，容器化产品填写 Chart 版本，SaaS 填写应用版本。7.3 Chart 版本执行前请按本次部署包的 `environments/default/version.yaml` 用 `helmfile list` 核对；SaaS 以 7.3 发布说明及包内版本为准。

|        **产品名 (Product)**       | **升级前版本（7.2.22）** | **升级后版本（7.3）** | **是否升级** |                   **备注**                  |
| :----------------------------: | :-----------------------: | :----------------------: | :------: | :---------------------------------------: |
|    **基础组件 (Infrastructure)**   |                           |                          |          |                                           |
|          ingress-nginx         |           4.2.5           |          4.13.8          |          |                     不升                    |
|           provisioner          |           2.4.0           |           2.4.0          |          |                     不升                    |
|             mysql8             |           10.3.0          |       10.3.0-bk.1        |          |                     不升                    |
|            rabbitmq            |           10.3.9          |          10.3.9          |          |                     不升                    |
|              redis             |          16.13.2          |       16.13.2-bk.1       |          |                     不升                    |
|          redis-cluster         |           7.6.4           |        7.6.4-bk.1        |          |                     不升                    |
|            zookeeper           |           9.0.4           |        9.0.4-bk.1        |          |                     不升                    |
|          elasticsearch         |           17.5.4          |       17.5.4-bk.1        |          |                     不升                    |
|              kafka             |           21.4.6          |       21.4.6-bk.1        |          |                     不升                    |
|             consul             |          11.3.19          |       11.3.19-bk.1       |          |                     不升                    |
|            influxdb            |           4.10.0          |          4.10.0          |          |                     不升                    |
|              etcd              |           8.5.0           |        8.5.0-bk.3        |          |                     不升                    |
|       mongodb（bk-mongodb）      |          10.30.6          |          10.30.6         |          |    app 4.4.10 原地不动，给 gse / job / bkrepo   |
|      mongodb7（bk-mongodb7）     |             —             |          15.6.20         |    新增    |         app 7.0，给 cmdb / bknodemgr        |
|       metrics-server（kube-system）      |          5.10.12          |          5.10.12         |          |   version.yaml 中两版相同，默认不升；与 7.2 一致       |
|        openbao（base-kms）       |             —             |        0.29.4-bk.1       |    新增    |   version.yaml 新增项，由 base-kms 模板管理；7.2 基线无此组件 |
|     external-secrets（base-kms）     |             —             |          0.13.0          |    新增    |   version.yaml 新增项，由 base-kms 模板管理；7.2 基线无此组件 |
|          bk-kms（base-kms）          |             —             |     v1.0.0-alpha.11      |    新增    |   version.yaml 新增项；网关密钥补齐见「补齐网关密钥」       |
|   **蓝鲸核心服务 (BlueKing Core)**   |                           |                          |          |                                           |
|             bkrepo             |        3.7.4-beta.1       |       4.1.2-beta.2       |     √    |                                           |
|             bkauth             |           1.0.2           |           1.5.1          |     √    |        含 AppSecret 加密漏洞修复，必须执行数据迁移        |
|          bk-apigateway         |          1.13.28          |          1.25.12         |     √    |          打开 `legacyEsb` / `bkEsb`         |
|              bkiam             |           0.2.21          |          0.2.21          |          |                     不升                    |
|            bk_iam_v4           |             —             |      2.0.0-alpha.46      |    新增    |           权限中心 4.0，7.2 基线不含该组件          |
|              bkssm             |           1.0.9           |       1.1.0-alpha.4      |     √    |                                           |
|           bk-console           |        0.1.5-beta.8       |       0.3.0-beta.15      |     √    |                                           |
| 用户管理（`bk-user` → `bk-user-v3`） |       1.4.14-beta.36      |      3.1.0-alpha.18      |   并行部署   |      保留 V2 release，新建 V3 release 后迁移      |
|           bkiam-saas           |           0.2.61          |          0.2.61          |          |                     不升                    |
|       bkiam-search-engine      |           0.1.4           |           0.1.5          |     √    |                                           |
|            bk-gse-ce           |       v2.1.6-beta.65      |      v2.2.0-beta.3       |     √    |                                           |
|             bk-cmdb            |        3.15.9-alpha2       |        3.16.3-feature-iamv4-alpha3        |     √    |             需先迁移 MongoDB 与数据结构            |
|             bkpaas3            |       1.6.0-beta.35       |      1.8.0-alpha.39      |     √    |                                           |
|       bkpaas-app-operator      |       1.6.0-beta.35       |      1.8.0-alpha.39      |     √    |                                           |
|      bkapp-log-collection      |           1.1.16          |           1.2.0          |     √    |                                           |
|        bk-ingress-nginx        |           1.3.5           |           1.3.5          |          |                     不升                    |
|         bk-ingress-rule        |           0.0.4           |           0.0.4          |          |                     不升                    |
|             bk-job             |        0.7.5-beta.9       |      0.9.7-alpha.380     |     √    |     配置加密在 0.7.4-beta.4 已引入，升级前确认已配置    |
|           bk-nodeman           |       2.4.12-rc.2208      |       2.5.0-rc.2204      |     √    |                                           |
|           bk-nodemgr           |             —             |      3.0.1-alpha.136     |    新增    |              与 bk-nodeman 并存              |
|            **SaaS**            |                           |                          |          |                                           |
|          bk_cmdb_saas          |        3.14.9-alpha2       |        3.15.3-feature-iamv4-alpha3        |     √    |                                           |
|             bk_sops            |          3.34.21          |        跟随 7.3 发布包        |     √    |                                           |
|            bk_notice           |       1.5.12-beta.1       |        跟随 7.3 发布包        |     √    |                                           |
| bk_flow_engine（旧应用可能为 `bk_flow`） |           1.9.8           |        跟随 7.3 发布包        |    可选    | 仅 7.2 已部署时处理；核对新包 app code 与升级关系 |
|             bk_itsm            |           2.8.2           | 保留现有版本；如 7.3 提供确认兼容的更高版本，再按发布说明升级 | 按需 | 不降级；继续承接权限中心 3.0 审批，权限中心 4.0 使用 `cw_aitsm` |
|            cw_aitsm            |             —             |           4.8.x          |    新增    |           IT 服务管理中心，与 bk_itsm 并存          |
|           **容器管理套餐**           |                           |                          |          |                                           |
|       bcs-services-stack       |          1.29.18          |     1.31.0-alpha.158     |     √    |                                           |
|           **监控日志套餐**           |                           |                          |          |                                           |
|     `bk_bkdata`（bkbase-v4）     |             —             |   跟随 bkbase-helmfile 发布  |    新增    |       监控指标新链路，app code 为 `bk_bkdata`      |
|    bkmonitor-operator-stack    |          3.6.158          |          3.6.190         |     √    |                                           |
|        bk-monitor        |        3.9.1-beta.7       |      3.12.0-beta.197     |     √    |                                    |
|       bk-log-search      |         4.7.5-rc.1        |       4.9.0-beta.17      |     √    |                                    |
|  bk-log-collector |           0.4.4           |           0.5.5          |     √    | 与 `bkunifylogbeat` 二进制版本 `7.8.1-rc.12` 区分 |
|     **持续集成套餐**    |                           |                          |          |         |
|       bk-ci       |       3.0.15-beta.13      |      4.0.0-alpha.51      |     √    |         |
|     bk-codecc     |        3.1.3-beta.2       |      4.0.2-alpha.60      |     √    |         |
|       **其他**      |                           |                          |          |         |
|      bk-cmsi      |             —             |      2.3.0-alpha.6       |    新增    |  消息通知渠道 |
|    bk-apicheck    |           2.1.8           |   3.0.0-tenant-alpha39   |     √    |         |
|   bk-bscp-stack   |       1.30.0-beta.12      |      1.30.0-beta.24      |     √    |         |
|       bk-hcm      |            未列出            |      1.1.9-tenant.26     |     √    |         |
| bk-aidev | — | 3.1.7-alpha.1 | 新增 | 7.3 新增产品 |
| bkfara | — | 0.1.88 | 新增 | 7.3 新增产品，部署前需先把 helm 升到 3.22.1 |

> 7.3 的新增产品为 `bk_iam_v4`、`bk-nodemgr`、`bk-aidev`、`bkfara`、`cw_aitsm`（SaaS）、`bk-cmsi`、`bk_bkdata`，其中 `bk_iam_v4`、`bk-nodemgr`、`cw_aitsm`、`bk-cmsi`、`bk_bkdata` 在本文流程内，`bk-aidev`、`bkfara` 按需单独部署。
>
> **`bkfara` 部署前必须先把中控机 helm 升到 `3.22.1`**（见「准备工作 → 可选：升级中控机 helm」），用 Helm `3.12.3` 会部署失败。
>
> `bk-audit`、`bk-dbm` 属于可选套餐，不在本文范围，按需单独升级。部署 `bk-dbm` 时别忘了它的两个业务字段（`bk.bluekingBizId` 业务集、`bk.dbaAppBkBizId` 业务 ID），清单见「管理员用户与业务 ID → 业务 ID 的落点清单」。


# 备份旧环境

请参考 7.1 版本的《[备份当前环境](../7.1/backup.md)》文档完成旧环境备份。跨版本升级请务必备份。

升级前备份：

> 下面的命令覆盖了 `bk-ci`、`bk-codecc`、`bcs`、`bk-bscp` 等产品。只备份本环境已部署的这部分：未部署的产品对应命令会报 `not found`，直接跳过即可，不影响其它库的备份结果。

```bash
# 本节沿用 .bashrc 中 7.2 的 INSTALL_DIR；后文「配置安装目录变量」会把它切到 7.3 目录。
OLD_INSTALL_DIR="${OLD_INSTALL_DIR:-$INSTALL_DIR}"
BACKUP_DIR="/data/bak/upgrade-72-to-73-$(date '+%Y%m%d%H%M')"
install -dv "$BACKUP_DIR"/{install,mysql,mongodb,zookeeper,manifests}
DATE="$(date '+%Y%m%d%H%M')"
BCS_MONGO__PASSWD="$(kubectl -n bcs-system get secret bcs-password -ojsonpath='{.data.mongodb-root-password}' | base64 -d)"

# bk-mysql8
kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysqldump -uroot "$@"' _ \
  --skip-opt --create-options --default-character-set=utf8mb4 -R -E -q -e \
  --single-transaction --no-autocommit --max-allowed-packet=1G --hex-blob --all-databases \
  > "$BACKUP_DIR/mysql/mysqldump_bk_mysql8_$DATE.sql"
# bk-ci-mysql
kubectl -n blueking exec sts/bk-ci-mysql -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysqldump -uroot "$@"' _ \
  --skip-opt --create-options --default-character-set=utf8mb4 -R -E -q -e \
  --single-transaction --no-autocommit --max-allowed-packet=1G --hex-blob --all-databases \
  > "$BACKUP_DIR/mysql/mysqldump_bkci_mysql_$DATE.sql"
# bcs-mysql
kubectl -n bcs-system exec sts/bcs-mysql -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysqldump -uroot "$@"' _ \
  --skip-opt --create-options --default-character-set=utf8mb4 -R -E -q -e \
  --single-transaction --no-autocommit --max-allowed-packet=1G --hex-blob --all-databases \
  > "$BACKUP_DIR/mysql/mysqldump_bcs_mysql_$DATE.sql"
# bscp-mysql
kubectl -n bk-bscp exec sts/bk-bscp-mysql -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysqldump -uroot "$@"' _ \
  --skip-opt --create-options --default-character-set=utf8mb4 -R -E -q -e \
  --single-transaction --no-autocommit --max-allowed-packet=1G --hex-blob --all-databases \
  > "$BACKUP_DIR/mysql/mysqldump_bscp_mysql_$DATE.sql"

# mongodb 备份目录
DATE="$(date '+%Y%m%d')"
install -dv $BACKUP_DIR/mongodb/{bk-mongodb,bcs-mongodb,bkci-mongodb,bkcodecc-mongodb}
rm -rf $BACKUP_DIR/mongodb/{bk-mongodb,bcs-mongodb,bkci-mongodb,bkcodecc-mongodb}/*

# bk-mongodb
kubectl -n blueking exec sts/bk-mongodb -c mongodb -- bash -c 'mongodump --gzip --out /tmp/'"'$DATE'"' --uri "mongodb://root:$MONGODB_ROOT_PASSWORD@$MONGODB_ADVERTISED_HOSTNAME:27017/?replicaSet=$MONGODB_REPLICA_SET_NAME&authSource=admin"'
kubectl -n blueking exec sts/bk-mongodb -c mongodb -- tar cf - /tmp/$DATE | tar xf - --strip-components=1 -C $BACKUP_DIR/mongodb/bk-mongodb

# bcs-mongodb
kubectl -n bcs-system exec deployments/bcs-mongodb -c mongodb -- bash -c 'mongodump --gzip --out /tmp/'"'$DATE'"' --uri "mongodb://root:$MONGODB_ROOT_PASSWORD@$BCS_MONGODB_SERVICE_HOST:27017"'
kubectl -n bcs-system exec deploy/bcs-mongodb -c mongodb -- tar cf - /tmp/$DATE | tar xf - --strip-components=1 -C $BACKUP_DIR/mongodb/bcs-mongodb

# bk-ci-mongodb（测试环境没有数据）
kubectl -n blueking exec sts/bk-ci-mongodb -c mongodb -- bash -c 'mongodump --gzip --out /tmp/'"'$DATE'"' --uri "mongodb://root:$MONGODB_ROOT_PASSWORD@$BK_CI_MONGODB_SERVICE_HOST:27017"'
kubectl -n blueking exec sts/bk-ci-mongodb -c mongodb -- tar cf - /tmp/$DATE | tar xf - --strip-components=1 -C $BACKUP_DIR/mongodb/bkci-mongodb

# bk-codecc-mongodb
kubectl -n blueking exec sts/bk-codecc-mongodb -c mongodb -- bash -c 'mongodump --gzip --out /tmp/'"'$DATE'"' --uri "mongodb://root:$MONGODB_ROOT_PASSWORD@$BK_CODECC_MONGODB_SERVICE_HOST:27017"'
kubectl -n blueking exec sts/bk-codecc-mongodb -c mongodb -- tar cf - /tmp/$DATE | tar xf - --strip-components=1 -C $BACKUP_DIR/mongodb/bkcodecc-mongodb

# bk-zookeeper
install -dv $BACKUP_DIR/zookeeper/$DATE
kubectl -n blueking exec sts/bk-zookeeper -c zookeeper -- tar cf - /bitnami/zookeeper/data | tar xf - --strip-components=2 -C $BACKUP_DIR/zookeeper/$DATE

# 安装目录与集群资源清单（7.2 安装目录只在这里备份一次，回退时从这里取）
cp -a "${OLD_INSTALL_DIR}" "$BACKUP_DIR/install/"
kubectl get all,ingress,cm,secret,pvc -A -o yaml > "$BACKUP_DIR/manifests/kubernetes.yaml"
helm list -A > "$BACKUP_DIR/manifests/helm-list.txt"

# 校验文件
find "$BACKUP_DIR" -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > "$BACKUP_DIR/SHA256SUMS"
du -sh "$BACKUP_DIR"/*
```

检查备份情况：

```bash
tree /data/bak/mysql
tree /data/bak/mongodb/ -L 3
tree /data/bak/zookeeper/ -L 2
```

> 注意：备份目录不要和业务 PVC 落在同一块盘；正式升级前建议至少做一次恢复演练。

# 准备工作

## 环境检查

升级前确认当前的 7.2 环境蓝鲸组件运行正常，通过 kubectl 查看是否有非 Running 状态的 Pod。

```bash
kubectl get pods --all-namespaces -o json | jq -r '.items[] | select(any(.status.containerStatuses[]; .ready==false and .state.terminated.reason != "Completed")) | "namespace: \(.metadata.namespace) -- pod: \(.metadata.name)"'
```

另外确认节点与存储：

```bash
kubectl get nodes
kubectl get sc
kubectl get pvc -A | grep -v Bound
helm list -A
helm version --short && helmfile --version
```

如果环境存在异常（节点非 Ready、PVC 未绑定、核心 Pod 异常），请先解决问题，不要升级。

再确认环境已升级到 7.2.22。按「更新前（7.2.22）」核对已部署组件的 Chart 版本；SaaS 版本在开发者中心核对生产环境的发布记录。

```bash
helm list -n blueking -o json | jq -r '.[] | "\(.name)\t\(.chart)\t\(.app_version)"' | sort
```

低于正式发布基线的产品，先按 7.2 升级文档补齐；使用更高版本的产品，先确认升级兼容性，不要降级。

## 安装蓝鲸下载脚本

鉴于目前容器化的软件包数量较多，我们提供了下载脚本帮助你下载文件并制备安装目录。此脚本无需提供给所有用户，所以我们把它安装到 `~/bin` 目录下：

```bash
mkdir -p ~/bin/
curl -sSf https://bkopen-1252002024.file.myqcloud.com/ce7/7.3-stable/bkdl-7.3-stable.sh -o ~/bin/bkdl-7.3-stable.sh && chmod +x ~/bin/bkdl-7.3-stable.sh
curl -sSfo ~/bin/bkdl-7-devel.sh https://bkopen-1252002024.file.myqcloud.com/ce7/bkdl-7-devel.sh && chmod +x ~/bin/bkdl-7-devel.sh
```

> 注：如果发布批次还没出 `bkdl-7.3-stable.sh`，先用 `bkdl-7-devel.sh` 代替，正式外发后再切换。

## 配置安装目录变量

前文的「升级前自查」「备份旧环境」用的是 `.bashrc` 里 7.2 的 `INSTALL_DIR`。本节把它改为 7.3 安装目录，之后所有命令都按新目录执行。

```bash
NEW_INSTALL_DIR=$HOME/bkce7.3-install
OLD_INSTALL_DIR=$HOME/bkce7.2-install
export INSTALL_DIR="$NEW_INSTALL_DIR"
export BK_NAMESPACE=blueking
export BACKUP_ROOT=/data/bak

# 修改 .bashrc
bashrc=$HOME/.bashrc
sed -ri 's|export INSTALL_DIR=.*|export INSTALL_DIR="'"${NEW_INSTALL_DIR%/}"'"|' "$bashrc"
source "$bashrc"
echo "INSTALL_DIR=\"$INSTALL_DIR\""
```

## 下载新的 bkhelmfile 包

在 **中控机** 下载新的 bkhelmfile 包（不下载证书，从旧安装目录迁移）：

```bash
# 本次 7.3 升级使用的部署包版本固定为 7.3.0-tenant-alpha.111，不要用 latest，避免批次漂移
export BK73_VERSION=7.3.0-tenant-alpha.111

# 下载成功后，最新的 helmfile 和默认配置在 $NEW_INSTALL_DIR/blueking 目录下，SaaS 包在 $NEW_INSTALL_DIR/saas 目录下
bkdl-7-devel.sh -ur "$BK73_VERSION" bkhelmfile-st-subdomain -i $NEW_INSTALL_DIR
test -d "$NEW_INSTALL_DIR/blueking/environments/default" && echo "[ok] $BK73_VERSION"
test -d "$NEW_INSTALL_DIR/bkbase-helmfile" && echo "[ok] bkbase-helmfile"
```

> 说明：`7.3.0-tenant-alpha.111` 是本次发布批次的 helmfile 包。如果换批次，需要同步复核本文的版本表与 `helmfile -f ... list` 结果。

> 如果本次升级是用仓库里已知版本的 helmfile（比如已适配过的分支），把整个 `blueking/` 与 `bkbase-helmfile/` 目录拷到 `$NEW_INSTALL_DIR` 即可，跳过上面这步。

## 可选：升级中控机 helm

> **本节为可选步骤。** 只有**计划部署 `bkfara`** 时才需要执行——`bkfara` 的 chart 依赖新版 helm 的能力，用 Helm `3.12.3` 会渲染/部署失败。不部署 `bkfara` 的环境可以跳过本节，继续使用现有 Helm。

当前 7.2 工具基线是 `3.12.3`，部署 `bkfara` 需要 `3.22.1`。helmfile 保持 `0.142.0`、helm-diff 保持 `3.1.3`，都不需要动。

如果不确定本批次是否需要 `bkfara`，先确认：

```bash
cd "$NEW_INSTALL_DIR/blueking"
ls 06-bkfara.yaml.gotmpl 2>/dev/null && yq '.version.bkfara' environments/default/version.yaml
```

后续 `06-bkfara.yaml.gotmpl` 需要执行 `sync`，就必须先把 helm 升到 `3.22.1`。

升级前先备份旧二进制，方便出问题时回退：

```bash
cp -av /usr/local/bin/helm /usr/local/bin/helm-$(helm version --template '{{.Version}}').bak
helm version --short
```

下载新的 helm 并替换（只下 helm，helmfile 不用动）：

```bash
bkdl-7-devel.sh -ur latest helm_cmd

cp -v "${INSTALL_DIR:-INSTALL_DIR-not-set}/bin/helm" /usr/local/bin/
hash -r
```

确认版本与插件：

```bash
helm version --short        # 预期 v3.22.1
helmfile --version          # 预期 0.142.0
helm plugin list            # 预期有 diff 3.1.3
```

> 如果部署 `bkfara` 时 helm 仍是 `3.12.3`，常见表现是 chart 渲染报错或 `06-bkfara.yaml.gotmpl sync` 阶段失败，先回到本节升级 helm 再重试。

> 中控机上如果 helm 不是装在 `/usr/local/bin`（`command -v helm` 查一下），按实际路径替换；`helmfile` 同理。


## 更新 helm repo 缓存

新版本的 chart 都有升级，更新缓存后才能下载到。

```bash
helm repo remove blueking
helm repo add blueking https://hub.bktencent.com/chartrepo/dev   # 正式外发后改为 stable 仓库
helm repo update blueking
```

# 配置

先从旧的安装目录迁移所需的文件到新安装目录，然后调整配置项适配新版本。

## 从旧 bkhelmfile 目录迁移文件

我们推荐你修改 custom-values 文件来实现自定义配置。如果你直接修改了预置的 values 文件，请自行迁移变动内容到新安装目录下的 custom-values 文件，**切勿直接覆盖**新 values 文件。

### 复制证书

```bash
cp -va "${OLD_INSTALL_DIR:-OLD_INSTALL_DIR-not-set}/blueking/environments/default/cert/" "${NEW_INSTALL_DIR}/blueking/environments/default/"
```

### 复制生成的凭据文件

```bash
while read f; do
  command cp -v "${OLD_INSTALL_DIR:-OLD_INSTALL_DIR-not-set}/blueking/$f" "${NEW_INSTALL_DIR}/blueking/$f"
done <<EOF
environments/default/app_secret.yaml
environments/default/bcs/auto-generated-secrets.yaml
environments/default/bcs/ipv6-custom.yaml.gotmpl
environments/default/bkapigateway_builtin_keypair.yaml
environments/default/paas3_initial_cluster.yaml
EOF
```

### 全局 custom-values

```bash
cp -v "${OLD_INSTALL_DIR:-OLD_INSTALL_DIR-not-set}/blueking/environments/default/custom.yaml" "${NEW_INSTALL_DIR}/blueking/environments/default/custom.yaml"
```

### 复制其他的 custom-values 文件

```bash
find ${OLD_INSTALL_DIR:-OLD_INSTALL_DIR-not-set}/blueking/environments/default/ -name "*custom-values.yaml.gotmpl" -printf "cp -v ${OLD_INSTALL_DIR:-OLD_INSTALL_DIR-not-set}/blueking/environments/default/%P ${NEW_INSTALL_DIR}/blueking/environments/default/%P\n" | bash
```

### 复制一键脚本的 redis 上传记录

新安装目录下还没有 `saas` 目录，先创建再复制：

```bash
install -dv "${NEW_INSTALL_DIR}/saas"
command cp -v "${OLD_INSTALL_DIR:-OLD_INSTALL_DIR-not-set}/saas/saas_install_step" "${NEW_INSTALL_DIR}/saas/saas_install_step"
```

### 修改 custom 文件指向 dev 仓库（外发可以删掉该部分）

```bash
yq -i '.imageRegistry="hub.bktencent.com/dev"' $INSTALL_DIR/blueking/environments/default/custom.yaml
```


## 准备：让模板可以被 yq 解析

后面多处要用 `yq` 从 values 模板里取全量默认值再写回 custom（业务 ID、bkrepo 凭证、日志 `extraEnvVars` 等），这一步是它们共同的前提。

`environments/default/` 下的 `*-values.yaml.gotmpl` 里混着 Go template 表达式（有些还是未加引号的，比如 `value: {{ .Values.bkDomainScheme }}://...`），整体不是合法 YAML，`yq` 直接读会报 `ParserError`。仓库自带的 `scripts/parse_gotmpl.sh` 会把 `{{ }}` 补上引号、去掉注释，输出成合法 YAML，之后就能正常用 `yq` 取任意节点：

```bash
cd "$NEW_INSTALL_DIR/blueking"

# 前置检查：脚本在不在、awk 是不是 gawk（脚本用了 gawk 的 match(..., arr) 扩展）
ls -l scripts/parse_gotmpl.sh
awk --version | head -1        # 需要 GNU Awk

# 用法：./scripts/parse_gotmpl.sh <file.gotmpl> [yq 表达式]
./scripts/parse_gotmpl.sh environments/default/bkapigateway-values.yaml.gotmpl '.dashboard.extraEnvVars'
```

> 若部署包里没有这个脚本，从仓库 `blueking/scripts/parse_gotmpl.sh` 取一份放到 `scripts/` 下即可。

关键是：**列表字段（`extraEnvVars`）不能整表替换**——Helm 对列表是整体替换而不是合并，而 custom 里可能已经有自定义项。正确做法是用脚本取出模板全量，按 `name` 做「custom 现有项保留、模板新增项追加」，再改目标字段的值；下文 API 网关和日志平台两节都按这个写法给好了命令。

## 制品库（bkrepo）的凭证配置

7.3 的 bkrepo 4.x 会校验配置中的密码强度。**升级前**先为已有 `bkdevops` 账号创建并写入新的平台 AK/SK；若需要更换 `admin` 密码，先生成强密码写入 7.3 values，再在仍运行的旧版制品库上调用接口修改数据库内的密码，并用新密码验权。最后核对 7.3 values 中的 AK、SK、`authorization` 和密码一致且正确，才能同步 `bk-repo`。仅修改 values 不会更新已有账号的密码或创建平台凭证。7.2 已生成的 `jwt.secretKey` 继续沿用，不要重新生成。

> 两层字段路径不同：`custom.yaml` 是 helmfile 层（`.bkrepo.common.*`），`bkrepo-custom-values.yaml.gotmpl` 和 `helm get values` 是 chart 层（`.common.*`、`.gateway.*`）。`common.password` 只能写 `custom.yaml`，写进 `bkrepo-custom-values` 不生效。

### 生成并写入（按 7.3 新装）

#### 1. 创建并写入 `bkdevops` 平台凭证

在 **7.2 的 `bk-repo` 仍在运行、尚未同步 7.3 Chart** 时执行。参考[制品库平台账号 API](https://git.woa.com/bkdevops/bk-repo/blob/master/docs/apidoc/auth/account.md)，使用现网有效的平台凭证为已有账号 `bkdevops` 新增一组 `PLATFORM` AK/SK。7.3 沿用原数据库，**必须使用 API 返回的 AK/SK，不在本地随机生成**。

从 `helm -n blueking get values bk-repo -a` 的 `.gateway.authorization` 读取 `Platform <Base64>`，解码得到旧 `AK:SK`。若现网曾单独覆盖 `.gateway.accessKey` 和 `.gateway.secretKey`，先确认 `.gateway.authorization` 对应这次要轮换的 `bkdevops` 凭证；不一致则停止。平台接口的 `X-BKREPO-UID` 固定使用制品库管理员 `admin`；仅提供 HTTP 的环境应在受信网络内操作。

```bash
(
  set +x
  set -eo pipefail
  umask 077
  cd "${NEW_INSTALL_DIR:?未设置新部署目录}/blueking"
  bkRepoCustomValues=environments/default/bkrepo-custom-values.yaml.gotmpl
  bkRepoRotationFile=environments/default/bkrepo-platform-rotation.txt

  bkRepoValues=$(helm -n blueking get values bk-repo -a -o yaml)
  bkRepoOldAuth=$(printf '%s\n' "$bkRepoValues" | yq '.gateway.authorization')
  [[ "$bkRepoOldAuth" == 'Platform '* ]] || { printf '%s\n' '缺少 Platform 格式的旧凭证。' >&2; exit 1; }
  bkRepoOldPair=$(printf '%s' "${bkRepoOldAuth#Platform }" | base64 -d)
  [[ "$bkRepoOldPair" == ?*:?* ]] || { printf '%s\n' '旧平台凭证无法解析为 AK/SK。' >&2; exit 1; }
  bkRepoOldAk=${bkRepoOldPair%%:*}
  bkRepoOldSk=${bkRepoOldPair#*:}

  bkRepoScheme=$(printf '%s\n' "$bkRepoValues" | yq '.bkDomainScheme // ""')
  bkRepoHost=$(printf '%s\n' "$bkRepoValues" | yq '.gateway.host // ""')
  bkRepoPath=$(printf '%s\n' "$bkRepoValues" | yq '.bkWebSiteAccess | select(.mode == "subpath") | .subPath // ""')
  bkRepoUrl="${bkRepoScheme:?缺少访问协议}://${bkRepoHost:?缺少制品库域名}${bkRepoPath%/}"

  # 已有轮换记录时停止，避免重复创建；记录只保存 AK。
  (set -o noclobber; printf '%s\n' "$bkRepoOldAk" > "$bkRepoRotationFile")
  bkRepoNewPair=$(printf 'header = "Authorization: %s"\n' "$bkRepoOldAuth" |
    curl -fsS --config - -H 'X-BKREPO-UID: admin' -X POST \
      "$bkRepoUrl/auth/api/account/credential/bkdevops?type=PLATFORM" |
    jq -er 'select(.code == 0) | .data | if type == "array" and length == 1 then .[0] else . end
      | select(.accessKey and .secretKey) | "\(.accessKey):\(.secretKey)"')
  bkRepoNewAk=${bkRepoNewPair%%:*}
  bkRepoNewSk=${bkRepoNewPair#*:}
  [[ "$bkRepoNewPair" == ?*:?* && "$bkRepoNewAk" != "$bkRepoOldAk" ]] || { printf '%s\n' '接口未返回有效的新 AK/SK。' >&2; exit 1; }
  bkRepoNewAuth="Platform $(printf '%s' "$bkRepoNewPair" | base64 | tr -d '\n')"

  touch "$bkRepoCustomValues"
  bkRepoNewAk="$bkRepoNewAk" bkRepoNewSk="$bkRepoNewSk" bkRepoNewAuth="$bkRepoNewAuth" \
    yq -i '.gateway.accessKey = strenv(bkRepoNewAk) | .gateway.secretKey = strenv(bkRepoNewSk) | .gateway.authorization = strenv(bkRepoNewAuth)' "$bkRepoCustomValues"
  printf '%s\n' "$bkRepoNewAk" >> "$bkRepoRotationFile"
)
```

另在同一份 `bkrepo-custom-values.yaml.gotmpl` 中保留 `.common.config.security.auth.jwt.secretKey`：优先沿用 7.2 生效值，现网及 7.3 自定义配置均无值时才生成（`openssl rand -hex 16`）。不要打印或提交包含凭证的配置文件。保留轮换记录供[验收后撤销旧凭证](#撤销制品库旧平台凭证)使用；若创建请求超时或写入失败，先核对凭证列表和配置，不要直接重发 `POST`。

#### 2. 升级前配置制品库 `admin` 密码

旧版 `bk-repo` 仍在运行时执行。若现网 `admin` 已使用符合 7.3 要求的强密码且本次不换，保留已在新目录写入的密码，不运行生成命令，直接进入下一节验证。否则先生成新密码，分别写入新目录的制品库和 PaaS values；**此时数据库中的密码仍是旧密码，不要先升级 release**。

```bash
(
  set +x
  set -e
  umask 077
  cd "${NEW_INSTALL_DIR:?未设置新部署目录}/blueking"
  bkRepoAdminPassword="Bk7_$(openssl rand -hex 12)"
  bkRepoAdminPassword="$bkRepoAdminPassword" yq -i '.bkrepo.common.password = strenv(bkRepoAdminPassword)' \
    environments/default/custom.yaml
  bkRepoAdminPassword="$bkRepoAdminPassword" yq -i '.global.bkrepoConfig.adminPassword = strenv(bkRepoAdminPassword)' \
    environments/default/bkpaas3-custom-values.yaml.gotmpl
)
```

#### 3. 升级前更新制品库 `admin` 密码

在**旧版 `bk-repo` 仍在运行**时调用接口，使数据库中的 `admin` 密码与刚写入 7.3 values 的密码一致。制品库地址读取当前运行的 release 生效 values（协议、域名及子路径）；旧密码从 `$OLD_INSTALL_DIR/blueking/environments/default/` 的 `values.yaml` 和 `custom.yaml` 合并读取，后者优先。若旧密码和新密码相同，跳过 PUT，但仍用新密码执行 GET 验证。请求体只包含 `pwd`，不得传入 `"admin": false`。HTTP 环境只应在受信网络内操作。

```bash
(
  set +x
  set -eo pipefail
  cd "${NEW_INSTALL_DIR:?未设置新部署目录}/blueking"
  bkRepoValues=$(helm -n blueking get values bk-repo -a -o yaml)
  bkRepoScheme=$(printf '%s\n' "$bkRepoValues" | yq e '.bkDomainScheme // ""' -)
  bkRepoHost=$(printf '%s\n' "$bkRepoValues" | yq e '.gateway.host // ""' -)
  bkRepoPath=$(printf '%s\n' "$bkRepoValues" | yq e '.bkWebSiteAccess | select(.mode == "subpath") | .subPath // ""' -)
  bkRepoUrl="${bkRepoScheme:?未读取到访问协议}://${bkRepoHost:?未读取到网关域名}${bkRepoPath%/}"

  bkRepoOldValuesDir="${OLD_INSTALL_DIR:?未设置旧部署目录}/blueking/environments/default"
  bkRepoOldValuesFiles=("$bkRepoOldValuesDir/values.yaml")
  if [[ -f "$bkRepoOldValuesDir/custom.yaml" ]]; then
    bkRepoOldValuesFiles+=("$bkRepoOldValuesDir/custom.yaml")
  fi
  bkRepoOldPassword=$(yq ea '. as $item ireduce ({}; . * $item) | .bkrepo.common.password // ""' "${bkRepoOldValuesFiles[@]}")
  bkRepoNewPassword=$(yq e '.bkrepo.common.password // ""' environments/default/custom.yaml)
  : "${bkRepoOldPassword:?未读取到旧制品库密码}" "${bkRepoNewPassword:?未读取到新制品库密码}"

  if [[ "$bkRepoOldPassword" != "$bkRepoNewPassword" ]]; then
    printf '%s' "$bkRepoNewPassword" | jq -Rs '{pwd: .}' |
      curl -fsS -X PUT --config <(printf '%s' "$bkRepoOldPassword" | jq -Rs -r '"user = " + (("admin:" + .) | @json)') \
        "$bkRepoUrl/auth/api/user/update/info/admin" \
        -H 'Accept: application/json' -H 'Content-Type: application/json' --data-binary @- |
      jq -e 'if .code == 0 and .data == true then "制品库密码已更新" else error(.message // "制品库改密失败") end'
  else
    printf '%s\n' '新旧密码一致，跳过改密；仍需验证数据库中的实际密码。'
  fi

  printf '%s' "$bkRepoNewPassword" | jq -Rs -r '"user = " + (("admin:" + .) | @json)' |
    curl -fsS --config - "$bkRepoUrl/auth/api/user/detail/admin" \
      -H 'Accept: application/json' |
    jq -e 'if .code == 0 and .data.admin == true then "新密码鉴权通过，管理员权限保留" else error("制品库管理员鉴权或权限验证失败") end'
)
```

若改密或新密码验证失败，**停止升级**；检查运行中制品库的入口、现网实际旧密码及权限。接口请求结果不确定时先尝试用新密码验证，不要直接重复 PUT。验证通过后再执行下文的升级前配置核对。

> 如果 bkrepo Pod 起不来、日志里提示密码强度或口令策略不满足，除了上面这些，还要看 `bkrepo.externalMongodb.password`——7.2 默认也是 `bkrepo` 这种弱口令。改它必须同步改 MongoDB 里 `bkrepo` 用户的密码（`db.changeUserPassword`），顺序是「先改库里的密码，再改 values」，否则连不上库。

## 补齐 app secret 与网关 RSA 密钥

7.3 新增了 `bk_auth`、`bk_login`、`bk_iam_v4`、`bk_nodemgr`、`bk_cmsi` 等 app code，以及 `bkiam`、`bk-bcs`、`bk-base`、`bk-nodemgr`、`bk-kms` 等内置网关的密钥配置，缺失时 Helmfile 会渲染失败。按「复制生成的凭据文件」迁移旧的 `app_secret.yaml`、`bkapigateway_builtin_keypair.yaml` 后，统一用 `prepare_credentials.sh --upgrade` 补齐：已有的有效值原样复用，新增的 app code／网关密钥自动生成，可安全重复执行（幂等）：

```bash
cd "$NEW_INSTALL_DIR/blueking"
bash ./scripts/prepare_credentials.sh --upgrade

# 检查关键 code 均非空
yq '.appSecret.bk_auth, .appSecret.bk_login, .appSecret.bk_cmsi, .appSecret.bk_bkdata, .appSecret.bk_nodemgr' \
  environments/default/app_secret.yaml
yq '.builtinGateway.bkiam, .builtinGateway."bk-bcs", .builtinGateway."bk-base", .builtinGateway."bk-nodemgr", .builtinGateway."bk-kms"' \
  environments/default/bkapigateway_builtin_keypair.yaml
```

> 如果旧文件中有手工维护的网关条目，升级 API 网关前，从 `$OLD_INSTALL_DIR` 中的原文件将这些条目补回。该脚本只负责 `credentials-values.yaml`、`app_secret.yaml`、`bkapigateway_builtin_keypair.yaml` 这三个独立凭据文件；制品库平台凭证的签发与改密（上一节）、CMSI/权限中心 V4 等**写入具体 release 的 custom-values.yaml.gotmpl** 的凭据仍按各自章节单独处理，不在本脚本范围内。

## 管理员用户与业务 ID

7.3 各产品间调用使用**单独的虚拟用户**，不能把它的登录名设为 7.2 迁移过来的实体用户 `admin`。在首次部署用户管理 V3 **之前**，随机生成一次虚拟用户登录名，写入 Helmfile 层的 `bkAdminVirutalUser`。该值会传给用户管理 Chart 的 `bkuser.bkAdminUsername`，并被其他产品的 values 模板引用：

```bash
cd "$NEW_INSTALL_DIR/blueking"
. ./scripts/lib/random.sh
# 与单租户新装相同：首位随机字母，后续 8 位随机字母或数字
BK_ADMIN_VIRTUAL_USER_LOGIN_NAME="$(random_string 1 'a-zA-Z')$(random_string 8 'a-zA-Z0-9')"
[[ "$BK_ADMIN_VIRTUAL_USER_LOGIN_NAME" =~ ^[A-Za-z][A-Za-z0-9_]{8}$ ]] || { echo '虚拟用户登录名生成失败。' >&2; exit 1; }
export BK_ADMIN_VIRTUAL_USER_LOGIN_NAME
yq -i '.bkAdminVirutalUser = strenv(BK_ADMIN_VIRTUAL_USER_LOGIN_NAME)' environments/default/custom.yaml
yq '.bkAdminVirutalUser' environments/default/custom.yaml
```

> `bkAdminVirutalUser` 沿用部署平台现有的字段拼写；其值是虚拟用户的 **login_name**，不是 `bk_username`。只在 V3 首次部署前生成和写入一次；如现有 custom 已填 `admin`，须确认 V3 尚未按该配置初始化，再用上述步骤替换。V3 创建虚拟用户后不得重新随机生成或改写该值，以免产品间身份不一致。迁移后的实体用户 `admin` 仍单独保留并在后文完成迁移、登录及授权验收。

> 用户管理 V3 根据生效 values 初始化虚拟用户后，按[升级用户管理 V3](#升级用户管理-v3)中的步骤查询其 `bk_username`，并写入中控机的 `~/.config/blueking/env.sh`。

业务 ID 相关配置沿用 7.2 的取值，**不要套用 7.3 新装的默认值**：

| 项 | 7.2 现网 | 7.3 新装默认 | 升级环境应填 |
|---|:-:|:-:|:-:|
| 蓝鲸业务 ID（`bk_biz_id`） | 2 | 1 | **2** |
| 蓝鲸业务集 ID（`bk_biz_set_id`） | 9991001 | 1 | **9991001** |

> 7.3 把业务 ID 和业务集都收敛成了 `1`。升级上来的环境如果在后续步骤里照抄这个默认值，会出现监控/日志数据落到错误的业务、BCS 项目迁移的业务 ID 与 CMDB 不一致、业务集归属错乱等问题，且这类错误升完才发现很难回改。
>
> 本环境沿用 7.2 的取值：**业务 ID = 2，业务集 ID = 9991001**。下面的命令都按这两个值走。
>
> 这两个值具体落在哪些产品的哪些字段上，见下面清单表——`environments/default/` 下的 values 模板已逐个核对过，共 8 个字段（另有 2 个在可选套餐 `bk-dbm` 里）。

### 业务 ID 的落点清单

7.3 的 values 模板里，凡是写死了业务标识的地方默认都是新装的 `1`，升级环境全部要通过 custom-values 覆盖：

| # | 产品 | custom-values 文件 | 字段 | 含义 | 7.3 默认 | 升级应填 |
|:-:|---|---|---|:-:|:-:|:-:|
| 1 | bk-apigateway | `bkapigateway-custom-values.yaml.gotmpl` | `dashboard.extraEnvVars` → `BCS_CLUSTER_BK_BIZ_ID` | 业务 ID | `1` | `2` |
| 2 | bk-apigateway | 同上 | `dashboard.extraEnvVars` → `BK_APIGW_MCP_SERVER_LOG_ES_INDEX` / `BK_APIGW_API_LOG_ES_INDEX` | 业务 ID 做索引前缀 | `1_bklog_*` | `2_bklog_*` |
| 3 | bk-paas3 | `bkpaas3-custom-values.yaml.gotmpl` | `apiserver.initialCluster.annotations.bkBizID` | 业务 ID | `1` | `2` |
| 4 | bk-nodeman | `bknodeman-custom-values.yaml.gotmpl` | `config.bluekingBizId` | **业务集 ID** | `1` | `9991001` |
| 5 | bcs-services-stack | `bcs-custom-values.yaml.gotmpl` | `global.env.BK_BCS_businessId` | 业务 ID | `"1"` | `"2"` |
| 6 | bcs-services-stack | 同上 | `bcs-project-manager.migration.project.init.businessID` | 业务 ID（项目迁移归属） | `"1"` | `"2"` |
| 7 | bk-monitor | `bkmonitor-custom-values.yaml.gotmpl` | `monitor.config.defaultBkBizID` | 业务 ID | `1` | `2` |
| 8 | bk-log-search | `bklog-search-custom-values.yaml.gotmpl` | `extraEnvVars` → `BKAPP_BLUEKING_BK_BIZ_ID` | 业务 ID | `1` | `2` |
| 9 | bk-dbm（可选套餐） | `bkdbm-custom-values.yaml.gotmpl` | `bk.bluekingBizId` | **业务集 ID** | `"1"` | `"9991001"` |
| 10 | bk-dbm（可选套餐） | 同上 | `bk.dbaAppBkBizId` | 业务 ID（DBM 管理主机所属业务） | `0` | `2` |

> 字段名容易看错的地方：`bknodeman` 的 `bluekingBizId` 在模板注释里明确标注为「业务集 ID」，填 `9991001`；其余带 `biz` 的字段都是**业务 ID**，填 `2`。`bkdbm` 的同名字段 `bk.bluekingBizId` 按同一语义处理，但 `bk-dbm` 属可选套餐，部署前建议再和 DBM 开发确认一次。
>
> 另外两个容易误伤的字段**不需要改**：`bkjob` 的 `features.bkBizIdCompatible` 只是「兼容 ESB 的 `bk_biz_id` 参数」开关，不是 ID；`bknodemgr` 的 `biz.resource_type_id` 是 IAM 资源类型名。

```bash
cd "$NEW_INSTALL_DIR/blueking"

# 沿用 7.2 的取值，不要改成 7.3 的默认 1 / 1
export bk_biz_id=2            # 蓝鲸业务 ID
export bk_biz_set_id=9991001  # 蓝鲸业务集 ID

# custom-values 不存在的先 touch 出来，后续用 yq 直接赋值
touch environments/default/{bkapigateway,bkpaas3,bknodeman,bcs,bkmonitor,bklog-search}-custom-values.yaml.gotmpl
```

### 写入 API 网关

`dashboard.extraEnvVars` 默认 6 项，这里只改 3 个值：`BCS_CLUSTER_BK_BIZ_ID`（业务 ID）和两个日志索引前缀。

> `BK_IAM_V4_ENABLED` 此处保持 `"false"`；升级过程中以及切换 API 网关的用户管理后端时都不修改，待基础套餐全部升级完成后，再按「升级蓝鲸基础套餐」末尾的「打开 API 网关的 IAM V4 开关」统一改为 `"true"`。

不要整表替换——custom 里可能已经定义过这个列表（7.2 就在里面加过环境变量），整体覆盖会把你自己的项和改过的值都冲掉。按 `name` 做「有则保留、无则追加」，再把上面这几个字段改掉：

```bash
cd "$NEW_INSTALL_DIR/blueking"

touch ./environments/default/bkapigateway-custom-values.yaml.gotmpl

# 取模板里的完整列表（名字 + 默认值）
export bkApiGwEnvVars="$(./scripts/parse_gotmpl.sh environments/default/bkapigateway-values.yaml.gotmpl '.dashboard.extraEnvVars')"

# 1) custom 现有项全部保留；模板里有、custom 里没有的项按 name 判重后追加
# 2) 再统一改业务 ID 和索引前缀（无论该项来自 custom 还是模板）
# 3) BK_IAM_V4_ENABLED 必须是字面量 "false"，不能保留模板表达式（原因见下方提示）
yq -i '
  (env(bkApiGwEnvVars)) as $tpl
  | (.dashboard.extraEnvVars // []) as $cur
  | .dashboard.extraEnvVars = (
      $cur + ($tpl | map(select(.name as $n | ($cur | map(.name) | any_c(. == $n)) | not)))
    )
  | (.dashboard.extraEnvVars[] | select(.name == "BCS_CLUSTER_BK_BIZ_ID")).value = strenv(bk_biz_id)
  | (.dashboard.extraEnvVars[] | select(.name | test("_LOG_ES_INDEX$")).value)
      |= strenv(bk_biz_id) + "_" + sub("^[0-9]+_"; "")
  | (.dashboard.extraEnvVars[] | select(.name == "BK_IAM_V4_ENABLED")).value = "false"
' environments/default/bkapigateway-custom-values.yaml.gotmpl

# 检查：项数 = custom 原有项 + 模板新增项；业务字段已改成 2；IAM V4 为字面量 false
yq '.dashboard.extraEnvVars | length' environments/default/bkapigateway-custom-values.yaml.gotmpl
yq '.dashboard.extraEnvVars[] | select(.name | test("BCS_CLUSTER_BK_BIZ_ID|ES_INDEX"))' \
  environments/default/bkapigateway-custom-values.yaml.gotmpl
yq -r '.dashboard.extraEnvVars[] | select(.name == "BK_IAM_V4_ENABLED") | .value' \
  environments/default/bkapigateway-custom-values.yaml.gotmpl   # 必须输出 false，不能是 {{ ... }}
```

> **`BK_IAM_V4_ENABLED` 必须写成字面量 `"false"`。** 它和列表里其它项不一样：模板里这一项的值是
|  |  |  |
| --- | --- | --- |
> `{{ .Values.bkapigateway.iamV4Enabled | toString | quote }}`，管道里的 `quote` 会自己加一对双引号。
> 如果按原样把模板表达式搬进 custom，helmfile 渲染后会得到 `value: ""true""`（两层引号），
> `helm` 解析 YAML 直接失败，报 `yaml: line NN: did not find expected key`，且报错只指向
> apigateway 的 values 文件，很难联想到是这一行。列表里其它项（如 `BK_ITSM4_TICKET_URL_TEMPLATE`）
> 的表达式输出不含引号，照搬没问题，所以只把这一项固定成字面量即可。
>
|  |  |
| --- | --- |
> 同理，自定义 `extraEnvVars` 时**不要**写 `value: "{{ ... | quote }}"` 这种外层加引号、管道又 `quote`
> 的形式；要么外层不加引号用 `quote`，要么外层加引号但管道只用 `toString` 之类不加引号的转换。


> 空 custom 时结果就是模板的 6 项（业务字段已改）；有自定义项时结果是「原有项 + 模板新增项」，不会丢项。`any_c` 是 yq 的「任一满足」，用来按 `name` 判重。

### 写入其余各层（PaaS / 节点管理 (bk-nodeman) / BCS / 监控）

```bash
cd "$NEW_INSTALL_DIR/blueking"

# 第三层：PaaS 平台
yq -i '.apiserver.initialCluster.annotations.bkBizID = strenv(bk_biz_id)' \
  environments/default/bkpaas3-custom-values.yaml.gotmpl

# 第五层：节点管理（bk-nodeman）（注意这里是业务集 ID）
yq -i '.config.bluekingBizId = strenv(bk_biz_set_id)' \
  environments/default/bknodeman-custom-values.yaml.gotmpl

# 容器管理平台
yq -i '.global.env.BK_BCS_businessId = strenv(bk_biz_id) |
       .bcs-project-manager.migration.project.init.businessID = strenv(bk_biz_id)
' environments/default/bcs-custom-values.yaml.gotmpl

# 监控平台
yq -i '.monitor.config.defaultBkBizID = strenv(bk_biz_id)' \
  environments/default/bkmonitor-custom-values.yaml.gotmpl
```

这几处都是 map 字段（不是列表），`yq -i` 只覆盖指定路径，其它配置不受影响。改完直接用脚本回读 custom 确认：

```bash
./scripts/parse_gotmpl.sh environments/default/bkpaas3-custom-values.yaml.gotmpl \
  '.apiserver.initialCluster.annotations.bkBizID'
./scripts/parse_gotmpl.sh environments/default/bknodeman-custom-values.yaml.gotmpl \
  '.config.bluekingBizId'
./scripts/parse_gotmpl.sh environments/default/bcs-custom-values.yaml.gotmpl \
  '.global.env.BK_BCS_businessId, .bcs-project-manager.migration.project.init.businessID'
./scripts/parse_gotmpl.sh environments/default/bkmonitor-custom-values.yaml.gotmpl \
  '.monitor.config.defaultBkBizID'
```

期望：`bkBizID`、`businessID`、`BK_BCS_businessId`、`defaultBkBizID` 都是 `2`，`bluekingBizId` 是 `9991001`。

### 写入日志平台

`extraEnvVars` 默认 12 项，同样按 `name` 合并，只把 `BKAPP_BLUEKING_BK_BIZ_ID` 改掉：

```bash
cd "$NEW_INSTALL_DIR/blueking"

touch ./environments/default/bklog-search-custom-values.yaml.gotmpl

export bklogExtraEnvVars="$(./scripts/parse_gotmpl.sh environments/default/bklog-search-values.yaml.gotmpl '.extraEnvVars')"

yq -i '
  (env(bklogExtraEnvVars)) as $tpl
  | (.extraEnvVars // []) as $cur
  | .extraEnvVars = (
      $cur + ($tpl | map(select(.name as $n | ($cur | map(.name) | any_c(. == $n)) | not)))
    )
  | (.extraEnvVars[] | select(.name == "BKAPP_BLUEKING_BK_BIZ_ID")).value = strenv(bk_biz_id)
' environments/default/bklog-search-custom-values.yaml.gotmpl

# 检查：项数、业务字段
yq '.extraEnvVars | length' environments/default/bklog-search-custom-values.yaml.gotmpl
yq '.extraEnvVars[] | select(.name == "BKAPP_BLUEKING_BK_BIZ_ID")' \
  environments/default/bklog-search-custom-values.yaml.gotmpl
```

> 脚本会把模板里未加引号的 `value: {{ .Values... }}` 自动补上双引号，所以写进 custom 的模板表达式是带引号的字符串。custom 也是 `.gotmpl`，渲染结果不变，但文件保持合法 YAML，后续 `yq` 回读、核对才能跑。


## 配置 ESB 和升级期间的登录兼容

7.2 升级到 7.3 后，蓝鲸产品（**`bk_itsm` 除外**）的调用入口会从 esb 切换到 apigw。但 **esb 服务在 7.3 里仍然保留**——权限中心 3.0 的产品审批还在用 `bk_itsm`，`bk_itsm` 走的是 esb。

第一层会先升级 API 网关，此时用户管理 V3 的登录接口尚未就绪。先打开网关 ESB 兼容，并通过各自的 custom-values 临时保留旧登录链路：

| 组件 | 配置项 | 7.3 默认 | 升级期间 | 作用 |
|---|---|:-:|:-:|---|
| API 网关 | `legacyEsb.enabled` | `false` | `true` | 兼容旧 ESB，同步存量 API 信息 |
| API 网关 | `bkEsb.enabled` | `false` | `true` | 部署 ESB 组件，供 `bk_itsm` 等继续使用 |
| API 网关 | `bkEsb.extraEnvVars` → `BK_ESB_CC_JWT_ENABLED` | 未配置 | 保持未配置（等同 `false`） | ESB 调用 CMDB 的 JWT 校验开关。**升级 CMDB 之前一直保持关闭**，到「升级 CMDB 前配置 ESB 公钥」一节再改为 `"true"` 并重新部署网关；与 `BK_IAM_V4_ENABLED` 无关 |
| API 网关 | `useLoginV3Url` | `true` | `false` | 升级期间及升级完成后均沿用旧版 ESB 登录校验 |
| API 网关 | `bkUserApiUrl` | `http://bkuser` | `http://bkuserapi-web` | 暂时连接 7.2 用户管理 V2 的 Service `bkuserapi-web` |
| API 网关 | `bkLoginApiUrl` | `http://bklogin` | `'{{ .Values.bkDomainScheme }}://{{ .Values.domain.bkDomain }}/login'` | 升级期间临时访问正式登录入口；切流后删除覆盖，使用 V3 内部服务默认值 |
| 用户管理 | `global.enableEsb` | `false` | `true` | 用户管理 V3 首次部署时仍提供 ESB 兼容 |

```bash
cd "$NEW_INSTALL_DIR/blueking"

touch environments/default/{bkapigateway,bkuser}-custom-values.yaml.gotmpl

yq -i '
  .legacyEsb.enabled = true
  | .bkEsb.enabled = true
  | .useLoginV3Url = false
  | .bkUserApiUrl = "http://bkuserapi-web"
  | .bkLoginApiUrl = "{{ .Values.bkDomainScheme }}://{{ .Values.domain.bkDomain }}/login"
' environments/default/bkapigateway-custom-values.yaml.gotmpl
yq -i '.global.enableEsb = true' environments/default/bkuser-custom-values.yaml.gotmpl
```

本节**不配置** `BK_ESB_CC_JWT_ENABLED`，让它保持关闭。该开关控制 ESB 调 CMDB 时是否校验 JWT，而 CMDB 侧要有对应的 ESB 公钥才能验签；公钥是在「升级 CMDB 前配置 ESB 公钥」一节才写入的，所以这里提前打开会导致 ESB→CMDB 调用验签失败。到那一节再一并打开该开关并重新部署网关。

如果之前已经按旧版本本文配置过（`bkEsb.extraEnvVars` 里已有 `BK_ESB_CC_JWT_ENABLED: "true"`），先改回 `"false"` 再继续：

```bash
cd "$NEW_INSTALL_DIR/blueking"
yq -i '
  .bkEsb.extraEnvVars = ((.bkEsb.extraEnvVars // [] |
      map(select(.name != "BK_ESB_CC_JWT_ENABLED"))) +
      [{"name": "BK_ESB_CC_JWT_ENABLED", "value": "false"}])
' environments/default/bkapigateway-custom-values.yaml.gotmpl
yq '.bkEsb.extraEnvVars[] | select(.name == "BK_ESB_CC_JWT_ENABLED")' \
  environments/default/bkapigateway-custom-values.yaml.gotmpl   # 应为 "false"
```

`bkEsb.extraEnvVars` 只更新指定名称的变量，保留列表中其他已有变量；`value` 必须是字符串。执行本节仅写入配置，不会立即更新运行中的网关。

这一步只写配置。待用户管理 V3 完成迁移和登录验证后，按下文「切换 API 网关的用户管理后端」同时删除 `bkUserApiUrl`、`bkLoginApiUrl` 的临时覆盖，继承 7.3 模板默认的 V3 服务地址；`useLoginV3Url` 保持 `false`，`legacyEsb.enabled` 和 `bkEsb.enabled` 保持开启。

> `externalDatabase.legacyEsb` 那段旧库连接（`name: "open_paas"`）在模板里是注释掉的，只有**从二进制（非容器化）环境**升级上来才需要补——用来连旧 ESB 库同步存量信息。7.2 容器化环境用的是 `externalDatabase.esb` 指向的 `bk_esb` 库，这段不用动。

## 提前配置新增域名解析

开始升级前，一次性将新增域名加入集群 CoreDNS，指向现有 Ingress 的集群内地址；`bkaidev`、`bkfara` 即使稍后才按需部署，也可提前配置。`cw_aitsm` 仍使用现有 `apps` 域名，不需新增解析。

```bash
(
  set -e
  cd "$NEW_INSTALL_DIR/blueking"
  bkDomain=$(yq ea '. as $item ireduce ({}; . * $item) | .domain.bkDomain' environments/default/{values,custom}.yaml)
  [[ -n "$bkDomain" && "$bkDomain" != null ]] || { echo 'bkDomain 未配置' >&2; exit 1; }
  bkIngressIp=$(kubectl get svc -A -l app.kubernetes.io/instance=ingress-nginx -o jsonpath='{.items[0].spec.clusterIP}')
  [[ -n "$bkIngressIp" && "$bkIngressIp" != None ]] || { echo '未找到 Ingress Service 的集群内 IP' >&2; exit 1; }
  ./scripts/control_coredns.sh update "$bkIngressIp" \
    "bkuser-v3.$bkDomain" "iam.$bkDomain" "nodemgr.$bkDomain" \
    "bkcmsi.$bkDomain" "bkbase.$bkDomain" "bkaidev.$bkDomain" "bkfara.$bkDomain"
)
```

**还需由用户配置对外 DNS 解析**：将上述新增域名指向实际对外的 Ingress 地址（不是 CoreDNS 使用的集群内 IP）；若只在本机验证，可按需配置本机 hosts。已有解析的不必重复添加，旧产品域名保持不变。

# 开始升级

> **提示**
> 接下来的升级操作都在 **新安装目录** 下进行。

## 进入新的工作目录

```bash
cd "${NEW_INSTALL_DIR}/blueking/"
```

## 停机窗口与最终备份

> **TODO：本节待重新调整。** 下面只是初稿（停机动作 + 最终备份命令），停机窗口的具体安排、备份范围和执行方式后续再改，先不要照此执行。

1. 发布停机公告
2. 冻结用户、CMDB、SaaS 与平台配置写入，停掉自动发布、定时同步和外部变更入口
3. 记录停机开始时间
4. 再执行一次最终备份（MySQL + MongoDB）

```bash
FINAL_BACKUP="$BACKUP_ROOT/final-after-freeze-$(date +%Y%m%d%H%M%S)"
install -dv "$FINAL_BACKUP"/{mysql,mongodb}

kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysqldump -uroot "$@"' _ \
  --single-transaction --routines --events --triggers \
  --default-character-set=utf8mb4 --hex-blob --all-databases \
  > "$FINAL_BACKUP/mysql/all-databases.sql"

kubectl -n blueking exec sts/bk-mongodb -c mongodb -- bash -c 'rm -rf /tmp/bk73-final && mongodump --gzip --out /tmp/bk73-final --uri "mongodb://root:$MONGODB_ROOT_PASSWORD@$MONGODB_ADVERTISED_HOSTNAME:27017/?replicaSet=$MONGODB_REPLICA_SET_NAME&authSource=admin"'
kubectl -n blueking exec sts/bk-mongodb -c mongodb -- tar cf - /tmp/bk73-final | tar xf - --strip-components=1 -C "$FINAL_BACKUP/mongodb"

find "$FINAL_BACKUP" -type f -print0 | sort -z | xargs -0 sha256sum > "$FINAL_BACKUP/SHA256SUMS"
```

## 新增 MongoDB 7.0 实例（4.4 保持不动）

### 部署 7.0 实例

> **部署包前置条件**：本文锁定的原始 `7.3.0-tenant-alpha.111` 不含 `bk-mongodb7` release，且 `bk-nodemgr` 默认仍指向 `.mongodb`。按下文部署前，先确认安装目录已合入 MongoDB 7 配置修订（helmfile-d `cb0cd12` 或等价配置：新增独立 release，并使 CMDB、节点管理3.0 (bk-nodemgr)指向新实例）。未补齐时不要直接执行本节，也不要用后续整包替换本文锁定版本。

补齐配置后，两个 MongoDB release 都保留，不把 4.4 原地升到 7.0：

| release | chart | app | 给谁用 |
|---|---|:-:|---|
| `bk-mongodb` | `mongodb-10.30.6` | 4.4.10 | gse、job、bkrepo（沿用现网，数据不动） |
| `bk-mongodb7` | `mongodb-15.6.20` | 7.0 | cmdb、bknodemgr（7.3 新要求） |

> 7.3 的 values 模板默认把 gse / job / bkrepo / cmdb **全指向了新实例 `mongodb7`**。升级环境必须按上表把 gse、job、bkrepo 改回 4.4，否则它们会连到一个空库，表现为业务数据「全部消失」。
>
> 如果你的环境自定义过 MongoDB（外部 / 自建实例），本节的部署放在自己的库上做即可：不需要 `bitnamiMongodb7`，但必须自己准备一个 **7.0** 实例给 cmdb / bknodemgr（这两个产品 7.3 要求 7.0），然后改 `custom.yaml` 里的 `.mongodb7.host` / `.mongodb7.host_port` 指向它。

本节部署新实例本身不依赖停机窗口，可以提前做，减少停机时间。

```bash
cd "$NEW_INSTALL_DIR/blueking"

# 老实例默认关闭，要手动打开让 helmfile 继续纳管（Pod 虽然还在，但不开 helmfile 会跳过它）
yq -i '.bitnamiMongodb.enabled = true | .bitnamiMongodb7.enabled = true' \
  environments/default/custom.yaml

# 新实例用独立的 root 密码和 replicaSetKey，不要和老实例相同
export MONGODB7_ROOT_PASSWORD=$(openssl rand -base64 48 | tr -dc 'a-zA-Z0-9' | head -c 24)
export MONGODB7_REPLICA_SET_KEY=$(openssl rand -hex 16)

yq -i '.mongodb7.rootPassword = strenv(MONGODB7_ROOT_PASSWORD) |
       .mongodb7.replicaSetKey = strenv(MONGODB7_REPLICA_SET_KEY)
' environments/default/custom.yaml

yq '.bitnamiMongodb.enabled, .bitnamiMongodb7.enabled, .mongodb.rootPassword, .mongodb7.rootPassword' \
  environments/default/custom.yaml
```

然后部署新实例：

```bash
helmfile -f base-storage.yaml.gotmpl -l name=bk-mongodb7 sync

kubectl -n blueking get pods -l app.kubernetes.io/instance=bk-mongodb7
kubectl -n blueking exec sts/bk-mongodb7 -c mongodb -- mongosh --quiet --eval 'db.version()'
```

`db.version()` 输出 `7.0.x` 即完成。新实例首次启动时会按 `mongodb7-values.yaml.gotmpl` 里的 `initdbScripts` 自动创建各产品的库用户（`cmdb`、`cmdb_events`、`nodemgr` 等），不需要手工建。

### 把 gse / job / bkrepo 改回 4.4

三个产品的 7.3 values 模板拼的是 `mongodb7.*`，要在 custom-values 里覆盖成老实例地址。用户名、密码、库名沿用 7.2 的取值（`values.yaml` 里的默认值和 `custom.yaml` 里的覆盖项合并后的结果），不用改。

> **如果你的环境自定义过 MongoDB，本节不需要做。** 只要 7.2 时产品连的就不是 helmfile 部署的 `bk-mongodb`（比如用外部 / 自建 MongoDB，或者 `custom.yaml` 里 `.mongodb.host` 被改成了自己的地址），说明模板里那个 `mongodb7.*` 本来就没生效，产品 values 里已经是你自己的地址，不存在「改回 4.4」的问题。
>
> 判断方法（`host` 是默认值 `bk-mongodb-headless` 才需要做本节）：
>
> ```bash
> yq '.mongodb.host, .mongodb.host_port, .bitnamiMongodb.enabled' environments/default/custom.yaml
> ```
>
> 这个结论对其他产品同样适用：自建 MongoDB 的环境，`cmdb` / `bknodemgr` 的 `mongodb7` 也要确认是否指向自己的实例，不限于 gse / job / bkrepo。

```bash
cd "$NEW_INSTALL_DIR/blueking"

# values.yaml 是 7.3 的默认值、custom.yaml 是用户覆盖项，先合并再取值
# （合并写法与 scripts/setup_bkce7.sh 一致，custom 在后，覆盖 values）
MERGED_VALUE=$(yq ea '. as $item ireduce ({}; . * $item)' environments/default/{values,custom}.yaml)

export MONGO_HOST_PORT=$(echo "$MERGED_VALUE" | yq e '.mongodb.host_port' -)   # 4.4 实例地址
export MONGO_RS=$(echo "$MERGED_VALUE" | yq e '.mongodb.rsName' -)

export JOB_MONGO_USER=$(echo "$MERGED_VALUE" | yq e '.job.mongodb.username' -)
export JOB_MONGO_PASS=$(echo "$MERGED_VALUE" | yq e '.job.mongodb.password' -)
export JOB_MONGO_DB=$(echo "$MERGED_VALUE" | yq e '.job.mongodb.database' -)

export BKR_MONGO_USER=$(echo "$MERGED_VALUE" | yq e '.bkrepo.externalMongodb.username' -)
export BKR_MONGO_PASS=$(echo "$MERGED_VALUE" | yq e '.bkrepo.externalMongodb.password' -)
export BKR_MONGO_DB=$(echo "$MERGED_VALUE" | yq e '.bkrepo.externalMongodb.database' -)

touch environments/default/{bkgse-ce,bkjob,bkrepo}-custom-values.yaml.gotmpl

# gse：字段是 externalMongodb.hosts（字符串形式），只改地址和副本集名
yq -i '.externalMongodb.hosts = strenv(MONGO_HOST_PORT) |
       .externalMongodb.replicaSetName = strenv(MONGO_RS)
' environments/default/bkgse-ce-custom-values.yaml.gotmpl

# job：字段是 externalMongoDB（DB 大写），整条 uri 重拼
yq -i '.externalMongoDB.uri = "mongodb://" + strenv(JOB_MONGO_USER) + ":" + strenv(JOB_MONGO_PASS)
       + "@" + strenv(MONGO_HOST_PORT) + "/" + strenv(JOB_MONGO_DB)
       + "?replicaSet=" + strenv(MONGO_RS) + "&authSource=" + strenv(JOB_MONGO_DB)
' environments/default/bkjob-custom-values.yaml.gotmpl

# bkrepo：字段是 externalMongodb（db 小写），模板里没有 authSource
yq -i '.externalMongodb.uri = "mongodb://" + strenv(BKR_MONGO_USER) + ":" + strenv(BKR_MONGO_PASS)
       + "@" + strenv(MONGO_HOST_PORT) + "/" + strenv(BKR_MONGO_DB)
       + "?replicaSet=" + strenv(MONGO_RS)
' environments/default/bkrepo-custom-values.yaml.gotmpl
```

回读确认三条都指向 4.4 实例（默认 `bk-mongodb-headless:27017`）：

```bash
yq '.externalMongodb.hosts, .externalMongodb.replicaSetName' environments/default/bkgse-ce-custom-values.yaml.gotmpl
yq '.externalMongoDB.uri'    environments/default/bkjob-custom-values.yaml.gotmpl
yq '.externalMongodb.uri'    environments/default/bkrepo-custom-values.yaml.gotmpl
```

> 三个产品的字段名不统一，手抄容易错：gse 是 `externalMongodb`（小写 db）、job 是 `externalMongoDB`（大写 DB，模板里还带一个 `architecture: "replicaset"`）、bkrepo 是 `externalMongodb`（小写 db）。
>
> 另外注意要改的是 `externalMongodb` 这一段，**不是 `mongodb.*`**：三个模板都是 `mongodb.enabled: false`（bitnami 子 chart 已关闭），写 `mongodb.hosts` 之类不会影响实际连接。
>
> 上面用 `strenv` 拼接是为了避开 shell 引号问题，但不会做 URL 编码——7.2 默认口令（`gse` / `job` / `bkrepo`）都很简单，改过密码且含 `@` `:` `/` 的环境需要手工编码。

`cmdb` 和 `bknodemgr` 不用改，它们的 values 默认就指向新实例 `mongodb7`。


## 补齐新增组件的数据库

升级时复用 7.2 的 MySQL，7.3 的新实例初始化脚本不会在已有数据目录上重新执行。先补齐本次要部署的组件所需的库，再执行相应的 Helmfile 同步。以下库名和字符集按 `blueking/environments/default/mysql8-values.yaml.gotmpl`；如果改过数据库名，或使用外部 MySQL，请按组件生效的 values 在实际连接的实例上执行相应 SQL，并确认部署账号有权访问。

| 组件 | 默认数据库 | 升级时的操作 |
|---|---|---|
| 权限中心 4.0（`bk_iam_v4`） | MySQL：`bk_iam_saas_v4`、`bk_iam_v4` | 权限中心 V4 新 release 部署前创建，并确认库为空 |
| 消息通知渠道（`bk-cmsi`） | MySQL：`bk_cmsi` | 部署前创建 |
| 节点管理3.0（bk-nodemgr）（`bk-nodemgr`） | MongoDB 7.0：`bknodemgr` | 新实例首次初始化时由 `add_nodemgr.js` 创建库用户；无需手工建空库 |
| `bkbase-v4`（`bk_bkdata`） | 默认使用独立的 `bkbase-mysql` | 部署时自动创建配置库，无需手动新建 |
| AI Dev（`bk-aidev`，可选） | MySQL：`bk_aidev`；RabbitMQ：用户 `bkaidev`、vhost `bkaidev` | 仅部署时创建，MySQL 和 RabbitMQ 都要补，见下文 |
| `bkfara`（可选） | MySQL：`bkfara_im`、`bkfara_agent`、`bkfara_aiops` | 仅部署时创建 |

**基础套餐：默认使用 `bk-mysql8` 时，一次补齐权限中心 4.0 和 CMSI 的库。**

```bash
kubectl -n blueking exec -i sts/bk-mysql8 -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot' <<'SQL'
CREATE DATABASE IF NOT EXISTS `bk_iam_saas_v4` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE DATABASE IF NOT EXISTS `bk_iam_v4` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE DATABASE IF NOT EXISTS `bk_cmsi` DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci;
SQL
```

**可选组件：只执行本次要部署的命令。**

```bash
# 部署 AI Dev 时执行
kubectl -n blueking exec -i sts/bk-mysql8 -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot' <<'SQL'
CREATE DATABASE IF NOT EXISTS `bk_aidev` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
SQL

# 部署 bkfara 时执行
kubectl -n blueking exec -i sts/bk-mysql8 -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot' <<'SQL'
CREATE DATABASE IF NOT EXISTS `bkfara_im` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE DATABASE IF NOT EXISTS `bkfara_agent` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE DATABASE IF NOT EXISTS `bkfara_aiops` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
SQL
```

**AI Dev 还需要在 `bk-rabbitmq` 里创建它的用户和 vhost。**升级复用 7.2 的 RabbitMQ，`rabbitmq-values.yaml.gotmpl` 里预置的用户和 vhost 只在首次初始化时导入，已有实例里没有 `bkaidev`。在中控机读取环境 values 里的 `bkaidev.rabbitmq`（与 `bkaidev-values.yaml.gotmpl` 用的是同一份），进入 `bk-rabbitmq` Pod 用 `rabbitmqctl` 创建，不需要同步 release，也不会重启 RabbitMQ。仅部署 AI Dev 时执行，可重复执行（用户已存在时 `add_user` 会提示 `already exists`，随后改为重置密码，属预期）：

```bash
cd "$NEW_INSTALL_DIR/blueking"
. scripts/lib/env_values.sh
U=$(bk_merge_env_values environments/default '.bkaidev.rabbitmq.username')
V=$(bk_merge_env_values environments/default '.bkaidev.rabbitmq.vhost')
P=$(bk_merge_env_values environments/default '.bkaidev.rabbitmq.password')

kubectl -n blueking exec bk-rabbitmq-0 -c rabbitmq -- sh -c '
rabbitmqctl add_vhost "$2"
rabbitmqctl add_user "$0" "$1" || rabbitmqctl change_password "$0" "$1"
rabbitmqctl set_user_tags "$0" management
rabbitmqctl set_permissions -p "$2" "$0" ".*" ".*" ".*"
' "$U" "$P" "$V"

# 核对
kubectl -n blueking exec bk-rabbitmq-0 -c rabbitmq -- rabbitmqctl list_user_permissions "$U"
```

默认创建的是用户 `bkaidev`、vhost `bkaidev`，对该 vhost 拥有 `.*` 的配置／写／读权限，与 `rabbitmq-values.yaml.gotmpl` 里的定义一致。**使用自建（外部）RabbitMQ 时不要执行上面的命令，请自行在实际实例上创建与 `bkaidev.rabbitmq` 配置一致的用户、vhost 和权限。**

**节点管理3.0（bk-nodemgr）：** 使用新部署的 `bk-mongodb7` 时，无需另跑建库命令。使用外部或已初始化的 MongoDB 7.0 时，先确认 `externalMongodb` 配置中的账号能读写目标库。如果配置为使用业务账号且该账号尚不存在，可用管理员连接目标 MongoDB，在 `mongosh` 中补建（下面沿用部署脚本的默认库名和账号；自定义时替换成实际值，并使认证库与应用配置一致）：

```javascript
const bkNodemgrDb = db.getSiblingDB("bknodemgr");
if (bkNodemgrDb.getUser("bknodemgr") === null) {
  bkNodemgrDb.createUser({
    user: "bknodemgr",
    pwd: passwordPrompt(),
    roles: [{ role: "readWrite", db: "bknodemgr" }]
  });
}
```

MongoDB 无需预建空库，业务数据会在首次写入时创建。`bkbase-v4` 的配置库由部署流程中的 `bkbase-v4-migration-config-db` 初始化，不要在 `bk-mysql8` 上另建一套。

## 升级蓝鲸基础套餐

业务 ID 相关的 custom-values 已经在「管理员用户与业务 ID」一节全部写好。完成上面的数据库准备后，按层升级。


### 升级第一层组件

第一层有三个 release：`bk-auth`、`bk-repo`、`bk-apigateway`。顺序上**先单独升 bkauth，数据迁移完成后再单独升网关**——AppSecret 的修复要先落到线上，`bk-repo` 和 `bk-apigateway` 起来时读到的才是新格式；`bk-repo` 本身不需要紧跟网关同时升级，挪到用户管理 V3 完成切流之后再单独升级（见「升级第二层组件」），顺序改为：**BKAuth → API 网关 → 用户管理 V3 → bk-repo → SSM 和 Console → 权限中心 V3→V4**。

#### 步骤 1：单独升级 BKAuth

升级前先完成下面三项检查：密钥不一致、密文超长、定时任务写入这三个问题都会影响升级后的 AppSecret 能否正常解密，放在升级前处理成本最低。

```bash
cd "$NEW_INSTALL_DIR/blueking"

# 1) 加密密钥必须和 7.2 一致（密钥一变，存量 AppSecret 全部解不出来）
#    取合并后的有效值：自定义过的写在 custom.yaml，没写就是 values.yaml 里的默认值
bkOldEncryptKey=$(yq ea '. as $item ireduce ({}; . * $item)' \
  "$OLD_INSTALL_DIR"/blueking/environments/default/{values,custom}.yaml | yq e '.bkauth.encryptKey' -)
bkNewEncryptKey=$(yq ea '. as $item ireduce ({}; . * $item)' \
  environments/default/{values,custom}.yaml | yq e '.bkauth.encryptKey' -)
echo "old=${bkOldEncryptKey} new=${bkNewEncryptKey}"

# 2) 密文长度检查：新格式每条多 16 个字符，app_secret 是 VARCHAR(128)
kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -N -e "SELECT id, app_code, LENGTH(app_secret) FROM bkauth.access_key WHERE LENGTH(app_secret) > 112;"'
echo "exit=$?"

# 3) 升级前挂起 access-key-sync：旧版 BKAuth 1.0.2 每 10 分钟写一次 AppSecret
#    BKAuth 1.1 及以上版本已移除此 CronJob，升级后无需检查或恢复
#    旧版 CronJob 名字带 revision 后缀，先查出来再改
bkAuthCronjobName=$(kubectl -n blueking get cronjob -o name | grep access-key-sync | head -1 | cut -d/ -f2)
echo "cronjob=$bkAuthCronjobName"
kubectl -n blueking patch cronjob "$bkAuthCronjobName" -p '{"spec":{"suspend":true}}'
kubectl -n blueking get cronjob "$bkAuthCronjobName" -o jsonpath='{.spec.suspend}{"\n"}'   # true
```

三项检查通过后，用 helmfile 单独部署 bkauth：

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-auth sync
```

部署完成后，继续执行下方的 AppSecret 迁移与复核，再进入步骤 2。

##### 重新加密存量 AppSecret

BKAuth 的 AppSecret 用 AES-GCM 加密，旧版本所有密文共用同一个 nonce，存在 nonce 复用缺陷：**拿到数据库密文的人，不需要加密密钥就能推算出明文之间的关系**，只要其中一条明文已知，另一条就会暴露。利用前提是能读到库里的密文（备份外泄、只读账号滥用、SQL 注入等）。

新版本起，每次加密都会独立生成随机 nonce，同时兼容解密旧格式。但要注意两点：

- **升级不等于风险解除**，升级只保证此后新写入的密文安全，存量密文仍是旧格式，必须跑迁移才算修完
- 旧格式兼容分支会在后续版本移除，届时未迁移的数据将无法读取

如需回退，见文末的 [BKAuth 回退](#bkauth-回退)。

本次升级将 BKAuth 从 `1.0.2` 升至 `1.5.1`。完成以下迁移和复核后，再升级 bkrepo 和 API 网关。

###### 升级后观察（迁移前）

**这一步不要跳过。** 此时存量数据未动，出现的任何异常都与迁移无关，便于定位。观察 **30 分钟以上**（校验结果有 5 分钟 Redis 缓存，几分钟内看不出问题不代表没问题）。

```bash
# writer = os（默认）看 stdout
kubectl -n blueking logs deploy/bkauth -c bkauth --tail=200 | grep -i decrypt || echo "[ok] 无 decrypt 日志"
```

正常情况下**不应出现任何 decrypt 相关错误**。出现下面这类日志说明有密文读不出来，迁移前必须排查：

```
verify app secret: decrypt stored secret fail
verify app secret of app code[xxx] fail since one stored secret cannot be decrypted
```

> 单条解密失败只影响该条 secret，同一个 App 的另一条仍可校验，不会直接表现为故障，所以必须主动 grep。`app secret has been disabled` 是既有日志，与本次变更无关。

同时在蓝鲸监控上对比 `POST /api/v1/apps/{bk_app_code}/access-keys/verify` 的请求量与非 2xx 占比，与升级前基线一致。

###### 备份 access_key 表

出问题时可以 `RENAME` 秒级恢复。**务必记录备份时刻**，回滚时要用它判断期间是否有新增数据。

```bash
BACKUP_TS=$(date '+%Y-%m-%d %H:%M:%S')
echo "backup_time=$BACKUP_TS" | tee /tmp/bkauth-backup-time.txt

kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -e "$1"' _ "
  DROP TABLE IF EXISTS bkauth.access_key_bak;
  CREATE TABLE bkauth.access_key_bak LIKE bkauth.access_key;
  INSERT INTO bkauth.access_key_bak SELECT * FROM bkauth.access_key;
  SELECT (SELECT COUNT(*) FROM bkauth.access_key)     AS live_rows,
         (SELECT COUNT(*) FROM bkauth.access_key_bak) AS backup_rows;"
```

两行数字必须一致。

###### 执行迁移

不确定版本时先确认：

```bash
kubectl -n blueking exec deploy/bkauth -c bkauth -- /app/bkauth version
```

1）查看当前状态（只读）：

```bash
# 1.5.x
kubectl -n blueking exec deploy/bkauth -c bkauth -- /app/bkauth secret-encryption check -c /app/config.yaml
# 1.0.7 ~ 1.4.x（仅回退场景才会用到）
# kubectl -n blueking exec deploy/bkauth -c bkauth -- /app/bkauth secret_encryption check -c /app/config.yaml
```

输出形如 `total=N, legacy=M, ok=K`，`fixed(legacy)` 是待迁移的旧格式，`legacy=M` 就是本次要迁移的行数。

2）预演，确认条数符合预期：

```bash
kubectl -n blueking exec deploy/bkauth -c bkauth -- /app/bkauth secret-encryption migrate -c /app/config.yaml --dry-run
```

3）正式执行（幂等可续跑，中途失败重跑即可从剩余部分继续；已迁移的行自动跳过）：

```bash
kubectl -n blueking exec deploy/bkauth -c bkauth -- /app/bkauth secret-encryption migrate -c /app/config.yaml
```

成功时以 `migrate success: N access keys re-encrypted` 结束、退出码 0。

4）复核，应输出 `legacy=0`：

```bash
kubectl -n blueking exec deploy/bkauth -c bkauth -- /app/bkauth secret-encryption check -c /app/config.yaml
```

> 在 1.5.x 上误用下划线写法会直接报 `unknown command "secret_encryption"`，退出码 1，不会连库也不会改数据，改用连字符重跑即可。

> **bkauth 升级后，开发者中心（PaaS）页面获取 SaaS 的 `app_secret` 会报错，需要升级到新版本 PaaS 才能解决**（旧版 PaaS 代码读不了 bkauth 新格式的加密数据）。PaaS 还没升级完这段窗口期，如果运维确实需要拿到某个应用的 `app_secret`，不要等 PaaS，直接到 bkauth 执行命令查：
>
> ```bash
> kubectl -n blueking exec deploy/bkauth -c bkauth -- \
>   /app/bkauth access-key list -c /app/config.yaml --app-code <app_code>
> ```
>
> `--app-code` 支持逗号分隔传多个（如 `--app-code bk_paas,bk_iam`）。该命令按设计就是明文输出 secret，**只能在中控机/运维终端临时执行查看，不要截图、不要贴进聊天或工单，看完就关闭终端历史**。等 PaaS 升级完成，开发者中心页面恢复正常后改回走页面获取，不再用这条命令。

###### 迁移后观察与收尾

重复前面的 decrypt 检查，至少等一个缓存周期（Redis 5 分钟）再确认是否有异常。

观察 **1~2 周**无异常、且 `check` 仍为 `legacy=0` 后再回收空间：

```bash
kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -e "$1"' _ "DROP TABLE bkauth.access_key_bak;"
```

#### 步骤 2：单独升级 API 网关

AppSecret 迁移复核通过且 BKAuth 运行正常后，确认已按「配置 ESB 和升级期间的登录兼容」配置网关：`useLoginV3Url: false`、`bkUserApiUrl: "http://bkuserapi-web"`，并将 `bkLoginApiUrl` 指向正式域名下的 `/login`。用户管理保持 `global.enableEsb: true`。

```bash
# 网关的旧 job 会卡住 sync，先删掉
kubectl -n blueking delete job bk-apigateway-wait-storages

helmfile -f base-blueking.yaml.gotmpl -l name=bk-apigateway sync
kubectl -n blueking get pods,jobs
```

> `bk-repo` 本次不在第一层同步，挪到「升级第二层组件」里用户管理 V3 完成切流之后单独升级（见下文「升级制品库 bk-repo」）。第一层这里确认 `bk-auth`、`bk-apigateway` 的迁移 Job 均为 `Completed`，再进入第二层。


### 升级第二层组件

按以下顺序执行：**用户管理 V3（含登录及网关后端切换）→ 消息通知渠道 cmsi → 制品库 bk-repo → SSM 和 Console → 权限中心 V3→V4（新 release、一次性数据迁移）**。现有 `bk-iam`、`bk-iam-saas` 保持 7.2 版本，不纳入本次同步；权限中心切换前仍需由它们承载 V3 请求。

#### 升级用户管理 V3

参考 [BKUser 2.x 升级 3.x](https://iwiki.woa.com/p/4069670334)。本节只覆盖 7.2 仅有本地数据源的迁移场景。

本地账密认证源由迁移命令自动配置，不需要手工初始化本地数据源或实体管理员账号。V3 会按前文 `bkAdminVirutalUser` 对应的 values 初始化**独立的系统虚拟用户**；该用户不是迁移后的实体 `admin`，不用于代替实体账号的登录和授权验收。**跳过** LDAP/MAD/自定义插件、外部数据源连接和字段映射、`takeover_check`、外部用户/部门 code 改写、部门 ID 复用记录重建及首次外部同步。迁移对账、实际登录和部门授权验证仍要做。

##### 1. 准备并行部署

2.x 不能原地升级成 3.x。保留现网 7.2 的 `bk-user` release、正式入口和 `bk_user_api` 数据库；7.3 的 `base-blueking.yaml.gotmpl` 单独声明 `bk-user-v3`，不接管或卸载现网 `bk-user`。**原始 `7.3.0-tenant-alpha.111` 部署包需先合入本项 Helmfile 配置修订**，不要现场手工改 release 名，也不需要更换部署包版本。

在新安装目录的 `environments/default/custom.yaml`（Helmfile 层）启用升级开关。新装默认关闭；升级环境启用后，即使完成切流也保留该开关，后续继续用 `bk-user-v3` 管理 V3。

```bash
cd "$NEW_INSTALL_DIR/blueking"
yq -i '.bkuser.upgradeV3.enabled = true' environments/default/custom.yaml
helmfile -f base-blueking.yaml.gotmpl -l name=bk-user-v3 list
kubectl -n blueking get ingress bk-login bk-user-saas -o wide
helm -n blueking history bk-user
```

确认 Helmfile 列出 `bk-user-v3`，并记录 7.2 的正式域名、路径及 `bk-user` 当前 revision，供切流和回退使用。

|  |  |
| --- | --- |
- **登录**：V3 直接使用原正式登录域名，不要求准备临时登录域名。7.2 的 `/login(/|$)(.*)` 正则路由与 V3 的 `/login/` 前缀路由可并存；按本文方案，切流前正式入口应继续命中 7.2。实际优先级要按现场 Ingress class、规则和控制器核对。若预部署后正式入口已命中 V3，先关闭 V3 登录 Ingress，待正式切流时再启用。
- **管理 SaaS**：V3 预部署时启用管理 Ingress，使用独立域名 `bkuser-v3.{{ .Values.domain.bkDomain }}`，与旧管理页并存；正式切流前不改旧管理域名。

V3 使用全新的 `bkuser`、`bklogin` 数据库，可复用 MySQL 实例，但不能复用 V2 的库或已有 V3 业务数据。若这两个库已存在，先确认没有残留的初始化或业务数据，不能仅凭 `CREATE DATABASE IF NOT EXISTS` 判断满足迁移条件。以下为内置 MySQL 示例：

```bash
kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -e "$1"' _ '
  CREATE DATABASE IF NOT EXISTS bklogin DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
  CREATE DATABASE IF NOT EXISTS bkuser  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
'
```

**准备 RabbitMQ 用户和 vhost。** 升级时复用 7.2 的 RabbitMQ。部署 `bk-user-v3` 前，按 `environments/default/rabbitmq-values.yaml.gotmpl` 补齐 `.bkuser.rabbitmq` 指定的用户和 vhost：新用户设置 `management` 标签，仅对该 vhost 授予 `configure`、`write`、`read` 权限（均为 `.*`）。不需要重新部署 RabbitMQ。

以下以内置 RabbitMQ 为例，从 `MERGED_VALUE` 取值；未定义时重新合并 `values.yaml` 和 `custom.yaml`。如果 V3 使用自建 RabbitMQ，或在组件的 custom values 中覆盖过连接配置，请在实际连接的实例上按生效配置创建，不要执行下面的内置实例命令。

```bash
(
  set -e
  cd "$NEW_INSTALL_DIR/blueking"

  bkMergeValues=${MERGED_VALUE:-$(yq ea '. as $item ireduce ({}; . * $item)' environments/default/{values,custom}.yaml)}
  bkUserRabbitmqUser=$(printf '%s\n' "$bkMergeValues" | yq e -e '.bkuser.rabbitmq.user | select(. != "")' -)
  bkUserRabbitmqVhost=$(printf '%s\n' "$bkMergeValues" | yq e -e '.bkuser.rabbitmq.vhost | select(. != "")' -)
  bkUserRabbitmqPassword=$(printf '%s\n' "$bkMergeValues" | yq e -e '.bkuser.rabbitmq.password | select(. != "")' -)

  printf '%s\n' "$bkUserRabbitmqPassword" | kubectl -n blueking exec -i sts/bk-rabbitmq -c rabbitmq -- bash -ec '
    bkUserRabbitmqUser=$1
    bkUserRabbitmqVhost=$2
    IFS= read -r bkUserRabbitmqPassword

    bkRabbitmqUsers=$(rabbitmqctl -q list_users --no-table-headers)
    if printf "%s\n" "$bkRabbitmqUsers" | cut -f1 | grep -Fxq -- "$bkUserRabbitmqUser"; then
      # 已有用户只校验密码，不自动改密或修改标签。
      rabbitmqctl authenticate_user "$bkUserRabbitmqUser" "$bkUserRabbitmqPassword"
    else
      rabbitmqctl add_user "$bkUserRabbitmqUser" "$bkUserRabbitmqPassword"
      rabbitmqctl set_user_tags "$bkUserRabbitmqUser" management
    fi

    bkRabbitmqVhosts=$(rabbitmqctl -q list_vhosts name --no-table-headers)
    if ! printf "%s\n" "$bkRabbitmqVhosts" | grep -Fxq -- "$bkUserRabbitmqVhost"; then
      rabbitmqctl add_vhost "$bkUserRabbitmqVhost"
    fi
    rabbitmqctl set_permissions -p "$bkUserRabbitmqVhost" "$bkUserRabbitmqUser" ".*" ".*" ".*"
  ' _ "$bkUserRabbitmqUser" "$bkUserRabbitmqVhost"
)
```

已有用户若密码校验失败，先确认生效配置与 RabbitMQ 上的凭证一致，再继续部署，不要直接重置账号密码。

##### 2. 配置并部署 V3

用 `parse_gotmpl.sh` 读取 `bkuser-values.yaml.gotmpl` 的默认 `bkuser.extraEnvs`，再用 `yq` 写入 `environments/default/bkuser-custom-values.yaml.gotmpl`。按 `name` 保留已有自定义项、补齐模板默认项，只更新五个 V2 MySQL 连接变量。V3 管理 Ingress 和 `bkUserUrl` 使用同一个独立域名；若使用子路径部署，`bkUserUrl` 仍需带实际访问路径。登录继续沿用正式入口；若旧环境自定义了登录域名，确认 `bkuser.bkLoginUrl`、`bklogin.ingress.host`、`bklogin.bkLoginAddr` 都指向原正式入口（`bkLoginAddr` 不带协议）。

MySQL 地址、端口和默认密码沿用前面 `MERGED_VALUE` 的合并结果（`custom.yaml` 覆盖 `values.yaml`）；若跳过了前面的 MongoDB 配置，本段会重新合并。以下适用于 V2 用户库使用公共 MySQL、库名为 `bk_user_api` 的环境。若 V2 用的是独立实例或自定义库名，按实际连接修改对应取值。优先使用 V2 只读账号：执行前可设置 `bkUserV2MysqlUser` 和 `bkUserV2MysqlPassword`；未设置时使用公共 MySQL 的 `root` 账号和 `.mysql.rootPassword`。密码会写入部署配置，不要打印或提交该文件。

```bash
(
  set -e
  cd "$NEW_INSTALL_DIR/blueking"

  bkMergeValues=${MERGED_VALUE:-$(yq ea '. as $item ireduce ({}; . * $item)' environments/default/{values,custom}.yaml)}
  bkUserV2MysqlHost=$(printf '%s\n' "$bkMergeValues" | yq e '.mysql.host' -)
  bkUserV2MysqlPort=$(printf '%s\n' "$bkMergeValues" | yq e '.mysql.port' -)
  if [[ -n ${bkUserV2MysqlUser:-} || -n ${bkUserV2MysqlPassword:-} ]]; then
    : "${bkUserV2MysqlUser:?请设置 V2 MySQL 账号}" "${bkUserV2MysqlPassword:?请设置 V2 MySQL 密码}"
  else
    bkUserV2MysqlUser=root
    bkUserV2MysqlPassword=$(printf '%s\n' "$bkMergeValues" | yq e '.mysql.rootPassword' -)
  fi
  bkUserExtraEnvs=$(./scripts/parse_gotmpl.sh environments/default/bkuser-values.yaml.gotmpl '.bkuser.extraEnvs')
  export bkUserV2MysqlHost bkUserV2MysqlPort bkUserV2MysqlUser bkUserV2MysqlPassword bkUserExtraEnvs

  bkUserCustomValues=environments/default/bkuser-custom-values.yaml.gotmpl
  touch "$bkUserCustomValues"
  yq -i '
    (env(bkUserExtraEnvs) // []) as $tpl
    | (.bkuser.extraEnvs // []) as $cur
    | ($cur + ($tpl | map(select(.name as $name | ($cur | map(.name) | any_c(. == $name)) | not)))) as $envs
    | .global.enableEsb = true
    | .bkuser.skipInitDefaultTenant = true
    | .bkuser.ingress.enabled = true
    | .bkuser.ingress.host = "bkuser-v3.{{ .Values.domain.bkDomain }}"
    | .bkuser.bkUserUrl = "{{ .Values.bkDomainScheme }}://bkuser-v3.{{ .Values.domain.bkDomain }}"
    | .bkuser.extraEnvs = (
        ($envs | map(select(.name | test("^BK_USER_V2_MYSQL_(HOST|PORT|NAME|USER|PASSWORD)$") | not))) + [
          {"name": "BK_USER_V2_MYSQL_HOST", "value": strenv(bkUserV2MysqlHost)},
          {"name": "BK_USER_V2_MYSQL_PORT", "value": strenv(bkUserV2MysqlPort)},
          {"name": "BK_USER_V2_MYSQL_NAME", "value": "bk_user_api"},
          {"name": "BK_USER_V2_MYSQL_USER", "value": strenv(bkUserV2MysqlUser)},
          {"name": "BK_USER_V2_MYSQL_PASSWORD", "value": strenv(bkUserV2MysqlPassword)}
        ]
      )
  ' "$bkUserCustomValues"
)
```

`bkuser.skipInitDefaultTenant: true` 让迁移命令先预留 V2 的 ID，再初始化默认租户；不要提前在 V3 手工建用户、录入部门或导入数据。迁移进程会把 V2 全量数据加载到内存，大规模环境按原文统计用户、头像及关系数据，先确认 `bkuser-web` 的内存上限能覆盖现有用量和迁移峰值。

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-user-v3 sync
kubectl -n blueking rollout status deploy/bkuser-web
kubectl -n blueking rollout status deploy/bklogin-web
# 确认目标镜像已包含迁移命令，缺失时停止，不回退到旧 db_migrate 脚本。
kubectl -n blueking exec deploy/bkuser-web -c main -- python manage.py upgrade_from_v2 --help
```

部署后确认正式登录请求仍由 7.2 后端处理，再进行数据迁移；不能只凭登录页面能打开判断请求到了哪一套。

##### 3. 预检查、迁移和对账

先执行只读预检查。报告有 `error` 时先处理（例如 V3 库已有数据占用 V2 的 ID、同级本地部门重名），不要用 `--force` 跳过。只有明确需要时才调整用户名后缀或密码过期回退策略；同次迁移的预检查、写入、对账及切流前追平必须使用一致的迁移参数。

```bash
kubectl -n blueking exec deploy/bkuser-web -c main -- \
  python manage.py upgrade_from_v2 precheck --report-file /tmp/bkuser-v2-precheck.json
```

**预检查结果判定：** 以输出末尾的 `issues` 汇总为准，并逐项核对 `[warning]` 和 `[info]` 的内容。Django 输出的 `fields.E010` 和 `fields.W342` 属于模型检查提示，不计入迁移报告的 `errors`。以下为测试环境输出节选，实际数量以执行结果为准：

```text
v2 data: 3 categories, 169 profiles, 37 departments
...
issues: 0 errors, 1 warnings, 5 infos
report written into /tmp/bkuser-v2-precheck.json
```

- **`0 errors`** 表示预检查没有阻断项，不代表可以忽略告警。示例的 `1 warnings` 是一类告警：`custom_field_unique_violated x11` 表示自定义字段 `age` 有 11 个重复值问题。先核对该字段是否应当唯一，再决定清理源数据还是调整字段规则；不要用 `--force` 跳过。
- **`password_expire_fallback x122`**：缺少密码更新时间或有效天数，这些用户按 `immediately` 处理，切流后可能需要按提示修改密码。`password_min_length_raised x3` 表示三个目录的最小密码长度从 8 调到了 10。
- **`profile_inactive`、用户名后缀相关提示**：已删除账号不迁移，所以计划中待迁移用户数不一定等于 V2 总数。本例为 `169 - 37 = 132`，与三个目录计划的 `38 + 32 + 62` 一致。非默认目录按计划加用户名后缀，`bk_username` 不变。

确认预检查为 `0 errors`，且告警和密码策略影响已确认后，再执行：

```bash
kubectl -n blueking exec deploy/bkuser-web -c main -- python manage.py upgrade_from_v2 apply &&
kubectl -n blueking exec deploy/bkuser-web -c main -- python manage.py upgrade_from_v2 verify
```

**迁移与对账验收：** 首次执行 `apply` 时，命令初始化迁移目标并写入数据。若 `apply` 执行失败，`verify` 不会执行；应排查迁移错误，暂缓切流。`verify` 应执行成功，且报告中不得存在未确认的差异。应以迁移计划为基准核对用户、部门 ID、`bk_username`、组织关系和本地账密记录，不以 V2 读取总数作为预期迁移数。

对账通过后仍需验证接口和实际登录。并行期间应直接核对 V3 的用户、部门和成员关系接口；正式登录入口仍由 V2 提供，V3 浏览器登录及授权验收在切流后进行。应验证原管理员和普通本地用户可以登录；有多个本地目录时，每个目录至少抽查一个账号。若原管理员迁移或登录验证失败，不得以新建的系统虚拟用户代替，也不得直接修改数据库补齐数据。

##### 4. 记录虚拟用户的 bk_username

首次 `apply` 与 `verify` 成功后，用户管理 V3 应已按部署时生效的 `bkuser.bkAdminUsername` 创建虚拟用户。使用单租户 `bk-admin.sh vuser uid` 以其 **login_name** 查询对应的 `tenant_user_id`（即后续使用的 `bk_username`），并写入中控机当前用户的 `~/.config/blueking/env.sh`。本方案的 7.2 默认实体管理员为 `admin`，迁移后其 `bk_username` 仍为 `admin`，因此将 `BK_DEFAULT_SUPERUSER_BK_USERNAME` 设为 `admin`；不要对虚拟用户再次执行 `vuser set`，也不要拿实体用户 `admin` 填充虚拟用户变量。

```bash
(
  set -e
  cd "$NEW_INSTALL_DIR/blueking"
  BK_ADMIN_VIRTUAL_USER_LOGIN_NAME=$(yq -r '.bkAdminVirutalUser // ""' environments/default/custom.yaml)
  [[ "$BK_ADMIN_VIRTUAL_USER_LOGIN_NAME" =~ ^[A-Za-z][A-Za-z0-9_]{8}$ ]] || {
    echo '虚拟用户 login_name 未配置或格式不正确，停止。' >&2; exit 1;
  }
  bkAdminVirtualUserBkUsername=$(./scripts/bk-admin.sh vuser uid "$BK_ADMIN_VIRTUAL_USER_LOGIN_NAME")
  [[ -n "$bkAdminVirtualUserBkUsername" && "$bkAdminVirtualUserBkUsername" != null ]] || {
    echo '未查到虚拟用户 bk_username，请核对 V3 的生效 values 和迁移结果。' >&2; exit 1;
  }

  bkEnvFile="$HOME/.config/blueking/env.sh"
  mkdir -p "$(dirname "$bkEnvFile")"
  touch "$bkEnvFile"
  chmod 600 "$bkEnvFile"
  # 更新虚拟用户变量和默认实体管理员；保留文件中其他配置。
  sed -i -E '/^[[:space:]]*(export[[:space:]]+)?(BK_ADMIN_VIRTUAL_USER_(LOGIN_NAME|BK_USERNAME)|BK_DEFAULT_SUPERUSER_BK_USERNAME)=/d' "$bkEnvFile"
  printf 'export BK_ADMIN_VIRTUAL_USER_LOGIN_NAME=%q\nexport BK_ADMIN_VIRTUAL_USER_BK_USERNAME=%q\nexport BK_DEFAULT_SUPERUSER_BK_USERNAME=admin\n' \
    "$BK_ADMIN_VIRTUAL_USER_LOGIN_NAME" "$bkAdminVirtualUserBkUsername" >> "$bkEnvFile"
)
. "$HOME/.config/blueking/env.sh"
```

此后新开 Shell 也须重新加载 `env.sh`。`BK_ADMIN_VIRTUAL_USER_LOGIN_NAME` 是随机登录名，`BK_ADMIN_VIRTUAL_USER_BK_USERNAME` 是查询得到的虚拟用户 `bk_username`；`BK_DEFAULT_SUPERUSER_BK_USERNAME=admin` 指迁移后的**实体管理员**，不能改成虚拟用户 ID。查询失败时先核对 `bk-user-v3` 的生效 values 与初始化状态，不继续后续部署。

##### 5. 冻结写入并切流

**1. 冻结 V2 写入并执行最终迁移**

在维护窗口内暂停所有向 V2 写入用户、部门和密码的任务及调用方，并暂停登录入口上的密码修改、重置操作。下列命令仅关闭 V2 管理入口，**不会阻止直接调用 V2 API 或从登录入口修改密码**。确认所有写入已暂停后，方可执行最终迁移；无法确认时应暂缓切流。

在同一个 Shell 中分段执行以下命令。删除旧管理 Ingress 前，先记录现网 Ingress 域名及 Helm 中生效的管理 URL（包含协议和访问路径），用于确认是否与 7.3 模板默认入口一致。

```bash
# 记录 7.2 的正式管理入口；若现场有多个域名，改用实际切流的域名。
bkUserSaasHost=$(kubectl -n blueking get ingress bk-user-saas -o jsonpath='{.spec.rules[0].host}')
bkUserSaasUrl=$(helm -n blueking get values bk-user -a -o yaml | yq e '.saas.bkUserUrl // ""' -)
export bkUserSaasHost bkUserSaasUrl
printf '管理域名：%s\n管理 URL：%s\n' "$bkUserSaasHost" "$bkUserSaasUrl"
```

确认上述域名和 URL 与实际入口一致后，在 7.2 的 custom values 中关闭 `saas.ingress.enabled`，并为缺少 TLS 配置的环境补齐 `saas.externalDatabase.default.tls.enabled: false`，避免后续同步旧 Chart 时出现 `nil pointer`。已有 TLS 配置保持不变。随后直接删除现有管理 Ingress。本步骤**不执行 `helmfile sync`**，不修改 Deployment 或 Service，因此不会因本步骤触发 Pod 重启。后续使用这份 7.2 配置同步时，Chart 不会重建该 Ingress。

若已执行旧文档命令，在 custom values 中留下 `saas.enabled: false`，应先撤销该项或恢复原值，避免之后同步时停用整个管理 SaaS。

```bash
(
  set -e
  cd "$OLD_INSTALL_DIR/blueking"
  bkUserCustomValues=environments/default/bkuser-custom-values.yaml.gotmpl
  touch "$bkUserCustomValues"
  yq -i '
    .saas.ingress.enabled = false
    | .saas.externalDatabase.default.tls.enabled = (.saas.externalDatabase.default.tls.enabled // false)
  ' "$bkUserCustomValues"
  kubectl -n blueking delete ingress bk-user-saas --ignore-not-found
  kubectl -n blueking get ingress bk-user-saas --ignore-not-found -o name
)
```

确认旧 `bk-user-saas` Ingress 不再列出，且所有 V2 写入均已暂停，再执行：

```bash
kubectl -n blueking exec deploy/bkuser-web -c main -- python manage.py upgrade_from_v2 apply &&
kubectl -n blueking exec deploy/bkuser-web -c main -- python manage.py upgrade_from_v2 verify
```

最终对账通过后继续切流。**切流后不得再次执行 `apply`。**

**2. 切换管理 SaaS**

**正式入口与 7.3 默认值一致时**，移除并行部署阶段增加的 `bkuser.ingress.host` 和 `bkuser.bkUserUrl` 覆盖项，让 Helmfile 按当前部署方式读取模板：独立子域使用 `bkuser.{{ .Values.domain.bkDomain }}`，子路径部署沿用主站域名及 `/bkuser`。不要把第一步记录的实际域名和 URL 写死。V3 登录 Ingress 保持启用，登录域名不变。

```bash
(
  set -e
  cd "$NEW_INSTALL_DIR/blueking"
  yq -i '
    .bkuser.ingress.enabled = true
    | del(.bkuser.ingress.host, .bkuser.bkUserUrl)
    | .bklogin.ingress.enabled = true
  ' environments/default/bkuser-custom-values.yaml.gotmpl
  helmfile -f base-blueking.yaml.gotmpl -l name=bk-user-v3 sync
  kubectl -n blueking get ingress bkuser bklogin -o wide
)
```

**正式入口为自定义配置时**，不要删除这两项。将上述 `del(...)` 一行改为下列两行，保留第一步记录的实际协议、域名和路径；执行前确认 `bkUserSaasHost` 和 `bkUserSaasUrl` 已导出且非空。

```text
    | .bkuser.ingress.host = strenv(bkUserSaasHost)
    | .bkuser.bkUserUrl = strenv(bkUserSaasUrl)
```

管理 Ingress 已切回正式域名后，并行部署阶段在 CoreDNS 里加的 `bkuser-v3.<BK_DOMAIN>` 解析不再使用，用 `control_coredns.sh del` 去掉（脚本会先备份 Corefile；同时确认对外 DNS 里没有为它单独配置的记录）。先检查 `bkuser` Ingress 已不再引用该域名，再删除：

```bash
(
  set -e
  cd "$NEW_INSTALL_DIR/blueking"
  bkDomain=$(yq ea '. as $item ireduce ({}; . * $item) | .domain.bkDomain' environments/default/{values,custom}.yaml)
  [[ -n "$bkDomain" && "$bkDomain" != null ]] || { echo 'bkDomain 未配置' >&2; exit 1; }
  if kubectl -n blueking get ingress bkuser -o jsonpath='{.spec.rules[*].host}' | tr ' ' '\n' | grep -qx "bkuser-v3.$bkDomain"; then
    echo 'bkuser Ingress 仍在使用 bkuser-v3 域名，先完成上面的切换' >&2; exit 1
  fi
  ./scripts/control_coredns.sh del "bkuser-v3.$bkDomain"
)
```

确认正式管理路由已指向 V3 后，进入登录切换。

**3. 切换登录入口**

确认 V3 登录 Ingress 已就绪后，在 7.2 custom values 中关闭登录 Ingress，再直接删除旧 `bk-login` Ingress。本步骤也不执行 `helmfile sync`；不关闭 `login.enabled`，保留 V2 登录和用户 API Service 直至网关后端切换完成。

```bash
(
  set -e
  cd "$OLD_INSTALL_DIR/blueking"
  yq -i '.login.ingress.enabled = false' environments/default/bkuser-custom-values.yaml.gotmpl
  kubectl -n blueking delete ingress bk-login --ignore-not-found
  kubectl -n blueking get ingress bk-login --ignore-not-found -o name
  kubectl -n blueking get ingress bklogin -o wide
  kubectl -n blueking get svc bk-login-web bkuserapi-web bklogin bkuser
)
```

旧 `bk-login` Ingress 不应再列出。确认正式 `/login` 请求实际到达 `bklogin`，再验证登录、产品跳转、管理页、组织架构和部门授权。

**4. 切换 ESB/API 后端**

执行下一节[切换 API 网关的用户管理后端](#切换-api-网关的用户管理后端)中的命令。后端切换及验收通过后，确认写入方已改用 V3，再解除冻结。确认旧入口及旧后端不再承载流量后，再单独安排下线 7.2 release。

若切换异常，保持写入冻结，按 **API 后端 → 登录 → SaaS** 的逆序恢复。恢复 V2 登录 Ingress 后，确认正式地址实际回到 V2；必要时关闭 V3 登录 Ingress。管理 SaaS 应先将 V3 的管理 Ingress 和 URL 改回独立域名，再恢复 V2 管理 SaaS，避免两代 Ingress 争用同一入口。**切流后在 V3 产生的变更不会自动回到 V2**，回退前应核对这些变更。

##### 切换 API 网关的用户管理后端

确认用户管理 V3 已完成数据迁移和登录验证后，从网关的 custom values 中**同时删除**升级期间临时覆盖的 `bkUserApiUrl` 与 `bkLoginApiUrl`，让网关继承 7.3 模板默认值：用户 API 为 `http://bkuser`，登录 API 为 `http://bklogin`。浏览器登录地址 `bkLoginUrl` 仍保持正式域名下的 `/login/`；不要把该网页地址用作 `bkLoginApiUrl`，否则旧协议校验可能拼出重复的 `/login/login/` 路径。

`useLoginV3Url` 在升级后仍保持 `false`，继续使用 ESB 兼容校验；`BK_IAM_V4_ENABLED` 此时仍保持 `"false"`（基础套餐升级完成后再打开），`legacyEsb.enabled`、`bkEsb.enabled` 和用户管理的 `global.enableEsb` 均保持开启。此步骤无需等待新版登录校验接口发布或权限中心 4.0 就绪。单独同步 API 网关：

```bash
cd "$NEW_INSTALL_DIR/blueking"

yq -i 'del(.bkUserApiUrl, .bkLoginApiUrl)' \
  environments/default/bkapigateway-custom-values.yaml.gotmpl

helmfile -f base-blueking.yaml.gotmpl -l name=bk-apigateway sync
```

重新登录网关控制台，确认网关列表可以加载，并抽样验证旧 ESB 的用户、部门和登录接口。本方案保留旧版 ESB 登录校验，用户管理的 `global.enableEsb` 继续保持 `true`，不在本次升级中关闭。

迁移和回退观察期结束后，从 V3 的 `bkuser.extraEnvs` 移除这五项 `BK_USER_V2_MYSQL_*` 配置并同步 `bk-user-v3`；专供迁移的只读账号可按需回收。保留 API 网关的 `legacyEsb.enabled` 和 `bkEsb.enabled`。

##### 可选：临时修复未跟上升级组件的登录地址

用户管理 V3 切流后，正式登录入口已经变了；没跟上这次切流节奏、还指向旧登录地址或旧 Service 的组件可能登录异常。目前已知要处理的有 PaaS 和 BCS 两个，都只在对应组件出现登录异常时才需要做，不影响其它升级步骤。

###### PaaS

用户管理 V3 切换后，如果开发者中心仍使用 7.2 版本，且其登录 API 地址仍指向旧 Service `http://bk-login-web`，可能无法完成登录。PaaS 的目标地址应与 7.3 模板的 `bkLoginApiUrl: {{ .Values.bkDomainScheme }}://{{ .Values.domain.bkMainSiteDomain }}/login` 一致。**ConfigMap 中要写入渲染后的实际 URL**，不能写入模板表达式，也不应使用内部 Service `http://bklogin/login` 代替正式域名。

仅在开发者中心登录失败时执行下列可选命令。命令从新安装目录的环境配置计算目标地址；当前值已正确则跳过，只对旧地址（或此前误设的内部 Service 地址）更新 `bkpaas3-apiserver-general-envs` 的 `PAAS_BK_LOGIN_API_URL`，并重启 **apiserver-web**：

```bash
(
  set -e
  cd "$NEW_INSTALL_DIR/blueking"
  bkPaasScheme=$(yq ea '. as $item ireduce ({}; . * $item) | .bkDomainScheme // ""' \
    environments/default/{values,custom}.yaml)
  bkPaasHost=$(yq ea '. as $item ireduce ({}; . * $item) | .domain.bkMainSiteDomain // ""' \
    environments/default/{values,custom}.yaml)
  case "$bkPaasScheme" in http|https) ;; *) printf '无效的域名协议\n' >&2; exit 1 ;; esac
  : "${bkPaasHost:?缺少主站域名 bkMainSiteDomain}"
  bkPaasTargetLoginUrl="${bkPaasScheme}://${bkPaasHost}/login"
  bkPaasLoginApiUrl=$(kubectl -n blueking get configmap bkpaas3-apiserver-general-envs \
    -o jsonpath='{.data.PAAS_BK_LOGIN_API_URL}')
  printf '当前地址：%s；目标地址：%s\n' "$bkPaasLoginApiUrl" "$bkPaasTargetLoginUrl"
  if [ "$bkPaasLoginApiUrl" = "$bkPaasTargetLoginUrl" ]; then
    printf '配置已正确，无需操作。\n'
  else
    case "$bkPaasLoginApiUrl" in
      http://bk-login-web|http://bklogin/login) ;;
      *) printf '当前不是已知的旧地址，停止修改，请先核对。\n' >&2; exit 1 ;;
    esac
    bkPaasWebPod=$(kubectl -n blueking get pods -o json | jq -r '
      [.items[] | select(.metadata.name | startswith("bkpaas3-apiserver-web-"))
        | select(.status.phase == "Running") | .metadata.name][0] // empty
    ')
    : "${bkPaasWebPod:?未找到运行中的 PaaS apiserver-web Pod}"
    kubectl -n blueking exec "$bkPaasWebPod" -c web -- python -c '
import requests, sys
r = requests.get(sys.argv[1] + "/api/v3/is_login/", timeout=10)
assert r.status_code == 200 and "json" in r.headers.get("content-type", ""), (r.status_code, r.headers.get("content-type"))
' "$bkPaasTargetLoginUrl"
    kubectl -n blueking patch configmap bkpaas3-apiserver-general-envs --type merge \
      -p "$(jq -nc --arg url "$bkPaasTargetLoginUrl" '{data:{PAAS_BK_LOGIN_API_URL:$url}}')"
    kubectl -n blueking rollout restart deployment/bkpaas3-apiserver-web
    kubectl -n blueking rollout status deployment/bkpaas3-apiserver-web --timeout=180s
  fi
)
```

随后重新登录开发者中心验证。此操作只修改现场 ConfigMap，后续 Helm 同步可能覆盖；升级 PaaS 时应以新版本的 values 为准，不将临时补丁当作长期配置。

###### BCS

用户管理 V3 切流完成后、BCS 还没升级到 7.3 这段窗口期，BCS 的登录可能跳转异常。不做也不影响后续升级，只有想在这段窗口期让 BCS 也能正常登录访问时才需要。**此时 BCS 还在跑 7.2 的 release，要改 `$OLD_INSTALL_DIR` 下的配置才会生效，不是 `$NEW_INSTALL_DIR`：**

```bash
cd "$OLD_INSTALL_DIR/blueking"
yq -i '."bcs-api-gateway".env.BK_BCS_bkLoginHost = "{{ .Values.bkDomainScheme }}://{{ .Values.domain.bkMainSiteDomain }}"' \
  environments/default/bcs-custom-values.yaml.gotmpl
yq '."bcs-api-gateway".env.BK_BCS_bkLoginHost' environments/default/bcs-custom-values.yaml.gotmpl

helmfile -f 03-bcs.yaml.gotmpl sync
```

只写配置不 `sync` 不会生效，必须让 `bcs-services-stack`（`03-bcs.yaml.gotmpl` 里唯一的 release，不需要加 `-l` 过滤）重新同步一次。这条覆盖要**一直保持到 BCS 升级（见下文[升级容器管理平台](#升级容器管理平台)）之前**，不要提前改回或删除；升级到 BCS 那一步时，配置会切到 `$NEW_INSTALL_DIR` 并重新 `sync`，这条 `$OLD_INSTALL_DIR` 下的覆盖自然就不再生效，不需要手动清理。

##### 为实体用户 admin 授予内置管理员权限

升级后，迁移过来的实体用户 `admin` 不自动具有用户管理内置管理员权限，不能直接在用户管理页面执行管理员操作。用管理命令直接授权，**不需要打开前端页面手工操作**。

在用户管理 V3 的 web Pod 中执行：

```bash
# 定位 web pod（deployment 名为 bkuser-web）
kubectl -n blueking get pods -o name | grep bkuser-web

# 授予实体用户 admin 内置管理员权限
kubectl -n blueking exec <bkuser-web-pod> -- \
  sh -c 'cd /app && python manage.py add_tenant_manager --username admin'
```

命令说明（已在 `bkuser:v3.1.0-alpha.18` 实测）：`add_tenant_manager` 的作用是「Add a real user as a tenant manager」，参数只有两个——`--username`（必填，实体用户名）和 `--tenant_id`（多租户必填、单租户忽略）。`bkuser:v3.1.0-alpha.16` 及更早版本没有该命令，先确认存在再执行：

```bash
kubectl -n blueking exec <bkuser-web-pod> -- \
  sh -c 'cd /app && python manage.py help 2>&1 | grep -c add_tenant_manager'   # 应为 1
```

**验证**：以实体用户 `admin` 登录用户管理，能进入管理页面并执行一项管理操作（如查看/修改租户配置）即授权生效。

> 注意区分两个同名 `admin`：一个是用户管理的**内置管理员**（IDP 体系），一个是 7.2 迁移过来的**实体用户** `admin`，两者不是同一身份。本步骤授权对象是**实体用户**。
>
> 临时 IDP 登录链接（`get_builtin_management_login_url` 的输出）属于敏感信息，不写入文档或日志。仅在需要走页面核验时临时获取。

##### 可选：下线用户管理 2.x

此步骤不影响后续 bk-repo、SSM 和 Console 升级，可在回退观察期结束后单独执行。执行前应确认 V3 管理页、正式登录入口、API 网关和旧版 ESB 兼容接口均已验收，且没有调用方再访问旧 `bkuserapi-web` 或 `bk-login-web`。如仍需保留快速回退能力，暂不卸载。

先核对两个 release 的名称和状态，确认待卸载的是 7.2 的 `bk-user`，且 `bk-user-v3` 处于 `deployed` 状态：

```bash
helm -n blueking list --all --filter '^bk-user(-v3)?$'
```

仅卸载 `bk-user`，不要卸载 `bk-user-v3`，也不要清理旧数据库或删除备份。若旧 release 有自定义资源或独立存储，先确认卸载的影响范围。

```bash
helm -n blueking uninstall bk-user --wait
```

卸载后检查 V3 release 及服务，并复验正式登录和网关控制台：

```bash
helm -n blueking list --all --filter '^bk-user(-v3)?$'
kubectl -n blueking get svc bkuser bklogin
```

结果应只保留 `bk-user-v3`，两个 V3 Service 均应存在。升级环境继续保留 `bkuser.upgradeV3.enabled: true`，后续仍使用 `bk-user-v3` 管理 V3。

#### 部署消息通知渠道（cmsi）

7.3 把 cmsi 从 API 网关的组件管理里拆出来了，作为独立 release 部署。先确认已按[补齐新增组件的数据库](#补齐新增组件的数据库)创建 `bk_cmsi`。**部署前**在 7.3 安装目录配置 `bkKrillEncryptSecretKey`；已有 custom-values 中的非空密钥必须沿用，不要因重跑命令而重新生成。下面只在该字段为空时生成新值，不在终端回显密钥：

```bash
(
  set -euo pipefail
  set +x
  umask 077
  cd "$NEW_INSTALL_DIR/blueking"
  cmsiCustom=./environments/default/bkcmsi-custom-values.yaml.gotmpl
  [ -f "$cmsiCustom" ] || touch "$cmsiCustom"
  if [ -z "$(yq -r '.bkKrillEncryptSecretKey // ""' "$cmsiCustom")" ]; then
    export bkKrillEncryptSecretKey=$(openssl rand -base64 32 | tr '+/' '-_')
    yq -i '.bkKrillEncryptSecretKey = strenv(bkKrillEncryptSecretKey)' "$cmsiCustom"
    unset bkKrillEncryptSecretKey
  fi
  # 只检查已配置，不打印密钥。
  yq -e '.bkKrillEncryptSecretKey != null and .bkKrillEncryptSecretKey != ""' "$cmsiCustom" >/dev/null
  printf '%s\n' 'CMSI 加密密钥已配置'
)
```

校验失败先处理配置，不执行部署；custom-values 中的密钥要与后续使用的同一 release 保持一致。

```bash
cd "$NEW_INSTALL_DIR/blueking"
helmfile -f 06-bkcmsi.yaml.gotmpl sync
```

> `bkcmsi-values.yaml.gotmpl` 会用 `required` 校验 `bkAdminVirutalUser`（前面已填随机生成的虚拟用户登录名），并用 `appSecret.bk_cmsi`，两者都要准备好。

##### 迁移旧 ESB 通知渠道配置

`bk-cmsi` 部署就绪后，若旧 ESB 已配置邮件、短信、语音或企业微信渠道，可直接执行以下命令迁移，再按需补配。命令从 `bk_esb.esb_channel` 读取旧配置，跳过空配置，并写入 `bk-cmsi` 的默认渠道配置（`--tenant default`）：

```bash
kubectl -n blueking exec deploy/bk-cmsi -c bk-cmsi -- sh -ec '
  : "${MYSQL_HOST:?}" "${MYSQL_PORT:?}" "${MYSQL_USER:?}" "${MYSQL_PASSWORD:?}"
  export ESB_DB_PASSWORD="$MYSQL_PASSWORD"
  exec python manage.py migrate_channels_from_esb \
    --esb-db-host "$MYSQL_HOST" --esb-db-port "$MYSQL_PORT" \
    --esb-db-user "$MYSQL_USER" --esb-db-name bk_esb \
    --tenant default
'
```

示例仅适用于 ESB 与 CMSI 共用 MySQL 实例、且 CMSI 容器的 MySQL 账号能读取 `bk_esb.esb_channel` 的情况。否则，使用旧 ESB 数据库的实际地址、端口、库名及有查询权限的账号，并在容器内通过 `ESB_DB_PASSWORD` 传入密码，不要把明文密码写进命令参数。若同一渠道在多个 ESB `board` 有有效配置，确认来源后再加 `--board` 筛选。

目标渠道已有非默认配置时会报冲突，默认不会覆盖。确需用旧 ESB 配置替换时，先核对差异并备份目标 `bk_cmsi` 数据库，再显式加 `--overwrite`。迁移后核对渠道状态并试发通知，验收前保留旧 ESB 配置。

没有旧渠道配置时可跳过迁移；迁移后还有渠道需要补配时，按下列示例配置（不要用示例值覆盖已迁移的配置）：

```bash
./scripts/bk-admin.sh cmsi            # 查看全部渠道
./scripts/bk-admin.sh cmsi mail template   # 查看渠道配置模板
./scripts/bk-admin.sh cmsi voice '{"qcloud_app_id": "xxx", "qcloud_app_key": "xxx"}'
./scripts/bk-admin.sh cmsi weixin '{"corp_id": "xxx", "to_user": "", "wx_type": "qy", "agent_id": "4", "wx_token": "", "wx_app_id": "", "wx_secret": "", "corp_secret": "xxx", "wx_template_id": ""}'
./scripts/bk-admin.sh cmsi sms '{"qcloud_app_id": "xxx", "qcloud_app_key": "xxx", "qcloud_sms_sign": "【腾讯蓝鲸】"}'
./scripts/bk-admin.sh cmsi mail '{"smtp_pwd": "xxx", "smtp_host": "smtp.exmail.qq.com", "smtp_port": 465, "smtp_user": "bk_sender@test.com", "mail_sender": "bk_sender@test.com", "smtp_usessl": true, "smtp_usetls": ""}'
```

#### 升级制品库 bk-repo

`bk-repo` 属于第一层 release（与 `bk-auth`、`bk-apigateway` 同批次打 `seq=first` 标签），因 AppSecret 新格式已由步骤 1 的 BKAuth 落地，这里单独同步即可，不要求紧跟在网关之后，只要求在**用户管理 V3 完成迁移、切流与验收后**执行。**同步 bk-repo 之前**必须完成「制品库（bkrepo）的凭证配置」一节的平台凭证注册与 `admin` 改密/验证，并核对即将使用的 7.3 values：

```bash
(
  set +x
  set -eo pipefail
  cd "${NEW_INSTALL_DIR:?未设置新部署目录}/blueking"
  bkRepoAk=$(yq e '.gateway.accessKey // ""' environments/default/bkrepo-custom-values.yaml.gotmpl)
  bkRepoSk=$(yq e '.gateway.secretKey // ""' environments/default/bkrepo-custom-values.yaml.gotmpl)
  bkRepoAuth=$(yq e '.gateway.authorization // ""' environments/default/bkrepo-custom-values.yaml.gotmpl)
  bkRepoPassword=$(yq e '.bkrepo.common.password // ""' environments/default/custom.yaml)
  bkRepoPaasPassword=$(yq e '.global.bkrepoConfig.adminPassword // ""' environments/default/bkpaas3-custom-values.yaml.gotmpl)
  : "${bkRepoAk:?缺少新 AK}" "${bkRepoSk:?缺少新 SK}" "${bkRepoPassword:?缺少新密码}"
  [[ "$bkRepoAuth" == "Platform $(printf '%s:%s' "$bkRepoAk" "$bkRepoSk" | base64 | tr -d '\n')" ]] || { printf '%s\n' 'AK、SK 与 authorization 不一致，停止升级。' >&2; exit 1; }
  bkRepoOldAuth=$(helm -n blueking get values bk-repo -a -o yaml | yq e '.gateway.authorization // ""' -)
  [[ "$bkRepoAuth" != "$bkRepoOldAuth" ]] || { printf '%s\n' '仍使用旧平台凭证，停止升级。' >&2; exit 1; }
  [[ "$bkRepoPassword" == "$bkRepoPaasPassword" ]] || { printf '%s\n' '制品库与 PaaS 的 admin 密码不一致，停止升级。' >&2; exit 1; }
  printf '%s\n' '新平台凭证与旧版不同；AK、SK、authorization 和两处 admin 密码配置一致。'
)
```

以上只核对配置值的一致性，**不能替代**前面的新平台凭证注册和新密码 API 验权；任一失败不得升级。旧平台凭证保留至业务验收和观察结束。不必等待 BKAuth 备份表清理。

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-repo sync
kubectl -n blueking get pods,jobs
```

> 确认 `bk-repo` 的迁移 Job 为 `Completed`，再进入「升级 SSM 和 Console」。

#### 升级 SSM

用户管理 V3 完成迁移、切流与验收后，同步 `bk-ssm`；不按 `seq=second` 整批同步——该标签下的 `bk-iam`（V3 核心，保持 7.2 不动）、`bk-user`（V2，保持运行，另有 `bk-user-v3` 走独立的 `user-v3-upgrade` 标签）此时都不能动，`bk-iam-v4` 在上一节单独处理，`bk-console` 挪到后面「升级 Console（桌面）」一节：

```bash
cd "$NEW_INSTALL_DIR/blueking"
helmfile -f base-blueking.yaml.gotmpl -l name=bk-ssm sync
```

> **`bk-console`（桌面）本节不处理，挪到「升级 Console（桌面）」一节，等 PaaS 升级完成后再同步。** `bk-console` 的迁移 Job 会改动 `open_paas` 库的表结构；如果在 PaaS（第三层）还没升级、仍用旧版代码访问 `open_paas` 库时就先升级了桌面，旧版 PaaS 的 ORM 和已经被桌面迁移改过的表结构对不上，会直接报 `Unknown column ... in 'field list'`（已踩过这个坑，见升级事项文档 P025）。

#### 升级权限中心 V3 → V4（单租户）

参考[权限中心 V3 升级 V4 运维手册（单租户）](https://iwiki.woa.com/p/4070263747)。本节只适用于 `default` 单租户。保留 7.2 的 `bk-iam`（V3 内核）和 `bk-iam-saas`（V3 SaaS）及其数据库，新建独立 release `bk-iam-v4` 和空的 `bk_iam_v4`、`bk_iam_saas_v4` 数据库；不要对旧 release 执行 7.3 Chart 的原地 `sync`，也不要将 V3 库作为 V4 的应用库。两库的建库命令见[补齐新增组件的数据库](#补齐新增组件的数据库)，已经存在时仍需确认没有上次部署遗留的 V4 业务数据。

迁移覆盖配置平台 `bk_cmdb`、消息通知中心 `bk_notice`／`bk-notice`、容器管理平台 `bk_bcs_app`、作业平台 `bk_job`、服务配置中心 `bk-bscp`、日志平台 `bk_log_search`、监控平台 `bk_monitorv3` 和标准运维 `bk_sops` 共 8 个系统的权限模型、个人与用户组权限、成员（含人员模板展开）、系统管理员和管理空间；不迁移开发者中心 `bk_paas3` 创建的用户组（即使组中含日志或监控权限）、过期或临时权限、黑名单及映射规则确认不迁移的操作。**这是一次性迁移，没有增量追平：`apply` 后 V3 对这 8 个系统的权限变更不会自动进入 V4。** 切换窗口要冻结这些系统在 V3 的申请、授权及用户组／成员调整，并保持冻结，直到相应接入系统已切换、验收及回退策略确认；无法冻结时不要执行 `apply`。迁移只读取 V3，不写 V3。

> **`bk_paas3`（开发者中心）不在这 8 个系统范围内，这里的迁移完全不管它。**注意区分两种性质不同的 PaaS 权限：**在旧版权限中心（V3）入口直接给 `bk_paas3` 授权的权限**（比如管理员在 IAM V3 控制台手工给某个用户加了 `bk_paas3` 的管理员权限），这次迁移和下文「升级 PaaS 并迁移开发者中心权限到 IAM V4」一节的 `migrate_perm_to_iam_v4` 命令都**不会**搬到 V4；真正会被迁移的，只有**开发者中心自己产品内部做的权限管理**（应用的分级管理员、应用用户组及其成员等 PaaS 自己维护的权限数据）。升级前如果不确定哪些是"V3 入口直接授权"、哪些是"PaaS 自己管理"，先找 PaaS 侧确认清楚，不要假定旧版权限中心里能看到的 `bk_paas3` 权限升级后都会自动带过去。

**1. 准备 V4 运行条件并部署**

- 确认用户管理 V3 已完成切流及迁移对账，用户名和部门 ID 与旧版一致；旧权限中心保持运行。V4 内核库与 SaaS 库必须为空，并可从 V4 Pod 访问。确认新目录已有 `bk_iam_v4` AppSecret 和网关公钥。V4 SaaS 使用 `.bkiamv4.rabbitmq` 中独立的用户和 vhost，不沿用 V3 的 `.bkiam.rabbitmq`。
- 首次部署 V4 前，按单租户的 32 位字母数字随机值规则生成 `itsmSystemToken`，写入 V4 专用 custom values；V3 仍在运行，不改它使用的全局 `bk-iam-saas.itsmSystemToken`。已有 V4 Token 时不重新生成，后续保持不变。

```bash
(
  set -euo pipefail
  cd "$NEW_INSTALL_DIR/blueking"
  bkIamCustomValues=environments/default/bkiam-v4-custom-values.yaml.gotmpl
  touch "$bkIamCustomValues"
  chmod 600 "$bkIamCustomValues"
  bkIamExistingToken=$(yq -r '."bk-iam-saas".itsmSystemToken // ""' "$bkIamCustomValues")
  if [[ -z "$bkIamExistingToken" ]]; then
    . ./scripts/lib/random.sh
    bkIamItsmSystemToken=$(random_string 32 'a-zA-Z0-9')
    export bkIamItsmSystemToken
    yq -i '."bk-iam-saas".itsmSystemToken = strenv(bkIamItsmSystemToken)' "$bkIamCustomValues"
  fi
)
```

- 以下内置 RabbitMQ 示例复用前文用户管理章节的创建／校验规则；若使用外部实例或自定义连接，在实际 RabbitMQ 上准备同名用户、vhost 及权限。已有用户只验证密码，不自动改密。

```bash
(
  set -e
  cd "$NEW_INSTALL_DIR/blueking"
  bkIamMergedValues=$(yq ea '. as $item ireduce ({}; . * $item)' environments/default/{values,custom}.yaml)
  bkIamRabbitmqUser=$(printf '%s\n' "$bkIamMergedValues" | yq -e '.bkiamv4.rabbitmq.username | select(. != "")' -)
  bkIamRabbitmqVhost=$(printf '%s\n' "$bkIamMergedValues" | yq -e '.bkiamv4.rabbitmq.vhost | select(. != "")' -)
  bkIamRabbitmqPassword=$(printf '%s\n' "$bkIamMergedValues" | yq -e '.bkiamv4.rabbitmq.password | select(. != "")' -)
  printf '%s\n' "$bkIamRabbitmqPassword" | kubectl -n blueking exec -i sts/bk-rabbitmq -c rabbitmq -- bash -ec '
    bkIamRabbitmqUser=$1; bkIamRabbitmqVhost=$2
    IFS= read -r bkIamRabbitmqPassword
    bkIamRabbitmqUsers=$(rabbitmqctl -q list_users --no-table-headers)
    if printf "%s\n" "$bkIamRabbitmqUsers" | cut -f1 | grep -Fxq -- "$bkIamRabbitmqUser"; then
      rabbitmqctl authenticate_user "$bkIamRabbitmqUser" "$bkIamRabbitmqPassword"
    else
      rabbitmqctl add_user "$bkIamRabbitmqUser" "$bkIamRabbitmqPassword"
      rabbitmqctl set_user_tags "$bkIamRabbitmqUser" management
    fi
    bkIamRabbitmqVhosts=$(rabbitmqctl -q list_vhosts name --no-table-headers)
    if ! printf "%s\n" "$bkIamRabbitmqVhosts" | grep -Fxq -- "$bkIamRabbitmqVhost"; then
      rabbitmqctl add_vhost "$bkIamRabbitmqVhost"
    fi
    rabbitmqctl set_permissions -p "$bkIamRabbitmqVhost" "$bkIamRabbitmqUser" ".*" ".*" ".*"
  ' _ "$bkIamRabbitmqUser" "$bkIamRabbitmqVhost"
)
```

**部署前配置迁移专用数据库连接**

V4 SaaS 临时读取 V3 内核库、V3 SaaS 库，并直连 V4 内核库；V4 SaaS 自身数据库仍由 Chart 配置。V3 两库账号至少有 `SELECT` 权限，V4 内核库账号至少有 `SELECT/INSERT/UPDATE/DELETE` 权限。V3 连接取自现网 release；V4 尚未部署，从新目录环境配置与 V4 custom values 取得连接。若使用单独的迁移账号，需在写入前替换对应连接信息。迁移连接暂不支持 TLS，数据库强制 TLS 时联系权限中心，不要继续。

```bash
(
  set -euo pipefail
  cd "$NEW_INSTALL_DIR/blueking"
  bkIamV3Db=$(helm -n blueking get values bk-iam -a -o json | jq -ce '
    .externalDatabase.default | {NAME: .database, HOST: .host, PORT: (.port | tostring), USER: .user, PASSWORD: .password}')
  bkIamSaasV3Db=$(helm -n blueking get values bk-iam-saas -a -o json | jq -ce '
    .externalDatabase.default | {NAME: .database, HOST: .host, PORT: (.port | tostring), USER: .user, PASSWORD: .password}')
  bkIamEnvValues=$(yq ea '. as $item ireduce ({}; . * $item)' \
    environments/default/{values,custom}.yaml)
  bkIamV4Db=$(printf '%s\n' "$bkIamEnvValues" | yq -o=json -I=0 '.mysql' - | jq -ce '
    {NAME: "bk_iam_v4", HOST: .host, PORT: (.port | tostring), USER: "root", PASSWORD: .rootPassword}')
  bkIamCustomValues=environments/default/bkiam-v4-custom-values.yaml.gotmpl
  bkIamV4CustomDb=$(yq -o=json -I=0 '."bk-iam".externalDatabase.default // {}' "$bkIamCustomValues")
  export bkIamV4Db bkIamV4CustomDb
  bkIamV4Db=$(jq -cn '
    (env.bkIamV4Db | fromjson) as $base | (env.bkIamV4CustomDb | fromjson) as $custom
    | {NAME: ($custom.name // $base.NAME), HOST: ($custom.host // $base.HOST),
       PORT: (($custom.port // $base.PORT) | tostring), USER: ($custom.user // $base.USER),
       PASSWORD: ($custom.password // $base.PASSWORD)}')
  for bkIamDb in "$bkIamV3Db" "$bkIamSaasV3Db" "$bkIamV4Db"; do
    [[ -n "$bkIamDb" ]] && printf '%s\n' "$bkIamDb" | jq -e 'all(.[]; . != null and . != "" and . != "null")' >/dev/null || {
      echo '数据库连接项缺失，请核对现网 release 与新目录配置。' >&2; exit 1;
    }
  done
  # 连接配置含密码，通过环境而非命令行参数传给 jq。
  export bkIamV3Db bkIamSaasV3Db bkIamV4Db
  bkIamMigrationEnvs=$(jq -cn '
    (env.bkIamV3Db | fromjson) as $v3
    | (env.bkIamSaasV3Db | fromjson) as $s3
    | (env.bkIamV4Db | fromjson) as $v4
    | [ {name:"IAM_V3_MYSQL_NAME",value:$v3.NAME}, {name:"IAM_V3_MYSQL_HOST",value:$v3.HOST},
      {name:"IAM_V3_MYSQL_PORT",value:$v3.PORT}, {name:"IAM_V3_MYSQL_USER",value:$v3.USER},
      {name:"IAM_V3_MYSQL_PASSWORD",value:$v3.PASSWORD},
      {name:"IAM_SAAS_V3_MYSQL_NAME",value:$s3.NAME}, {name:"IAM_SAAS_V3_MYSQL_HOST",value:$s3.HOST},
      {name:"IAM_SAAS_V3_MYSQL_PORT",value:$s3.PORT}, {name:"IAM_SAAS_V3_MYSQL_USER",value:$s3.USER},
      {name:"IAM_SAAS_V3_MYSQL_PASSWORD",value:$s3.PASSWORD},
      {name:"IAM_V4_MYSQL_NAME",value:$v4.NAME}, {name:"IAM_V4_MYSQL_HOST",value:$v4.HOST},
      {name:"IAM_V4_MYSQL_PORT",value:$v4.PORT}, {name:"IAM_V4_MYSQL_USER",value:$v4.USER},
      {name:"IAM_V4_MYSQL_PASSWORD",value:$v4.PASSWORD} ]')
  unset bkIamEnvValues bkIamV3Db bkIamSaasV3Db bkIamV4Db bkIamV4CustomDb bkIamDb
  export bkIamMigrationEnvs
  yq -i '
    (."bk-iam-saas".extraEnvs // [] | map(select(.name | test("^IAM_(V3|SAAS_V3|V4)_MYSQL_(NAME|HOST|PORT|USER|PASSWORD)$") | not))) as $keep
    | ."bk-iam-saas".extraEnvs = ($keep + env(bkIamMigrationEnvs))
  ' "$bkIamCustomValues"
)
```

V4 custom values 现含数据库密码，不要打印或提交。V3 与 V4 使用不同的权限中心网关名，V4 按 Chart 默认配置部署，无需关闭其网关自动同步。旧权限中心 release 仍保留，接入系统是否转向 V4 另按迁移和验收步骤执行。

```bash
cd "$NEW_INSTALL_DIR/blueking"
helmfile -f base-blueking.yaml.gotmpl -l name=bk-iam-v4 sync
kubectl -n blueking get jobs -l app.kubernetes.io/instance=bk-iam-v4
kubectl -n blueking rollout status deploy/bk-iam-saas-web
kubectl -n blueking rollout status deploy/bk-iam
```

核对 `bk-iam-saas-migrate-db-*`、`bk-iam-migrate-db-*` 和 `bk-iam-saas-post-migrate-*` Job 均成功，各 Pod 正常。迁移用的 15 项环境变量已在首次部署时注入，核对变量名及到三库的连通性，不要回显密码。此时 V4 尚无上述 8 个系统是正常状态。手册未给出已包含 `upgrade_from_v3` 命令的最低镜像版本，**在继续前必须在实际镜像上确认命令存在**；若缺失，不要用其他旧迁移脚本替代。

```bash
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- python manage.py upgrade_from_v3 --help
```

**2. 先同步 V4 组织架构**

部署不会立即同步组织（定时任务在每日 0 点）；迁移依赖 V4 中已有的用户与部门。先手动执行并核对输出的 `default` 租户同步结果：

```bash
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- python manage.py sync_organization
```

**3. 只读分析、报告确认与冻结写入**

```bash
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- \
  python manage.py upgrade_from_v3 analyze --output /tmp/v3-migration
bkIamSaasPod=$(kubectl -n blueking get pod \
  -l app.kubernetes.io/instance=bk-iam-v4,app.kubernetes.io/name=bk-iam-saas,app.kubernetes.io/component=web \
  -o jsonpath='{.items[0].metadata.name}')
: "${bkIamSaasPod:?未找到 V4 SaaS Web Pod}"
umask 077
bkIamReportDir="$HOME/iam-v3-migration-report-$(date +%Y%m%d%H%M%S)"
kubectl -n blueking cp -c main "$bkIamSaasPod:/tmp/v3-migration" "$bkIamReportDir"
```

查看报告的 `report.md` 与 `issues.csv`，交权限中心确认 8 个系统的权限映射、未迁移条目及角色数上限。“V4 中找不到的主体”应仅为已删除或离职用户；大量在职用户缺失时重新核对组织同步，不得强行 `apply`。报告含用户和权限数据，只交给有权限的人员，不上传公开位置。报告确认后，在切换窗口冻结 V3 对这 8 个系统的权限及成员写入；确认冻结有效再执行下一步。若分析与执行之间 V3 数据发生变化，应重新分析并复核报告。

**4. 一次性写入并校验**

权限中心确认报告、已落实变更冻结与 8 个系统的 V4 接入安排后，才执行：

```bash
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- \
  python manage.py upgrade_from_v3 apply --output /tmp/v3-migration &&
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- cat /tmp/v3-migration/verify.md
```

`apply` 会重新分析并写入 V4，然后生成 `/tmp/v3-migration/verify.md`。检查每个系统的「多出」均为 **0**；「缺少」仅限 V4 中找不到的已删除主体。若超出此范围，保持冻结、不切换，取出整个 `/tmp/v3-migration` 交权限中心排查；不要直接修改数据库或因报错而忽略校验。`apply` 失败时手册说明 V4 内核库与 SaaS 库的迁移写入同一事务回滚，排除原因后可重新执行；**成功后不重复执行 `apply`**。只有在尚未切换的测试环境且获权限中心确认时，才可使用 `upgrade_from_v3 reset --confirm` 后重新迁移；`reset` 会删除迁移写入的全部授权、用户组、管理空间和迁移角色（**不删除系统模型**），切换后严禁执行。重新迁移的完整步骤见文末「IAM V4 回退」开头的「只回退已迁移的权限」。

**5. 收尾与接入系统切换**

迁移验收通过后，从 V4 自定义 values 中删除刚添加的 15 项迁移连接，保留其他 `extraEnvs`；此处不重新同步 V4：

```bash
cd "$NEW_INSTALL_DIR/blueking"
bkIamCustomValues=environments/default/bkiam-v4-custom-values.yaml.gotmpl
yq -i '
  ."bk-iam-saas".extraEnvs |= map(select(.name | test("^IAM_(V3|SAAS_V3|V4)_MYSQL_(NAME|HOST|PORT|USER|PASSWORD)$") | not))
' "$bkIamCustomValues"
```

此时仅清除了配置文件中的连接；运行中的 Pod 会在后续正常更新时移除已注入的环境变量。

8 个系统仍需逐个部署接入 V4 的新版本，并确认系统已存在时可更新 V4 中由迁移创建、**回调地址为空且 `auth_token` 已重生成**的系统信息；不能仅凭 V4 权限模型已写入就认为业务完成切流。开发者中心 `bk_paas3` 的用户组由其自身读取 V3 并在 V4 重建，不包含在本次迁移。V3 与 V4 的权限中心网关名不同，V4 网关按 Chart 默认流程同步；API 网关现有的 `BK_IAM_V4_ENABLED: "false"` 仍保持不变，不在本节改为 `true`，待基础套餐全部升级完成后再统一打开。切换前 V3 保持可用，发生异常先让未切换的系统继续使用 V3；切换后 V4 新增的数据不会自动回流 V3，回退须核对两边差异。

V4 管理员权限需分别授予实体管理员与管理员虚拟用户，**虚拟用户不能替代迁移后的实体 `admin`**。使用前文记录的两个 `bk_username`（不是虚拟用户的随机登录名）分别授权，再核对 V4 SaaS 的管理空间、用户组、成员及用户的“我的权限”：

```bash
. "$HOME/.config/blueking/env.sh"
: "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认实体管理员的 bk_username}"
: "${BK_ADMIN_VIRTUAL_USER_BK_USERNAME:?请先确认管理员虚拟用户的 bk_username}"
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" iam4
./scripts/bk-admin.sh grant "$BK_ADMIN_VIRTUAL_USER_BK_USERNAME" iam4
```

若镜像尚未提供 `upgrade_from_v3`、迁移报告未经权限中心确认，或 8 个系统接入 V4 的方案尚未确定，保留 V3 和写入冻结的边界，**不要把 V4 已部署误认为 8 个系统已切换**。

本阶段如需撤销 IAM V4 部署及已迁入的权限，参见文末 [IAM V4 回退](#iam-v4-回退)；仅在依赖产品尚未切换到 V4 时适用。

> **从现在起到后面「升级 Console（桌面）」一节 `bk-console` 真正升级完成之间，这整段窗口期桌面还是旧版，用户点桌面图标访问权限中心 4.0 可能受影响而不准。** 临时让用户直接访问 IAM V4 的地址，不经过桌面跳转。用下面的命令取当前环境里 `bk-iam-v4` release 实际生效的 Ingress 域名：
>
> ```bash
> kubectl -n blueking get ingress -l app.kubernetes.io/instance=bk-iam-v4 --no-headers \
>   -o custom-columns='HOSTS:.spec.rules[*].host' |
>   tr ',' '\n' | sed '/^$/d' | sort -u |
>   awk -v scheme="${HTTP_SCHEMA:-https}" '{print scheme"://"$0}'
> ```
>
> 按 `app.kubernetes.io/instance=bk-iam-v4` 精确过滤，取到的是当前环境真正的 V4 域名（例如 `https://iam.x.bktencent.com`），不会和旧版 V3 的 `bkiam.x.bktencent.com`／`bkiam-api.x.bktencent.com` 混在一起；桌面升级完成、验证正常后可以不再使用这个临时地址。

#### 部署 cw_aitsm（IT 服务管理中心）

权限中心 4.0 的产品审批走 `cw_aitsm`，紧跟在权限中心升级验收完成后部署，不用等到后面的 SaaS 章节，尽量缩短「提单过渡期」这段权限中心 4.0 产品发起提单会失败的窗口。与继续承接权限中心 3.0 审批的 `bk_itsm` **并存**。`bk_itsm` 是否需要升级见后文「核对 bk_itsm（按需升级）」，这里只提前部署 `cw_aitsm`：

```bash
install -dv $NEW_INSTALL_DIR/saas && cd $NEW_INSTALL_DIR/saas
wget https://share-1252002024.file.myqcloud.com/push_files/cw_aitsm.tgz
sha256sum cw_aitsm.tgz

cd "$NEW_INSTALL_DIR/blueking"
./scripts/setup_bkce7.sh -i cw_aitsm
```

部署完成后确认 `cw_aitsm` 发布成功且 Pod Ready。应用管理员（`bkapp`）和桌面应用仍按原计划留在后面「授权 SaaS 管理员与桌面应用」一节与其他新装/更新的 SaaS 一起批量处理，这里不单独授权；但权限中心 4.0 的系统管理员（`iam4 system`）和应用管理员是两种不同角色、互不替代，确认权限中心已注册 `cw_aitsm` 后要在这里单独补授：

```bash
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system cw_aitsm
```

> **提单过渡期提示：**上面这步部署完成前，权限中心 4.0 产品发起提单会失败，属于预期现象；此期间需要授权时，可临时使用空间管理。部署 `cw_aitsm` 后再验证提单流程。

#### API 网关初始化 ITSM 资源

**作用：**把 API 网关自身的资源同步注册进 ITSM 体系，让网关相关的权限申请单能找到对应的审批流程；`cw_aitsm` 刚部署完就执行这一步，避免网关资源一直没注册导致提单找不到审批流程。

```bash
kubectl -n blueking exec deploy/bk-apigateway-dashboard -c bk-apigateway-dashboard -- python manage.py register_to_itsm
```

> 注：部分版本不一定带这个命令，先确认再执行，不要用 `register_to_bk_notice` 代替。

#### ITSM 导入审批流程

**作用：**在权限中心 4.0（`bk-iam-saas`）侧初始化/导入当前租户的审批流程定义，让权限中心 4.0 产生的提单能对接到刚部署的 `cw_aitsm` 审批模板，不做这一步提单会因为找不到审批流程而失败。

```bash
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- \
  /usr/local/bin/python manage.py init_tenant_approval_process
```


### 升级第三层组件

先单独同步 `bk-gse`，再搬库并升级 `bk-cmdb`；CMDB 验收后单独升级 PaaS（先确认其 IAM V4 开关、后迁移开发者中心权限），最后同步其余第三层组件。旧 `bk-iam`、`bk-iam-saas` 及其搜索组件继续保留 7.2 版本，不随第三层同步。

#### 升级 GSE

```bash
cd "$NEW_INSTALL_DIR/blueking"
helmfile -f base-blueking.yaml.gotmpl -l name=bk-gse sync
```

> **升级 GSE 后、节点管理（nodeman）升级完成前，nodeman 的「安装 Agent/Proxy」功能不可用**：新版 GSE 下线了部分接口（旧版 nodeman 仍依赖这些接口）。这段时间内不要在 nodeman 里执行安装 Agent/Proxy 的操作，等后面「升级节点管理（bk-nodeman）」完成后功能恢复。

#### 升级 PaaS 并迁移开发者中心权限到 IAM V4

参考 [PaaS 从 IAM V3 升级到 IAM V4 操作手册](https://iwiki.woa.com/p/4068858181)。**前置：**权限中心 4.0 已在第二层部署并完成组织、相关系统权限迁移和验收，`bk_paas3` 在 V4 中可用；开发者中心自身的应用用户组不包含在第二层 8 个系统的通用迁移中，必须在升级 PaaS 后单独迁移。这里打开的是 **PaaS 自身**的 IAM V4 接入，API 网关全局 `BK_IAM_V4_ENABLED` 此时仍保持 `"false"`（基础套餐升级完成后再打开）。

> **本节 `migrate_perm_to_iam_v4` 只迁移开发者中心自己产品内部管理的权限**（应用分级管理员、应用用户组及其成员等 PaaS 自己维护的数据），**不会**迁移"在旧版权限中心（V3）入口直接给 `bk_paas3` 授权的权限"——这部分权限前面「升级权限中心 V3 → V4」一节的 8 个系统迁移也不覆盖（`bk_paas3` 本来就不在那 8 个系统里）。换句话说，不管走哪条迁移路径，V3 控制台里手工给 `bk_paas3` 加过的权限都不会自动带到 V4，升级前要让使用方清楚这一点，必要时提前手工在 V4 里重新授权。

> **先核对 `global.bkMonitor.enabled` 这项配置，升级前是 `true` 的话临时改成 `false`。**监控平台在本方案里要等到后面「升级监控平台」一节才升级，这段窗口期该特性可能受影响，需要先关掉，等监控平台升级验收通过后再回到这里改回 `true` 并重新同步（见下文「升级监控平台」一节开头的提示，那边不重复做这一步）：
>
> ```bash
> helm -n blueking get values bk-paas -a -o yaml | yq '.global.bkMonitor.enabled'
> ```
>
> 上面结果为 `true` 时才需要关闭；已经是 `false` 则跳过：
>
> ```bash
> cd "$NEW_INSTALL_DIR/blueking"
> f=environments/default/bkpaas3-custom-values.yaml.gotmpl
> yq -i '.global.bkMonitor.enabled = false' "$f"
> helmfile -f base-blueking.yaml.gotmpl -l name=bk-paas sync
> helm -n blueking get values bk-paas -a -o yaml | yq '.global.bkMonitor.enabled'   # 应为 false
> ```
>
> **这是可选动作，不关闭也能正常使用开发者中心**，只是在监控平台升级完成前，页面上可能会出现类似"查询告警失败: an unexpected error when request bkmonitor apigw"的报错提示，不影响其他功能。

> **升级前提示：监控平台升级前，SaaS 绑定 APM（OpenTelemetry）增强服务可能失败。** 部署绑定了 `otel` 增强服务的 SaaS 时，PaaS 会调用监控平台的网关接口创建资源实例。此时监控平台尚未升级，可能出现以下预期报错：
>
> `步骤 [配置资源实例] 出错了，原因：配置资源实例异常: unable to provision instance for services<otel>`
>
> 如需在监控平台升级前继续部署 SaaS，且允许暂不创建 `otel` 增强服务实例，可临时关闭 PaaS 的 `global.bkOtel.enabled`。该开关与上面的 `global.bkMonitor.enabled` 独立，已关闭则无需重复设置。
>
> ```bash
> (
>   set -euo pipefail
>   umask 077
>   cd "$NEW_INSTALL_DIR/blueking"
>   f=environments/default/bkpaas3-custom-values.yaml.gotmpl
>   [ -f "$f" ] || touch "$f"
>   yq -i '.global.bkOtel.enabled = false' "$f"
> )
> ```
>
> 尚未升级 PaaS 时，关闭后按下文顺序升级；若 PaaS 已升级，则单独重新部署 `bk-paas`，确认开关生效后再重试 SaaS 部署：
>
> ```bash
> (
>   set -euo pipefail
>   cd "$NEW_INSTALL_DIR/blueking"
>   helmfile -f base-blueking.yaml.gotmpl -l name=bk-paas sync
>   helm -n blueking get values bk-paas -a -o yaml | yq '.global.bkOtel.enabled'  # 应为 false
> )
> ```

**1. 升级前核对版本和 IAM V4 配置。**`bkpaas3` 和 `bkpaas-app-operator` 的目标版本均为 `1.8.0-alpha.39`，与当前本地 `environments/default/version.yaml` 一致；参考手册若写其他版本，以实际部署包为准。

本地基础模板将 `iamVersion: v4`、`bkIamV4Url`、`bkPluginsIamMigrateSkip: true` 写在 `apiserver.*`。对照实际目标 Chart 的 values 和模板、覆盖用的 `bkpaas3-custom-values.yaml.gotmpl`，确认 PaaS Web 容器的 `PAAS_BK_IAM_VERSION=v4`（Django 配置 `BK_IAM_VERSION=v4`）、IAM V4 URL 和网关环境 `prod`，同时保留 V3 的 `bkIamUrl`、`bkIamResourceApiUrl` 供迁移读取。目标 Chart 无法取得、迁移命令不可用或配置不能确认时，先停在本步。

**2. 单独升级。**在上述检查通过后先升级 `bkpaas-app-operator`，再升级 `bk-paas`；后续第三层批量命令均排除这两个 release，不重复升级。升级期间请自行关注**本次** `bkpaas3-apiserver-init-data` Job 的执行状态和最终结果；Job 名称带修订号，升级环境中成功执行曾耗时约 9～21 分钟。若仍在运行，等待完成；若失败或超时，先排查原因，不要直接重复 `sync` 或开始权限迁移。

```bash
cd "$NEW_INSTALL_DIR/blueking"
helmfile -f base-blueking.yaml.gotmpl -l name=bkpaas-app-operator sync
helmfile -f base-blueking.yaml.gotmpl -l name=bk-paas sync
```

在正式权限迁移完成前，不把开发者中心对外权限视为已切换完成。

```bash
kubectl -n blueking rollout status deployment/bkpaas3-apiserver-web --timeout=900s
```

以下命令以容器名 `web`、容器工作目录含 `manage.py` 为前提；若实际部署不同，先按目标 Chart 调整执行位置。**Web Deployment 的选择器同时匹配 Web/Worker Pod，不能使用 `kubectl exec deploy/bkpaas3-apiserver-web -c web`**，必须通过组件标签找到实际 Web Pod 并显式执行到该 Pod；后续命令在同一终端沿用 `bkPaasWebPod`。此时监控、日志平台尚未升级并接入 IAM V4，预演和正式迁移均默认加 `--skip-observability-scope`：只暂缓为管理空间配置监控／日志权限范围，**不代表这部分权限已迁移完成**。监控、日志升级后须补迁并对账。**预演可不停服**；日志保存到受限备份目录，查看或分享时注意脱敏：

```bash
# 不依赖前文整体冻结时创建的 $FINAL_BACKUP（新开终端或隔了较久，这个变量很可能已经丢了）；
# PaaS 这步单独在 $BACKUP_ROOT（默认 /data/bak）下维护自己固定的产品目录，不带时间戳，可重复执行不受会话影响。
: "${BACKUP_ROOT:=/data/bak}"
bkPaasBackupDir="$BACKUP_ROOT/paas-iam-v4"
umask 077
mkdir -p "$bkPaasBackupDir"
chmod 700 "$bkPaasBackupDir"
bkPaasWebPod=$(kubectl -n blueking get pods \
  -l app.kubernetes.io/instance=bk-paas,app.kubernetes.io/component=bkpaas3-web \
  -o json | jq -r '[.items[] | select(.status.phase == "Running") |
    select(any(.spec.containers[]; .name == "web")) | .metadata.name] | sort | .[0] // empty')
: "${bkPaasWebPod:?未找到运行中的 PaaS Web Pod}"
bkPaasDryRunLog="$bkPaasBackupDir/dry-run.log"
if kubectl -n blueking exec "pod/$bkPaasWebPod" -c web -- \
  python manage.py migrate_perm_to_iam_v4 --dry-run --skip-observability-scope \
  > "$bkPaasDryRunLog" 2>&1; then
  bkPaasDryRunRc=0
else
  bkPaasDryRunRc=$?
fi
printf 'dry-run 退出码：%s；日志：%s\n' "$bkPaasDryRunRc" "$bkPaasDryRunLog"
test -s "$bkPaasDryRunLog" || printf '警告：dry-run 日志为空\n' >&2
# 定位风险和失败应用；仍须通读日志确认迁移范围。
awk '/没有可用的分级管理员且创建者不可用|无法获取应用.*蓝鲸监控空间|403 Client Error|迁移失败|迁移结束|ERROR|Traceback/ {print NR ":" $0}' "$bkPaasDryRunLog"
tail -n 30 "$bkPaasDryRunLog"
if [ "$bkPaasDryRunRc" -ne 0 ]; then
  printf 'dry-run 退出码非 0；先按下文逐项核对失败应用，不能仅凭提示继续正式迁移。\n' >&2
fi
```

检查 `dry-run.log`：有“没有可用的分级管理员且创建者不可用”时，先核对受影响应用，再决定是否配置 `--fallback-manager`。本阶段因监控和日志尚未完成升级，已默认跳过这两个系统的管理空间权限范围；若仍报“无法获取应用的蓝鲸监控空间”或其他异常，先排查原因，不要把所有失败都归因于未升级。

> **升级环境预演中的已知例外：**每次实际跑出来失败的应用数量和名单不是固定的，必须以**当次** `dry-run.log` 的实际输出为准，不要照抄下面这次的具体应用名。以 2026-12-22 15:04 这次预演为例，日志显示 24 个应用中成功 21 个、失败 3 个，失败的是 `bk_aidev`、`bk_iam_v4`、`bk_nodemgr`，报错都是读取旧 IAM V3 网关 `/api/bk-iam/prod/.../grade_managers/.../members/` 返回 403。这类失败通常是 PaaS 初始化注册的**新增外链应用**；初始化时 PaaS 已启用 IAM V4，权限建立在 V4，旧 V3 不存在需要搬迁的历史应用权限。**仅在逐个核对失败名单里的应用确实没有 V3 历史成员权限、且 V4 中已有对应授权后，才可以把它们在 dry-run 中的旧 V3 读取失败记为预期例外**，不要为了消除报错而盲目配置 `--fallback-manager` 或授予 V3 全局权限。预演退出码即使为 0，也要核对实际"失败 N 个"的明细；退出码非 0 时也不能只因"历史上见过类似失败"就直接当预期例外继续。失败名单里出现了新的、之前没见过的应用，或者同一个应用这次失败原因和历史不一样，都必须先排查清楚再继续；正式迁移后仍要核对成功／失败记录和 V4 实际授权。

**3. 停止 PaaS 业务写入后正式迁移。**安排维护窗口，阻断应用管理操作及后台写任务，但保留用于执行命令的 apiserver-web 容器；确认无并发写入且数据库备份可用。本步骤**不要求为 `/data/iam` 新增 PVC**。`--mapping-file` 使用的是 Web Pod **容器内路径**，不能直接写中控机的 `$bkPaasBackupDir`；迁移结束后（包括报错时），立即从**同一个 Pod**将映射文件复制到中控机 `$bkPaasBackupDir/mapping.json`（即上一步定义的 `$BACKUP_ROOT/paas-iam-v4`，和这段代码不在同一个终端会话时，照上一步重新赋值一次 `bkPaasBackupDir` 即可，不用找回任何历史变量）。该文件是重试时获取原 V3 ID 的依据，备份完成前不要重启或替换该 Pod。

```bash
bkPaasMigrateRc=0
kubectl -n blueking exec "pod/$bkPaasWebPod" -c web -- sh -ec '
  mkdir -p /data/iam
  python manage.py migrate_perm_to_iam_v4 --mapping-file /data/iam/mapping.json --skip-observability-scope
' > "$bkPaasBackupDir/migrate.log" 2>&1 || bkPaasMigrateRc=$?

kubectl -n blueking exec "pod/$bkPaasWebPod" -c web -- \
  cat /data/iam/mapping.json > "$bkPaasBackupDir/mapping.json"
printf '映射文件已备份：%s\n' "$bkPaasBackupDir/mapping.json"

# 连同 /data/iam 整个目录一起打包（含 mapping.json、成功／失败记录等迁移产物），完整留一份现场
kubectl -n blueking exec "pod/$bkPaasWebPod" -c web -- \
  tar czf - -C /data iam > "$bkPaasBackupDir/data-iam.tar.gz"
printf '/data/iam 整目录已打包：%s\n' "$bkPaasBackupDir/data-iam.tar.gz"

printf '正式迁移退出码：%s；日志：%s\n' "$bkPaasMigrateRc" "$bkPaasBackupDir/migrate.log"
```

仅在预演确有需要时，为正式命令追加 `--fallback-manager <现有可用管理员>`；本阶段 `--skip-observability-scope` 为默认选项，不应因为正式迁移成功就将监控／日志权限范围标记为已完成。正式命令结束后（包括报错时），成功／失败记录 `migrate_iam_v4_success_records.json`、`migrate_iam_v4_failed_records.json` 已经包含在上面打包的 `data-iam.tar.gz` 里，不用再单独复制；需要查看时解压该包即可：

```bash
tar xzf "$bkPaasBackupDir/data-iam.tar.gz" -C "$bkPaasBackupDir" \
  iam/migrate_iam_v4_success_records.json iam/migrate_iam_v4_failed_records.json
```

确认 `$bkPaasBackupDir/mapping.json`（即 `$BACKUP_ROOT/paas-iam-v4/mapping.json`）和 `$bkPaasBackupDir/data-iam.tar.gz` 都存在且 `mapping.json` 是有效 JSON；若迁移退出码非 0，先核对日志与失败记录，不恢复业务写入，也不要在丢失映射的情况下重试。

若文件缺失或复制失败，先保留原 Pod 并核查 `/data/iam` 和迁移日志；**不得删除映射文件、清库或换空目录重跑**。重跑前应将备份的映射文件恢复到可用的同一路径，避免丢失旧 V3 ID 对应关系。结合迁移日志和成功／失败记录核对应用及用户组，验证开发者中心登录、权限授权和应用管理；全部通过后恢复业务写入。PaaS 已切 V4 或正式迁移开始后，文末“依赖产品尚未切换”条件下的简化 [IAM V4 回退](#iam-v4-回退) 不再适用。

**4. 迁移产品标签分类。** PaaS 升级及数据库备份完成后，沿用上文选定的 PaaS Web Pod。先预览迁移结果，不修改产品标签：

```bash
: "${bkPaasWebPod:?请先按上文选定运行中的 PaaS Web Pod}"
kubectl -n blueking exec "pod/$bkPaasWebPod" -c web -- \
  python manage.py migrate_product_tags
```

核对预览输出与现有产品标签分类，确认迁移范围及备份可用后，再实际执行；如预览报错或结果不符合预期，先停止，不运行下面的命令：

```bash
kubectl -n blueking exec "pod/$bkPaasWebPod" -c web -- \
  python manage.py migrate_product_tags --dry-run false
```

执行后核对命令结果和产品标签分类，不把预览成功视为正式迁移完成；不要未经核对就重复执行实际迁移。

**5. 为已部署的 SaaS 授予实体管理员权限。**确认 PaaS 权限正式迁移及结果核对完成后、继续第三层其他组件之前，参考单租户部署时的 `bk-admin.sh grant ... bkapp` 授权方式，为 7.2 已部署的配置平台、标准运维、ITSM、消息通知应用，以及前文已部署的 `cw_aitsm` 授权；不要只授权 `bk_notice`，也不要使用会波及业务自建应用的 `ALL`。**仅在 7.2 确实部署过 `bk_flow` 时**，再单独为它授权：

```bash
cd "$NEW_INSTALL_DIR/blueking"
./scripts/bk-admin.sh grant admin bkapp bk_cmdb_saas bk_sops bk_itsm cw_aitsm bk_notice
```

仅在 7.2 已部署流程引擎时，再执行可选授权（应用 code 是 `bk_flow_engine`，不是旧文档里的 `bk_flow`）：

```bash
./scripts/bk-admin.sh grant admin bkapp bk_flow_engine
```

该脚本会先检查每条命令列出的应用是否都存在，再逐个授权；若现网缺少某个必选 SaaS 或 app code 不同，先核实部署清单，不要直接改成 `ALL`。核对实际授权的每个应用管理员输出均包含 `admin`；这里的 `admin` 是实体用户的 `bk_username`，不是虚拟用户的登录名。若授权失败，先排查 PaaS/IAM V4 的权限状态，不继续后续组件同步。`cw_aitsm` 等本轮新增应用此时尚未部署，不在这一批授权；后文 SaaS 章节完成后再统一为已更新及新装的应用授权。

> **PaaS 升级后：暂勿使用「平台管理」的集群相关功能。**「平台管理」是新版开发者中心新增的功能，其中「添加集群」等操作依赖新版容器管理平台（BCS）的网关接口。此时 BCS 尚未升级，先不要使用或验收这些操作；待 [BCS 升级](#升级容器管理平台) 完成并确认相关网关接口可用后，再开放使用。

#### 上传 PaaS Runtimes

对照 7.3 本地部署文档与 7.2 的《上传 PaaS runtimes 到制品库》：原步骤只列了 3 个 Go 和 4 个 Heroku-24 Python 版本，**漏了公共文件 `common`、`uv`、开发框架模板 `pysdk` / `nodesdk` / `gosdk`，以及 Python、pip、Node 和其余 Go 版本的基线清单**。这些文件供 PaaS 自建应用及 `package` 格式源码包构建使用；现有 `image` 格式 SaaS 不依赖全部 runtimes。

这是升级而非重建：沿用 7.2 已上传到制品库 `bkpaas` 项目的资源，不删除、不覆盖已有版本。下面列全 7.3 部署清单中的 Heroku-24 Python 与较新的 Go 版本；**先核对制品库及实际应用需求，只下载并上传缺失版本**，7.2 已上传的同版本不必重复：

```bash
cd "$NEW_INSTALL_DIR/blueking"
for v in 3.11.14 3.11.17 3.12.12 3.12.15 3.13.11 3.13.17 3.14.2 3.14.9 3.15.1; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 python-heroku24=$v
done
for v in 1.23.12 1.24.10 1.24.13 1.25.4 1.25.14 1.26.10 1.27.3; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 go=$v
done
```

如 7.2 阶段未上传完整基线，或还需支持这些语言／版本，则按实际缺口从 7.3 本地部署清单补充下载；**已在制品库的同版本无需重传**。不要为了升级把所有旧版本重新上传一遍：

```bash
# 公共构建文件与三类开发框架模板
bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 common
bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 uv
bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 pysdk
bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 nodesdk
bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 gosdk

# 旧 Python 与 pip（使用旧版构建栈／源码包时按需补）
for v in 2.7.18 3.6.8 3.6.12 3.10.5 3.11.10; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -r paas3-1.6 python=$v
done
for v in 9.0.2 19.1.1 20.0.2 20.1.1 20.2.3 20.2.4 20.3.4; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -r paas3-1.6 pip-whl-py23=$v
done
for v in 21.3.1 22.0.4 22.1.2 22.2.2 22.3.1 23.0.1; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -r paas3-1.6 pip-whl=$v
done

# Node 与旧 Go（实际应用需要且制品库缺失时再补）
for v in 10.10.0 12.16.3 14.16.1 16.16.0 22.23.4 24.22.1 26.12.1; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -r paas3-1.6 node=$v
done
for v in 1.12.17 1.17.10 1.18.6 1.19.1 1.20.14 1.22.3 1.22.12 1.23.8 1.24.2; do
  bkdl-7.2-stable.sh -C ce7/paas-runtimes -ur paas3-1.6 go=$v
done
```

下载成功后，上传本次需要补齐的文件。下面沿用 7.2 的上传循环，它会遍历**新安装目录的** `../paas-runtimes/`；不要指向旧安装目录或把 7.2 的所有文件重新上传。为避免重复上传，请先确认该目录中只放了这次需要补齐的文件，或按需要收窄循环的文件范围。在中控机的 `blueking` 目录执行：

```bash
cd "$NEW_INSTALL_DIR/blueking"
test -d ../paas-runtimes
source <(kubectl get secret -n blueking bkpaas3-apiserver-bkrepo-envs -o json | jq -r '.data.BLOBSTORE_BKREPO_CONFIG|@base64d|gsub(", ";"\n")|gsub("[{}]";"")')
while read filepath; do
  bucket="${filepath#../paas-runtimes/}"
  bucket="${bucket%%/*}"
  remote="/${filepath#../paas-runtimes/*/}"
  remote="${remote%/*}/"
  scripts/bkrepo_tool.sh -u "$USERNAME" -p "$PASSWORD" -P "$PROJECT" -i "$ENDPOINT/generic" -n "$bucket" -X PUT -O -R "$remote" -T "$filepath"
  sleep 1
done < <(find ../paas-runtimes/ -mindepth 2 -type f)
```

> 循环会扫描**新下载目录下的全部文件**；如已在该目录放有旧文件，先自行核对本次需要上传的范围，不要把“目录中有文件”等同于“制品库缺失”。7.2 文档说明，重复上传同名文件可能返回制品库 `251012 Node existed`，此时只对该文件可视为已存在；其他错误仍须排查。上传后到 `bkpaas` 项目的 `bkpaas3-platform-assets` 仓库确认所需路径可见。

#### 升级 Console（桌面）

**PaaS 升级并验收通过后，才能同步 `bk-console`（蓝鲸桌面）**，不要提前。`bk-console` 的迁移 Job 会改动 `open_paas` 库的表结构；如果这时候 PaaS（第三层）还没升级完、仍在用旧版代码访问 `open_paas` 库，旧版 PaaS 的 ORM 和已经被桌面迁移改过的表结构对不上，会直接报 `Unknown column ... in 'field list'`。

```bash
cd "$NEW_INSTALL_DIR/blueking"
helmfile -f base-blueking.yaml.gotmpl -l name=bk-console sync
kubectl -n blueking get pods,jobs | grep bk-console
```

> 从权限中心 V3→V4 升级完成到这里 `bk-console` 真正升级完这段窗口期桌面访问权限中心 4.0 可能受影响，临时直连地址的取法见前文「升级权限中心 V3 → V4」一节末尾；桌面升级完成、验证正常后不再需要那个临时地址。

#### 升级 CMDB（停服后迁移至 MongoDB 7.0）

> **升级前必读：**请先阅读 [【V7.3 重要公告】蓝鲸配置平台（CMDB）接口及数据兼容性变更说明](https://bk.tencent.com/s-mart/community/question/15563)，确认现有接口调用和数据使用是否受影响，再开始升级。

**前置条件：**第二层的权限中心 V4 已部署、组织同步完成，且对 8 个系统的权限迁移已完成分析、写入与校验。CMDB 采用停服、备份、迁移到新库、部署新版的流程；不要手工 `mongorestore` 后再跑 `in-place-upgrade`，也不要在本节重复执行 IAM V3 → V4 权限迁移。

升级 CMDB **之前**，先在新安装目录的 `environments/default/custom.yaml` 中沿用 **7.2 现网实际使用的** CMDB ZooKeeper 账号和密码。下列变量为 7.2 默认值；**如果 7.2 环境自行修改过账密，先手动将两个变量改为现网实际值**，不能用默认值覆盖自定义凭据。这只是填写新版 CMDB 的连接配置，不创建账号、不修改现有密码或 ZooKeeper ACL：

```bash
cd "$NEW_INSTALL_DIR/blueking"
(
  export bkCmdbZkUsername='cc'
  export bkCmdbZkPassword='3.0#bkcc'
  yq -i '.cmdb.zookeeper.username = strenv(bkCmdbZkUsername) |
         .cmdb.zookeeper.password = strenv(bkCmdbZkPassword)' \
    environments/default/custom.yaml
)
```

`bkcmdb-values.yaml.gotmpl` 会将上述两个值传给 `configAndServiceCenter.user` / `password`。`custom.yaml` 含明文凭据，保留原有受限文件权限，避免在命令输出、日志或提交记录中打印其内容。

**升级 CMDB 前，先打开 ESB 调 CMDB 的 JWT 开关并重新部署 API 网关。**`BK_ESB_CC_JWT_ENABLED` 在「配置 ESB 和升级期间的登录兼容」一节是刻意保持关闭的——那时 CMDB 还没配 ESB 公钥，提前打开会让 ESB→CMDB 的调用验签失败。现在要升 CMDB 了，先打开开关、重新部署网关，再配公钥。

> **本节仅在本次确实要升级 CMDB 时执行。**若本次跳过 CMDB（留在 7.2），则 `BK_ESB_CC_JWT_ENABLED` 一直保持关闭，本节和下一节的公钥配置都不做——老版本 CMDB 的 chart 没有 `common.apiServer.jwt.esbPublicKey` 字段，配了也不生效（详见升级事项文档的问题清单 P015）。"只升网关、不升 CMDB"这条路径就是靠保持该开关关闭来保证 ESB→CMDB 调用正常的。

```bash
cd "$NEW_INSTALL_DIR/blueking"

yq -i '
  .bkEsb.extraEnvVars = ((.bkEsb.extraEnvVars // [] |
      map(select(.name != "BK_ESB_CC_JWT_ENABLED"))) +
      [{"name": "BK_ESB_CC_JWT_ENABLED", "value": "true"}])
' environments/default/bkapigateway-custom-values.yaml.gotmpl

# 回读确认已为 "true"
yq '.bkEsb.extraEnvVars[] | select(.name == "BK_ESB_CC_JWT_ENABLED")' \
  environments/default/bkapigateway-custom-values.yaml.gotmpl

# 只重新部署 API 网关，不整批同步
helmfile -f base-blueking.yaml.gotmpl -l name=bk-apigateway sync

# 同步会触发网关的迁移类 Job（名称带 revision 后缀），sync 本身不保证已等到它跑完；
# 取最新一个 bk-apigateway-dashboard-post-migrate-N，显式等它 Complete 再继续
bkApigwPostMigrateJob=$(kubectl -n blueking get jobs -o json | \
  jq -r '.items[] | select(.metadata.name | startswith("bk-apigateway-dashboard-post-migrate-")) |
    [.metadata.creationTimestamp, .metadata.name] | @tsv' | sort | tail -1 | cut -f2)
: "${bkApigwPostMigrateJob:?未找到 bk-apigateway-dashboard-post-migrate Job}"
kubectl -n blueking wait --for=condition=complete "job/$bkApigwPostMigrateJob" --timeout=300s
kubectl -n blueking get job "$bkApigwPostMigrateJob"

kubectl -n blueking rollout status deploy/bk-apigateway-bk-esb --timeout=180s
kubectl -n blueking get pods | grep bk-apigateway-bk-esb
```

确认 ESB Pod 已按新配置重建并 Running，再继续配置公钥。

**升级 CMDB 前配置 ESB 公钥。**上一节已把 `BK_ESB_CC_JWT_ENABLED` 置为 `"true"` 并重新部署网关；这里从现有 ESB 的 `get_api_public_key` 接口读取公钥，恢复公钥中的换行符，**对完整 PEM 内容做 base64 编码**，写入新目录 `bkcmdb-custom-values.yaml.gotmpl` 的 `common.apiServer.jwt.esbPublicKey`。`apiServer.jwt.publicKey` 是 CMDB 网关自己的公钥，**不能拿它替代 ESB 公钥**。使用当前环境 `app_secret.yaml` 中的 `bk_cmdb` 密钥发起 HTTPS 请求，勿把密钥原文写进文档、命令历史或 custom-values；若 HTTPS 不可用，先处理安全访问方式，不直接降级为明文 HTTP 发送凭据：

```bash
(
  set -euo pipefail
  umask 077
  cd "$NEW_INSTALL_DIR/blueking"
  bkDomain=$(yq ea '. as $item ireduce ({}; . * $item) | .domain.bkDomain' \
    environments/default/{values,custom}.yaml)
  bkCmdbSecret=$(yq -r '.appSecret.bk_cmdb' environments/default/app_secret.yaml)
  bkEsbAuth=$(BK_CMDB_SECRET="$bkCmdbSecret" jq -nc \
    '{bk_app_code:"bk_cmdb",bk_app_secret:env.BK_CMDB_SECRET,bk_username:"admin"}')
  unset bkCmdbSecret
  bkEsbPublicKeyB64=$(
    curl -fsS --location --config <(
      BK_ESB_AUTH="$bkEsbAuth" jq -nr \
        '"header = " + (("X-Bkapi-Authorization: " + env.BK_ESB_AUTH) | @json)'
    ) "https://bkapi.${bkDomain}/api/c/compapi/v2/esb/get_api_public_key" |
      jq -er 'if .result == true and .code == 0 then .data.public_key
               else error(.message // "获取 ESB 公钥失败") end' |
      python3 -c 'import sys,base64; pem=sys.stdin.read().replace(chr(92)+"n",chr(10)).strip()+chr(10); assert pem.startswith("-----BEGIN PUBLIC KEY-----"); print(base64.b64encode(pem.encode()).decode())'
  )
  unset bkEsbAuth
  printf '%s' "$bkEsbPublicKeyB64" | base64 -d | openssl pkey -pubin -noout >/dev/null
  bkCmdbCustom="environments/default/bkcmdb-custom-values.yaml.gotmpl"
  if test -s "$bkCmdbCustom"; then
    cp -p "$bkCmdbCustom" "$bkCmdbCustom.bak-$(date +%Y%m%d%H%M%S)"
  fi
  touch "$bkCmdbCustom"
  BK_ESB_PUBLIC_KEY_B64="$bkEsbPublicKeyB64" yq -i \
    '.common.apiServer.jwt.esbPublicKey = strenv(BK_ESB_PUBLIC_KEY_B64)' "$bkCmdbCustom"
  test "$(yq -r '.common.apiServer.jwt.esbPublicKey' "$bkCmdbCustom")" = "$bkEsbPublicKeyB64"
  printf 'CMDB ESB 公钥已写入 custom-values（未输出公钥内容）。\n'
)
```

公钥属于验证材料，应按权限管理并备份 custom-values；上面的配置步骤**不执行 Helm 同步或刷新线上 CMDB**。如果 ESB 接口返回失败、PEM 无法通过 OpenSSL 校验，停止升级并排查，不能写入空值。

顺序如下（MongoDB 7.0 已在前文准备，不重复部署）：

1. 停止旧 CMDB，确认无残留写入。
2. 备份旧 MongoDB 的 CMDB 主库和 watch 库。
3. 确认前文部署的 MongoDB 7.0 就绪、新库尚无业务数据。
4. 用 `copy-to-new-db --full-sync` 将两个旧库迁移并升级到 MongoDB 7.0 的新库。
5. 部署前确认新版 CMDB 启用 IAM 认证／模型注册并指向 V4 网关，再部署、检查 Job 与索引。

**1. 停止 cmdb 服务（后端 + 前端）**

后端迁移期间旧版前端（`bk_cmdb_saas`）如果还在访问旧后端，会和正在搬迁的数据产生读写冲突；两个一起停：

```bash
kubectl -n blueking get deploy -o name | grep cmdb
kubectl -n blueking scale deploy -l app.kubernetes.io/instance=bk-cmdb --replicas=0
kubectl -n bkapp-bk0us0cmdb0us0saas-prod scale deploy/bk0us0cmdb0us0saas-m-web--web --replicas=0
kubectl -n blueking get pods | grep cmdb
kubectl -n bkapp-bk0us0cmdb0us0saas-prod get pods
```

> label 不是 `app.kubernetes.io/instance` 时，按上面 `get deploy -o name` 的输出逐个 `kubectl scale deploy/<name> --replicas=0`。目标是 adminserver / apiserver / authserver / cacheservice 全部归零、`bk_cmdb_saas` 的前端 Pod 也归零，没有残留写入，确认之后再往下走。

**2. 备份 cmdb 数据库**

停机窗口那份最终备份里已经有完整的一份（`$FINAL_BACKUP/mongodb`）。如果之后 cmdb 还有变更（升其他层期间有人访问过），再单独补一次。旧实例的 `mongodump` 不支持 `--nsInclude`，分别按库导出；归档直接写到中控机，不依赖 Pod 内的临时目录：

```bash
(
  set -euo pipefail
  umask 077
  : "${FINAL_BACKUP:?未设置最终备份目录}"
  mkdir -p -m 700 "$FINAL_BACKUP/mongodb"
  bkCmdbBackupDir="$FINAL_BACKUP/mongodb/cmdb-before-upgrade-$(date +%Y%m%d%H%M%S)"
  mkdir -m 700 "$bkCmdbBackupDir"
  for bkCmdbDb in cmdb cmdb_events; do
    kubectl -n blueking exec sts/bk-mongodb -c mongodb -- bash -ec '
      mongodump --db "$1" --gzip --archive \
        --uri "mongodb://root:$MONGODB_ROOT_PASSWORD@$MONGODB_ADVERTISED_HOSTNAME:27017/?replicaSet=$MONGODB_REPLICA_SET_NAME&authSource=admin"
    ' _ "$bkCmdbDb" > "$bkCmdbBackupDir/${bkCmdbDb}.archive.gz"
    test -s "$bkCmdbBackupDir/${bkCmdbDb}.archive.gz"
  done
  sha256sum "$bkCmdbBackupDir/"*.archive.gz > "$bkCmdbBackupDir/SHA256SUMS"
  printf 'CMDB 补充备份目录：%s\n' "$bkCmdbBackupDir"
)
```

**3. 确认 MongoDB 7.0 已就绪**

前文已部署新的 MongoDB 7.0；旧的 4.4 仍保留给 GSE／JOB／bkrepo。本节只核对版本、两实例连通性及目标 `cmdb`、`cmdb_events` 库尚无业务写入，不再次执行 Helmfile 部署或手工恢复。若使用自定义／外部 MongoDB，须确认新旧实例各自可达、数据库名与用户权限，以实际配置替代下面默认的 StatefulSet 和库名。新版 CMDB values 的 `.mongodb7.host_port`、`.mongodb7.rsName`、`.cmdb.mainMongodb`、`.cmdb.watchMongodb` 必须与迁移目标一致。

```bash
kubectl -n blueking get sts bk-mongodb bk-mongodb7
kubectl -n blueking exec sts/bk-mongodb7 -c mongodb -- mongosh --quiet --eval 'db.version()'
# 只显示新库集合数量，不输出凭据；两个库迁移前预期均为 0。
kubectl -n blueking exec sts/bk-mongodb7 -c mongodb -- sh -ec \
  'mongosh --quiet -u root --password "$MONGODB_ROOT_PASSWORD" --authenticationDatabase admin --eval "$1"' \
  _ '["cmdb","cmdb_events"].forEach(function(n){print(n+": "+db.getSiblingDB(n).getCollectionNames().length+" collections")})'
```

> 预期版本是 7.0.x。目标库若已有非本次迁移产生的数据，不要覆盖或重跑全量迁移；先核实数据来源并决定如何处置。上述查询密码会短暂出现在新 Pod 的进程参数中，执行期间限制进程查看权限。

##### 可选：迁移前准备中控机与 MongoDB 网络

本升级环境的中控机能直连两套 MongoDB Pod IP，无需转发；其他中控机不一定在集群网络内，能使用 `kubectl` 也不代表能解析 Service 域名或访问 Pod 网段。**默认不执行本小节**，直接使用下一节的直连命令。单副本实例适用；多副本／外部 MongoDB 须使用中控机可达的实际 primary 地址，不要假定 Pod `-0` 是 primary。

仅在无法直连 Pod IP、但中控机能访问集群 API 时，在**即将执行迁移的同一个终端**运行以下可选准备命令；两路转发只监听本机，无须打开其他终端：

```bash
kubectl -n blueking port-forward --address 127.0.0.1 pod/bk-mongodb-0 27018:27017 >/dev/null 2>&1 &
export bkOldForwardPid=$!
kubectl -n blueking port-forward --address 127.0.0.1 pod/bk-mongodb7-0 27019:27017 >/dev/null 2>&1 &
export bkNewForwardPid=$!
export bkOldMongoHost=127.0.0.1 bkOldMongoPort=27018
export bkNewMongoHost=127.0.0.1 bkNewMongoPort=27019
export bkUsePortForward=1
```

随后**保持当前终端运行迁移步骤**；迁移命令结束或报错时会清理这两路转发。若准备后取消迁移，手动执行 `kill "$bkOldForwardPid" "$bkNewForwardPid"` 清理。若连集群 API 也不可达，先换到能访问集群及旧、新数据库的执行机，不能执行迁移。

##### 4. 使用升级工具将全部 CMDB 数据迁入新库

> **TODO：`tool_ctl` 这个升级工具目前尚未外发。** 外发前需确认该工具的获取方式、是否需要额外下载／合入部署包，并在外发文档中补充说明；本节内容仅适用于已持有该工具的内部环境，不能直接照抄进外发资料。

在中控机执行 `$NEW_INSTALL_DIR/blueking/scripts/tool_ctl`（本环境为 `/root/bkce7.3-install/blueking/scripts/tool_ctl`）。`copy-to-new-db --full-sync` 同时处理主库与 watch 库，必须分别传入旧／新的 URI 和副本集名称；先完成备份、停服和目标空库检查。**该工具是幂等的**：迁移报错时不要跳过问题直接重跑，应先定位并解决报错原因（连接、凭据、磁盘空间等），确认后再重新执行同一条迁移命令即可，不需要额外清理目标库或加参数；报错未解决前不要启动新版 CMDB。默认动态获取 Pod IP 并检查两个端点；执行了上面的可选网络准备时，使用当前终端已配置的 `127.0.0.1` 转发地址。Pod 重建后 IP 可能变化，迁移期间应保持数据库实例稳定。以下库名是默认值，自定义过则以旧 CMDB 和新版 values 的实际库名替换：

```bash
(
  set -euo pipefail
  umask 077
  : "${NEW_INSTALL_DIR:?未设置新安装目录}"
  if [ "${bkUsePortForward:-0}" = 1 ]; then
    : "${bkOldForwardPid:?须先运行可选网络准备步骤}"
    : "${bkNewForwardPid:?须先运行可选网络准备步骤}"
    # 转发已在同一终端的准备小节启动；无论迁移成功或失败，在此清理。
    trap 'kill "$bkOldForwardPid" "$bkNewForwardPid" 2>/dev/null || true' EXIT
  fi
  bkOldMongoHost=${bkOldMongoHost:-$(kubectl -n blueking get pod bk-mongodb-0 -o jsonpath='{.status.podIP}')}
  bkNewMongoHost=${bkNewMongoHost:-$(kubectl -n blueking get pod bk-mongodb7-0 -o jsonpath='{.status.podIP}')}
  bkOldMongoPort=${bkOldMongoPort:-27017}
  bkNewMongoPort=${bkNewMongoPort:-27017}
  : "${bkOldMongoHost:?旧库地址为空}"
  : "${bkNewMongoHost:?新库地址为空}"
  # 两个端点必须都可达；可选转发模式下等待转发就绪，失败则退出并清理。
  for bkAttempt in 1 2 3 4 5; do
    if python3 -c 'import socket,sys; s=socket.create_connection((sys.argv[1],int(sys.argv[2])),3); s.close()' "$bkOldMongoHost" "$bkOldMongoPort" 2>/dev/null &&
       python3 -c 'import socket,sys; s=socket.create_connection((sys.argv[1],int(sys.argv[2])),3); s.close()' "$bkNewMongoHost" "$bkNewMongoPort" 2>/dev/null; then
      break
    fi
    if [ "$bkAttempt" -eq 5 ]; then
      printf '旧库或新库连接失败，请检查网络、Pod 状态及转发权限\n' >&2
      exit 1
    fi
    sleep 1
  done
  # 从各自运行中的 Pod 取凭据和副本集名称；不要从本地默认 values 猜旧库密码。
  bkOldMongoPassword=$(kubectl -n blueking exec sts/bk-mongodb -c mongodb -- sh -c 'printf %s "$MONGODB_ROOT_PASSWORD"')
  bkNewMongoPassword=$(kubectl -n blueking exec sts/bk-mongodb7 -c mongodb -- sh -c 'printf %s "$MONGODB_ROOT_PASSWORD"')
  bkOldRsName=$(kubectl -n blueking exec sts/bk-mongodb -c mongodb -- sh -c 'printf %s "$MONGODB_REPLICA_SET_NAME"')
  bkNewRsName=$(kubectl -n blueking exec sts/bk-mongodb7 -c mongodb -- sh -c 'printf %s "$MONGODB_REPLICA_SET_NAME"')
  : "${bkOldMongoPassword:?旧库凭据为空}"
  : "${bkNewMongoPassword:?新库凭据为空}"
  : "${bkOldRsName:?旧库副本集名为空}"
  : "${bkNewRsName:?新库副本集名为空}"
  # URI 中的特殊字符必须转义；不回显密码或完整 URI。
  bkOldPasswordEscaped=$(bkPassword="$bkOldMongoPassword" python3 -c 'import os, urllib.parse; print(urllib.parse.quote(os.environ["bkPassword"], safe=""))')
  bkNewPasswordEscaped=$(bkPassword="$bkNewMongoPassword" python3 -c 'import os, urllib.parse; print(urllib.parse.quote(os.environ["bkPassword"], safe=""))')
  unset bkOldMongoPassword bkNewMongoPassword

  # 显式捕获退出码再判断：子 shell 已 set -e，直接调用一旦非 0 会立即退出、
  # 看不到明确提示；用 if 承接这一条命令，让 set -e 对它失效，便于先打印退出码再决定是否继续。
  if "$NEW_INSTALL_DIR/blueking/scripts/tool_ctl" migrate-tenant copy-to-new-db --full-sync \
    --old-mongo-uri="mongodb://root:${bkOldPasswordEscaped}@${bkOldMongoHost}:${bkOldMongoPort}/cmdb?authSource=admin&directConnection=true" \
    --old-mongo-rs-name="$bkOldRsName" \
    --mongo-uri="mongodb://root:${bkNewPasswordEscaped}@${bkNewMongoHost}:${bkNewMongoPort}/cmdb?authSource=admin&directConnection=true" \
    --mongo-rs-name="$bkNewRsName" \
    --old-watch-mongo-uri="mongodb://root:${bkOldPasswordEscaped}@${bkOldMongoHost}:${bkOldMongoPort}/cmdb_events?authSource=admin&directConnection=true" \
    --old-watch-mongo-rs-name="$bkOldRsName" \
    --watch-mongo-uri="mongodb://root:${bkNewPasswordEscaped}@${bkNewMongoHost}:${bkNewMongoPort}/cmdb_events?authSource=admin&directConnection=true" \
    --watch-mongo-rs-name="$bkNewRsName"; then
    bkCmdbMigrateRc=0
  else
    bkCmdbMigrateRc=$?
  fi
  printf '迁移工具退出码：%s\n' "$bkCmdbMigrateRc"
  if [ "$bkCmdbMigrateRc" -ne 0 ]; then
    printf '迁移工具退出码非 0，停止——先排查并解决报错原因，再重新执行同一条命令（工具幂等，无需额外清理）；问题解决前不要继续部署新版 CMDB\n' >&2
    exit "$bkCmdbMigrateRc"
  fi
)
```

> `--full-sync` 覆盖旧主库和旧 watch 库的数据迁移；不要再执行手工 `mongorestore` 或 `in-place-upgrade`。工具所在主机必须能连接旧、新 URI 的端点；直连不可达但集群 API 可用时，可在同一终端启用上面的可选转发，迁移期间保持会话运行，不要关闭当前终端。**安全提示：**工具的 URI 参数会短暂出现在中控机进程参数中，限制该主机登录及进程查看权限，不开启 shell `set -x`，日志不要留存含凭据的 URI。外部实例没有上述 Pod 环境变量时，先从其授权凭据管理处获取对应连接信息，再按相同的八个参数执行，切勿套用默认密码。

迁移工具成功退出后，**先只读检查 MongoDB 7.0** 中的 `cmdb` 和 `cmdb_events`，再部署新版 CMDB。命令仅输出库级统计与前 20 个集合名称，不打印业务记录或数据库密码：

```bash
kubectl -n blueking exec sts/bk-mongodb7 -c mongodb -- bash -ec '
  mongosh --quiet -u root --password "$MONGODB_ROOT_PASSWORD" \
    --authenticationDatabase admin --eval "$1"
' _ '
  for (const name of ["cmdb", "cmdb_events"]) {
    const current = db.getSiblingDB(name);
    const stats = current.stats();
    const names = current.getCollectionNames().sort();
    print(JSON.stringify({database: name, collections: stats.collections,
      documents: stats.objects, dataSizeBytes: stats.dataSize, indexes: stats.indexes}));
    print("sampleCollections: " + names.slice(0, 20).join(", "));
    if (name === "cmdb" && stats.collections === 0) {
      throw new Error("cmdb 主库无集合，停止部署并排查迁移结果");
    }
  }
'
```

将两个库的集合数和文档数与迁移前旧库／备份统计对照；数据结构转换可能使新旧集合名及数量不同，**库中有数据不等于迁移完整**。`cmdb_events` 若旧库原本为空，迁移后为空可以是正常情况；旧库非空而目标库异常为空、工具报错或统计差异无法解释时，先停止部署并排查，不要直接重跑全量迁移。查询密码虽不回显，仍会短暂出现在 Pod 内 `mongosh` 进程参数中，按前述要求限制进程查看权限。

##### 5. 启用 CMDB 的 IAM V4 接入并部署新版

**第一次 sync 前：打开 CMDB 升级期间的 IAM V3 回调兼容服务开关，并临时关掉 `iam.job.enabled`。** `cmdb.iamv3server.enabled` 写在 `environments/default/custom.yaml`，打开后 `bk-cmdb-iamv3server` 会随本次 CMDB sync 一起部署，在升级窗口期顶替旧版 authserver 接收 IAM V3 回调，供旧版 bscp 等尚未升级的产品继续使用。

`iam.job.enabled` 不要直接改 `bkcmdb-values.yaml.gotmpl`（这是默认值模板，开头有裸的 Go 模板变量赋值，不是合法 YAML，`yq` 解析不了）；改**同一个 release 里排在最后、会覆盖默认值的 `bkcmdb-custom-values.yaml.gotmpl`**，这个文件是纯 YAML，`yq` 可以直接读写：

```bash
cd "$NEW_INSTALL_DIR/blueking"
# 部署前打开 IAM V3 回调兼容服务开关
yq -i '.cmdb.iamv3server.enabled = true' environments/default/custom.yaml
yq '.cmdb.iamv3server.enabled' environments/default/custom.yaml   # 应为 true

# 第一次 sync 先关掉权限模型注册 Job
yq -i '.iam.job.enabled = false' environments/default/bkcmdb-custom-values.yaml.gotmpl
yq '.iam' environments/default/bkcmdb-custom-values.yaml.gotmpl
```

```bash
cd "$NEW_INSTALL_DIR/blueking"
helmfile -f base-blueking.yaml.gotmpl -l name=bk-cmdb sync
kubectl -n blueking get pods,jobs
kubectl -n blueking rollout status deploy/bk-cmdb-iamv3server --timeout=180s
```

`bk-cmdb-iamv3server` Ready 后，按本节末尾「升级期间的 IAM V3 回调兼容服务」把 IAM V3 回调地址切到该服务。

**sync 成功后，再重启一次除 adminserver 外的其余 CMDB 服务。** 本次 sync 滚动更新时，其它服务（apiserver、authserver、cacheservice、coreservice 等）很可能比 adminserver 先启动完成；它们从 ZooKeeper 读取的还是 adminserver 更新前写入的旧配置，第一次启动起来的进程里配置是过期的。等 adminserver 和其余 Deployment 都 Ready 后，再统一重启一遍非 adminserver 的服务，确保全部读到的是这次 sync 写入的新配置：

```bash
kubectl -n blueking get deploy -l app.kubernetes.io/instance=bk-cmdb --no-headers -o custom-columns=:metadata.name |
  grep -v '\-adminserver$' |
  xargs -r -n1 -I{} kubectl -n blueking rollout restart deploy/{}

kubectl -n blueking get deploy -l app.kubernetes.io/instance=bk-cmdb --no-headers -o custom-columns=:metadata.name |
  grep -v '\-adminserver$' |
  xargs -r -n1 -I{} kubectl -n blueking rollout status deploy/{} --timeout=180s
```

> 用标签选出全部 CMDB Deployment 再排除 `adminserver`，不写死具体服务名清单——不同 Chart 版本/部署形态启用的子服务可能不完全一致（比如是否启用 `cloudserver`、`synchronizeserver` 还是 `syncserver`）。adminserver 本身不用重启，它就是配置的来源。

等待 CMDB 的数据库迁移、`auth-register` 和启用时的 `migrate-dataid` Job 成功，所有 Deployment Ready；核对 `cc_*` 到 `default_*` 的数据、模型与实例数量，验证页面、API 和 IAM V4 鉴权。旧 IAM V3 → V4 的权限迁移已在第二层完成，这里不重复执行。

> `auth-register` 提示找不到管理员账号时，先回到用户管理 V3 校验，确认 `admin` 已导入；不要直接重跑数据迁移工具。

**CMDB 后端 sync 成功后，立即在这里升级 `bk_cmdb_saas`，不要等到后面的「升级 SaaS」章节再处理。** `bk_cmdb_saas` 是 CMDB 的 Web 前端，7.2 的旧版前端会一直运行到升级被处理为止；只升级了后端、前端还没跟上的这段时间窗口里，访问 CC 页面（如 `https://cmdb.x.bktencent.com/#/business/index`）会报错——新后端的接口行为和旧前端预期的不一致：

```bash
cd "$NEW_INSTALL_DIR/blueking"
./scripts/setup_bkce7.sh -i bk_cmdb_saas -f
```

确认新版前端跑起来后，再继续下面"验证页面、API 和 IAM V4 鉴权"的检查。「升级 SaaS」章节的[更新配置平台 saas](#更新配置平台-saas)一节不再重复执行这条命令，只在那里留一句指回本节的说明。

确认权限中心已注册 `bk_cmdb` 后，为平台管理员补授 `bk_cmdb` 的系统管理员角色（`bk_cmdb_saas` 使用后台已注册的系统 `bk_cmdb`，没有独立的 `bk_cmdb_saas` 权限系统；后面「打开 API 网关的 IAM V4 开关」处基础套餐合并授权里也会再次授权 `bk_cmdb`，命令可重复执行，不会覆盖已有管理员）：

```bash
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system bk_cmdb
```

> **CMDB 迁移完的角色数可能超过 `bkiam-v4-values.yaml.gotmpl` 里 `systemOverrides.bk_cmdb.maxRoleCount` 的限制（部署脚本默认是 500）。** 如果 CC 的接口日志出现类似 `code: INVALID_ARGUMENT, msg: the number of roles in system should not be more than 500` 的报错，先到权限中心 4.0 用的 MySQL 里查一下 `bk_cmdb` 迁移后在 IAM V4 库里实际的角色数：
>
> ```bash
> kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -c \
>   'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -N -e "select count(1) from \`bk_iam_v4\`.\`role\` where system_id='"'"'bk_cmdb'"'"';"'
> ```
>
> 确认实际角色数确实超过（或接近）当前限制后，按需调大 `maxRoleCount`（不要盲目调到一个固定值，依据查到的实际数量留出余量）。**不要改 `bkiam-v4-values.yaml.gotmpl`**——这是部署包自带的默认值模板，开头有裸的 Go 模板变量赋值，本身不是合法 YAML，`yq` 直接解析会报 `did not find expected node content`；应该改**同一个 release 的 `bkiam-v4-custom-values.yaml.gotmpl`**（在 `base-blueking.yaml.gotmpl` 里排在 `bk-iam-v4` 的 `values:` 列表最后、会覆盖默认值），这个文件是纯 YAML，`yq` 可以直接读写，改完重新部署 `bk-iam-v4`：
>
> ```bash
> cd "$NEW_INSTALL_DIR/blueking"
> touch environments/default/bkiam-v4-custom-values.yaml.gotmpl
> chmod 600 environments/default/bkiam-v4-custom-values.yaml.gotmpl
> yq -i '."bk-iam".systemOverrides.bk_cmdb.maxRoleCount = 1000' \
>   environments/default/bkiam-v4-custom-values.yaml.gotmpl
> yq '."bk-iam".systemOverrides.bk_cmdb' environments/default/bkiam-v4-custom-values.yaml.gotmpl
> helmfile -f base-blueking.yaml.gotmpl -l name=bk-iam-v4 sync
> ```
>
> Helm 的 values 合并按 key 递归合并，这里只写了 `maxRoleCount` 一个叶子字段，不会把默认值模板里同级的 `maxActionCount`／`maxResourceTypeCount` 覆盖掉。

部署后直接在 CMDB AdminServer Pod 内刷新 DB 索引（属于本步验收，不是重复搬库）：

```bash
kubectl -n blueking exec deploy/bk-cmdb-adminserver -c adminserver -- \
  curl -fsS -X POST -H 'Content-Type: application/json' \
    -H 'X-Bk-Tenant-Id: default' -H 'X-Bkcmdb-User: migrate' \
    http://bk-cmdb-admin:80/migrate/v3/migrate/sync/db/index
```

检查接口返回结果，确认索引刷新成功；若返回失败，先查看 AdminServer 日志，不要重复执行 CMDB 数据搬迁。

**部署确认成功后，把 `iam.job.enabled` 改回 `true` 并再 sync 一遍**，跑一次权限模型注册 Job：

```bash
cd "$NEW_INSTALL_DIR/blueking"
yq -i '.iam.job.enabled = true' environments/default/bkcmdb-custom-values.yaml.gotmpl
yq '.iam' environments/default/bkcmdb-custom-values.yaml.gotmpl

helmfile -f base-blueking.yaml.gotmpl -l name=bk-cmdb sync
kubectl -n blueking get pods,jobs
```

`iam.job.enabled` 重新打开后，确认 `bk-cmdb-auth-register-<revision>` 这个 Job 跑成 `Complete`，再继续后面的验证；`auth-register` 的排查提示见上文。

同样要等 adminserver 和其余 Deployment 都 Ready，再重启一遍非 adminserver 的服务（命令同上文），确保鉴权开关生效后读到的是最新配置。

> **背景：IAM V4 + CMDB 升级后，旧版 bscp 中与业务相关的功能会报错，直到 bscp 升级到新版本。**
>
> - **原因：**旧版 bscp 仍使用 IAM V3，由 IAM V3 回调 CMDB 获取业务（`biz`）资源信息（`/auth/v3/find/resource`，`method=fetch_instance_info`）。CMDB 切换到 IAM V4 后，只接受来自 IAM V4 的回调，对 V3 的回调返回 401，因此 V3 无法再取到业务信息。新版本 bscp 自行查询权限，不再依赖 IAM 回调 CMDB，升级后恢复。
> - **典型报错：**页面请求提示 `获取权限失败, err: rpc error: code = Unknown desc: gen apply url: response body.code: 1902201, message:API authentication information registered in the access system is illegal: bk_cmdb's API response body.code is 401, body.message=request not from iam! ... [POST /auth/v3/find/resource body.data.method=fetch_instance_info](system_id=bk_cmdb, resource_type_id=biz) ... (RESOURCE_PROVIDER_UNAUTHORIZED)`。
> - **本方案处理：**部署 CMDB 时已启用 IAM V3 回调兼容服务，并按本节末尾「升级期间的 IAM V3 回调兼容服务」把回调地址切到该服务，旧版 bscp（以及其他尚未升级、仍依赖 V3 协议回调的产品）在升级窗口期可继续正常使用。若 bscp 升级完成前仍出现该报错，先检查 `bk-cmdb-iamv3server` 是否 Ready、回调地址是否已切到 `http://bk-cmdb-iamv3`，不要以该报错为由回滚 CMDB 或 IAM V4。bscp 升级后，再验证业务列表和权限申请链接能正常生成。
> - **若未启用兼容服务：**升级 IAM V4 和 CMDB 之后、bscp 升级之前，bscp 中查询业务、依赖业务权限的功能不可用或报错；这不是 CMDB 或 IAM V4 升级失败，不需要排查或回退。

> **升级期间的 IAM V3 回调兼容服务（`bk-cmdb-iamv3server`）。** 部署 CMDB 前已把 `cmdb.iamv3server.enabled` 置为 `true`（见本节开头），该服务已随 CMDB 一起部署，在升级窗口期顶替旧版 authserver 接收 IAM V3 回调。
>
> 确认 `bk-cmdb-iamv3server` Pod Ready 后，进 `bk-cmdb-apiserver` 容器执行，把 IAM V3 回调地址切到这个兼容服务：
>
> ```bash
> kubectl -n blueking exec deploy/bk-cmdb-apiserver -c apiserver -- \
>   curl -s -X PUT "http://bk-cmdb-iamv3/update/callback_host" \
>   -H "Content-Type: application/json" \
>   -d '{"host":"http://bk-cmdb-iamv3"}'
> ```
>
> 返回 `{"result":true,...}` 即成功。**所有产品升级完成后**，把回调地址改回旧版 authserver（Service 名 `bk-cmdb-auth`），再关闭开关、把 `iamv3server` 的副本数调为 0（不要直接删除这个 Deployment，方便下次需要时重新启用）：
>
> ```bash
> kubectl -n blueking exec deploy/bk-cmdb-apiserver -c apiserver -- \
>   curl -s -X PUT "http://bk-cmdb-iamv3/update/callback_host" \
>   -H "Content-Type: application/json" \
>   -d '{"host":"http://bk-cmdb-auth.blueking.svc.cluster.local"}'
>
> cd "$NEW_INSTALL_DIR/blueking"
> yq -i '.cmdb.iamv3server.enabled = false' environments/default/custom.yaml
> kubectl -n blueking scale deploy/bk-cmdb-iamv3server --replicas=0
> ```

> **本节升级遇到问题需要撤销时，按 [CMDB 回退](#cmdb-回退) 操作**，不要只回滚 Chart 或只清一部分数据——CMDB 的前端、后端、mongodb7 迁移数据、API 网关 ESB JWT 开关要按该节给出的顺序一起处理。

#### 其他组件升级

GSE、CMDB 和 PaaS（含 App Operator）已单独处理；保持旧 IAM V3 相关 release 不变，仅同步第三层剩余组件：

```bash
helmfile -f base-blueking.yaml.gotmpl \
  -l seq=third,name!=bk-gse,name!=bk-cmdb,name!=bk-paas,name!=bkpaas-app-operator,name!=bk-iam-saas,name!=bk-iam-search-engine sync
```

> 服务配置中心（`bk-bscp`）不在上面这条 `seq=third` 批量命令范围内（它用独立的 `06-bkbscp.yaml.gotmpl`），作为可选升级项单独放在后文 [可选：升级服务配置中心（bk-bscp）](#可选升级服务配置中心bk-bscp)。

### 升级第四层组件

作业平台的配置加密（`bk-job-0.7.4-beta.4`）与网关证书（`bk-job-0.7.5-beta.3`）都应在 7.2 阶段完成。升级前按上文「注意：7.2 升级过程中有配置与凭证更新」逐项自查；漏配时先在 7.2 环境补齐，再继续 7.3 升级。

如未配置并更新至新版本，服务会出现 `Unable to calculate signature using RSA PrivateKey. Could not sign data` 报错，影响正常运行。

> **JOB 消息通知渠道说明：**升级后的 JOB 可通过 `cmsi.apiType` 单独选择 CMSI 的对接方式：`apigw` 或 `esb`（在 `bkjob-custom-values.yaml.gotmpl` 的 `cmsi` 下设置 `apiType: apigw` 或 `apiType: esb`）。此选项只选择 CMSI 接口类型，不要求其他接口一起改为 ESB。若选 `apigw`，先确认前文独立部署的 `bk-cmsi` 及其网关已就绪；在该组件尚未部署的过渡期，可按需继续走旧 ESB CMSI。若选 `esb`，只需配置该开关即可。ESB CMSI 是否迁往 `bk-cmsi` 为可选动作，待新渠道验收后再切换。

**升级作业平台前，先开启 ESB 兼容开关。** 将 `bkjob-custom-values.yaml.gotmpl` 顶层的 `bkEsbEnabled` 设为 `true`，让尚未切换到 API 网关的其他产品继续调用作业平台的 ESB 接口。此开关与上面的 `cmsi.apiType` 无关。

```bash
cd "$NEW_INSTALL_DIR/blueking"
yq -i '.bkEsbEnabled = true' environments/default/bkjob-custom-values.yaml.gotmpl
yq '.bkEsbEnabled' environments/default/bkjob-custom-values.yaml.gotmpl  # 应为 true
```

确认输出为 `true` 后，再执行升级：

```bash
helmfile -f base-blueking.yaml.gotmpl -l seq=fourth sync
kubectl -n blueking get pods,jobs
```

确认作业平台升级成功、IAM V4 中已注册系统 `bk_job` 后，为平台管理员授予该系统的管理员角色：

```bash
source "$HOME/.config/blueking/env.sh" &&
  bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system bk_job
```

### 升级第五层组件：节点管理（bk-nodeman）

只升级现有的 `bk-nodeman`。保留它与节点管理3.0（bk-nodemgr）并行运行；`bk_job`、`bk_nodeman` 的桌面图标已在 7.2 注册，不重复添加。并行期间保留节点管理（bk-nodeman）的前端和 SaaS 服务；节点管理3.0部署并完成迁移后，再下线 2.x 的前端和 SaaS 流量，只保留后端供监控平台调用，见下文「迁移后调整三」。

#### 升级前：继承 7.2 的 Agent 运行／数据目录

7.3 的 `bknodeman-values.yaml.gotmpl` 把 Linux 的 `bkAppGseAgentRunDir`、`bkAppGseAgentDataDir` 改为 `/usr/local/gse/plugins/{run,data}`，Windows 的 `bkAppGseWinAgentRunDir`、`bkAppGseWinAgentDataDir` 改为 `C:\\gse\\plugins\\{run,data}`。对既有节点的升级不要直接套用这些新默认值：从 **7.2 基础 values 与可选的 7.2 custom-values 合并后**提取四个生效目录（custom 优先），写入 7.3 的 `bknodeman-custom-values.yaml.gotmpl`，保留其中已有的业务集 ID 和其他自定义字段。旧 custom-values 不存在时使用旧基础 values；任一目录为空则停止，不猜测默认路径。命令只改 7.3 的 custom-values，不修改旧目录或节点上的 Agent 文件。

```bash
(
  set -euo pipefail
  cd "$NEW_INSTALL_DIR/blueking"
  oldNmDir="$OLD_INSTALL_DIR/blueking/environments/default"
  oldNmCustom="$oldNmDir/bknodeman-custom-values.yaml.gotmpl"
  newNmCustom="environments/default/bknodeman-custom-values.yaml.gotmpl"

  # 合并 7.2 基础与自定义 values；旧 custom 不存在时只读基础 values。
  oldNmDirs=$(
    {
      ./scripts/parse_gotmpl.sh "$oldNmDir/bknodeman-values.yaml.gotmpl"
      if [ -f "$oldNmCustom" ]; then
        printf '\n---\n'
        ./scripts/parse_gotmpl.sh "$oldNmCustom"
      fi
    } | yq ea -o=json -I=0 '
      (. as $item ireduce ({}; . * $item)).config |
      with_entries(select(.key | test("^bkAppGse(Win)?Agent(Run|Data)Dir$")))' -
  )
  # 四项缺失或为空时不写入新 values。
  printf '%s' "$oldNmDirs" | jq -e 'length == 4 and all(.[]; type == "string" and length > 0)' >/dev/null
  cp -p "$newNmCustom" "$newNmCustom.bak-$(date +%Y%m%d%H%M%S)"
  NM_DIRS="$oldNmDirs" yq -i '
    .config = ((.config // {}) * (strenv(NM_DIRS) | from_json)) |
    .config style="" |
    .config |= with_entries(.key style="")
  ' "$newNmCustom"
)
```

> 写入后 `.config` 会展开为多行 YAML，四个目录的键名不加双引号；Windows 路径通过 YAML → JSON → YAML 传递，不用手工处理反斜杠转义。若 7.2 还有其他环境覆盖文件，应先确认旧环境最终生效的四项目录。

#### 升级前：启用节点管理（bk-nodeman） Ingress 和 SaaS

7.3 的 `bknodeman-values.yaml.gotmpl` 默认将 `ingress.enabled` 和 `saas.enabled` 设为 `false`。升级现有节点管理（bk-nodeman）前，在同一个 `bknodeman-custom-values.yaml.gotmpl` 中将两项设为布尔值 `true`，保留前面继承的 Agent 目录等配置。这两项只在与节点管理3.0（bk-nodemgr）并行期间需要，节点管理3.0迁移完成后要回退，见「迁移后调整三」：

```bash
cd "$NEW_INSTALL_DIR/blueking"
yq -i '.ingress.enabled = true | .saas.enabled = true' \
  environments/default/bknodeman-custom-values.yaml.gotmpl
```

#### 升级节点管理（bk-nodeman）

完成上述目录继承及 Ingress、SaaS 配置后，再单独执行升级：

```bash
cd "$NEW_INSTALL_DIR/blueking"
helmfile -f base-blueking.yaml.gotmpl -l name=bk-nodeman sync
```


### 部署节点管理3.0（bk-nodemgr）

`bk-nodemgr` 是新增 release，不用 `seq=fifth` 一起同步。先按[补齐新增组件的数据库](#补齐新增组件的数据库)确认 `externalMongodb` 指向准备好的 MongoDB 7.0 实例（默认库名 `bknodemgr`）。**首次部署前**，还要从现有 `bk-nodeman` release 的生效 values 继承 Linux/Windows Agent 安装、日志及 Plugin 运行／数据目录；之后再配置 GSE 消息槽与默认直连管控单元，最后执行 `bk-nodemgr sync`。直连地址应是目标 Agent 实际可达的 GSE 接入地址；下面的取值适用于默认部署拓扑。

#### 首次部署前：继承现有节点管理（bk-nodeman）的 GSE 目录

先查看八项目录的实际取值（`-a` 包含 Chart 默认值和现网覆盖值）：

```bash
helm -n blueking get values bk-nodeman -a -o yaml | \
  yq '.config | with_entries(select(.key | test("^bkAppGse(Win)?Agent(Home|LogDir|RunDir|DataDir)$")))' -
```

7.3 的 `bk-nodemgr` **不识别**旧 `config.bkAppGse*` 键。对应关系为：按本例旧 Linux/Windows `AgentHome` `/usr/local/gse` / `C:\gse`，新组件需在 `backend.config.gseDeployConfs` 各系统项的 `baseDeployDir` 配置其上一级 `/usr/local/` / `C:\`（组件会自行追加 `gse`）；旧 `AgentLogDir` 对应 `custom.logDir`；旧 `AgentRunDir`、`AgentDataDir` 在节点管理（bk-nodeman）模板中实际标为 **Plugin** 运行／数据目录，对应 `pluginCustom.v2RunDir`、`pluginCustom.v2DataDir`，供 2.x 插件兼容安装使用，**并不是**新组件独立的 Agent Run/Data 字段。

在新安装目录执行下面的配置写入（使用 **mikefarah/yq v4.30.6**）。Helm 会整体替换数组，因此优先沿用 custom-values 中的完整 `gseDeployConfs` 列表；没有列表时才读取 7.3 基础模板。写入前从 `values.yaml` 和 `custom.yaml` 读取合并后的 `gse.env`（`custom.yaml` 优先，未配置时用 `gse`），将列表中的 `{{ $gseEnv }}` 替换成实际值，不在生成的 custom-values 中定义模板变量。八项目录缺失、为空或 `AgentHome` 未以 `/gse`、`\gse` 结尾时停止，不猜目录；Linux 的校验 `endswith("/gse")` 中斜杠前不能多一个空格。

```bash
(
  set -euo pipefail
  cd "$NEW_INSTALL_DIR/blueking"
  nmCustom=environments/default/bknodemgr-custom-values.yaml.gotmpl
  nmDirs=$(helm -n blueking get values bk-nodeman -a -o yaml | \
    yq -o=json -I=0 '.config | with_entries(select(.key | test("^bkAppGse(Win)?Agent(Home|LogDir|RunDir|DataDir)$")))' -)
  printf '%s' "$nmDirs" | jq -e '
    length == 8 and all(.[]; type == "string" and length > 0) and
    (.bkAppGseAgentHome | endswith("/gse")) and
    (.bkAppGseWinAgentHome | endswith("\\gse"))
  ' >/dev/null

  # 只修正盘符路径里实际重复的反斜杠；不改日志目录或 UNC 路径。
  nmDirs=$(printf '%s' "$nmDirs" | jq -ce '
    def normalize_drive_path:
      if test("^[A-Za-z]:\\\\") then gsub("\\\\+"; "\\") else . end;
    .bkAppGseWinAgentHome |= normalize_drive_path |
    .bkAppGseWinAgentRunDir |= normalize_drive_path |
    .bkAppGseWinAgentDataDir |= normalize_drive_path
  ')

  nmEnvValues=(environments/default/values.yaml)
  if [ -f environments/default/custom.yaml ]; then
    nmEnvValues+=(environments/default/custom.yaml)
  fi
  nmGseEnv=$(yq ea -o=json -I=0 '. as $item ireduce ({}; . * $item) | .gse.env' "${nmEnvValues[@]}" | \
    jq -er 'if . == null then "gse" else strings | select(length > 0) end')

  nmDeployConfs=null
  if [ -s "$nmCustom" ]; then
    nmDeployConfs=$(yq -o=json -I=0 '.backend.config.gseDeployConfs' "$nmCustom")
  fi
  if [ "$nmDeployConfs" = null ]; then
    nmDeployConfs=$(./scripts/parse_gotmpl.sh environments/default/bknodemgr-values.yaml.gotmpl | \
      yq -o=json -I=0 '.backend.config.gseDeployConfs' -)
  fi
  # 只替换列表中的字符串值，保留 Windows 路径里的反斜杠。
  nmDeployConfs=$(printf '%s' "$nmDeployConfs" | jq -ce --arg gseEnv "$nmGseEnv" '
    if type != "array" or length == 0 then error("gseDeployConfs 不是非空列表")
    else walk(if type == "string" then gsub("\\{\\{\\s*\\$gseEnv\\s*\\}\\}"; $gseEnv) else . end) end
  ')

  if [ -f "$nmCustom" ]; then
    cp -p "$nmCustom" "$nmCustom.bak-$(date +%Y%m%d%H%M%S)"
  else
    touch "$nmCustom"
  fi
  NM_DIRS="$nmDirs" NM_DEPLOY_CONFS="$nmDeployConfs" yq -i '
    (strenv(NM_DIRS) | from_json) as $d |
    .backend.config.gseDeployConfs = (strenv(NM_DEPLOY_CONFS) | from_json) |
    del(.backend.config.gseDeployConfs[].custom.eventDataIDs) |
    (.backend.config.gseDeployConfs[].custom.zoneID) = "test" |
    (.backend.config.gseDeployConfs[].custom.cityID) = "test" |
    (.backend.config.gseDeployConfs[] | select(.generation == 2 and .osType == "linux")) |= (
      .baseDeployDir = ($d.bkAppGseAgentHome | sub("gse$"; "")) |
      .custom.logDir = $d.bkAppGseAgentLogDir |
      .pluginCustom.v2RunDir = $d.bkAppGseAgentRunDir |
      .pluginCustom.v2DataDir = $d.bkAppGseAgentDataDir
    ) |
    (.backend.config.gseDeployConfs[] | select(.generation == 2 and .osType == "windows")) |= (
      .baseDeployDir = ($d.bkAppGseWinAgentHome | sub("gse$"; "")) |
      .custom.logDir = $d.bkAppGseWinAgentLogDir |
      .pluginCustom.v2RunDir = $d.bkAppGseWinAgentRunDir |
      .pluginCustom.v2DataDir = $d.bkAppGseWinAgentDataDir
    ) |
    .backend style="" |
    .backend.config style="" |
    with(.backend.config.gseDeployConfs; ... style="") |
    (.backend.config.gseDeployConfs[] | select(.generation == 2 and .osType == "windows") | .baseDeployDir) style="double" |
    (.backend.config.gseDeployConfs[] | select(.generation == 2 and .osType == "windows") | .custom.logDir) style="double" |
    (.backend.config.gseDeployConfs[] | select(.generation == 2 and .osType == "windows") | .pluginCustom.v2RunDir) style="double" |
    (.backend.config.gseDeployConfs[] | select(.generation == 2 and .osType == "windows") | .pluginCustom.v2DataDir) style="double"
  ' "$nmCustom"
  chmod 600 "$nmCustom"
)
```

命令会解析 `gseDeployConfs` 中的 `{{ $gseEnv }}`（包括已有列表中的残留占位符），并移除各系统项的 `custom.eventDataIDs`。Linux、Windows、Darwin 各项的 `custom.zoneID`、`custom.cityID` 仍设为 `test`。已经写成实际值的路径不会因调整 `gse.env` 而自动改写；其余配置保持不变。`with(...; ... style="")` 将 `gseDeployConfs` 及子项（包括键名）写为展开的多行 YAML，不留下 `{...}` 或带引号的键；随后仅将 Windows 项的 `baseDeployDir`、`custom.logDir`、`pluginCustom.v2RunDir` 和 `pluginCustom.v2DataDir` **字符串值**设为 YAML 双引号样式，键名仍不加引号。Windows 路径中的反斜杠由 yq 在双引号里自动转义；`.backend` 和 `.backend.config` 也设为块格式。基础 Chart 模板不改。

按上面示例期望目录，写入后的 Linux 项应为 `baseDeployDir: /usr/local/`、`custom.logDir: /var/log/gse`、`pluginCustom.v2RunDir: /var/run/gse`、`pluginCustom.v2DataDir: /var/lib/gse`；Windows 项应为 `baseDeployDir: "C:\\"`、`custom.logDir: "C:\\gse\\logs"`、`pluginCustom.v2RunDir: "C:\\gse\\data"`、`pluginCustom.v2DataDir: "C:\\gse\\data"`（示例按单个实际反斜杠显示为双引号 YAML）。Windows 路径由 YAML → JSON → YAML 转换，不要手工增加反斜杠；同时保留原列表的 `baseWorkDir`、`manualScriptPath`、IPC 等配置及 Darwin 条目。现场若有额外覆盖文件，先以最终生效的 values 为准核对。**Windows 路径纠正：**写入前会把 `baseDeployDir`、`pluginCustom.v2RunDir`、`pluginCustom.v2DataDir` 对应旧配置中盘符路径的连续反斜杠合并为单个；`custom.logDir` 和 UNC 网络路径不做此处理。双引号 YAML 中，实际路径 `C:\gse\data` 应写为 `"C:\\gse\\data"`，而不是 `"C:\\\\gse\\\\data"`。

#### 配置消息槽及默认直连管控单元

直接用 `yq` 读取上一步生成的 `bknodemgr-custom-values.yaml.gotmpl`（纯 YAML），不要先用 `parse_gotmpl.sh` 转换，以免带反斜杠的 Windows 路径被误判为非法转义。已有有效的 `slot_id` 和 `token` 时直接复用；原文件无法解析或消息槽配置不完整时停止，只有两项均未配置时才发起注册。

如果之前已发起注册，但没有确认结果写入，先核对 GSE 中的注册结果，**不要直接重跑注册**。下列命令不会打印 token。

```bash
# 不使用子 Shell：成功后 BK_GSE_SLOT_ID/BK_GSE_SLOT_TOKEN 留在当前 Shell。
configure_nodemgr_slot() {
  local -
  set +x
  set -uo pipefail
  local nmCustom nmSlot slotState slotResponse slotInfo slotID slotToken
  if [ -z "${NEW_INSTALL_DIR:-}" ]; then printf '%s\n' '未设置 NEW_INSTALL_DIR' >&2; return 1; fi
  cd "$NEW_INSTALL_DIR/blueking" || return 1
  nmCustom=environments/default/bknodemgr-custom-values.yaml.gotmpl
  # 上一步生成的是纯 YAML，直接读取原文件。解析失败不得注册。
  if ! nmSlot=$(yq -o=json -I=0 '.backend.config.gse' "$nmCustom" 2>/dev/null); then
    printf '%s\n' '无法读取 custom-values；请检查文件及 YAML 格式（含 Windows 路径），未发起注册。' >&2
    return 1
  fi
  slotState=$(printf '%s' "$nmSlot" | jq -er -s '
    if length != 1 then "invalid"
    else .[0] |
      if . != null and type != "object" then "invalid"
      else .pluginSlotID as $id | .pluginSlotToken as $token |
        if ($id | type == "number" and . > 0 and . == floor) and
          ($token | type == "string" and test("\\S")) then "reuse"
        elif ($id == null or $id == 0) and ($token == null or $token == "") then "empty"
        else "invalid" end
      end
    end
  ') || return 1
  case "$slotState" in
    reuse)
      BK_GSE_SLOT_ID=$(printf '%s' "$nmSlot" | jq -r '.pluginSlotID') || return 1
      BK_GSE_SLOT_TOKEN=$(printf '%s' "$nmSlot" | jq -r '.pluginSlotToken') || return 1
      export BK_GSE_SLOT_ID BK_GSE_SLOT_TOKEN
      printf '%s\n' '消息槽配置已存在，已加载到当前 Shell，跳过注册'
      return 0
      ;;
    empty) ;;
    *) printf '%s\n' '消息槽配置不完整或无效，请核对已有注册记录；未发起注册。' >&2; return 1 ;;
  esac
  chmod 600 "$nmCustom" || return 1
  (umask 077; cp "$nmCustom" "$nmCustom.bak-$(date +%Y%m%d%H%M%S)") || return 1
  if ! slotResponse=$(kubectl -n blueking exec deploy/bk-apigateway-dashboard -c bk-apigateway-dashboard -- \
    curl -fsS -X POST -H 'Content-Type: application/json' \
    http://bk-gse-cluster:28808/api/v2/cluster/service/register/slot \
    -d '{"bk_plugin_name":"bk-nodemgr-relay","http_callback":"http://bk-nodemgr-backend:28104/api/v3/proxy","remark":"bknodemgr relay slot"}'); then
    printf '%s\n' '未取得注册成功响应，请核对 GSE 注册记录后再决定是否重试。' >&2
    return 1
  fi
  # 只接受响应中唯一且有效的一组 slot_id/token；不依赖外层是否有 data 包装。
  if ! slotInfo=$(printf '%s' "$slotResponse" | jq -ce '
    [.. | objects | select(has("slot_id") and has("token"))] |
    select(length == 1) | .[0] |
    {slot_id: (.slot_id | tonumber?), token: .token} |
    select((.slot_id | type == "number" and . > 0 and . == floor) and
           (.token | type == "string" and test("\\S")))
  ' 2>/dev/null); then
    printf '%s\n' '注册响应缺少有效的 slot_id/token；可能已注册，先核对 GSE，勿直接重试。' >&2
    return 1
  fi
  slotID=$(printf '%s' "$slotInfo" | jq -r '.slot_id') || return 1
  slotToken=$(printf '%s' "$slotInfo" | jq -r '.token') || return 1
  if ! BK_GSE_SLOT_ID="$slotID" BK_GSE_SLOT_TOKEN="$slotToken" yq -i '
    .backend.config.gse.pluginSlotID = env(BK_GSE_SLOT_ID) |
    .backend.config.gse.pluginSlotToken = strenv(BK_GSE_SLOT_TOKEN) |
    .backend style="" |
    .backend.config style="" |
    with(.backend.config.gse; ... style="") |
    .backend.config.gse.pluginSlotToken style="double"
  ' "$nmCustom" || ! chmod 600 "$nmCustom" ||
    ! BK_GSE_SLOT_ID="$slotID" BK_GSE_SLOT_TOKEN="$slotToken" yq -e '
      (.backend.config.gse.pluginSlotID == env(BK_GSE_SLOT_ID)) and
      (.backend.config.gse.pluginSlotToken == strenv(BK_GSE_SLOT_TOKEN))
    ' "$nmCustom" >/dev/null; then
    printf '%s\n' '注册已返回成功，但落盘或回读失败；请核对 GSE 注册记录，不要重试注册。' >&2
    return 1
  fi
  BK_GSE_SLOT_ID="$slotID"
  BK_GSE_SLOT_TOKEN="$slotToken"
  export BK_GSE_SLOT_ID BK_GSE_SLOT_TOKEN
  printf '%s\n' '消息槽注册成功，配置已写入并回读确认（令牌不显示）'
}
configure_nodemgr_slot
```

仅在上一步成功后，继续配置默认直连管控单元。消息槽令牌此时留在当前 Shell 的环境变量中，不要启用 `set -x`；部署完成且不再需要复用时执行 `unset BK_GSE_SLOT_TOKEN slotResponse slotInfo slotToken`，避免后续命令无意继承令牌。

```bash
# 默认直连管控单元（运行后续拓扑迁移前必须存在）；仍在当前 Shell 执行。
configure_nodemgr_direct_unit() {
  local -
  set -uo pipefail
  local nmCustom
  if [ -z "${NEW_INSTALL_DIR:-}" ]; then printf '%s\n' '未设置 NEW_INSTALL_DIR' >&2; return 1; fi
  cd "$NEW_INSTALL_DIR/blueking" || return 1
  nmCustom=environments/default/bknodemgr-custom-values.yaml.gotmpl
  if ! yq -e '.' "$nmCustom" >/dev/null 2>&1; then
    printf '%s\n' 'custom-values 无法按 YAML 解析，请先检查文件格式；未配置默认直连管控单元。' >&2
    return 1
  fi
  bkGseTaskIp=$(kubectl get pod -A -l app=gse-cluster -o jsonpath='{.items[0].status.hostIP}') || return 1
  bkGseFileIp=$(kubectl get pod -A -l app=gse-file -o jsonpath='{.items[0].status.hostIP}') || return 1
  bkGseDataIp=$(kubectl get pod -A -l app=gse-data -o jsonpath='{.items[0].status.hostIP}') || return 1
  if [ -z "$bkGseTaskIp" ] || [ -z "$bkGseFileIp" ] || [ -z "$bkGseDataIp" ]; then
    printf '%s\n' '缺少 GSE Pod 所在节点的 IP；停止写入。' >&2
    return 1
  fi
  export bkGseTaskIp bkGseFileIp bkGseDataIp
  yq -i '
    .backend.config.networkUnit.defaultDirectUnit.enabled = true |
    .backend.config.networkUnit.defaultDirectUnit.name = "default" |
    .backend.config.networkUnit.defaultDirectUnit.clusterEndpoints = [ strenv(bkGseTaskIp) + ":28668" ] |
    .backend.config.networkUnit.defaultDirectUnit.fileEndpoints    = [ strenv(bkGseFileIp) + ":28925" ] |
    .backend.config.networkUnit.defaultDirectUnit.dataEndpoints    = [ strenv(bkGseDataIp) + ":28625" ]
  ' "$nmCustom" || return 1
}
configure_nodemgr_direct_unit
```

#### 部署节点管理3.0（bk-nodemgr）

确认目录继承、消息槽与默认直连管控单元的 custom-values 已写好，再单独执行部署：

```bash
helmfile -f base-blueking.yaml.gotmpl -l name=bk-nodemgr sync
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a bk_nodemgr
./scripts/set_desktop_default_app.sh -a bk_nodemgr
```

本次只新增 `bk_nodemgr` 桌面图标：第一条给指定管理员添加图标，第二条设为新用户的默认图标。

确认权限模型同步任务 `bk-nodemgr-bkiamv4-sync` 已完成后，再为平台管理员授予系统 `bk_nodemgr` 的系统管理员角色：

```bash
source "$HOME/.config/blueking/env.sh" &&
  bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system bk_nodemgr
```

> **部署后注意：新旧节点管理的文件下发链路不同。** 节点管理 3.0（`bk-nodemgr`）通过 `bk-nodemgr-file` 模块下发文件，不再经过作业平台；旧版节点管理（`bk-nodeman`）仍使用作业平台的文件源。新旧版本并行期间，按实际发起下发的版本排查，别把两条链路混用。

### 迁移存量节点到节点管理3.0（bk-nodemgr）

`bk-nodeman` 2.x 与 `bk-nodemgr` 3.0 在过渡期并存，**部署新 release 并不迁移旧数据，也不会自动升级 Agent**。先了解[官方拓扑迁移手册](https://github.com/TencentBlueKing/bk-nodemgr/blob/master/docs/operation/migrate/nodeman_topo_to_nodemgr/README.md)、[主插件进程迁移手册](https://github.com/TencentBlueKing/bk-nodemgr/blob/master/docs/operation/migrate/nodeman_process_to_nodemgr/README.md)和[SOPS 插件迁移手册](https://github.com/TencentBlueKing/bk-nodemgr/blob/master/docs/operation/migrate/nodeman_sops_to_nodemgr/README.md)。本节的拓扑、主插件进程迁移由中控机 `$NEW_INSTALL_DIR/blueking/scripts/bk-nodemgr-migrate.sh`（升级环境当前为 `/root/bkce7.3-install/blueking/scripts/bk-nodemgr-migrate.sh`）串联，**不用逐条手工运行官方 Python 导入命令**；SOPS 流程和 IAM 权限不在此脚本范围内。脚本已放到上述升级环境目录；在其他环境执行前须将同一版本脚本放到对应的 `$NEW_INSTALL_DIR/blueking/scripts/`，并核对版本。包装脚本**只读取同目录**的 `export_nodeman_topo.py`、`import_nodeman_topo.py`、`export_nodeman_process.py`，校验固定版本的 SHA-256 后复制到本次计划目录，再经 `kubectl exec` 送入旧节点管理（bk-nodeman） Pod 的临时目录执行（执行后删除）；运行时不会从 GitHub 下载或执行远端脚本。这三个官方 Python 文件已按包装脚本锁定的版本放到升级环境的 `scripts/` 目录并通过 SHA-256 核验；其他环境须准备相同版本，运行前不要跳过校验或混用其他版本。

#### 迁移内容与边界（执行前先读）

1. **拓扑数据：**旧节点管理（bk-nodeman）的 Cloud（管控区域 ID）对应节点管理3.0（bk-nodemgr）从 CMDB 同步的 NetworkArea；旧 AccessPoint 的 GSE 任务、文件、数据端点进入节点管理3.0的 AccessPoint；非直连 Cloud 对应非直连 NetworkUnit，其 Agent／Proxy 主机按归属关联到对应管控单元。Cloud-0 的 Agent 归属部署时已创建的默认直连管控单元。导出只读取旧 `node_man_cloud`、`node_man_host`、`node_man_accesspoint`、`node_man_installchannel`，不会删除旧数据；已删除／不可见的 Cloud 被排除，安装通道、接入点不匹配、找不到对应 Cloud/AccessPoint 等情况会被跳过，必须核对报告并单独判断。**Agent 的 assign 只更新归属；Proxy 的 assign 会发起工作流，可能在现网 Proxy 上真实安装插件**，不是纯数据库复制；要确认 Proxy 可接受下发并核对工作流终态。拓扑脚本不安装或升级普通 Agent。
2. **主插件进程／配置：**旧节点管理（bk-nodeman）导出未删除的主插件安装订阅，筛选对应主机最新进程记录、主配置模板、进程控制命令，按租户／业务／插件分组；写入节点管理3.0（bk-nodemgr）的 `process_v2_<tenant>` 和 `process_v2_config_<tenant>` 集合，采用 upsert，**仅回填导出的记录，不删除旧节点管理数据，也不代表现场插件二进制已更新**。后续节点管理3.0会周期性同步进程状态。**所有导出的插件分组（含 `bkmonitorbeat`、`bkunifylogbeat`、`bk-collector` 等）都直接迁移，不判断监控／日志平台是否已升级**；`plan` 的 `process-plan.log` 列出全部选中的分组，先核对。注意官方导出只覆盖「`source_id` 指向主插件订阅（`is_main` 且未删除）」的进程；Agent 安装等流程直接装上、`source_id` 为空的进程不会被导出，需另行评估。
3. **SOPS 插件：**这是标准运维流程中的「节点管理(Nodeman)」节点迁移到「节点管理V3(Nodemgr)」节点，**不由拓扑／进程脚本自动改流程**。请流程负责人按[官方对照手册](https://github.com/TencentBlueKing/bk-nodemgr/blob/master/docs/operation/migrate/nodeman_sops_to_nodemgr/README.md)逐个搬运节点参数、改下游输出变量引用并试跑；旧插件的「停止」不能直接换成新插件的「卸载」，新旧成功数统计口径也可能不同。建议在拓扑与 Agent 升级验收后再切换生产流程。
4. **IAM 权限：**此前权限中心 3.0 → 4.0 的迁移已在上文处理，**这里不重跑通用 IAM 迁移**；使用网关与页面前仍需核对迁移用户／应用在节点管理3.0（bk-nodemgr）的实际权限。发现缺权先按 IAM 验收结果定位，不以数据库手工改权代替迁移。
5. **上传 `nodemgr_packages`（必须在脚本正式写入拓扑前完成）：**准备 Agent、Proxy、插件包和 GSE 证书。当前 `setup_bkce7.sh` 将 `bk-collector.tgz`、`bk-nodemgr-relay.tgz` 放入 `plugin-v3`，其余下载到插件目录的包（包括存在时的 `bkunifylogbeat` 包）按当前逻辑放入 `plugin-v2`；**不能据此认定 `bkunifylogbeat` 的 V3 包已经预置**，须在后续监控／日志切换前另行核对其 V3 包来源、上传方式及节点管理3.0（bk-nodemgr）可用状态。包预置本身也不等于升级或切换旧插件。单租户默认目标租户为 `default`，不用额外指定 `--tenant-id`。该上传脚本会清理节点管理3.0 file Pod 中的旧包缓存，重跑前核对来源包及上传结果；若找不到运行中的 file Pod 会跳过，`bk-collector` 上传失败也可能只打印提示，**不能把命令退出当成包已齐全**。
6. **在节点管理3.0（bk-nodemgr）页面安装／升级 Agent：**在拓扑及可迁主插件进程验收后，从节点管理3.0页面选择正确业务、管控区域与管控单元，对存量 Agent 执行**升级**（未安装的主机才执行安装），按已上传的目标版本逐批操作；核对工作流终态、心跳、Proxy 与主插件状态，避免将一次失败的升级误判为迁移成功。拓扑／进程脚本本身不代替此步，不要求立即卸载旧节点管理（bk-nodeman）。
7. **日志相关插件的 V2 → V3 切换：**`bkunifylogbeat`、`bk-collector` 的进程记录已随本脚本一并迁移，但**不升级插件、不停掉旧 V2 插件**；待监控和日志平台升级完成后，由监控／日志侧制定并执行「停止 V2 插件更新 → 切换 V3 插件」的方案。第 5 步按现有脚本预置 `bk-collector` 的 V3 包，`bkunifylogbeat` 的 V3 包**尚不能确认已预置，须单独核实并补齐**；具体切换和验收仍是下文 TODO，不能把包上传或本次 `apply` 成功当作已完成切换。

**现场执行顺序（与上面的内容分类不同）：**先核对第 4 项 IAM 前置条件及第 1、2 项的数据范围；完成第 5 项包上传及节点管理3.0（bk-nodemgr）网关／CMDB 同步／默认直连管控单元检查，再运行脚本 `plan`。审阅导出、跳过项与选中的进程分组列表，完成目标数据库备份并确认 Proxy 下发影响后才运行 `apply`（内部先写拓扑，再回填导出的主插件进程）；随后进行第 6 项页面 Agent 升级和第 3 项 SOPS 流程人工迁移。第 7 项的插件切换保留到监控／日志升级后处理。**不能照编号从 1 到 7 直接顺序执行写操作**，尤其不要在包未上传时对 Proxy 执行拓扑 assign。

```bash
# 中控机：先准备包。下载清单按现场核对；本步骤只下载／上传，不升级主机插件。
cd "$NEW_INSTALL_DIR/blueking"
bkdl-7-devel.sh -ur latest gse_agent gse_proxy bkmonitorbeat bkunifylogbeat bk-collector bk-nodemgr-relay
./scripts/setup_bkce7.sh -u nodemgr_packages
```

`plan` 与 `apply` 使用**同一**工作目录和 Kubernetes 上下文，且脚本要求 Linux 中控机具备 `kubectl`、`yq`、`tar`、`tee`、`sha256sum`，**中控机不需要 Python**：官方 Python 脚本和脚本自带的整理逻辑都在旧节点管理（bk-nodeman） backend-api Pod（Python 3.11）内执行，拓扑导入也由该 Pod 访问 API 网关；中控机只负责校验、传送文件和保存计划目录。先确认 `bk-nodemgr` 的 `prod` 网关已发布、目标租户已从 CMDB 同步 NetworkArea／主机、默认管控区域 ID `0` 下有唯一默认直连管控单元；确认源节点管理对应单租户 `default`，不自动改写源数据的租户 ID。**无需手工传迁移环境变量或输入 AppSecret**：脚本默认租户 `default`、命名空间 `blueking`、数据库 `bknodemgr` 和当前 Kubernetes 上下文；从 `~/.config/blueking/env.sh` 的 `BK_DEFAULT_SUPERUSER_BK_USERNAME` 取得用户名，从同安装目录的 `bknodemgr-values.yaml.gotmpl` 取得 `appCode`，从 `app_secret.yaml` 及其后续环境 values 的覆盖结果读取对应密钥，并按环境 values 的实际覆盖顺序读取域名和 HTTPS 协议，组成 `https://bkapi.<BK_DOMAIN>/api/bk-nodemgr/prod`。必须确保应用有网关资源权限；缺少配置、密钥、或访问模式不是 HTTPS 子域名时脚本会停止，不会在日志中回显密钥。**目标节点管理3.0（bk-nodemgr）的 MongoDB 不一定在本集群**：连接信息默认取自环境 values（`mongodb7.host`／`port`／`rootUsername`／`rootPassword`／`rsName` 和 `nodemgr.mongodb.database`，与节点管理3.0部署一致），在 `bk-nodemgr-backend` Pod 内用 `mongosh` 非交互连接；使用外部或自定义 MongoDB 时，可用 `--mongo-hosts`、`--mongo-user`、`--mongo-db`、`--mongo-auth-db`、`--mongo-replset`、`--mongo-options`、`--mongo-exec` 等选项覆盖，密码只能通过 `--mongo-password-file` 或环境变量 `bkMongoPassword` 提供，不接受命令行传入。`apply` 必须带与 `plan` 相同的连接选项，连接目标变化会被计划清单拦截。完整选项见 `bk-nodemgr-migrate.sh --help`。

**预期内的失败：**`plan`／`apply` 的拓扑步骤里，旧节点管理（bk-nodeman）的「未分配」管控区域 `bk_networkarea_id=90000001` 在 7.3 的 CMDB／节点管理3.0（bk-nodemgr）中已不存在（被 `-1` 取代），官方脚本会打印 `NetworkArea not synced, skip this cloud` 并把它记为一条失败。脚本只在该区域名下没有任何 Proxy／Agent 主机时忽略它，并输出 `[已忽略] bk_networkarea_id=90000001 ...`；其他任何失败，或该区域名下有主机，仍会使命令报错退出，须按报告处理。**下面从 `$NEW_INSTALL_DIR/blueking/scripts/` 调用迁移脚本；先确认同目录的三个官方 Python 文件均已到位且 SHA-256 校验通过，缺失或不匹配时脚本会在生成计划目录前停止。**

```bash
cd "$NEW_INSTALL_DIR/blueking"
# 用户无需 export bkTenantId、bkApigwBase、bkAppCode、bkUsername 或 AppSecret。
# 脚本从本安装目录的环境 values、app_secret.yaml 和 ~/.config/blueking/env.sh 自动读取；
# 三份官方 Python 文件须位于 scripts/ 同目录，缺失或哈希不匹配会停止，不会在线下载。
bash "$NEW_INSTALL_DIR/blueking/scripts/bk-nodemgr-migrate.sh" plan ./bk-nodemgr-migration
```

`plan` 将导出旧拓扑与主插件进程、执行 MongoDB 目标库预检和拓扑 dry-run；审阅 `topology.json`、`process-plan.log`、`topology-plan.log`，核对目标租户、AccessPoint／NetworkUnit 映射、跳过项、Proxy 影响、实际选中的全部插件分组。新工作目录必须不存在；这些产物可能包含节点拓扑、插件配置与凭据，按受限备份管理。目标 MongoDB 7.0（默认 `bknodemgr`）写入前应完成备份；若列表有不符合预期的插件或主机，**不要运行 apply**。

```bash
# 只有 plan 已核对、目标数据库已备份、Proxy 下发风险已确认后才执行。
bash "$NEW_INSTALL_DIR/blueking/scripts/bk-nodemgr-migrate.sh" apply ./bk-nodemgr-migration
```

`apply` 无自动回滚。验收时对照 `topology-apply.log`、`process-apply.log`，确认非直连管控单元／接入点／主机归属、Cloud-0 Agent、Proxy 工作流终态及导入的主插件进程／配置；失败或跳过项不得仅凭脚本退出码忽略。存量插件状态待下一轮同步（约 10 分钟）再观察；勿因此批量重装所有 Agent。**SOPS 和日志插件切换都不在此脚本中**。

#### 迁移后调整一：先关闭节点管理3.0（bk-nodemgr）对监控的对接

监控平台要到后文才升级。在它升级前，先把节点管理3.0（bk-nodemgr）对监控的对接开关设为 `false`（路径为 `backend.config.monitor.enabled`，Chart 默认是 `true`），**监控平台升级并验收后再改回 `true`**，见后文「升级监控平台」里的待办。在 `apply` 验收后执行（命令只改 `bknodemgr-custom-values.yaml.gotmpl` 里的这一个键，其余配置原样保留）：

```bash
cd "$NEW_INSTALL_DIR/blueking"
yq -i '
  .backend style="" |
  .backend.config style="" |
  .backend.config.monitor.enabled = false |
  .backend.config.monitor style=""
' environments/default/bknodemgr-custom-values.yaml.gotmpl
yq '.backend.config.monitor.enabled' environments/default/bknodemgr-custom-values.yaml.gotmpl   # 应为 false

helmfile -f base-blueking.yaml.gotmpl -l name=bk-nodemgr sync
helm -n blueking get values bk-nodemgr -a -o yaml | yq '.backend.config.monitor.enabled' -      # 应为 false
```

同步会更新 `bk-nodemgr` 的 release，`backend` 可能滚动重启，执行后确认 Pod 全部 Ready。

#### 迁移后调整二：提示用户在节点管理3.0（bk-nodemgr）页面安装 Agent

> **须提示用户：**拓扑和主插件进程迁移只改节点管理3.0（bk-nodemgr）里的归属和进程记录，**不会替换主机上正在运行的 Agent，也不会自动安装 Agent**。迁移完成后，请通知用户登录**节点管理3.0页面**（桌面图标 `bk_nodemgr`，地址 `<协议>://nodemgr.<BK_DOMAIN>/`），在这里对存量主机**升级 Agent**，对尚未安装的主机**安装 Agent**；今后新增主机也在新版页面安装。已迁移的主机请只在新版页面操作，避免与旧版节点管理（bk-nodeman）页面对同一台主机重复下发。操作要点见上文「迁移内容与边界」第 6 项：选对业务、管控区域和管控单元，按批进行，并核对工作流终态、心跳、Proxy 与主插件状态。


#### 迁移后调整三：下线节点管理（bk-nodeman）的前端和 SaaS，保留后端

节点管理3.0（bk-nodemgr）部署并完成存量节点迁移、Agent 已在新版页面升级之后，通知用户节点管理（bk-nodeman）的前端和 SaaS 将下线，此后统一使用节点管理3.0。**只下线前端和 SaaS 的流量，保留 2.x 后端**：监控平台经 API 网关 `bk-nodeman` 调用节点管理，该网关的后端是集群内的 `http://bk-nodeman-backend-api`，不依赖 Ingress 和 SaaS，下线后监控的调用不受影响。分两步：先回退升级前打开的两个开关并重新部署，再把应用市场里的外链应用下线。

> **下线前确认：**节点管理（bk-nodeman）上已没有未完成的安装、升级、插件任务。2.x 的 Ingress 同时承载了 `/backend/` 路由，节点管理的回调地址 `BKAPP_NODEMAN_CALLBACK_URL`、权限中心 V3 的资源回调都指向 `bknodeman.<BK_DOMAIN>`；关闭 Ingress 后这些外部入口不再可用，监控页面里跳转到节点管理的链接（`bkNodemanUrl`）也会打不开。

**1. 回退 Ingress 和 SaaS 开关，重新部署节点管理（bk-nodeman）。**即把「升级前：启用节点管理（bk-nodeman） Ingress 和 SaaS」那一步的两个开关改回 `false`（7.3 的默认值），保留已继承的 Agent 目录等其他配置：

```bash
cd "$NEW_INSTALL_DIR/blueking"
f=environments/default/bknodeman-custom-values.yaml.gotmpl
cp -p "$f" "$f.bak-$(date +%Y%m%d%H%M%S)"
yq -i '.ingress.enabled = false | .saas.enabled = false' "$f"
yq '.ingress.enabled, .saas.enabled' "$f"   # 应都为 false

helmfile -f base-blueking.yaml.gotmpl -l name=bk-nodeman sync
```

同步后 `bk-nodeman-saas-api`、`bk-nodeman-saas-web` 两个 Deployment 和 Service 以及 `bk-nodeman` Ingress 会被删除，8 个后端 Deployment 和 `bk-nodeman-backend-api` Service 保留。核对：

```bash
kubectl -n blueking get deploy,svc,ingress | grep -i nodeman
# 应只剩 bk-nodeman-backend-* 的 Deployment、bk-nodeman-backend-api 的 Service，没有 saas 和 Ingress
```

**2. 下线应用市场里的节点管理（bk-nodeman）外链应用 `bk_nodeman`。**`bk_nodeman` 在开发者中心是一个外链应用（无引擎应用），桌面上的图标同步自它的应用市场配置。用开发者中心自带的 `disable_market` 命令关闭它的市场配置，**只关市场，不删除应用**，应用 code、密钥和网关授权都不变，后端调用不受影响：

```bash
bkPaasWeb=$(kubectl -n blueking get pods \
  -l app.kubernetes.io/name=bkpaas3-apiserver,app.kubernetes.io/component=bkpaas3-web -o name | head -1)
kubectl -n blueking exec "$bkPaasWeb" -c web -- python manage.py disable_market --app-code bk_nodeman
```

输出 `已关闭应用(bk_nodeman)的市场配置.` 即成功。这里要用标签选择 Web Pod，不要用 `exec deploy/...`，Worker 也匹配该 Deployment 的选择器。命令会把桌面库中该应用的 `state` 改为 `0`（已下架），效果是：已经添加到用户桌面的图标变灰、点击提示“应用已下架”（不会自动从用户桌面移除）；应用市场里不再可添加；新用户不会再默认添加。

**回退：**见文末 [节点管理（bk-nodeman）下线回退](#节点管理bk-nodeman下线回退)。

### 升级 SaaS

#### 下载新版本 saas 包

`下载链接为敏感信息`，如果文件不见了，需要再跑下 `https://devops.woa.com/console/pipeline/bkee/p-3c1ec11b16a840bea2c9c90d15916276/`

```bash
install -dv $NEW_INSTALL_DIR/saas && cd $NEW_INSTALL_DIR/saas
wget https://share-1252002024.file.myqcloud.com/push_files/bk_notice.tgz
wget https://share-1252002024.file.myqcloud.com/push_files/bk_cmdb_saas.tgz
wget https://share-1252002024.file.myqcloud.com/push_files/bk_sops.tgz
wget https://share-1252002024.file.myqcloud.com/push_files/bk_cmsi.tgz
sha256sum *.tgz > SaaS-SHA256SUMS
```

> `cw_aitsm` 的包已经在前面「部署 cw_aitsm（IT 服务管理中心）」一节下载并部署过了，这里不重复下载。

> 正式执行时以本次发布矩阵为准，逐个核对包内 `app_desc.yaml` 的 `bkAppCode` 与版本，不要从 7.2 安装目录复制旧包。**可选：**若 7.2 已部署流程引擎（`bk_flow_engine`，历史名称 `bk_flow`），还需从同批 7.3 发布产物取得 `bk_flow_engine.tgz` 并放入 `$NEW_INSTALL_DIR/saas`；未部署则无需下载。此包的具体下载链接、版本及与旧应用的升级关系以本次发布产物和说明为准，不从其他包的链接推测。

#### 更新消息通知中心

```bash
cd $NEW_INSTALL_DIR/blueking
./scripts/setup_bkce7.sh -i notice -f
```

发布成功且权限中心已注册 `bk_notice`（不是网关名 `bk-notice`）后，补授系统管理员：

```bash
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system bk_notice
```

#### 更新标准运维

本步骤只补充 `BKAPP_CALLBACK_KEY` 配置，其余升级配置沿用现网。依据本地《标准运维 蓝鲸 7.2 升级 7.3 版本操作指引》：**原环境已配置回调密钥时必须沿用原值，不能因升级重新生成；同一生产环境的 `default`、`api`、`callback`、`pipeline` 四个模块使用同一个值。**

**1. 获取回调密钥（发布新版本前执行）。**

在中控机执行，命名空间固定为 `bkapp-bk0us0sops-prod`，无需手工填写 Pod 名称。密钥写入权限为 `600` 的文件，不在终端回显；不要使用 `bash -x`，也不要把密钥贴入文档或日志。

```bash
bkSopsNamespace=bkapp-bk0us0sops-prod
bkSopsPod=$(kubectl -n "$bkSopsNamespace" get pods \
  -l 'bkapp.paas.bk.tencent.com/code=bk_sops,bkapp.paas.bk.tencent.com/module-name=default,bkapp.paas.bk.tencent.com/process-name=web' \
  -o jsonpath='{.items[0].metadata.name}')
echo "使用 Pod：$bkSopsPod"

# 通过 Django settings 读取当前生效的回调密钥；settings.CALLBACK_KEY 为 bytes，长度 44。
bkSopsCallbackKeyFile="$NEW_INSTALL_DIR/saas/bk_sops-callback-key.txt"
kubectl -n "$bkSopsNamespace" exec "$bkSopsPod" -- /app/.heroku/python/bin/python3 manage.py shell -c \
  'from django.conf import settings; k = settings.CALLBACK_KEY; print(k.decode() if isinstance(k, bytes) else k, end="")' \
  > "$bkSopsCallbackKeyFile"
chmod 600 "$bkSopsCallbackKeyFile"
wc -c < "$bkSopsCallbackKeyFile"
```

取到的是 7.2 当前实际生效的密钥：**已配置过环境专用密钥时即为该密钥，直接沿用**。`settings.CALLBACK_KEY` 始终有值，未显式配置时返回的是源码内置默认值；因此不能靠文件内容判断是否专用密钥，需按 PaaS 中 `BKAPP_CALLBACK_KEY` 是否配置过判断。若确为内置默认值，按下一步生成新密钥。

**仅当原环境未配置专用密钥、实际使用源码默认值时**，先处理完所有在途回调，或安排旧版本继续承接旧回调，再生成新密钥。确认满足条件后，在**与上一步相同的 Shell** 中执行；生成一次即可，保存后四个模块共用，不要为每个模块单独生成：

```bash
kubectl -n "$bkSopsNamespace" exec "$bkSopsPod" -- /app/.heroku/python/bin/python3 \
  -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())' \
  | tr -d '\n' > "$bkSopsCallbackKeyFile"
chmod 600 "$bkSopsCallbackKeyFile"
wc -c < "$bkSopsCallbackKeyFile"
```

**2. 在 bkpaas 配置环境变量。**

发布前，将密钥文件中的同一个原值配置为标准运维（`bk_sops`）生产环境四个模块的 `BKAPP_CALLBACK_KEY`。

命令在 PaaS 的 **Web Pod** 的 `web` 容器里执行。沿用前文「单独升级 PaaS」里取到的 `bkPaasWebPod`（换终端时按前文那段重新赋值）：

```bash
: "${bkPaasWebPod:?请先按前文「单独升级 PaaS」获取 bkPaasWebPod}"
kubectl -n blueking get pod "$bkPaasWebPod" -o jsonpath='{.spec.containers[*].name}{"\n"}'
```

```bash
sopsCallbackKey=$(cat "$bkSopsCallbackKeyFile")
test -n "$sopsCallbackKey" || { echo '回调密钥文件为空' >&2; false; }
for module in default api callback pipeline; do
  kubectl -n blueking exec "pod/$bkPaasWebPod" -c web -- \
    env PYTHONWARNINGS=ignore python manage.py upsert_config_var \
      --app-code bk_sops --module "$module" --env prod \
      --key BKAPP_CALLBACK_KEY --value="$sopsCallbackKey" \
      --description '标准运维回调密钥' --is-sensitive --overwrite || break
done
unset sopsCallbackKey
```

参数说明：`--env prod` 为生产环境（可选 `stag` 预发布、`global` 所有环境）；升级只发布生产环境，所以用 `prod`。`--is-sensitive` 标记为敏感变量；`--overwrite` 表示已存在同名变量时覆盖，命令可重复执行（幂等，写入的仍是同一个原值）。`env PYTHONWARNINGS=ignore` 只是压掉容器内 Python 3.14 的 SyntaxWarning 等噪声，不影响行为。

环境变量变更后需要重新部署才能生效；下一步 `setup_bkce7.sh -i sops -f` 重新发布后生效。命令成功后可在「蓝鲸 PaaS → 标准运维 → 模块配置 → 环境变量（生产环境）」里核对四个模块都已出现 `BKAPP_CALLBACK_KEY`（敏感变量不回显明文）。

**3. 发布标准运维并验证回调。**

确认四个模块的配置已保存后再执行升级：

```bash
cd "$NEW_INSTALL_DIR/blueking"
./scripts/setup_bkce7.sh -i sops -f
```

发布后核对四个模块的密钥配置一致且已生效。沿用旧专用密钥时，用 7.2 签发的存量回调验证 7.3 能接收，再验证新任务回调，以任务实际继续推进为准；已切换新密钥时，旧回调应已处理完或仍由旧版本承接，不将其直接切给新版本。

确认权限中心已注册 `bk_sops` 后，补授系统管理员：

```bash
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system bk_sops
```

#### 可选：更新流程引擎 bk_flow_engine

仅当 **7.2 已部署流程引擎**时执行；若未部署则跳过，不把此步骤当作新装需求。应用 code 是 `bk_flow_engine`（历史上写作 `bk_flow`），模块为 `default`（Interface）和 `default-engine`（默认 Engine）。依据本地《BKFlow 蓝鲸 7.2 升级 7.3 版本操作指引》。

**升级环境复用已有加密配置，不重新生成。**回调密钥、内部 Token、凭证加密密钥一旦变更：存量回调链接立即失效（旧链接返回 `400 invalid token`）、Interface 与 Engine 之间的调用鉴权失败、已加密的凭证解不开。所以升级场景一律沿用现网值，只有 7.2 实际在用源码内置默认值时才需要切换（见第 3 步）。

**1. 读取并沿用现有配置（发布新版本前执行）。**

从中控机读取当前 Pod 上实际生效的值，写入权限 `600` 的文件、不在终端回显；不要使用 `bash -x`，不要把值贴进文档、命令历史或 conversation log。命名空间固定，无需手工填 Pod 名：

```bash
cd "$NEW_INSTALL_DIR/blueking"
bkFlowNs=bkapp-bk0us0flow0us0engine-prod
bkFlowEnvFile="$NEW_INSTALL_DIR/saas/bk_flow_engine-env.txt"
# 第 2 步 upsert_config_var 用的取值文件（600 权限，只给当前 shell source，勿 cat 打印）
bkFlowValuesFile="$NEW_INSTALL_DIR/saas/bk_flow_engine-values.sh"
umask 077
mkdir -p "$(dirname "$bkFlowEnvFile")"

kubectl -n "$bkFlowNs" get deploy \
  bk0us0flow0us0engine--web bk0us0flow0us0engine-m-default-engine--web -o json |
  python3 -c '
import json, sys

WANT = ["APP_INTERNAL_TOKEN", "BKFLOW_DEFAULT_CALLBACK_KEY",
        "DEFAULT_ENGINE_APP_INTERNAL_TOKEN", "INTERFACE_APP_INTERNAL_TOKEN",
        "PRIVATE_SECRET", "BKFLOW_CREDENTIAL_CIPHER", "BKFLOW_PLATFORM_API_MODE"]

import shlex
values_path = sys.argv[1]

def collect(item):
    env = {}
    for c in item["spec"]["template"]["spec"]["containers"]:
        for e in c.get("env", []):
            if e["name"] in WANT and "value" in e:
                env[e["name"]] = e["value"]
    return env

items = json.load(sys.stdin)["items"]
deploys = {i["metadata"]["name"]: collect(i) for i in items}
iface = next(v for k, v in deploys.items() if not k.startswith("bk0us0flow0us0engine-m-"))
engine = next(v for k, v in deploys.items() if k.startswith("bk0us0flow0us0engine-m-"))

for mod, env in (("default", iface), ("default-engine", engine)):
    for k in WANT:
        if k in env:
            print("%s\t%s\t%d" % (mod, k, len(env[k])))
        else:
            print("%s\t%s\t%s" % (mod, k, "(未配置,沿用默认)"))

# 另存取值文件（shell 赋值格式），给第 2 步 upsert_config_var 用；
# 变量名形如 default__BKFLOW_DEFAULT_CALLBACK_KEY，module 的 "-" 换成 "_"
with open(values_path, "w") as f:
    for mod, env in (("default", iface), ("default-engine", engine)):
        prefix = mod.replace("-", "_")
        for k in WANT:
            if k in env:
                f.write("%s__%s=%s\n" % (prefix, k, shlex.quote(env[k])))

# 交叉一致性校验：只输出结论，不输出值
checks = [
    ("回调密钥 Interface==Engine",
     iface.get("BKFLOW_DEFAULT_CALLBACK_KEY") == engine.get("BKFLOW_DEFAULT_CALLBACK_KEY")),
    ("DEFAULT_ENGINE_APP_INTERNAL_TOKEN == Engine APP_INTERNAL_TOKEN",
     iface.get("DEFAULT_ENGINE_APP_INTERNAL_TOKEN") == engine.get("APP_INTERNAL_TOKEN")),
    ("INTERFACE_APP_INTERNAL_TOKEN == Interface APP_INTERNAL_TOKEN",
     engine.get("INTERFACE_APP_INTERNAL_TOKEN") == iface.get("APP_INTERNAL_TOKEN")),
    ("回调密钥长度 44",
     len(iface.get("BKFLOW_DEFAULT_CALLBACK_KEY", "")) == 44),
    ("Engine APP_INTERNAL_TOKEN 长度 <= 32",
     len(engine.get("APP_INTERNAL_TOKEN", "")) <= 32),
]
for name, ok in checks:
    print("CHECK\t%s\t%s" % (name, "PASS" if ok else "FAIL"))
' "$bkFlowValuesFile" > "$bkFlowEnvFile"
chmod 600 "$bkFlowEnvFile" "$bkFlowValuesFile"

# 先看配置清单，再看一致性校验
echo "== 配置清单（键名与长度，不含值）=="
grep -v '^CHECK' "$bkFlowEnvFile" |
  awk -F'\t' '{printf "  %-16s %-34s %s\n", $1, $2, ($3 ~ /^[0-9]+$/ ? "len=" $3 : $3)}'
echo "== 一致性校验 =="
grep '^CHECK' "$bkFlowEnvFile" |
  awk -F'\t' '{printf "  %-58s %s\n", $2, $3}'
grep -q '^CHECK.*FAIL' "$bkFlowEnvFile" &&
  echo "!! 存在 FAIL，先查清原因再继续，不要重新生成新值去对齐" || true
```

四组校验全部 `PASS` 才继续；出现 `FAIL` 说明 7.2 现网的 Interface 与 Engine 令牌不一致，先查清原因（常见于历史轮换过其中一侧但没同步），不要靠重新生成新值去"对齐"——那会让存量调用全部失效。

核对要点（与《BKFlow 指引》一致）：

- `BKFLOW_DEFAULT_CALLBACK_KEY`：同一环境的 Interface 与 Engine **共用同一把 44 位密钥**
- `APP_INTERNAL_TOKEN`：Interface 与 Engine 各自持有；Engine 侧长度不超过 32 字符
- `DEFAULT_ENGINE_APP_INTERNAL_TOKEN`（在 Interface）：必须**等于默认 Engine 的 `APP_INTERNAL_TOKEN`**
- `INTERFACE_APP_INTERNAL_TOKEN`（在每个 Engine）：必须**等于 Interface 的 `APP_INTERNAL_TOKEN`**
- `PRIVATE_SECRET`、`BKFLOW_CREDENTIAL_CIPHER`、`BKFLOW_PLATFORM_API_MODE`：**未配置属正常**，分别走"沿用应用密钥""默认 AES""默认 `apigw`"。不要为了配置齐全去新增，否则可能改变现网行为

**2. 在 bkpaas 配置环境变量。**

给 `default`（Interface）和 `default-engine`（默认 Engine）两个模块写环境变量。取值来自第 1 步生成、权限 `600` 的取值文件 `$bkFlowValuesFile`（变量名形如 `default__BKFLOW_DEFAULT_CALLBACK_KEY` / `default_engine__APP_INTERNAL_TOKEN`）。除下表所列，其余（MySQL / RabbitMQ / Redis 绑定、`BKFLOW_MODULE_CODE`、网关名、服务发现、旧回调入口）**全部沿用现网配置**，不要因为升级去改。

| 环境变量 | 填什么 | 生效模块 |
| --- | --- | --- |
| `BKPAAS_MULTI_TENANT_MODE` | `false`（优先于旧别名 `ENABLE_MULTI_TENANT_MODE`） | 两个模块都确认 |
| `BKFLOW_DEFAULT_CALLBACK_KEY` | 第 1 步读到的**原值**，两模块共用同一把 | 两个模块 |
| `APP_INTERNAL_TOKEN` | 第 1 步读到的**原值** | 两个模块各自的值 |
| `DEFAULT_ENGINE_APP_INTERNAL_TOKEN` | 与默认 Engine 的 `APP_INTERNAL_TOKEN` 一致 | `default` |
| `INTERFACE_APP_INTERNAL_TOKEN` | 与 Interface 的 `APP_INTERNAL_TOKEN` 一致 | `default-engine` |
| `BKFLOW_PLATFORM_API_MODE` | 默认 `apigw`；仍依赖旧 ESB 通知或审批协议时选 `legacy` 并验证 | 两个模块 |
| `PRIVATE_SECRET`、`BKFLOW_CREDENTIAL_CIPHER` | 沿用原值 | 两个模块 |

沿用前文「更新标准运维」第 2 步里的 `bkPaasWebPod`，并读入第 1 步的取值文件：

```bash
: "${bkPaasWebPod:?请先按前文「单独升级 PaaS」获取 bkPaasWebPod}"
. "$bkFlowValuesFile"

# 敏感变量统一走这个函数（--is-sensitive，已存在则 --overwrite；命令可重复执行）
upsert_bkflow_env () {  # <module> <key> <value>
  kubectl -n blueking exec "pod/$bkPaasWebPod" -c web -- \
    env PYTHONWARNINGS=ignore python manage.py upsert_config_var \
      --app-code bk_flow_engine --module "$1" --env prod \
      --key="$2" --value="$3" --is-sensitive --overwrite
}

upsert_bkflow_plain () {  # <module> <key> <value>  （非敏感）
  kubectl -n blueking exec "pod/$bkPaasWebPod" -c web -- \
    env PYTHONWARNINGS=ignore python manage.py upsert_config_var \
      --app-code bk_flow_engine --module "$1" --env prod \
      --key="$2" --value="$3" --overwrite
}

# default（Interface）
upsert_bkflow_plain default BKPAAS_MULTI_TENANT_MODE false
upsert_bkflow_env default BKFLOW_DEFAULT_CALLBACK_KEY "$default__BKFLOW_DEFAULT_CALLBACK_KEY"
upsert_bkflow_env default APP_INTERNAL_TOKEN "$default__APP_INTERNAL_TOKEN"
upsert_bkflow_env default DEFAULT_ENGINE_APP_INTERNAL_TOKEN "$default_engine__APP_INTERNAL_TOKEN"

# default-engine（默认 Engine）
upsert_bkflow_plain default-engine BKPAAS_MULTI_TENANT_MODE false
upsert_bkflow_env default-engine BKFLOW_DEFAULT_CALLBACK_KEY "$default__BKFLOW_DEFAULT_CALLBACK_KEY"
upsert_bkflow_env default-engine APP_INTERNAL_TOKEN "$default_engine__APP_INTERNAL_TOKEN"
upsert_bkflow_env default-engine INTERFACE_APP_INTERNAL_TOKEN "$default__APP_INTERNAL_TOKEN"

unset -f upsert_bkflow_env upsert_bkflow_plain
unset default__BKFLOW_DEFAULT_CALLBACK_KEY default__APP_INTERNAL_TOKEN \
      default_engine__APP_INTERNAL_TOKEN default_engine__INTERFACE_APP_INTERNAL_TOKEN \
      default__DEFAULT_ENGINE_APP_INTERNAL_TOKEN
```

- 只写 7.2 实际配置过的项。第 1 步清单里显示"未配置，沿用默认"的 `PRIVATE_SECRET`、`BKFLOW_CREDENTIAL_CIPHER`、`BKFLOW_PLATFORM_API_MODE` **不要写入**（走默认值，配了反而改变现网行为）；若现场这几项确实有值，按同样格式用 `upsert_bkflow_env <module> <key> <value>` 补写。
- `--env prod` 是生产环境（可选 `stag` 预发布、`global` 所有环境）；升级只发布生产环境，用 `prod`。
- `env PYTHONWARNINGS=ignore` 只是压掉容器内 Python 3.14 的 SyntaxWarning 等噪声，不影响行为。
- 环境变量变更后需要重新部署才能生效；下一步 `setup_bkce7.sh -i flow_engine -f` 会重新发布即生效。可在「蓝鲸 PaaS → 流程引擎 → 模块配置 → 环境变量（生产环境）」核对 `default`、`default-engine` 两个模块的上述键都已写入。

**3. 发布流程引擎并验证回调。**

```bash
cd "$NEW_INSTALL_DIR/blueking"
if [ -f "$NEW_INSTALL_DIR/saas/bk_flow_engine.tgz" ]; then
  ./scripts/setup_bkce7.sh -i flow_engine -f &&
    ./scripts/bk-admin.sh grant admin bkapp bk_flow_engine
else
  printf '缺少 bk_flow_engine.tgz，停止可选更新\n' >&2
  false
fi
```

发布钩子会给 Interface 和每个 Engine 执行 `migrate`，并同步网关、补齐默认 Engine 路由、注册通知与 Webhook。确认两个模块的 Pod 均已完成升级、`showmigrations` 无待执行项；若本次用到独立统计库（`STATISTICS_DB_HOST` 与 `STATISTICS_DB_NAME` 同时配置），需在目标模块环境手动执行 `python manage.py migrate statistics --database=statistics`。

验证：用 7.2 签发的存量回调链接抽测，7.3 应能接收并把节点推进；再验证新任务的回调。以任务实际继续推进为准，不只看接口返回。

**4. 仅当 7.2 使用的是源码内置默认密钥时，才切换新密钥。**

`BKFLOW_DEFAULT_CALLBACK_KEY` 未显式配置时，代码里始终有内置默认值，所以不能靠"有值"判断是否为专用密钥——要看 PaaS 里是否配置过该项。确属内置默认值的，按《BKFlow 指引》1.3 节处理：先停新发等待节点并排空在途回调，再统一切换为新密钥（切换后旧链接返回 `400 invalid token`，需盘点超过 30 天的旧链接）。若确需不停机分步切换，过渡期临时设 `BKFLOW_ALLOW_LEGACY_DEPLOY_SECRETS=1`，旧回调结束后同步轮换并**立即移除**。

生成新密钥（在受控终端执行，输出直接录入密钥管理，勿写入文档或日志）：

```bash
python -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())'
python -c 'import uuid; print(uuid.uuid4().hex)'
```

轮换内部 Token 时，需同步更新环境变量与 Interface 库中的 `ModuleInfo` 路由记录（默认 Engine 更新 `space_id=0`，独立 Engine 核对对应空间记录；发布钩子只创建缺失的默认记录）。

> **全新部署与升级的差异（部署脚本已按此实现）。**`setup_bkce7.sh -i flow_engine` 只在**应用命名空间尚不存在**（全新部署）时生成回调密钥与内部 Token，写入 `$NEW_INSTALL_DIR/saas/bk_flow_engine_secret.env`（权限 600），再按模块生成 `bk_flow_engine_<module>_value.yaml` 并导入环境变量；生成一次后重复执行会复用该文件，不会重新生成。**命名空间已存在（升级/重装）时脚本跳过环境变量配置**，沿用 PaaS 中现有值——所以升级环境不需要也不应该让脚本重新生成密钥。若要重新生成，先备份并删除 `bk_flow_engine_secret.env`，但必须同步处理在途回调与 `ModuleInfo`。

> 若发布包说明要求额外迁移或 app code 不同，先按实际发布说明处理，不把新应用部署成功等同于旧数据已迁移。**不要**仅凭包名变化删除旧应用。

#### 更新配置平台 saas

已在「启用 CMDB 的 IAM V4 接入并部署新版」一节、CMDB 后端 sync 成功后立即升级过，这里不重复执行；若那一步尚未完成，先回到该节处理。

#### 核对 bk_itsm（按需升级）

`bk_itsm` 继续承接权限中心 3.0 的审批。7.2.22 的参考版本是 `2.8.2`；如果 7.3 未提供明确兼容、且高于现网版本的 `bk_itsm`，保留现有版本，不执行下面的部署命令，直接验证提单流程。不要用旧包降级，也不要用 `cw_aitsm` 覆盖 `bk_itsm`。`cw_aitsm` 已在前文单独部署，这里不重复部署。

仅当 7.3 发布说明确认有适用的更高版本时，下载对应的 `bk_itsm.tgz` 到 `$NEW_INSTALL_DIR/saas/`，核对包内 `app_desc.yaml` 的应用标识和版本，再在 `$NEW_INSTALL_DIR/blueking` 执行：

```bash
./scripts/setup_bkce7.sh -i bk_itsm -f

# 同步用户数据
./scripts/bk-admin.sh flush user
```

如果执行了部署，先确认 `bk_itsm` 发布成功且 Pod 均 Ready。无论是否升级，都要分别验证权限中心 3.0（`bk_itsm`）与 4.0（`cw_aitsm`）的提单流程。

#### 授权 SaaS 管理员与桌面应用

```bash
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" bkapp bk_cmdb_saas bk_sops cw_aitsm bk_notice
./scripts/add_user_desktop_app.sh -u $BK_DEFAULT_SUPERUSER_BK_USERNAME -a 'bk_sops,cw_aitsm,bk_cmdb_saas,bk_notice'
./scripts/set_desktop_default_app.sh -a 'bk_sops,cw_aitsm,bk_cmdb_saas,bk_notice'
```

### 打开 API 网关的 IAM V4 开关

基础套餐（第一层到第五层及 CMSI）全部升级完成后，最后打开 API 网关的 IAM V4 开关：把网关 `dashboard.extraEnvVars` 里的 `BK_IAM_V4_ENABLED` 改为 `"true"`。此前各步骤一直保持 `"false"`（见「写入 API 网关」），避免权限中心 4.0 尚未就绪、各系统尚未接入 V4 时网关提前走 V4。命令只改这一项，其余环境变量和网关配置保持不变，可重复执行：

```bash
cd "$NEW_INSTALL_DIR/blueking"
f=environments/default/bkapigateway-custom-values.yaml.gotmpl
cp -p "$f" "$f.bak-$(date +%Y%m%d%H%M%S)"
yq -i '.dashboard.extraEnvVars = ((.dashboard.extraEnvVars // []) | map(select(.name != "BK_IAM_V4_ENABLED")) + [{"name":"BK_IAM_V4_ENABLED","value":"true"}])' "$f"
yq '.dashboard.extraEnvVars[] | select(.name == "BK_IAM_V4_ENABLED") | .value' "$f"   # 应为 true

helmfile -f base-blueking.yaml.gotmpl -l name=bk-apigateway sync
```

同步后核对 `dashboard`、`dashboard-beat`、`dashboard-celery` 三个 Deployment 的该变量均为 `true` 且 Ready：

```bash
for d in bk-apigateway-dashboard bk-apigateway-dashboard-beat bk-apigateway-dashboard-celery; do
  echo "$d: $(kubectl -n blueking get deploy $d -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="BK_IAM_V4_ENABLED")].value}') ready=$(kubectl -n blueking get deploy $d -o jsonpath='{.status.readyReplicas}/{.spec.replicas}')"
done
```

同步时网关会滚动更新并重新执行迁移类 Job，等 `dashboard-post-migrate-*` 完成再验收。回退时把该值改回 `"false"` 并再次同步网关。

**基础套餐（API 网关、配置平台、开发者中心、作业平台）全部确认就绪后，为平台管理员补授这四个系统的系统管理员角色**（系统 ID 分别是 `bk_apigateway`、`bk_cmdb`、`bk_paas3`、`bk_job`，和权限中心超管 `iam4 super`、网关管理员 `gw`、开发者中心应用管理员 `bkapp` 都是不同角色，互不替代）：

```bash
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system bk_apigateway bk_cmdb bk_paas3 bk_job
```

## 升级容器管理平台

修改蓝鲸业务 id（与「管理员用户与业务 ID → 写入其余各层」里写的是同一处，重复执行结果一致；从本节直接开始时按下面执行即可）。这里**必须沿用 7.2 现网的 `2`**，不能写成 7.3 新装的默认值 `1`：BCS 的项目迁移会按这个 ID 归属业务，填错会导致项目、集群、容器数据挂到错误的业务上，且迁移完成后很难回改。

```bash
cd "${NEW_INSTALL_DIR}/blueking/"

# 若当前是新的 shell 会话，先确认变量（值必须与「管理员用户与业务 ID」一节保持一致）
export bk_biz_id=2

yq -i '.global.env.BK_BCS_businessId = strenv(bk_biz_id) |
       .bcs-project-manager.migration.project.init.businessID = strenv(bk_biz_id)
' environments/default/bcs-custom-values.yaml.gotmpl

# 回读确认
yq '.global.env.BK_BCS_businessId, .bcs-project-manager.migration.project.init.businessID' environments/default/bcs-custom-values.yaml.gotmpl
```

两条输出都应该是 `2`。

开始更新（`bk_bcs` 默认已在桌面，无需重复添加）：

```bash
helmfile -f 03-bcs.yaml.gotmpl sync
```

确认权限中心已注册容器管理平台（`bk_bcs_app`）后，授予平台管理员该系统的系统管理员角色（和两个网关的管理员是不同角色，不能互相替代）：

```bash
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system bk_bcs_app
```

## 升级监控日志套餐

监控 7.3 强依赖 `bk_bkdata`（bkbase-v4），依赖顺序为：**BCS → Kafka 与 bkbase 存储 → bkbase-v4（bk_bkdata）→ Consul → 监控平台 → 日志平台 → 采集器**。Kafka 在 bkbase 部署前同步；Consul 在下文升级监控平台时同步，无需提前插入 bkbase 步骤。


### 部署 bkbase-v4（bk_bkdata）

> **部署前资源提醒：建议先新增 2 台 node。**bkbase-v4 会部署 Doris、HDFS、VictoriaMetrics 等存储组件，对节点内存和磁盘有额外要求；新增节点的规格请参考[蓝鲸部署资源准备说明](https://bk.tencent.com/docs/markdown/ZH/DeploymentGuides/7.2/prepare.md)，并结合现网负载及存储容量核对后，再开始下面的存储组件部署。

在蓝鲸 7.3 中，新增指标数据经 bkbase-v4 接入并写入 VictoriaMetrics。配置库随部署自动创建，不需要预先建库，见[补齐新增组件的数据库](#补齐新增组件的数据库)。

#### 前置检查

首次生成自定义配置（脚本依赖前文已导出的 `INSTALL_DIR="$NEW_INSTALL_DIR"`，会从 `blueking/environments/default` 合并环境配置；bkbase MySQL 连接信息取自 `bkbase-helmfile/environments/default/values.yaml`）：

```bash
cd "$NEW_INSTALL_DIR/blueking"
install -dv ../bkbase-helmfile/environments/custom
bkbaseCustom=../bkbase-helmfile/environments/custom/values.yaml
if [ ! -s "$bkbaseCustom" ]; then
  ./scripts/generate_bkbasev4_custom_yaml.sh -f "$bkbaseCustom"
else
  printf '%s\n' '已有 bkbase custom values，跳过重新生成；请人工核对配置差异'
fi
```

> 生成后核对 `paasUrl`、`configDb`、`ddRedis`、`kafka`、`bklogDefaultEs`、BCS 相关配置与镜像仓库是否适用于升级环境；配置文件含密码，不要直接 `yq .` 输出全文到终端或公开日志。脚本会覆盖目标文件，后续如需重新生成，先备份并比对已有自定义配置，避免丢失人工调整。

`bk_bkdata` 的 app secret 已在前文「补齐 app secret」统一生成，此处**不再重复生成**，只核对本地值与运行中的 `bkauth-config`；本地缺失时停止部署，回到前文核对：

```bash
(
  set -euo pipefail
  set +x
  cd "$NEW_INSTALL_DIR/blueking"
  localSecret=$(yq -r '.appSecret.bk_bkdata // ""' environments/default/app_secret.yaml)
  [ -n "$localSecret" ] || { printf '%s\n' 'bk_bkdata secret 为空，先核对前文的 app secret 配置' >&2; exit 1; }
  bkauthConfig=$(kubectl -n blueking get cm bkauth-config -ojsonpath='{.data.config\.yaml}')
  runningSecret=$(yq -r '.accessKeys.bk_bkdata // ""' - <<< "$bkauthConfig")
  if [ -z "$runningSecret" ]; then
    helmfile -f base-blueking.yaml.gotmpl -l name=bk-auth sync
  elif [ "$runningSecret" != "$localSecret" ]; then
    printf '%s\n' '本地与运行中的 bk_bkdata secret 不一致，请先核对，勿直接覆盖' >&2
    exit 1
  fi
  unset localSecret runningSecret bkauthConfig
)
```

> 检查的是密钥是否一致，而非打印密钥本身；不要把 secret 回显到终端或贴入日志。

写入 appToken 与公钥。`bk-base` 的网关密钥应已在「补齐网关 RSA 密钥」中生成，并随第一层组件升级生效；这里直接读取公钥，不再生成密钥或重部署网关：

```bash
(
  set -euo pipefail
  set +x
  umask 077
  cd "$NEW_INSTALL_DIR/bkbase-helmfile"
  keys=./environments/custom/keys.yaml
  [ -f "$keys" ] || touch "$keys"  # 初次部署时此文件默认不存在，yq -i 要求文件已存在
  chmod 600 "$keys"

  bkbase_token=$(yq -r '.appSecret.bk_bkdata // ""' "$NEW_INSTALL_DIR/blueking/environments/default/app_secret.yaml")
  jwtPubKeyB64=$(yq -r '.builtinGateway.bk-base.publicKeyBase64 // ""' "$NEW_INSTALL_DIR/blueking/environments/default/bkapigateway_builtin_keypair.yaml")
  [ -n "$bkbase_token" ] && [ -n "$jwtPubKeyB64" ] || { printf '%s\n' '缺少 bk_bkdata secret 或 bk-base 网关公钥' >&2; exit 1; }
  export bkbase_token jwtPubKeyB64
  yq -i '.appCode = "bk_bkdata" | .appToken = strenv(bkbase_token) | .jwtPubKeyB64 = strenv(jwtPubKeyB64)' "$keys"
  unset bkbase_token jwtPubKeyB64

  # 三项加密密钥必须成套沿用；已有任何一项时，不允许重跑时重新生成覆盖。
  existing=0
  for key in cryptInstanceKey cryptRootKey cryptRootIV; do
    value=$(yq -r ".$key // \"\"" "$keys")
    if [ -n "$value" ] && [ "$value" != xxx ]; then existing=$((existing + 1)); fi
  done
  unset value
  if [ "$existing" -eq 0 ]; then
    keyYaml=$(./scripts/generate_keys.sh -o yaml)
    cryptInstanceKey=$(yq -r '.cryptInstanceKey // ""' - <<< "$keyYaml")
    cryptRootKey=$(yq -r '.cryptRootKey // ""' - <<< "$keyYaml")
    cryptRootIV=$(yq -r '.cryptRootIV // ""' - <<< "$keyYaml")
    [ -n "$cryptInstanceKey" ] && [ -n "$cryptRootKey" ] && [ -n "$cryptRootIV" ] || exit 1
    export cryptInstanceKey cryptRootKey cryptRootIV
    yq -i '.cryptInstanceKey = strenv(cryptInstanceKey) | .cryptRootKey = strenv(cryptRootKey) | .cryptRootIV = strenv(cryptRootIV)' "$keys"
    unset cryptInstanceKey cryptRootKey cryptRootIV keyYaml
  elif [ "$existing" -ne 3 ]; then
    printf '%s\n' '加密密钥不完整：先恢复原有三项，不要生成新密钥' >&2
    exit 1
  fi

  for key in appToken jwtPubKeyB64 cryptInstanceKey cryptRootKey cryptRootIV; do
    yq -e ".$key != null and .$key != \"\" and .$key != \"xxx\"" "$keys" >/dev/null || exit 1
  done
  printf '%s\n' 'bkbase keys 已配置并通过非空校验（密钥未回显）'
)
```

> `environments/custom/keys.yaml` 含应用密钥、公钥和加密密钥，限制文件权限并妥善备份；后续重试必须复用原有 `cryptInstanceKey`、`cryptRootKey`、`cryptRootIV`，不能随意轮换。

#### 确认 storageClass

VictoriaMetrics、Doris、HDFS 的数据卷都走 `bkbase-helmfile` 的配置项，默认留空即用集群默认 StorageClass：

```bash
kubectl get sc
```

没有默认 StorageClass 或要指定其它存储时：

```bash
cd $NEW_INSTALL_DIR/bkbase-helmfile
storageClassName="<上面查到的名称>"
yq -i ".vm.storageClass=\"$storageClassName\"" ./environments/custom/values.yaml
yq -i ".doris.storageClass=\"$storageClassName\"" ./environments/custom/values.yaml
yq -i ".hdfs.storageClass=\"$storageClassName\"" ./environments/custom/values.yaml
```

> StorageClass 只在 PVC 创建时生效；若因缺少 StorageClass 导致新建 PVC 一直 Pending，先核对 `kubectl -n bkbase get pvc`、PVC/PV 绑定状态与回收策略。**不要直接删除已有 PVC**：确认是本次新建且不含存量数据、备份和回退方案均可用后，再按具体 PVC 逐个处理。

#### 部署

`bkbase-helmfile/helmfile.yaml` 只包含 bkbase 自身的 release，**存储组件要单独部署**。按单租户部署文档的顺序，先配置库和 Kafka，再部署 VictoriaMetrics、HDFS、Doris，最后部署 bkbase-v4。HDFS 依赖现有 `blueking` 命名空间的 ZooKeeper，名称空间应为 `bkbase`，预计耗时 10–20 分钟：

```bash
cd "$NEW_INSTALL_DIR/bkbase-helmfile"
touch ./environments/custom/version.yaml
helmfile -f 00-mysql.yaml sync      # bkbase 配置库

cd "$NEW_INSTALL_DIR/blueking"
helmfile -f monitor-storage.yaml.gotmpl -l name=bk-kafka sync  # 7.2 已有实例沿用并按升级方案更新

cd "$NEW_INSTALL_DIR/bkbase-helmfile"
helmfile -f 00-vm.yaml sync         # VictoriaMetrics
helmfile -f 00-hdfs.yaml sync       # HDFS（namespace: bkbase）
```

##### 部署 Doris

|  |  |  |
| --- | --- | --- |
与单租户部署文档一致，先在**所有可能调度 Doris FE/BE 的节点**设置并持久化 `vm.max_map_count=2000000`。先用 `kubectl get nodes -o wide` 核对节点范围；若已通过节点标签或调度约束限制 Doris，仅调整相应节点，不要直接照搬全节点修改。下面默认枚举全部可调度节点的 InternalIP，并要求中控机可用 root 身份 SSH 到这些节点；失败立即停止，不使用 `|| true` 忽略错误：

```bash
(
  set -euo pipefail
  dorisNodeIPs=$(kubectl get nodes -o json | yq -r '.items[] | select(.spec.unschedulable != true) | .status.addresses[] | select(.type == "InternalIP") | .address')
  [ -n "$dorisNodeIPs" ] || { printf '%s\n' '未找到可调度节点的 InternalIP' >&2; exit 1; }
  printf '待配置 Doris 节点：\n%s\n' "$dorisNodeIPs"
  for node in $dorisNodeIPs; do
    ssh "$node" 'set -eu
      conf=/etc/sysctl.d/99-bkbase-doris.conf
      if [ -e "$conf" ] && [ "$(cat "$conf")" != "vm.max_map_count = 2000000" ]; then
        echo "已有不同的 Doris sysctl 配置，先人工核对：$conf" >&2
        exit 1
      fi
      printf "%s\n" "vm.max_map_count = 2000000" > "$conf"
      sysctl -w vm.max_map_count=2000000 >/dev/null
      test "$(sysctl -n vm.max_map_count)" -ge 2000000
    '
  done
)
```

> 配置文件需在节点重启后继续生效；如有其它 sysctl 文件覆盖此值，应先处理冲突并在重启后复核。Doris FE/BE 数据卷仍按上文 `doris.storageClass` 配置，不要误用已有 7.2 业务 PVC。节点内核参数全部确认后，再执行 Doris 部署并检查 Pod/PVC 状态：

```bash
cd "$NEW_INSTALL_DIR/bkbase-helmfile"
helmfile -f 00-doris.yaml sync
kubectl -n bkbase get pods,pvc
```

确认 Doris FE/BE 的 Pod 就绪且对应 PVC 已绑定；若仍为 Pending 或出现重启、初始化失败，先排查，不继续部署 bkbase-v4：

```bash
helmfile -f helmfile.yaml sync      # bkbase-v4 自身
```

验证指标链路：

```bash
kubectl -n bkbase exec deploy/bkbase-v4-api-deployment -c bkbase-v4-api-container -- ./bkbase_cli install-test vmraw
```

输出到 `Query result: ... "status":"success"` 即通。最后授权网关、系统管理员与桌面应用（权限中心的系统 ID 是 `bkbase`，不是网关名 `bk-base`，也不是应用 ID `bk_bkdata`）：

```bash
cd $NEW_INSTALL_DIR/blueking
./scripts/bk-admin.sh grant $BK_DEFAULT_SUPERUSER_BK_USERNAME gw bk-base
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system bkbase
./scripts/add_user_desktop_app.sh -u $BK_DEFAULT_SUPERUSER_BK_USERNAME -a 'bk_bkdata'
./scripts/set_desktop_default_app.sh -a 'bk_bkdata'
```

### 升级监控平台

> **可选：如果前面「升级 PaaS」一节把开发者中心的 `global.bkMonitor.enabled` 临时改成了 `false`，本节监控平台升级并验收通过后，改回 `true` 并重新同步 PaaS：**
>
> ```bash
> cd "$NEW_INSTALL_DIR/blueking"
> f=environments/default/bkpaas3-custom-values.yaml.gotmpl
> yq -i '.global.bkMonitor.enabled = true' "$f"
> helmfile -f base-blueking.yaml.gotmpl -l name=bk-paas sync
> helm -n blueking get values bk-paas -a -o yaml | yq '.global.bkMonitor.enabled'   # 应为 true
> ```
>
> 如果前面没有改过这项配置（升级前本来就是 `false`，或没有启用这个特性），跳过本提示。

注：
1. 存量指标数据使用 transfer 接入，使用 influxdb 存储
2. 存量系统事件数据使用 transfer 接入，使用 es 存储
3. 新的指标数据使用 bkbase v4 链路接入，使用 vm 存储
4. 自定义事件/日志使用 transfer 接入，使用 es 存储

部署前先注册监控的 gse slot，并配置 bkbase 的 redis：

```bash
kubectl -n blueking exec deploy/bk-apigateway-dashboard -c bk-apigateway-dashboard -- \
  curl -s http://bk-gse-cluster:28808/api/v2/cluster/service/register/slot \
  -d '{"bk_plugin_name":"bkmonitorbeat","http_callback":"http://bk-monitor-api/api/v4/bk_gse_slot/","remark":"bkmonitorbeat http callback slot"}'

touch environments/default/bkmonitor-custom-values.yaml.gotmpl
yq -i "
  .monitor.config.gseSlotId=\"<slot_id>\" |
  .monitor.config.gseSlotToken=\"<token>\"
" environments/default/bkmonitor-custom-values.yaml.gotmpl

HOST=$(yq '.ddRedis.host' ../bkbase-helmfile/environments/custom/values.yaml)
PORT=$(yq '.ddRedis.port' ../bkbase-helmfile/environments/custom/values.yaml)
PASSWORD=$(yq '.ddRedis.password' ../bkbase-helmfile/environments/custom/values.yaml)
yq -i ".config.bkBaseRedisHost = \"$HOST\"" environments/default/bkmonitor-custom-values.yaml.gotmpl
yq -i ".config.bkBaseRedisPort = $PORT" environments/default/bkmonitor-custom-values.yaml.gotmpl
yq -i ".config.bkBaseRedisPassword = \"$PASSWORD\"" environments/default/bkmonitor-custom-values.yaml.gotmpl
```

> **兼容旧流程服务（bk_itsm）的存量处理套餐。**监控平台升级后，仍在用旧流程服务（bk_itsm）的存量处理套餐会通过 ESB 接口调用监控，需要提前打开 ESB 兼容开关，否则升级后这些套餐无法继续使用。在监控平台 custom-values 中配置后再升级：
>
> ```bash
> yq -i '.global.bkEsbEnabled = true' environments/default/bkmonitor-custom-values.yaml.gotmpl
> yq '.global.bkEsbEnabled' environments/default/bkmonitor-custom-values.yaml.gotmpl   # 应为 true
> ```
>
> 重新部署监控后即可继续使用上述存量处理套餐。不再使用旧流程服务（bk_itsm）的 ESB 调用时保持默认 `false`。

升级监控：

```bash
helmfile -f monitor-storage.yaml.gotmpl -l name=bk-consul sync
helmfile -f 04-bkmonitor.yaml.gotmpl sync
./scripts/bk-admin.sh grant $BK_DEFAULT_SUPERUSER_BK_USERNAME gw bk-monitor
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system bk_monitorv3
./scripts/add_user_desktop_app.sh -u $BK_DEFAULT_SUPERUSER_BK_USERNAME -a 'bk_monitorv3,bk_fta_solution'
./scripts/set_desktop_default_app.sh -a 'bk_monitorv3,bk_fta_solution'
```

> **PaaS 监控权限待补迁：**前面开发者中心的 IAM V4 迁移默认使用了 `--skip-observability-scope`，因此监控平台升级成功**不会自动补齐**应用管理空间的监控权限范围。此处先核对监控接入 IAM V4 及相关接口可用；由于该选项同时跳过**日志**权限范围，继续升级下文的日志平台，待两者均就绪后按后文待办补迁，不能把此前 PaaS 迁移的成功视为监控／日志权限已验收。

> **待办：监控平台升级并验收后，把节点管理3.0（bk-nodemgr）的监控对接改回开启。**迁移存量节点后，为避免监控平台未升级时对接，已将 `backend.config.monitor.enabled` 设为 `false`。确认监控平台已升级、`bk-monitor` 网关接口可用后，改回 `true` 并同步；未改回时节点管理3.0与监控的对接会一直保持关闭：
>
> ```bash
> cd "$NEW_INSTALL_DIR/blueking"
> yq -i '
>   .backend style="" |
>   .backend.config style="" |
>   .backend.config.monitor.enabled = true |
>   .backend.config.monitor style=""
> ' environments/default/bknodemgr-custom-values.yaml.gotmpl
> helmfile -f base-blueking.yaml.gotmpl -l name=bk-nodemgr sync
|  |  |
| --- | --- |
> helm -n blueking get values bk-nodemgr -a -o yaml | yq '.backend.config.monitor.enabled' -      # 应为 true
> ```

#### 可选：恢复 PaaS 的 APM（OpenTelemetry）增强服务

如果升级前已启用 `otel` 增强服务，且在升级期间临时关闭了 `global.bkOtel.enabled`，请在监控平台升级验收通过、相关网关接口可用后，重新打开开关并部署 `bk-paas`。原本未启用，或升级期间没有关闭的环境，跳过本节。

```bash
(
  set -euo pipefail
  cd "$NEW_INSTALL_DIR/blueking"
  f=environments/default/bkpaas3-custom-values.yaml.gotmpl
  yq -i '.global.bkOtel.enabled = true' "$f"
  helmfile -f base-blueking.yaml.gotmpl -l name=bk-paas sync
  helm -n blueking get values bk-paas -a -o yaml | yq -e '.global.bkOtel.enabled == true'
)
```

确认开关已生效后，部署一个绑定了 `otel` 增强服务的 SaaS，验证「配置资源实例」步骤能正常完成。

### 升级日志平台

新版本日志平台强依赖其对应的索引（`bklog` 相关索引）状态为 `green`，否则索引轮转失败。

```bash
helmfile -f 04-bklog-search.yaml.gotmpl sync
./scripts/bk-admin.sh grant $BK_DEFAULT_SUPERUSER_BK_USERNAME gw bk-log-search
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system bk_log_search
./scripts/add_user_desktop_app.sh -u $BK_DEFAULT_SUPERUSER_BK_USERNAME -a 'bk_log_search'
./scripts/set_desktop_default_app.sh -a 'bk_log_search'
```

#### 修复日志 ES 副本（V4 迁移前必做）

监控和日志平台都升级完成后，在 **BKLog SaaS 容器 `manage.py` 所在目录**执行，全程在同一个 Bash 终端操作：

```bash
# 1. 检查 yellow 索引（默认只检查 yellow，不影响 red 的整体集群检查）
read -rp '租户 ID ' TENANT
python manage.py repair_log_es_replicas --bk_tenant_id "$TENANT" --all
```

核对输出里 `WOULD_REPAIR` 的集群 ID、索引和原副本数；多节点和外部 ES 这条命令只做诊断，不会真正修复。

```bash
# 2. 修复内置采集项——仅适用于确认长期只有一个数据节点的蓝鲸自带默认 ES
# 副本会被降到 0，没有冗余，执行前先确认备份可用
read -rp '蓝鲸自带 ES 集群 ID ' CLUSTER
python manage.py repair_log_es_replicas --bk_tenant_id "$TENANT" --all --builtin-only \
  --builtin-es-cluster-id "$CLUSTER" --confirm
```

该命令只把因 `same_shard` 无法分配的副本降到 0，目标索引转绿后会同步 Metadata 和采集项配置。

```bash
# 3. 复查，确认全部转绿
python manage.py repair_log_es_replicas --bk_tenant_id "$TENANT" --all
```

核对 `SKIP` 和剩余异常；确认日志相关索引全部为 `green` 后，才能执行 [`migrate_log_collectors_to_v4`](https://github.com/TencentBlueKing/bk-monitor/blob/master/bklog/apps/log_databus/management/commands/migrate_log_collectors_to_v4.md) 这个 V4 迁移命令。

> - **自建项或没有内置清单：** 第 2 步把 `--all --builtin-only` 换成 `--bk_biz_id 123 --collector_config_ids 456 789`（替换为实际 ID），先去掉 `--confirm` 预演一遍再正式执行。
> - **索引已经是 green 但配置没同步：** 第 2 步加 `--config-only`，同样先预演再执行。
> - **返回 FAILED / BLOCKED：** 命令会继续处理其它采集项，结束时整体返回非零；已经改完的不会自动回滚，按提示定位问题后重试即可，不需要整体重来。

**待办（升级验收前必须完成）：补迁 PaaS 管理空间的监控／日志权限范围。**确认监控与日志平台均已升级、接入 IAM V4 且相关接口可用后，回到前文的 [PaaS 权限迁移](#升级-paas-并迁移开发者中心权限到-iam-v4)，核对 `--skip-observability-scope` 跳过的应用及权限范围，使用已备份的 `$BACKUP_ROOT/paas-iam-v4/mapping.json` 保留原 V3/V4 ID 对应关系，制定并验证补迁方案；补迁后逐应用核对 IAM V4 管理空间中的监控／日志权限范围。当前 PaaS 迁移手册只给出首次迁移和跳过参数，**未提供已迁移应用的观测权限单独补迁命令**：不要在空目录重新执行全量迁移，也不要简单去掉该参数后直接重跑并假定幂等。若尚未确认安全的补迁流程，将此项列为未完成，不能宣称权限迁移验收通过。

### 更新监控与日志采集器

更新蓝鲸所在 k8s 集群的监控和日志采集器（都依赖节点上的 gse-agent 正常）：

```bash
helmfile -f 04-bkmonitor-operator.yaml.gotmpl sync
helmfile -f 04-bklog-collector.yaml.gotmpl sync
```

> **TODO：由监控／日志系统迁移 `bkunifylogbeat` 与 `bk-collector` 插件。**前文 `nodemgr_packages` 按现有脚本预置 `bk-collector` 的 V3 包（以现场上传结果和节点管理3.0 (bk-nodemgr)可用状态为准），但 `bkunifylogbeat` 下载包当前会进入 `plugin-v2`，**其 V3 包的来源、上传路径及可用状态尚需核实和补齐**。拓扑／主进程脚本已把这两个插件的进程记录迁入节点管理3.0，但迁移、上传 Chart 和包都**不会自动停掉 V2 插件或把存量进程切到 V3**。待监控与日志组件及采集器升级、Agent 状态验证后，先核对现网 V2 订阅和采集结果、准备回退措施；由监控／日志侧核实 V3 包齐全，再停止 V2 插件更新、切换到节点管理3.0 V3 插件，逐项验证进程、配置、指标与日志链路。具体切换命令及验收办法仍待补充；在完成前将这两项标记为未切换，不要提前停用存量插件。



### 迁移存量主机的采集器插件

升级监控、日志及 k8s 采集器后，存量主机上仍运行节点管理（bk-nodeman）的 V2 插件进程。本节把它们切换为节点管理3.0（bk-nodemgr）的 V3 插件进程。前提：节点管理3.0已部署、存量节点已迁移（见「迁移存量节点到节点管理3.0（bk-nodemgr）」），监控平台已升级。**不要提前停用存量插件。**

本节分两部分：`bk-collector`（监控提供的升级命令）和 `bkunifylogbeat`（待补充）。

#### 先了解：V2 与 V3 插件的区别

节点管理（bk-nodeman）装的是 **V2 插件**，节点管理3.0（bk-nodemgr）装的是 **V3 插件**。两者的**文件**可以同时存在于同一台主机（目录互不冲突），Agent（`gse_agent`）目录不变，区别在插件的目录布局和进程。**但并不是所有插件的 V2、V3 进程都能同时运行**：以 `bk-collector` 为例，V2 和 V3 监听的端口相同（如 4317、4318、10205），**同一台主机上只能运行其中一个**，另一个会因端口被占用而启动失败或反复重启。下面以 GSE 安装目录 `/usr/local/gse` 为例（`<gse_home>` 即该目录）：

| 对比项 | V2 插件（节点管理 (bk-nodeman)） | V3 插件（节点管理3.0 (bk-nodemgr)） |
| --- | --- | --- |
| 插件目录 | 所有插件共用一个目录 `<gse_home>/plugins/` | **每个插件一个独立目录** `<gse_home>/plugin/default/<插件名>/`（注意是 `plugin`，不带 s；`default` 是插件分组） |
| 可执行文件 | `plugins/bin/<插件名>`，所有插件共用同一组 `start.sh`、`stop.sh`、`restart.sh`、`reload.sh` | `plugin/default/<插件名>/bin/<插件名>`，每个插件自带一组脚本 |
| 配置 | `plugins/etc/<插件名>.conf`，子配置在 `plugins/etc/<插件名>/` | `plugin/default/<插件名>/etc/<插件名>.conf`，子配置在 `etc/<插件名>/` |
| pid 文件 | 集中在 Agent 运行目录 `/var/run/gse/<插件名>.pid` | 在插件自己目录下 `plugin/default/<插件名>/run/<插件名>.pid` |
| 数据文件 | 集中在 Agent 数据目录 `/var/lib/gse/`（`<插件名>.bkpipe.db`、`meta.json`） | 在插件自己目录下 `plugin/default/<插件名>/data/` |
| 日志 | `/var/log/gse/`（由配置决定） | 同样由配置决定，默认也在 `/var/log/gse/` |
| 描述文件 | `plugins/project.yaml`（所有插件合一） | `plugin/default/<插件名>/project_<插件名>.yaml`（每个插件一份） |
| 谁来管理 | 节点管理（bk-nodeman）（订阅、插件包、配置模板） | 节点管理3.0（bk-nodemgr）（部署策略、V3 插件包、子配置） |
| 进程命令行 | `./<插件名> -c ../etc/<插件名>.conf`，工作目录是 `plugins/bin` | 命令行一样，工作目录是 `plugin/default/<插件名>/bin` |

两种进程**命令行几乎相同，不能凭 `ps` 分辨**，用可执行文件路径区分：

```bash
for p in $(pgrep -x bkmonitorbeat); do echo "pid=$p exe=$(readlink -f /proc/$p/exe)"; done
# exe 在 .../gse/plugins/bin/ 下是 V2，在 .../gse/plugin/default/<插件名>/bin/ 下是 V3
```

迁移存量主机的采集器插件，就是把这台主机上的 V2 进程停掉、改由 V3 进程接管。需要特别注意：

- **`bk-collector` 的 V2、V3 不能同时运行（端口相同）**：必须先停 V2、再启 V3，两者之间该主机不上报数据，属于预期窗口。V3 装好但不启动时与 V2 共存没有问题。本方案 bk-collector 的升级命令是“先装 V3 不启动，下发配置后停 V2 再启 V3”；手工操作时不要先启动 V3，否则 V3 会因端口被占用反复重启，而且 V2 若不是受 GSE 托管的进程还停不掉。其他插件（如 `bkmonitorbeat`）是否允许 V2、V3 同时运行，以各插件自身为准，本升级环境里 `bkmonitorbeat` 就出现了两个进程同时运行的情况（见下）。
- **pid 文件位置不同**：V2 的 pid 在 `/var/run/gse`，V3 在插件目录里。节点管理3.0（bk-nodemgr）停 V2 进程时读的是 V2 的 pid 文件，位置来自前文写入的 `gseDeployConfs[].pluginCustom.v2RunDir`，写错会导致停不掉 V2。
- **配置不会自动搬**：V2 目录下的配置不会被复制到 V3 目录，V3 的配置由节点管理3.0（bk-nodemgr）的部署策略重新下发（对 bk-collector 就是升级命令的“下发子配置”这一步）。
- **回退要两边都留意**：切换后 V2 目录和文件仍保留在主机上，但 V2 进程已被停掉；回退流程目前未验证，见下文限制。


#### bk-collector

把 Proxy 与自定义上报默认主机（`CUSTOM_REPORT_DEFAULT_PROXY_IP`）上的 bk-collector，从节点管理（bk-nodeman）插件进程切换为节点管理3.0（bk-nodemgr）插件进程。全程只用监控提供的一个升级命令 `upgrade_bk_collector_nodeman_v3`（在监控 api 容器内执行），命令的**具体用法、参数、结果判读和失败重跑见 [bk-collector 升级命令使用说明](#bk-collector-升级命令使用说明)**。

**执行流程**

1. 刷新策略时，先按当前 Proxy 与默认上报主机重新计算各场景，新建或更新 V3 部署策略（只涉及 V3，不更新 V2 订阅）。
2. 盘点主机：目标主机以监控部署策略覆盖的主机为准，按节点管理3.0（bk-nodemgr）中 V3 进程状态生成计划。节点管理3.0中 V2 运行、但不在任何策略内的主机只列出，不处理。
3. 没有 V3 进程的主机安装 V3 但不启动。
4. 下发子配置：执行覆盖该主机的部署策略，把子配置写到未启动的 V3 上。全新安装时全部执行；重跑时跳过已下发的策略。执行前先等这些策略最近一次执行结束，最近一次未成功下发到该主机的策略也重新执行，避免主机上留着旧内容就切换。等待任务结束后，按主机逐条核对策略子配置都已存在。
5. 停止 V2 进程。节点管理3.0（bk-nodemgr）直接向 GSE 查询 V2 进程，未运行时直接结束；这种情况会在结果里提示上机确认，因为不受托管的遗留进程同样会被判为“未运行”。
6. 拉起 V3 进程，确认节点管理3.0（bk-nodemgr）记录为 `running` 且 `auto_start=true`。

主机按批执行第 3～6 步，某一批有失败主机时，后续批次不再执行。**第 5、6 步之间该批主机不上报数据，属于预期的停机窗口。**只做“准备”时执行到第 4 步，V2 保持运行、V3 保持停止。

**前置条件**

1. 监控已开启 bk-collector 的节点管理3.0（bk-nodemgr）开关并发布。本仓库 `bkmonitor-values.yaml.gotmpl` 的 `monitor.extraEnvVars` 里对应 `BKAPP_ENABLE_BK_COLLECTOR_NODEMAN_V3: 'true'`（同时有 `BKAPP_ENABLE_NODEMAN_V3`），升级监控后核对生效；监控 api 的环境变量名以实际 Pod 为准。
   - 开关打开后各场景的定时任务开始建 V3 策略，约 30 分钟建全（APM 应用每 30 分钟轮一遍）。打开开关后立即迁移时策略可能不全，**升级命令必须刷新策略**，否则只按已有策略下发，缺的部分看不出来。
   - 开关打开后 V2 订阅不再更新，V3 未切换前新增或修改的配置（新 APM 应用、新自定义上报等）任何机器都收不到，**打开开关和执行升级应放在同一个变更窗口**。
   - V3 未安装时执行策略，节点管理3.0（bk-nodemgr）会跳过这些主机，不写任何文件；所以命令总是先装 V3、再下发。
   - 输出中有 `[missing]` 行时先排查 worker 日志，或刷新策略重新生成。
2. 节点管理3.0（bk-nodemgr）已正常运行可用。
3. bk-collector 的 V3 插件包已上传（前文 `nodemgr_packages`），并设为目标平台的默认版本。
4. **节点管理3.0（bk-nodemgr）部署配置中的 V2 目录与主机实际一致**：`gseDeployConfs[].pluginCustom.v2RunDir` / `v2DataDir` 要和主机上 V2 的 run、data 目录相同（前文「继承 7.2 的 Agent 运行／数据目录」已按 7.2 取值写入）。
   - 核对方法：在任意一台 V2 主机上，`<v2RunDir>/bk-collector.pid` 的内容应等于正在运行的 V2 进程 pid。
   - 不一致时停止 V2 会用错误的 pid 文件：GSE 判定 V2 未运行，只取消托管、不停止进程。之后 V3 因端口被占用反复重启，而且再次停止 V2 也无法停掉它，只能上机手动停。
5. **目标主机上只有一个受 GSE 托管的 V2 进程**。早年遗留的、不受托管的 bk-collector 进程会一直占用端口，而 V2 的 `stop.sh` 只匹配 `plugins/bin/` 下的进程，停不掉它。上机检查见下文“上机核对”。

**迁移操作**

下面的命令都在中控机执行，通过 `kubectl exec` 进入监控 api 容器，命令的参数、结果判读和失败重跑的完整说明见 [bk-collector 升级命令使用说明](#bk-collector-升级命令使用说明)。先定义一个变量：

```bash
bkMonitorApi=$(kubectl -n blueking get pods --no-headers -o custom-columns=:metadata.name | grep -E '^bk-monitor-api-[a-z0-9]+-[a-z0-9]+$' | head -1)
echo "$bkMonitorApi"
```

**1. 打开并发布监控的开关。**命令会先检查开关，**未打开时直接报 `ENABLE_BK_COLLECTOR_NODEMAN_V3 is disabled` 并退出，什么都不做**。先确认监控 api 容器里 `BKAPP_ENABLE_BK_COLLECTOR_NODEMAN_V3` 为 `true`；输出不是 `true`（空值或没有该变量）时，确认 `bkmonitor-values.yaml.gotmpl` 的 `monitor.extraEnvVars` 里有 `BKAPP_ENABLE_BK_COLLECTOR_NODEMAN_V3: 'true'`，再同步监控，同步后重新取 Pod 名核对：

```bash
# 1) 检查当前开关
kubectl -n blueking get pod "$bkMonitorApi" \
  -o jsonpath='{.spec.containers[0].env[?(@.name=="BKAPP_ENABLE_BK_COLLECTOR_NODEMAN_V3")].value}'; echo

# 2) 输出不是 true 时，同步监控
cd "$NEW_INSTALL_DIR/blueking"
helmfile -f 04-bkmonitor.yaml.gotmpl sync

# 3) 同步后 Pod 会重建，重新取 Pod 名并核对，应输出 true
bkMonitorApi=$(kubectl -n blueking get pods --no-headers -o custom-columns=:metadata.name | grep -E '^bk-monitor-api-[a-z0-9]+-[a-z0-9]+$' | head -1)
kubectl -n blueking get pod "$bkMonitorApi" \
  -o jsonpath='{.spec.containers[0].env[?(@.name=="BKAPP_ENABLE_BK_COLLECTOR_NODEMAN_V3")].value}'; echo
```

> **注意：**开关打开后，各场景的定时任务开始建 V3 策略，但 V2 订阅不再更新。从这一步到第 5 步切换完成之前，新增或修改的 bk-collector 配置（新 APM 应用、新自定义上报等）任何机器都收不到，**把第 1 步到第 5 步放在同一个变更窗口内**。

**2. 查看计划（不做任何改动）。**输出里每台目标主机一行，记下其中的 `host=<主机 ID>`：

```bash
kubectl -n blueking exec "$bkMonitorApi" -c bk-monitor-api -- sh -c 'cd /app/code && python manage.py upgrade_bk_collector_nodeman_v3'
```

**3. 建策略并准备（V2 不动）。**刷新策略、给目标主机安装 V3 但不启动、下发全部子配置，所有主机 V2 保持运行。输出中有 `[refresh failed]` 或 `[missing]` 时先排查再继续：

```bash
kubectl -n blueking exec "$bkMonitorApi" -c bk-monitor-api -- sh -c 'cd /app/code && python manage.py upgrade_bk_collector_nodeman_v3 --refresh --confirm --prepare_only'
```

**4. 单台灰度切换。**选一台主机（`<主机 ID>` 取自第 2 步），切换后按下文“上机核对”检查进程、端口和收发数据：

```bash
kubectl -n blueking exec "$bkMonitorApi" -c bk-monitor-api -- sh -c 'cd /app/code && python manage.py upgrade_bk_collector_nodeman_v3 --bk_host_ids <主机 ID> --confirm'
```

**5. 全量切换。**灰度通过后切换全部目标主机，命令较慢时放到后台运行并看日志，`[result]` 段出现即执行结束；有失败主机时用原命令重跑，已完成的部分不会重复执行：

```bash
kubectl -n blueking exec "$bkMonitorApi" -c bk-monitor-api -- sh -c 'cd /app/code && nohup python -u manage.py upgrade_bk_collector_nodeman_v3 --confirm > /tmp/upgrade_bk_collector.log 2>&1 &'
kubectl -n blueking exec "$bkMonitorApi" -c bk-monitor-api -- tail -f /tmp/upgrade_bk_collector.log
```

同一时间只运行一个升级命令，不要并行执行。升级前各节点的 `plugin/default/` 下通常都还没有 `bk-collector` 的 V3，目标主机以第 2 步的计划输出为准。

**上机核对**：节点管理3.0（bk-nodemgr）里的进程状态是同步快照，V3 反复重启时命令仍可能报告成功，**切换后以主机上的检查为准**。`<gse_home>` 指 GSE 安装目录：

```bash
# 进程：应只剩 V3 进程，可执行文件在 <gse_home>/plugin/default/bk-collector/bin/ 下
for p in $(pgrep -x bk-collector); do echo "pid=$p start=$(ps -o lstart= -p $p) exe=$(readlink -f /proc/$p/exe)"; done

# 端口：4317/4318/10205 等端口应由 V3 进程监听
ss -ltnp | grep bk-collector

# 重启次数：同一分钟内反复出现启动日志说明在反复重启（日志目录以节点管理3.0（bk-nodemgr）配置为准）
grep -a "register 'skywalking' component" <V3 日志目录>/bk-collector.log | tail -5

# 收发：receiver/exporter 计数持续增长、发送失败为 0
curl -s 127.0.0.1:4310/metrics | grep -E "^bk_collector_(uptime|receiver_handled_total|exporter_sent_total|exporter_send_failures_total)"
```

切换前检查遗留进程：有多个 V2 进程，或监听端口的进程不是 V2 pid 文件中的 pid，说明存在遗留进程，需要人工确认后处理。

**已知限制**

- 节点管理3.0（bk-nodemgr）不同版本生成的子配置文件名格式不同（如追加 `_host_<主机ID>`）。命令按配置文件的 `set` 字段（`deploy_policy_<策略ID>`）识别所属策略；在主机上按文件名对比 V2、V3 配置时需注意这一点。
- 应用配置生成失败的 APM 应用没有部署策略，切换后这类应用在该主机上不再有配置。执行前可刷新策略重新生成，并查看刷新失败的输出。
- 节点管理3.0（bk-nodemgr）中主机信息不完整（节点代际或操作系统为空）时，安装 V3 会返回参数错误，需要先在节点管理3.0修复主机信息。
- **切换后的回退流程尚未验证。**

#### bkunifylogbeat

> **TODO：待补充。**`bkunifylogbeat` 从节点管理（bk-nodeman）插件切换到节点管理3.0（bk-nodemgr）插件的操作步骤由日志侧提供，补充后写在这里。补充前，**不要停用存量的 V2 `bkunifylogbeat`**；其 V3 包的来源、上传路径及节点管理3.0可用状态仍需核实（见上一节的 TODO）。


#### bk-collector 升级命令使用说明

> **TODO：待补充。**`upgrade_bk_collector_nodeman_v3` 的具体用法（命令速查、参数、后台运行、结果判读、失败重跑）整理后写在这里，上文「bk-collector」一节中的链接指向本节。

## 可选：升级服务配置中心（bk-bscp）

服务配置中心（`bk-bscp`）是**可选升级**的产品：**仅当 7.2 已部署 `bk-bscp` 时执行本节**，未部署则整节跳过。它用独立的 `06-bkbscp.yaml.gotmpl` 同步，不在前面任何 `seq=third` 等批量命令范围内。升级前需已完成 CMDB 与 IAM V4 的升级（旧版 bscp 在 CMDB 切到 IAM V4 后业务相关功能会报错，升级到新版 bscp 后恢复，见「升级 CMDB（停服后迁移至 MongoDB 7.0）」一节的说明）；具体配置可参考 [install-bscp.md](https://github.com/TencentBlueKing/support-docs/blob/master/ZH/DeploymentGuides/7.3/install-bscp.md)，本环境对应的 values 位于 `environments/default/bscp/` 下。

```bash
cd "$NEW_INSTALL_DIR/blueking"
helmfile -f 06-bkbscp.yaml.gotmpl sync
kubectl -n blueking get pods,jobs | grep bscp
```

确认升级成功、权限中心已注册该系统（系统 ID 是 `bk-bscp`）后，为平台管理员补授系统管理员：

```bash
bash -o pipefail ./scripts/bk-admin.sh grant "${BK_DEFAULT_SUPERUSER_BK_USERNAME:?请先确认平台管理员}" iam4 system bk-bscp
```

升级完成后验证 bscp 的业务列表和权限申请链接能正常生成。

## 收尾检查

```bash
helmfile -f base-blueking.yaml.gotmpl list
helm list -n blueking
kubectl -n blueking get pods,jobs
```

逐项对比目标版本与当前 release，只补升尚未完成的 release，**不要**重复执行 CMDB 数据迁移工具。

# 升级验证

## 集群与版本

```bash
kubectl get nodes
kubectl get pvc -A
kubectl get pods -A
helm list -A
helm version --short    # 部署了 bkfara 应为 v3.22.1，否则保持 3.12.3 即可
helmfile --version      # 应为 0.142.0
helm plugin list        # 应有 diff 3.1.3
```

检查非 Ready 容器：

```bash
kubectl get pods -A -o json | jq -r '
  .items[]
  | select(any(.status.containerStatuses[]?;
      .ready == false and (.state.terminated.reason // "") != "Completed"))
  | [.metadata.namespace, .metadata.name,
     ([.status.containerStatuses[]? | select(.ready == false) | .name] | join(","))]
  | @tsv
'
```

## 域名与接口

```bash
BK_DOMAIN=$(yq '.domain.bkDomain' environments/default/custom.yaml)
for url in "https://$BK_DOMAIN" "https://$BK_DOMAIN/login/" "https://bkapi.$BK_DOMAIN"; do
  echo "===== $url ====="
  curl -kI --connect-timeout 5 "$url" || true
done
```

## 功能验证

1. 管理员与普通用户可以登录、退出和访问桌面
2. 用户管理数据源、IDP、部门、用户、密码策略正常（V3）
3. CMDB 模型、主机、业务、事件与权限注册正常
4. 权限中心 4.0（`bk_iam_v4`）可访问，`admin` 已具备权限中心管理员
5. 作业平台脚本执行与文件分发正常
6. PaaS 应用发布与 SaaS 后台任务正常
7. 节点管理（bk-nodeman）、节点管理3.0（bk-nodemgr）的 Agent、Proxy 心跳与插件状态正常
8. API 网关 API 调用、同步与发布正常；esb 组件已部署（`bk-apigateway-esb` Pod 正常），`bk_itsm` 的产品审批链路可用
9. 监控采集、告警、事件、日志检索正常，bkbase 指标链路 `install-test vmraw` 通过
10. 配置与渲染结果中不存在 `bk-login-web`、`bkuserapi-web` 旧引用
11. 消息通知渠道（mail/sms/voice/weixin）按需配置成功
12. BKAuth 版本为 `1.5.1`，`secret-encryption check` 输出 `legacy=0`，无 decrypt 错误日志

```bash
kubectl -n blueking exec deploy/bkauth -c bkauth -- /app/bkauth version
kubectl -n blueking exec deploy/bkauth -c bkauth -- /app/bkauth secret-encryption check -c /app/config.yaml
kubectl -n blueking logs deploy/bkauth -c bkauth --tail=200 | grep -i decrypt || echo "[ok] 无 decrypt 日志"
```

13. 业务 ID 与业务集沿用 7.2 的取值（`2` / `9991001`），没有变成 7.3 新装的 `1` / `1`

```bash
cd "${NEW_INSTALL_DIR}/blueking"

# 8 个字段逐个回读（清单见「管理员用户与业务 ID」），用同一个脚本解析 custom，避免模板语法干扰
p() { ./scripts/parse_gotmpl.sh "environments/default/$1" "$2"; }

p bkapigateway-custom-values.yaml.gotmpl \
  '.dashboard.extraEnvVars[] | select(.name | test("BCS_CLUSTER_BK_BIZ_ID|ES_INDEX")) | "\(.name)=\(.value)"'
p bkpaas3-custom-values.yaml.gotmpl '.apiserver.initialCluster.annotations.bkBizID'
p bknodeman-custom-values.yaml.gotmpl '.config.bluekingBizId'
p bcs-custom-values.yaml.gotmpl '.global.env.BK_BCS_businessId, .bcs-project-manager.migration.project.init.businessID'
p bkmonitor-custom-values.yaml.gotmpl '.monitor.config.defaultBkBizID'
p bklog-search-custom-values.yaml.gotmpl '.extraEnvVars[] | select(.name == "BKAPP_BLUEKING_BK_BIZ_ID") | .value'
```

除 `bknodeman` 的 `bluekingBizId` 应为 `9991001`（业务集）外，其余都应为 `2`。再确认运行中的 Pod 实际拿到的是新值：

```bash
kubectl -n blueking get deploy bk-apigateway-dashboard -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="BCS_CLUSTER_BK_BIZ_ID")].value}{"\n"}'
kubectl -n blueking get deploy bk-monitor --ignore-not-found -o yaml 2>/dev/null | grep -m1 defaultBkBizID || true
```

最后登录桌面确认「业务」列表是 7.2 现网业务、业务集归属正确。若出现 `1`，说明有一步照抄了 7.3 默认值，需回到「管理员用户与业务 ID」改正后重新渲染部署，并检查监控日志数据是否已落到错误业务。

14. 两个 MongoDB 实例并存，版本分别是 4.4 和 7.0

```bash
kubectl -n blueking exec sts/bk-mongodb -c mongodb -- mongosh --quiet --eval 'db.version()'    # 4.4.10
kubectl -n blueking exec sts/bk-mongodb7 -c mongodb -- mongosh --quiet --eval 'db.version()'   # 7.0.x
```

如果 gse / job / bkrepo 出现「数据为空」（主机列表空、历史作业查不到、镜像仓库空），说明连接串还指向 `mongodb7`，回到「把 gse / job / bkrepo 改回 4.4」核对三条 URI。

## 清理（验收后）

完成业务验收并观察稳定后，再安排：旧安装目录、4.4 的 `bk-mongodb`（gse/job/bkrepo 也切到 7.0 之后再退役）、CMDB 旧 PVC、搬库时留在中控机和 `bk-mongodb7` 上的 `/tmp/cmdb-mig`、BK User V2 数据库与工作负载、升级期间产生的临时 Pod/Job。

备份按变更管理要求保留，不要在升级完成当天删除。

### 撤销制品库旧平台凭证

仅在 `bk-repo` 与所有使用旧平台凭证的调用方均已切换，并完成业务验收、结束回退观察期后执行。验收应覆盖实际制品上传、下载及启用的依赖链路。以下命令使用 **7.3 网关正在使用的新凭证**鉴权，只删除轮换记录中属于 `bkdevops` 的旧 AK，不删除应用账号及其余凭证。请使用与创建时相同的部署目录和集群。

```bash
(
  set +x
  set -eo pipefail
  cd "${NEW_INSTALL_DIR:?未设置新部署目录}/blueking"
  bkRepoRotationFile=environments/default/bkrepo-platform-rotation.txt
  mapfile -t bkRepoRotation < "$bkRepoRotationFile"
  bkRepoOldAk=${bkRepoRotation[0]:-}
  bkRepoNewAk=${bkRepoRotation[1]:-}
  bkRepoOldAk=${bkRepoOldAk%$'\r'}
  bkRepoNewAk=${bkRepoNewAk%$'\r'}
  if [[ ${#bkRepoRotation[@]} -ne 2 || -z "$bkRepoOldAk" || -z "$bkRepoNewAk" || "$bkRepoOldAk" == "$bkRepoNewAk" ]]; then
    printf '%s\n' '新旧 AK 的轮换记录缺失或不一致，停止撤销。' >&2
    exit 1
  fi

  bkRepoValues=$(helm -n blueking get values bk-repo -a -o yaml)
  bkRepoScheme=$(printf '%s\n' "$bkRepoValues" | yq e '.bkDomainScheme // ""' -)
  bkRepoHost=$(printf '%s\n' "$bkRepoValues" | yq e '.gateway.host // ""' -)
  bkRepoPath=$(printf '%s\n' "$bkRepoValues" | yq e '.bkWebSiteAccess | select(.mode == "subpath") | .subPath // ""' -)
  : "${bkRepoScheme:?未读取到制品库访问协议}" "${bkRepoHost:?未读取到制品库网关域名}"
  bkRepoUrl="${bkRepoScheme}://${bkRepoHost}${bkRepoPath%/}"

  bkRepoNewAuth=$(kubectl -n blueking exec deploy/bk-repo-bkrepo-gateway -c gateway -- printenv BK_REPO_AUTHORIZATION)
  bkRepoActivePair=
  if [[ "$bkRepoNewAuth" =~ ^Platform\ ([A-Za-z0-9+/]+=*)$ ]]; then
    bkRepoActivePair=$(printf '%s' "${BASH_REMATCH[1]}" | base64 -d)
  fi
  if [[ "${bkRepoActivePair:-}" != "$bkRepoNewAk:"?* ]]; then
    printf '%s\n' '当前制品库网关未使用本次生成的新 AK，停止撤销。' >&2
    exit 1
  fi

  bkRepoRequest() {
    printf 'Authorization: %s\nX-BKREPO-UID: admin\n' "$bkRepoNewAuth" |
      jq -Rr '"header = " + (. | @json)' |
      curl -fsS --config - -H 'Accept: application/json' "$@"
  }

  bkRepoListUrl="${bkRepoUrl}/auth/api/account/credential/list/bkdevops"
  bkRepoRequest "$bkRepoListUrl" |
    BK_REPO_OLD_AK="$bkRepoOldAk" BK_REPO_NEW_AK="$bkRepoNewAk" jq -e '
      .code == 0
      and any(.data[]; .accessKey == env.BK_REPO_NEW_AK and .status == "ENABLE")
      and any(.data[]; .accessKey == env.BK_REPO_OLD_AK)
    ' >/dev/null || { printf '%s\n' '新凭证鉴权或新旧 AK 核对失败，未撤销。' >&2; exit 1; }

  read -r -p '已确认所有调用方切换且回退观察期结束？输入 yes 以撤销旧凭证：' bkRepoConfirm
  [[ "$bkRepoConfirm" == yes ]] || exit 1
  bkRepoOldAkPath=$(printf '%s' "$bkRepoOldAk" | jq -sRr '@uri')
  bkRepoRequest -X DELETE "${bkRepoUrl}/auth/api/account/credential/bkdevops/${bkRepoOldAkPath}" |
    jq -e 'if .code == 0 and .data == true then "旧平台凭证已撤销" else error("旧平台凭证撤销失败") end'

  bkRepoRequest "$bkRepoListUrl" |
    BK_REPO_OLD_AK="$bkRepoOldAk" BK_REPO_NEW_AK="$bkRepoNewAk" jq -e '
      if .code == 0 and any(.data[]; .accessKey == env.BK_REPO_NEW_AK and .status == "ENABLE")
        and (any(.data[]; .accessKey == env.BK_REPO_OLD_AK) | not)
      then "回查通过：新凭证有效，旧 AK 已不在列表中" else error("旧凭证撤销结果未通过回查") end
    '
)
```

如删除或回查失败，先用新凭证核对列表，不要重复执行删除。旧凭证撤销后，直接恢复引用旧 AK/SK 的 Helm revision 不会恢复鉴权；如需回退，必须让回退配置继续使用有效凭证。

# 新产品部署

升级并验收完成后，如需部署 7.3 的新产品，按各产品的**单租户部署文档**操作。本章先列出文档入口，与升级环境相关的差异（已有的 values、密钥、业务 ID、域名等）以及具体命令，后续按产品补充。

> 下面的链接都在 `TencentBlueKing/support-docs` 仓库的 `ZH/DeploymentGuides/7.3/` 目录下。**该仓库不对匿名访问开放**，需用有权限的 GitHub 账号打开；链接指向 `master` 分支。

| 产品 | 说明 | 单租户部署文档 |
| --- | --- | --- |
| AIDev | 蓝鲸 AIDev 平台（`bk-aidev`），7.3 新增产品。**强依赖流程引擎服务（`bk_flow_engine`），须先确认它已部署**，见下方「AIDev 的前置依赖」。数据库须提前创建，见前文「[补齐新增组件的数据库](#补齐新增组件的数据库)」 | [install-bkaidev.md](https://github.com/TencentBlueKing/support-docs/blob/master/ZH/DeploymentGuides/7.3/install-bkaidev.md) |
| BKFara | 分析处置平台（`bkfara`），7.3 新增产品。部署前中控机 helm 须先升到 `3.22.1`，数据库同样见「[补齐新增组件的数据库](#补齐新增组件的数据库)」；开始前请先阅读该文档的前置依赖 | [install-bkfara.md](https://github.com/TencentBlueKing/support-docs/blob/master/ZH/DeploymentGuides/7.3/install-bkfara.md) |
| 图表平台（BKVision） | 蓝鲸数据体系中的可视化工具，可选 | [install-bkvision.md](https://github.com/TencentBlueKing/support-docs/blob/master/ZH/DeploymentGuides/7.3/install-bkvision.md) |

**AIDev 的前置依赖：流程引擎服务（`bk_flow_engine`）。**流程引擎服务不是 7.3 的新产品，但 AIDev 强依赖它，部署 AIDev 前必须先确认它已就绪：

- 7.2 已部署流程引擎的环境：已在前文「升级 SaaS」里的可选步骤中升级，这里只需确认升级结果；
- 7.2 没有部署的环境：先按其单租户部署文档新装，再部署 AIDev：[install-bkflow.md](https://github.com/TencentBlueKing/support-docs/blob/master/ZH/DeploymentGuides/7.3/install-bkflow.md)。

本升级方案已覆盖的产品，对应的单租户文档仅作对照参考：

- 基础套餐：[install-bkce.md](https://github.com/TencentBlueKing/support-docs/blob/master/ZH/DeploymentGuides/7.3/install-bkce.md)
- 持续集成套餐：[install-ci-suite.md](https://github.com/TencentBlueKing/support-docs/blob/master/ZH/DeploymentGuides/7.3/install-ci-suite.md)
- 监控日志套餐（基础计算平台）：[install-co-suite.md](https://github.com/TencentBlueKing/support-docs/blob/master/ZH/DeploymentGuides/7.3/install-co-suite.md)
- 服务配置中心（BSCP）：[install-bscp.md](https://github.com/TencentBlueKing/support-docs/blob/master/ZH/DeploymentGuides/7.3/install-bscp.md)
- 各产品部署后需运维提前配置才能生效的功能项（主要给测试使用）：[deployed-config.md](https://github.com/TencentBlueKing/support-docs/blob/master/ZH/DeploymentGuides/7.3/deployed-config.md)

> **TODO：**补充每个新产品在本升级环境上的部署步骤、与升级后现状的差异（已有 values、业务 ID、域名、凭据、版本号）以及验收项。

# 关于 bk-admin 工具

常用子命令：

```bash
./scripts/bk-admin.sh grant BK_USERNAME iam4              # 权限中心管理员
./scripts/bk-admin.sh grant BK_USERNAME gw ALL            # API 网关管理员
./scripts/bk-admin.sh grant BK_USERNAME bkapp APP_CODE... # 开发者中心应用管理员
./scripts/bk-admin.sh su BK_USERNAME paas|bkrepo|log|...  # django 超管
./scripts/bk-admin.sh flush user                          # 刷新用户缓存
./scripts/bk-admin.sh cmsi [CHANNEL [template|on|off|JSON]]
```

# 回退

## 通用回退要点

1. 先恢复访问入口和流量，再恢复数据
2. 每个独立升级阶段只回退当前阶段，不要整体回退；BKAuth 单独算一个阶段，见下方 [BKAuth 回退](#bkauth-回退)
3. 老 `bk-mongodb`（4.4）没被改动，gse / job / bkrepo 回滚只需把三条连接串改回去；CMDB 已搬到 7.0 并做过 `migrate-tenant`，只能按备份恢复到 4.4，不能只回滚 Chart
4. SaaS 用 PaaS 版本管理与迁移前的数据库备份回滚
5. 未确认数据状态前，不要重复运行迁移工具
6. 用户管理 V3 切流后产生的数据不会自动回写 V2，正式升级前约定回滚时限

```bash
helm list -A
helm -n blueking history <release>
kubectl -n blueking logs job/<job> --all-containers --tail=300
kubectl -n <ns> describe pod <pod>
kubectl -n <ns> logs <pod> --all-containers --previous --tail=300
```

## IAM V4 回退

### 只回退已迁移的权限，重新迁移

如果只是需要把已迁移的权限清掉后重新迁移（例如迁移报告不符合预期，或迁移后发现数据有问题），**不需要销毁 V4 release 和重建库**，先 `reset` 再 `apply` 即可：

```bash
# 1. 回退已迁移的权限（--confirm 必须显式带上，否则命令不会执行）
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- \
  python manage.py upgrade_from_v3 reset --confirm

# 2. 重新迁移（--output 必填，报告写入该目录）
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- \
  python manage.py upgrade_from_v3 apply --output /tmp/v3-migration
kubectl -n blueking exec deploy/bk-iam-saas-web -c main -- cat /tmp/v3-migration/verify.md
```

- `reset` 删除的是 `apply` 写入的授权、用户组、管理空间和迁移角色，**不删除系统模型**。重新 `apply` 后，按「迁移」一节的标准检查 `verify.md`：每个系统的「多出」均为 **0**。
- 只适用于**依赖 V4 的产品尚未切换**、V4 里没有需要保留的新增权限的阶段。已有系统切到 V4 后，V4 中新增的授权会随 `reset` 一并丢失，严禁执行。
- 执行前确认 V3 侧写入仍处于冻结状态，避免两次迁移之间 V3 又产生新的变更；执行 `reset` 前建议先备份两个 V4 库（见下文的备份命令）。
- 若要连 V4 release 和库一起撤销，才使用下文的整体回退。

**仅适用于 `bk-iam-v4` 已部署（V3 权限可能已迁入 V4），但依赖 `bk_iam_v4` 的产品尚未升级／切换，且没有 V4 独有授权需要保留的阶段。**先人工确认所有接入系统仍使用 V3，并停止 V4 的管理操作；只销毁新 release 和重建 **`bk_iam_v4`、`bk_iam_saas_v4` 两个 V4 库**，不回滚用户管理，不删除 `bk-iam`、`bk-iam-saas` 或它们的数据库。若已有产品切到 V4，或 V4 出现不能丢弃的新增权限，禁止直接执行此步骤，需单独制定数据与接入系统回退方案。

下例仅适用于两个 V4 库都位于内置 `blueking/bk-mysql8:3306` 的情况；先核对已部署 release 的实际连接，非此情况不要执行数据库命令。销毁 release 前备份两个 V4 库，备份包含权限数据，限制文件权限并按要求留存：

```bash
(
  set -euo pipefail
  umask 077
  cd "${NEW_INSTALL_DIR:?未设置新部署目录}/blueking"
  helm -n blueking get values bk-iam-v4 -a -o json | jq -e '
    (."bk-iam".externalDatabase.default
      | .name == "bk_iam_v4" and .host == "bk-mysql8" and (.port | tonumber) == 3306)
    and (."bk-iam-saas".externalDatabase.default
      | .name == "bk_iam_saas_v4" and .host == "bk-mysql8" and (.port | tonumber) == 3306)
  ' >/dev/null || { printf 'V4 数据库不是内置 bk-mysql8，停止回退。\n' >&2; exit 1; }
  bkIamDbCount=$(kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -ec '
    MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -N -B -e \
      "SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME IN ('\''bk_iam_v4'\'', '\''bk_iam_saas_v4'\'');"
  ')
  [ "$bkIamDbCount" = 2 ] || { printf 'V4 两库不齐全，停止回退。\n' >&2; exit 1; }

  bkIamRollbackDir="$HOME/iam-v4-rollback-$(date +%Y%m%d-%H%M%S)"
  mkdir -m 700 "$bkIamRollbackDir"
  kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -ec '
    MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot --single-transaction --quick \
      --routines --triggers --events --hex-blob --set-gtid-purged=OFF \
      --databases bk_iam_v4 bk_iam_saas_v4
  ' > "$bkIamRollbackDir/iam-v4.sql"
  test -s "$bkIamRollbackDir/iam-v4.sql"
  sha256sum "$bkIamRollbackDir/iam-v4.sql"
  printf '备份目录：%s\n' "$bkIamRollbackDir"
  read -r -p '已确认无产品切流、备份可用，输入 yes 销毁 V4 release 并清空两库：' bkIamConfirm
  [ "$bkIamConfirm" = yes ] || exit 1

  helmfile -f base-blueking.yaml.gotmpl -l name=bk-iam-v4 destroy
  kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -ec '
    MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -uroot -e \
      "DROP DATABASE \`bk_iam_v4\`; CREATE DATABASE \`bk_iam_v4\` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
       DROP DATABASE \`bk_iam_saas_v4\`; CREATE DATABASE \`bk_iam_saas_v4\` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
  '
  [ -z "$(helm -n blueking list -a -q --filter '^bk-iam-v4$')" ] || {
    printf 'V4 release 尚未移除，停止验收。\n' >&2; exit 1;
  }
  bkIamDbState=$(kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -ec '
    MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -uroot -N -B -e \
      "SELECT (SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME IN ('\''bk_iam_v4'\'', '\''bk_iam_saas_v4'\'')),
              (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA IN ('\''bk_iam_v4'\'', '\''bk_iam_saas_v4'\''));"
  ')
  [ "$bkIamDbState" = "$(printf '2\t0')" ] || {
    printf 'V4 两库不存在或并非空库，停止验收：%s\n' "$bkIamDbState" >&2; exit 1;
  }
  printf 'V4 release 已移除，两库均存在且共 0 张表。\n'
)
```

确认 release 已不存在、两库均为 **0 张表**；任一步失败都先排查，不要直接重复清库。此回退不恢复到 V4 写入过的权限：V3 数据仍保留，解除 V3 写入冻结前确认接入系统仍走 V3。以后重新迁移时，保留原 V4 专用 `itsmSystemToken`，核对 RabbitMQ 的 V4 用户、vhost 和授权；按[升级权限中心 V3 → V4（单租户）](#升级权限中心-v3--v4单租户)重新部署、同步组织，并重新分析、确认报告后执行一次迁移。如果先前已从 V4 custom values 移除迁移数据库连接，还需在部署前重新配齐，不要直接在空库上重用旧报告。

## CMDB 回退

CMDB 的前端（`bk_cmdb_saas`）和后端（`bk-cmdb`）是两个独立部署，回退要按顺序来：**先停服（前端 + 后端）→ 回退前端 → 回退后端**。不要先回退后端——前端还是新版时会继续按新接口访问刚回退的旧后端，行为对不上。

**1. 先停服，前端和后端都停，避免回退过程中还有写入：**

```bash
kubectl -n blueking scale deploy -l app.kubernetes.io/instance=bk-cmdb --replicas=0
kubectl -n bkapp-bk0us0cmdb0us0saas-prod scale deploy/bk0us0cmdb0us0saas-m-web--web --replicas=0
```

**2. 回退前端：到 `$OLD_INSTALL_DIR` 执行部署命令**（不是 `$NEW_INSTALL_DIR`，拿的是 7.2 旧包）：

```bash
cd "$OLD_INSTALL_DIR/blueking"
./scripts/setup_bkce7.sh -i bk_cmdb_saas -f
```

**3. 回退后端：**

```bash
cd "$NEW_INSTALL_DIR/blueking"
helm -n blueking history bk-cmdb   # 确认本轮升级前最后一次稳定部署的 revision
helm -n blueking rollback bk-cmdb <迁移前的revision> --wait --timeout 10m
kubectl -n blueking get pods -l app.kubernetes.io/instance=bk-cmdb
```

> **`--wait` 可能因为多个微服务同时冷启动抢注册 ZK 而短暂超时报错（`context deadline exceeded`）**，这不代表回退失败，只是存活探针提前判定失败触发了重启。先用 `kubectl get pods` 确认全部 Deployment 都已 `Ready` 且无持续重启，再把同一条 `helm rollback` 命令重新跑一次——这次资源已经一致，会很快收敛，release 状态也会从 `failed` 刷新成 `deployed`，不需要重复任何数据操作。

**4. 回退 API 网关的 ESB JWT 开关。** 「升级 CMDB 前配置 ESB 公钥」一节把 API 网关的 `BK_ESB_CC_JWT_ENABLED` 改成了 `"true"`；CC 回退到 7.2 旧版本后，这个开关必须一起改回 `"false"`，否则旧版 ESB 继续按新开关校验 CMDB 的 JWT，会和刚回退的旧版 CMDB 对不上：

```bash
cd "$NEW_INSTALL_DIR/blueking"
yq -i '
  .bkEsb.extraEnvVars = ((.bkEsb.extraEnvVars // [] |
      map(select(.name != "BK_ESB_CC_JWT_ENABLED"))) +
      [{"name": "BK_ESB_CC_JWT_ENABLED", "value": "false"}])
' environments/default/bkapigateway-custom-values.yaml.gotmpl

# 回读确认已为 "false"
yq '.bkEsb.extraEnvVars[] | select(.name == "BK_ESB_CC_JWT_ENABLED")' \
  environments/default/bkapigateway-custom-values.yaml.gotmpl

helmfile -f base-blueking.yaml.gotmpl -l name=bk-apigateway sync
```

> 和正向升级时一样，`sync` 之后要等 `bk-apigateway-dashboard-post-migrate` 这个 Job 跑完（见「升级 CMDB 前配置 ESB 公钥」一节里取最新 Job 名称 + `kubectl wait --for=condition=complete` 的写法，这里不重复贴），再继续后面的验证。

> **如升级时已启用 IAM V3 回调兼容服务（`bk-cmdb-iamv3server`）：** 回退到旧版 CMDB 后旧版 authserver 自行接收 IAM V3 回调，不再需要该兼容服务。先把 IAM V3 回调地址改回旧版 authserver，再关闭开关并把副本数调为 0：
>
> ```bash
> kubectl -n blueking exec deploy/bk-cmdb-apiserver -c apiserver -- \
>   curl -s -X PUT "http://bk-cmdb-iamv3/update/callback_host" \
>   -H "Content-Type: application/json" \
>   -d '{"host":"http://bk-cmdb-auth.blueking.svc.cluster.local"}'
>
> cd "$NEW_INSTALL_DIR/blueking"
> yq -i '.cmdb.iamv3server.enabled = false' environments/default/custom.yaml
> kubectl -n blueking scale deploy/bk-cmdb-iamv3server --replicas=0
> ```

**5. 验证：** 前端访问正常、后端 Pod 全部 `Running` 且无异常重启、CC 页面核心功能（业务列表、主机）可用。

**如果回退后仍有问题（数据不一致、页面报错等），按下面步骤回滚老 `bk-mongodb`（4.4）后重来：**

1. 再次停服（这次只需要停后端，前端在第 2 步已经是旧版，不受影响）：

   ```bash
   kubectl -n blueking scale deploy -l app.kubernetes.io/instance=bk-cmdb --replicas=0
   ```

2. 用升级 CC 前做的那份备份（见「备份 cmdb 数据库」一节产出的 `cmdb-before-upgrade-*` 目录，或停机窗口最终备份里的同名目录），逐库 `mongorestore --drop` 恢复到老 `bk-mongodb`：

   ```bash
   bkCmdbBackupDir=/path/to/cmdb-before-upgrade-XXXXXXXX   # 替换成实际备份目录
   for bkCmdbDb in cmdb cmdb_events; do
     cat "$bkCmdbBackupDir/${bkCmdbDb}.archive.gz" | kubectl -n blueking exec -i bk-mongodb-0 -c mongodb -- bash -ec '
       mongorestore --drop --gzip --archive -u root --password "$MONGODB_ROOT_PASSWORD" --authenticationDatabase admin
     '
   done
   ```

   恢复前建议先用 `mongo ... db.getSiblingDB(name).stats()` 记一下当前文档数作基线，恢复后核对文档数与基线一致、`0 document(s) failed to restore`。

3. 重新拉起后端，确认全部 `Running` 且无重启后，**重新跑一次第 3 步的 `helm rollback` 命令**让 release 状态收敛成 `deployed`：

   ```bash
   kubectl -n blueking scale deploy -l app.kubernetes.io/instance=bk-cmdb --replicas=1
   kubectl -n blueking get pods -l app.kubernetes.io/instance=bk-cmdb
   helm -n blueking rollback bk-cmdb <迁移前的revision> --wait --timeout 10m
   ```

未在本节范围内的两件事：迁移产生的新 mongodb7（7.0）里的 `cmdb`／`cmdb_events` 两库需要另外清理，不属于"回退"步骤的一部分（回退不依赖它们是否被清掉）；权限中心 V4 的回退见上面的 [IAM V4 回退](#iam-v4-回退)。

## BKAuth 回退

**执行 migrate 之后不能只回退镜像**，旧版本只会用固定 nonce 解密，读不懂新格式密文，回退后所有 AppSecret 校验都会失败。风险窗口从**升级那一刻**就开始了，不是从迁移开始——升级后新建或轮换的 AppSecret 已经是新格式。

回退必须镜像和数据一起回：

```bash
# 1. 确认备份之后没有新增数据（有新增的会丢失）
kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -e "$1"' _ "
  SELECT COUNT(*) FROM bkauth.access_key WHERE created_at > '$(cut -d= -f2 /tmp/bkauth-backup-time.txt)';"

# 2. 原子切换
kubectl -n blueking exec sts/bk-mysql8 -c mysql -- bash -c \
  'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -e "$1"' _ "
  RENAME TABLE bkauth.access_key TO bkauth.access_key_broken,
               bkauth.access_key_bak TO bkauth.access_key;"

# 3. 再回滚镜像
helm -n blueking rollback bk-auth
```

切换后 Redis 里可能残留新格式密文，等 5 分钟 TTL 过期，或清理 `bkauth:*:ak:*` 相关 key。想"只回退镜像、保留已迁移数据"是做不到的。

## 节点管理（bk-nodeman）下线回退

撤销「迁移后调整三」里的下线操作：把 `ingress.enabled`、`saas.enabled` 改回 `true` 并再次同步 `bk-nodeman`，然后重新开启应用市场配置。

```bash
cd "$NEW_INSTALL_DIR/blueking"
f=environments/default/bknodeman-custom-values.yaml.gotmpl
cp -p "$f" "$f.bak-$(date +%Y%m%d%H%M%S)"
yq -i '.ingress.enabled = true | .saas.enabled = true' "$f"
yq '.ingress.enabled, .saas.enabled' "$f"   # 应都为 true

helmfile -f base-blueking.yaml.gotmpl -l name=bk-nodeman sync
kubectl -n blueking get deploy,svc,ingress | grep -i nodeman
```

同步后 `bk-nodeman-saas-api`、`bk-nodeman-saas-web` 两个 Deployment 和 Service，以及 `bk-nodeman` Ingress 会重新创建，等它们 Ready 再继续。应用市场重新开启（与 `disable_market` 对应的写法，在开发者中心 Web Pod 内执行）：

```bash
bkPaasWeb=$(kubectl -n blueking get pods \
  -l app.kubernetes.io/name=bkpaas3-apiserver,app.kubernetes.io/component=bkpaas3-web -o name | head -1)
kubectl -n blueking exec -i "$bkPaasWeb" -c web -- sh -c 'cd /app && python manage.py shell' <<'PY'
from paasng.accessories.publish.market.models import MarketConfig
from paasng.accessories.publish.sync_market.handlers import market_config_update_handler
from paasng.platform.applications.models import Application
app = Application.objects.get(code="bk_nodeman")
mc = MarketConfig.objects.update_enabled(app, True)
market_config_update_handler(sender=mc, instance=mc, created=False)
PY
```

执行后该应用恢复到市场可添加状态。已变灰的用户桌面图标不会自动恢复，需要用户重新从应用市场添加，或按需重新执行 `add_user_desktop_app.sh`。
