# 监控日志套餐部署问题案例

正常部署流程见[部署监控日志套餐](../install-co-suite.md)。

<a id="doris-max-map-count"></a>

## Doris BE 提示 `vm.max_map_count` 不足

### 表现

Doris FE 已就绪，但 BE 反复重启，主容器日志提示 `vm.max_map_count` 不足。`sysctl` 初始化容器显示 `Completed`，日志里却有 `Invalid argument`。本例的 Chart 将 `2000000` 渲染成了 `2e+06`，节点读到的值仍为 `262144`。

### 排查处理

1. 在中控机执行 `kubectl -n bkbase get pods -o wide`，确认 BE Pod 所在节点。核对 BE 主容器和 `sysctl` 初始化容器的日志，并在节点上执行 `sysctl -n vm.max_map_count` 读取实际值。
2. 按[部署 Doris 的前置要求](../install-co-suite.md#doris)，在所有可能承载 BE 的节点设置并持久化配套版本所需的值。使用十进制整数（例如 `2000000`），并逐节点回读；不要以初始化容器的 `Completed` 作为生效依据。
3. 若配套制品的渲染清单仍将值写成科学计数法，先确认是否使用了已修正的模板。若设置过覆盖，确认 `bkbase-helmfile/environments/custom/doris-values.yaml.gotmpl` 中的 `be.sysctl.maxMapCount` 为字符串（如 `"2000000"`）。从 `$INSTALL_DIR/bkbase-helmfile` 运行 `helmfile -f 00-doris.yaml template`，确认生成的命令是 `sysctl -w vm.max_map_count=2000000`；不要共享含凭据的完整渲染结果。
4. 节点参数生效后，观察现有 BE Pod 能否自行恢复。若原部署仍在等待，先等它返回，不并行重跑。确认 BE 全部就绪后，再继续部署 BKBase。

### 总结

本例在节点参数写入并回读成功后，原部署自行完成。无需删除 Pod 或 PVC，也无需延长 Helm 等待时间。

<a id="bkbase-webserver-scheme"></a>

## BKBase Webserver 因入口协议不一致启动失败

### 表现

BKBase 的迁移任务完成，但 Webserver 启动失败，日志显示访问用户服务时发生 TLS 证书校验错误。本例实际使用 HTTP 入口，但 Webserver 的用户服务地址被渲染成了 HTTPS。

### 排查处理

1. 核对基础套餐的 `bkDomainScheme` 和实际入口，再比对 BKBase Webserver 渲染后的用户服务、登录、API 网关和 IAM 前端地址。其他入口（例如 BCS）有独立协议时，以各自的实际配置为准。
2. 使用配套的 Webserver 模板。若复用了旧版 BKBase 自定义配置，在 `bkbase-helmfile/environments/custom/values.yaml` 中将 `bkDomainScheme` 合并为基础套餐的实际协议；若另有 Webserver 专用覆盖，也检查是否把 URL 写死。部署实际使用 HTTPS 时，应修复证书和信任链，不要改为 HTTP 或跳过校验来绕过错误。
3. 待原部署命令结束后，从中控机只处理 Webserver 对应的 release。先渲染核对 URL，确认无误后再同步。渲染内容可能含有凭据，仅在受控终端核对相关配置：

   ```bash
   cd "$INSTALL_DIR/bkbase-helmfile"
   helmfile -f 04-webserver.yaml.gotmpl -l name=bkbase-v4-webserver template
   helmfile -f 04-webserver.yaml.gotmpl -l name=bkbase-v4-webserver sync
   kubectl -n bkbase get deploy,pods
   ```

4. 确认 Webserver 的 Deployment 就绪，且启动日志不再出现协议或证书错误，再按[监控日志套餐部署步骤](../install-co-suite.md#deploy-bkbase)继续，最后从蓝鲸桌面打开 BKBase 验证访问。

### 总结

先区分入口协议配错与 HTTPS 证书不受信任。本例只校正 Webserver 的地址并同步该 release，不需要重新安装 BKBase 存储组件。
