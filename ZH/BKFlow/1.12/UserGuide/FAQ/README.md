# 常见问题

## 1. 为什么执行过的调试任务没有出现在普通任务列表中？

为避免调试数据干扰业务任务管理，BKFlow 默认将调试任务（Mock / 调试运行）与普通任务列表隔离，且默认不计入运营统计（可通过 `STATISTICS_INCLUDE_MOCK` 调整）。如需查看调试记录，请切换到调试任务视图或直接按任务 ID 查询。

## 2. 空间配置中的 `space_plugin_config` 能阻止插件执行吗？

不能。`space_plugin_config` 仅控制画布插件选择面板的**可见范围**（`allow_all` / `allow_list` / `deny_list`），不是执行权限开关。修改可见范围不会中断正在运行的任务，但如果隐藏了已有流程正在使用的插件，可能导致对应节点无法在画布中继续编辑，请在保存前仔细核对名单。

## 3. 修改 `canvas_mode` 后，为什么已有流程的画布样式没有变化？

`canvas_mode`（`horizontal` / `vertical`）仅对修改后**新建的流程**生效，不会自动转换已有流程模板的画布布局，避免破坏存量流程的节点排版。

## 4. API 插件的 `v2.0.0`、`v3.0.0` 和 `v4.0.0` 应该如何选择？

- **V2（`v2.0.0`，默认）**：适用于基础单版本 API 接入场景，无需额外配置。
- **V3（`v3.0.0`）**：需要使用 `enable_standard_response`（基于 HTTP 状态码判断成功）或自定义 `headers` 时，在 `list meta api` 响应中指定 `"version": "v3.0.0"`。
- **V4（`v4.0.0`）**：面向需要多业务版本管理、原生表单、执行快照固化、异步取消等能力的开放插件接入方，接入方式详见 [API 插件开发](../SystemAccess/api_plugin.md)。

## 5. 组合 Token 申请失败或自动续期未生效怎么办？

- **组合申请**：请确认服务侧已启用 `BKAPP_TOKEN_COMPOSITE_ENABLED=true`（默认开启），且请求体中仅传 `grants`（不能同时传顶层 `resource_type`/`resource_id`/`permission_type`），单次 `grants` 条数需在 1 至 32 条之间。
- **自动续期**：空间配置 `token_auto_renewal` 默认为 `true`，仅在重新申请相同授权集合或显式调用续期接口时刷新到期时间；普通业务接口校验 Token 不会自动续期，已过期或已撤销的 Token 也无法续期。

## 6. Mako 表达式渲染未生效或 HTTP 插件请求被拦截是什么原因？

- **Mako 白名单**：BKFlow 默认开启 `BKFLOW_MAKO_WHITELIST_MODE=enforce`，会对 Mako 表达式中的根标识符进行安全白名单校验，命中非法标识符时拦截并原样回显，避免模板注入风险。
- **HTTP 插件域名限制**：出于安全考虑，内置 HTTP 请求插件仅允许访问环境配置允许的域名列表；如需访问新的业务域名，请联系环境管理员在部署配置中放行。

## 7. 旧版本如何平滑升级到 Python 3.11 / Django 4.2？

- 升级需同步更新依赖环境至 Python 3.11 与 Django 4.2（采用 `bamboo-pipeline 4.0.6` 与 `bamboo-engine 3.0.7`），并确保 `bin/pre_release.sh` 中的数据库迁移全部执行成功。
- 若仍在使用 MySQL 5.7，BKFlow 已内置 Django 4.2 对 MySQL 5.7 的兼容补丁；若对接旧版蓝鲸平台接口，可通过设置 `BKFLOW_PLATFORM_API_MODE=legacy` 保留原有通知、审批与人员选择接口行为。
- 如计划将凭证加密算法切换为 `BKFLOW_CREDENTIAL_CIPHER=SM4`，须先将所有读写凭证的服务实例升级到支持 SM4 解密的版本，再开启 SM4 写入（开启后仍兼容读取历史 AES 密文）。
