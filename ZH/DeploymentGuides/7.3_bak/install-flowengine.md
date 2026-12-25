# 部署流程引擎服务

流程引擎服务（`bk_flow_engine`）是**基础可选组件**，提供通用流程编排能力，不随基础套餐安装。部署前确认[基础套餐](install-bkce.md)和开发者中心已可用。

## 下载安装包

<!-- TODO(发布前): 将流程引擎的下载命令切换为正式的 bkdl-7.3-stable.sh。 -->

```bash
bkdl-7-devel.sh -r latest flow_engine
test -s "$INSTALL_DIR/saas/bk_flow_engine.tgz"
```

若在开发者中心页面发布，可在浏览器下载配套的 S-Mart 安装包。直链待提供期间，可将中控机已下载的原始包复制到浏览器所在电脑后上传。

| 应用 | 应用 ID | 浏览器下载链接 |
| --- | --- | --- |
| 流程引擎服务 | `bk_flow_engine` | TODO 待提供 |

## 部署流程引擎

### 使用脚本部署

首次部署前，确认中控机的 `python3` 可以导入 `cryptography.fernet`。在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
bash "$INSTALL_DIR/blueking/scripts/setup_bkce7_saas.sh" deploy bk_flow_engine
```

脚本首次导入默认变量时，会生成一把回调密钥和两枚内部令牌，按下表的对应关系导入各模块，无需先在页面逐项填写。脚本默认把这些变量导入为「全部环境」，生成值保存在 `$INSTALL_DIR/saas/bk_flow_engine_secret.env`，新建文件权限为 `0600`。首次部署不要加 `--skip-default-env`。续跑时保留该文件；若应用已部署但文件缺失，先在开发者中心核对两个模块原有配置，不要通过重新生成密钥来续装。变量导入失败时，参见[流程引擎变量导入失败](troubles/deploy-saas.md#flow-engine-reserved-env)。

已部署后，如果只需重发一个模块，指定 `--module default` 或 `--module default-engine`，并且**必须加 `--skip-default-env`**，保留已有回调密钥和模块间令牌。需新增单个变量时，按[通过命令配置并保留已有配置](manual-install-saas.md#add-saas-env-keep-existing)操作，不要用 values 批量导入替代。

### 在开发者中心部署

1. 按[SaaS 页面发布流程](manual-install-saas.md#publish-saas-in-paas)上传安装包，确认应用 ID 为 `bk_flow_engine`。只上传安装包不会生成回调密钥或内部令牌。
2. 发布前，在 [Linux 中控机](prepare-bkctrl.md)的终端用 `openssl` 生成一把回调密钥和两枚内部令牌。此时不需要先部署 BKFlow，不需要进入 Pod，也不需要安装 Python 包。使用脚本部署时会自动生成，无需手动执行这一步。

   ```bash
   # 第 1 行输出：两个模块共用的 Fernet 回调密钥
   openssl rand -base64 32 | tr '/+' '_-'
   # 第 2、3 行输出：依次为 default、default-engine 各自的内部令牌
   openssl rand -hex 16
   openssl rand -hex 16
   ```

   回调密钥为 44 个字符，复制时保留末尾的 `=`；两个内部令牌各为 32 个十六进制字符，取值应不同。不要将生成值粘贴到文档或共享日志。

   在开发者中心的「模块配置 → 环境变量」中，分别选择 `default`（接口模块）和 `default-engine`（引擎模块），按下表添加**生产环境**变量，并标为敏感变量。

   | 环境变量 | `default`（接口模块） | `default-engine`（引擎模块） |
   | --- | --- | --- |
   | `BKFLOW_DEFAULT_CALLBACK_KEY` | 第 1 行输出 | 与 `default` 相同的密钥 |
   | `APP_INTERNAL_TOKEN` | 第 2 行输出 | 第 3 行输出 |
   | `DEFAULT_ENGINE_APP_INTERNAL_TOKEN` | 第 3 行输出（引擎模块自己的令牌） | 不配置 |
   | `INTERFACE_APP_INTERNAL_TOKEN` | 不配置 | 第 2 行输出（接口模块自己的令牌） |

   正常情况下沿用 `BKFLOW_PLATFORM_API_MODE=apigw` 和 `BKFLOW_CREDENTIAL_CIPHER=AES` 的应用默认值，不必手动新增变量；模块互访和回调地址优先使用 PaaS 服务发现，只有默认地址不适用时才需要覆盖。
3. 在「部署管理」选择生产环境和本次上传的版本。先发布 `default`，确认成功后再发布 `default-engine`。两个模块均发布成功后，从生产环境的「访问」入口打开应用，运行一条测试流程，确认任务能提交到引擎并返回执行结果。

## 授权

确认模块在开发者中心均为部署成功，再在中控机为管理员账号授予应用和网关管理权限：

```bash
cd "$INSTALL_DIR/blueking"
source "$HOME/.config/blueking/env.sh"
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" bkapp bk_flow_engine
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" gw bk-flow-engine
```

- `bk-admin.sh grant ... bkapp bk_flow_engine`：授予开发者中心应用 `bk_flow_engine` 的应用管理员（`ADMINISTRATOR`）角色，用于管理该应用。执行前会确认应用存在。如后续有平台服务通过服务虚拟用户调用该应用且遇到应用级鉴权限制，可按需为 `$BK_ADMIN_VIRTUAL_USER_BK_USERNAME` 追加相同授权。
- `bk-admin.sh grant ... gw bk-flow-engine`：授予 API 网关 `bk-flow-engine` 的网关管理员（`MAINTAINER`）角色，用于管理该网关。执行前会确认网关存在且归属当前环境，校验不通过时不会写入。

社区版流程引擎不单独注册权限中心 4.0 系统，不执行 `iam4 system`。它的应用内系统超级管理员和空间管理员需单独授权，按需执行：

```bash
# 系统超级管理员：可进入 Admin 管理端管理全局配置和空间
./scripts/bk-admin.sh su "$BK_DEFAULT_SUPERUSER_BK_USERNAME" bkflow

