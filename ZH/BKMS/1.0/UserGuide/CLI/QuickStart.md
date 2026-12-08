# 命令行工具快速上手

## 介绍

`bkms-cli` 是蓝鲸服务治理平台提供的命令行工具，支持查看应用基础信息、构建、部署和查询部署结果等功能。

## 安装

安装前先到 [GitHub Releases](https://github.com/TencentBlueKing/blueking-service-governance/releases) 确认要使用的版本。生产和流水线环境应固定版本，不要使用 `latest`。

通过 npm 安装（需要 Node.js 18+）：

```shell
npm i -g @blueking/bkms-cli@<version>
```

或使用 Go 安装（需要 Go 1.25.5+）：

```shell
go install github.com/TencentBlueKing/blueking-service-governance/bkms-cli@<version>
```

升级时将 `<version>` 替换为目标版本号，并在升级前查看该版本的变更说明。

## 用户登录

使用本工具需要认证用户的身份，如果未认证或认证信息已过期，需要重新登录以更新认证信息。

### 交互式登录

`bkms-cli` 提供交互式的用户登录能力，执行 `bkms-cli login` 命令即可登录：

```shell
$ bkms-cli login
Now we will open your browser...
Please copy and paste the access_token from your browser.
>>> AccessToken: ********  # 从唤起的浏览器窗口中复制并粘贴 AccessToken
User login... success!
```

### 无浏览器环境登录

在远程服务器等无法拉起本地浏览器的环境执行 `bkms-cli login` 时，终端会提示无法自动打开浏览器。

此时可在本地浏览器访问 `https://bkms.example.com/user_token/token?redirect_login=true`（将 `bkms.example.com` 替换为实际平台域名），复制页面展示的 `access_token` 值，然后在终端执行 `bkms-cli login --access-token <token>` 完成登录。

## 凭据安全

- 只在可信终端中完成登录，不要在聊天、工单、截图或命令日志中传递 Token。
- 使用 `--access-token` 时避免命令被 shell 历史或进程列表记录，登录后及时清理相关记录。
- CLI 配置保存在当前用户目录下。不要共享该目录，并确保配置文件仅当前用户可读写。
- 自动化任务应使用专用账号和独立凭据，不要复用个人 Token。
