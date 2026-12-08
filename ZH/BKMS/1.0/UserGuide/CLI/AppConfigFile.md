# 应用配置文件管理

`bkms-cli app app-cfg-file` 用于查看和修改应用配置文件：

- `view`：查看配置内容和元数据
- `edit`：更新配置内容

配置分为默认配置 `content` 和环境覆盖配置 `overlayContent`。指定 `--env` 时操作环境覆盖层；最终生效内容为两者合并后的 `compiledContent`。

## 查看配置

```shell
bkms-cli app app-cfg-file view \
  --app <app-id> \
  [--env <env-name>] \
  [--name <file-name>] \
  [-o json|yaml|jq=<expr>]
```

存在多个配置文件时，通过 `--name` 指定文件名。

示例：

```shell
# 查看默认配置
bkms-cli app app-cfg-file view --app my-trpc-app

# 查看指定环境的覆盖配置
bkms-cli app app-cfg-file view --app my-trpc-app --env test -o json

# 导出配置内容
bkms-cli app app-cfg-file view \
  --app my-trpc-app \
  -o 'jq=.content' > trpc_go.yaml
```

## 修改配置

```shell
bkms-cli app app-cfg-file edit \
  --app <app-id> \
  [--env <env-name>] \
  [--name <file-name>] \
  (-f <file-path> | --file-content <content>) \
  [--description <desc>] \
  [--view-compiled-content]
```

| 参数 | 说明 |
| --- | --- |
| `--app` | 应用 ID |
| `--env` | 环境名称；省略时修改默认配置 |
| `--name` | 配置文件名；存在多个文件时需要指定 |
| `-f` | 从本地文件读取内容 |
| `--file-content` | 直接传入配置内容，与 `-f` 二选一 |
| `--description` | 本次修改的版本说明 |
| `--view-compiled-content` | 更新后输出合并结果 |

示例：

```shell
bkms-cli app app-cfg-file edit \
  --app my-trpc-app \
  --env test \
  -f trpc_go_test.yaml \
  --description "调整测试环境端口" \
  --view-compiled-content
```

> **安全提示：** 导出的文件和 `compiledContent` 可能包含渲染后的配置。不要把密码、Token、私钥等敏感变量渲染进配置文件；本地文件使用完后及时安全删除，不要提交到代码仓库或上传到工单。

## 常见问题

### `no app config file found`

确认应用 ID、环境名称是否正确，以及应用是否已初始化配置文件。

### `multiple app config files found`

通过 `--name` 指定错误信息中列出的配置文件名。

### `app config file is not editable`

配置由 BSCP 等外部系统管理，需要到对应系统修改。

### `only one of --file or --file-content can be specified`

`-f` 和 `--file-content` 只能使用一个。