# 空间管理员：可管理当前环境的全部空间
./scripts/bk-admin.sh grant "$BK_DEFAULT_SUPERUSER_BK_USERNAME" bkflow ALL
```

也可将 `ALL` 换成一个或多个数字空间 ID，以只授权指定空间。`su ... bkflow` 只授予流程引擎系统超级管理员（`is_superuser`），不会加入空间管理员；`grant ... bkflow` 只把用户加入空间的 `superusers` 管理员列表，不会授予系统超级管理员。`grant ... bkflow` 会先校验全部空间 ID 为数字、存在且归属当前环境，任一不满足时整体退出、不写入；`ALL` 只处理执行时已存在的空间，当前环境没有空间时会报错，后续新建的空间需重新授权，因此应在创建空间后执行，例如完成[为 BKFara 准备流程引擎空间](#prepare-bkfara-space)后再授权。

## 添加桌面图标

部署完成后，将「流程引擎服务」设为默认桌面应用。用户首次打开蓝鲸桌面时，会自动获得该图标：

```bash
cd "$INSTALL_DIR/blueking"
./scripts/set_desktop_default_app.sh -a 'bk_flow_engine'
```

如果平台管理员已经打开过蓝鲸桌面，已有桌面不会自动补上图标。在同一目录执行以下命令，为该管理员添加图标。`-u` 使用管理员的 `BK_USERNAME`，不是登录名：

```bash
source "$HOME/.config/blueking/env.sh"
./scripts/add_user_desktop_app.sh -u "$BK_DEFAULT_SUPERUSER_BK_USERNAME" -a 'bk_flow_engine'
```

## 访问

在蓝鲸桌面打开「流程引擎服务」，检查页面可访问，并用一个测试流程验证执行记录。若后续部署 [AIDev](install-bkaidev.md)，此时可以初始化流程类智能体；若部署 [BKFara](install-bkfara.md)，还需准备下列流程引擎空间。

<a id="prepare-bkfara-space" name="prepare-bkfara-space"></a>

## 为 BKFara 准备流程引擎空间

部署 BKFara 前必须完成此步骤。确认流程引擎生产环境已就绪、`bk-flow-engine` 网关已发布到生产环境，且应用 `bk_fara` 已获得创建空间接口的调用权限；如发布包未预授权，请在 API 网关按需授权。然后在中控机执行：

```bash
cd "$INSTALL_DIR/blueking"
./scripts/bk-flow-space-init.sh --write
```

脚本先查询已有的 `bkfara` 空间，确认不存在时才创建；再次执行会复用同一个空间，返回相同的 JSON `space_id`。成功后，脚本在 `~/.config/blueking/env.sh` 中保存 `BKFLOW_DEFAULT_SPACE_ID`，不重复追加。`--write` 同时更新 `environments/default/bkfara-custom-values.yaml.gotmpl` 中的 `global.bkfara.config.extraEnv.BKFLOW_SDK_DEFAULT_SPACE_ID`，供 BKFara 部署使用。这个数字 ID 不是 AIDev 的空间标识。

若脚本无法查询空间，请先在流程引擎「空间管理」中核对 `bkfara` 空间并取得数字 ID，再给上述命令加 `--space-id` 并保留 `--write`，无需重新创建空间。
