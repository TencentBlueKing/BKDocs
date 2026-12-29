# 渠道配置与迁移

部署 `bk-cmsi` 后，需要为实际使用的通知渠道（`mail`、`sms`、`voice`、`weixin`）写入供应商配置或自定义回调地址。

> **安全提示**：请在受控终端执行渠道配置，避免将真实 SMTP 密码、腾讯云密钥或微信 Secret 写入文档、Git 仓库或公开日志。敏感字段在写入数据库时会自动加密存储。

## 配置方式概览

`bk-cmsi` 提供两种命令行配置入口：

1. **中控机脚本（推荐社区版 7.3 部署环境使用）**：通过部署脚本 `./scripts/bk-admin.sh cmsi` 查看模板、保存配置与启停渠道。
2. **容器内 Management Command**：在 `bk-cmsi` Pod 内执行 `python manage.py configure_channel` / `list_channels`，适合多租户精细化配置或脚本自动化。

## 一、使用中控机脚本配置（`bk-admin.sh`）

在中控机进入蓝鲸部署目录执行：

```bash
cd "$INSTALL_DIR/blueking"

# 1. 查看渠道配置模板（将 mail 替换为 sms / voice / weixin 可查看对应模板）
./scripts/bk-admin.sh cmsi mail template

# 2. 写入渠道配置（布尔值使用 JSON 小写 true / false）
./scripts/bk-admin.sh cmsi mail '<渠道配置 JSON>'

# 3. 查看已配置的全部渠道
./scripts/bk-admin.sh cmsi

# 4. 启用或停用指定渠道
./scripts/bk-admin.sh cmsi mail enable
./scripts/bk-admin.sh cmsi mail disable
```

## 二、使用 Management Command 配置（`configure_channel`）

在 `bk-cmsi` 容器内按 `(tenant_id, channel_type)` 执行配置（存在即更新，不存在即创建）。单租户模式或配置多租户兜底渠道时，`<tenant_id>` 填 `default`。

### 1. 邮件渠道（`mail`）

使用内置 SMTP 服务器发送邮件：

```bash
python manage.py configure_channel default --config '{
    "channel_type": "mail",
    "enabled": true,
    "settings": {
        "smtp_host": "smtp.example.com",
        "smtp_port": 465,
        "smtp_user": "noreply@example.com",
        "smtp_pwd": "<password>",
        "smtp_usessl": true,
        "smtp_usetls": false,
        "mail_sender": "noreply@example.com"
    }
}'
```

| 参数 | 必填 | 默认值 | 说明 |
| --- | --- | --- | --- |
| `smtp_host` | 是 | 无 | SMTP 服务器地址 |
| `smtp_port` | 是 | `25` | SMTP 端口（常见为 `25`、`465`、`587`） |
| `smtp_user` | 是 | 无 | SMTP 登录账号 |
| `smtp_pwd` | 是 | 无 | SMTP 登录密码（自动加密存储） |
| `smtp_usessl` | 否 | `false` | 是否启用 SSL 连接 |
| `smtp_usetls` | 否 | `false` | 是否启用 STARTTLS 加密 |
| `mail_sender` | 否 | `blueking@bking.com` | 默认发件人邮箱地址 |

### 2. 短信渠道（`sms`）

使用内置腾讯云短信服务发送通知：

```bash
python manage.py configure_channel default --config '{
    "channel_type": "sms",
    "enabled": true,
    "settings": {
        "qcloud_app_id": "<app_id>",
        "qcloud_app_key": "<app_key>",
        "qcloud_sms_sign": "【腾讯蓝鲸】"
    }
}'
```

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| `qcloud_app_id` | 是 | 腾讯云短信应用 `SDKAppID` |
| `qcloud_app_key` | 是 | 腾讯云短信应用 `AppKey`（自动加密存储） |
| `qcloud_sms_sign` | 否 | 短信签名；发送内容未以 `【` 开头时会自动补全签名 |

> 发送短信前，需先在腾讯云短信控制台完成短信签名与正文模板的申请与审核。

### 3. 语音渠道（`voice`）

使用内置腾讯云语音通知服务发送语音播报：

```bash
python manage.py configure_channel default --config '{
    "channel_type": "voice",
    "enabled": true,
    "settings": {
        "qcloud_app_id": "<app_id>",
        "qcloud_app_key": "<app_key>"
    }
}'
```

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| `qcloud_app_id` | 是 | 腾讯云语音应用 `SDKAppID` |
| `qcloud_app_key` | 是 | 腾讯云语音应用 `AppKey`（自动加密存储） |

### 4. 微信渠道（`weixin`）

通过 `wx_type` 指定企业微信（`qy`）或微信公众号（`mp`）。完整前置配置与用户绑定流程详见 [微信通知接入](WeChat.md)。

```bash
# 企业微信示例
python manage.py configure_channel default --config '{
    "channel_type": "weixin",
    "enabled": true,
    "settings": {
        "wx_type": "qy",
        "corp_id": "<corp_id>",
        "corp_secret": "<corp_secret>",
        "agent_id": "<agent_id>"
    }
}'
```

### 5. 自定义回调渠道（`custom_channel_url`）

如果希望将某渠道请求直接转发到企业自建通知服务，可在配置 JSON 中指定非空 `custom_channel_url`，具体协议见 [自定义消息渠道协议](../../DevelopTools/CustomChannel.md)：

```bash
python manage.py configure_channel default --config '{
    "channel_type": "sms",
    "enabled": true,
    "custom_channel_url": "https://notify.example.com/api/send_sms",
    "settings": {}
}'
```

### 6. 查询渠道配置（`list_channels`）

```bash
python manage.py list_channels --tenant default
python manage.py list_channels --tenant default --channel_type mail
```

## 三、从 7.2 ESB 迁移渠道配置（`migrate_channels_from_esb`）

从 7.2 升级至 7.3 时，可使用 `migrate_channels_from_esb` 命令以只读方式读取原 `bk-apigateway` ESB 数据库（`esb_channel` 表）中的 `mail`、`sms`、`voice`、`weixin` 渠道配置，跳过空配置后写入 `bk-cmsi` 并自动加密敏感凭据。

```bash
# 1. 先执行 --dry-run 预览迁移计划（敏感字段自动脱敏，不写库）
ESB_DB_PASSWORD='<password>' python manage.py migrate_channels_from_esb \
  --esb-db-host <host> \
  --esb-db-port 3306 \
  --esb-db-user <user> \
  --esb-db-name bk_esb \
  --tenant default \
  --dry-run

# 2. 核对输出无误后，去掉 --dry-run 正式迁移
ESB_DB_PASSWORD='<password>' python manage.py migrate_channels_from_esb \
  --esb-db-host <host> \
  --esb-db-port 3306 \
  --esb-db-user <user> \
  --esb-db-name bk_esb \
  --tenant default
```

如果容器内与旧 ESB 共用同一 MySQL 实例且当前账号具备 `bk_esb.esb_channel` 查询权限，可直接复用容器环境变量：

```bash
ESB_DB_PASSWORD="$MYSQL_PASSWORD" python manage.py migrate_channels_from_esb \
  --esb-db-host "$MYSQL_HOST" \
  --esb-db-port "$MYSQL_PORT" \
  --esb-db-user "$MYSQL_USER" \
  --esb-db-name bk_esb \
  --tenant default \
  --dry-run
```

### 迁移注意事项

- **只读来源**：命令对 ESB 数据库仅执行只读 `SELECT`，不会修改原 ESB 配置。
- **目标租户选择**：`--tenant` 为必填项。未开启多租户时填 `default`；开启多租户时填具体租户 ID（填 `default` 表示写入所有租户共用的兜底渠道）。
- **仅迁移数据库配置**：若旧环境通过直接修改 ESB 源码中的 `components/generic/templates/cmsi/toolkit/configs.py` 配置渠道，数据库中无记录会被视为空配置跳过，请改用 `configure_channel` 手工配置。
- **冲突保护与 `--overwrite`**：若目标租户对应渠道已非初始默认配置（含手工修改或重复执行迁移），命令默认整批拒绝写入；确认需要覆盖时，请先备份 `channel_tenantchannel` 与 `channel_tenantchannelsensitiveinfo` 两张表，再显式添加 `--overwrite`。覆盖时 ESB 管理的字段（含空值、`is_active`、`dest_url`）以 ESB 为准，`bk-cmsi` 独有字段保留不变。
- **`dry-run` 动作说明**：

| `action` | 含义 |
| --- | --- |
| `create` | 目标租户尚无该渠道，将新建 |
| `update` | 目标渠道仍为默认配置，将直接写入 |
| `conflict` | 目标渠道已非默认配置，未加 `--overwrite` 时正式执行会整批拒绝 |
| `overwrite` | 目标渠道已非默认配置，已加 `--overwrite`，将按规则覆盖 |

- **多 `board` 过滤**：若同一渠道在不同 `board` 下存在多条有效配置，可通过 `--board <board>` 指定来源；同一 `board` 下存在重复记录时请先在 ESB 中清理。

## 四、验证发送

配置完成后，可通过蓝鲸 API 网关管理页面验证渠道可用性：

1. 进入蓝鲸 API 网关（`apigw.<主域名>`），打开 `bk-cmsi` 网关。
2. 进入「在线调试」，选择 `prod` 环境及对应发送接口（如 `send_mail`、`send_sms`）。
3. 填写接收人（`receiver__username` 或 `receiver`）及消息内容，发起请求并确认实际收到通知。
