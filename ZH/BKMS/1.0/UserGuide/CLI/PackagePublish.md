# 包发布

包发布用于在开发、测试等非生产环境中，将本地编译的二进制上传到目标 Pod 并重启业务进程。**生产环境严禁使用。**

## 使用前提

1. 执行机器能访问目标集群 API Server 或 BCS 网关。
2. 已在目标环境开启[开发模式](../Guide/TrpcDevMode.md)，并重新部署应用使配置生效。
3. `bkms-cli` 已登录并设置默认工作空间。
4. 执行账号具备目标 BCS 集群的项目查看、集群查看和命名空间域资源操作权限。
5. 待上传文件为目标容器操作系统和 CPU 架构可执行的二进制。

> **安全提示：** 包发布等同于向运行中的容器写入并执行代码。仅向确有调试需要的人员授予权限，操作完成后及时关闭开发模式并重新部署；不要用它绕过镜像构建、制品晋级和生产发布流程。

## 命令

```shell
bkms-cli app publish \
  --app <app-id> \
  --env <env-name> \
  --instance-ids <pod-name-1>,<pod-name-2> \
  -f /absolute/path/to/binary
```

| 参数 | 说明 |
| --- | --- |
| `--app` | 应用 ID |
| `--env` | 目标环境名称 |
| `--instance-ids` | 目标 Pod 名称，多个值用英文逗号分隔 |
| `-f` | 本地二进制的绝对路径 |

发布过程会依次处理目标 Pod。完成后可在「部署管理 → 实例列表」查看热更新状态、操作人和时间。

## 指定二进制路径

应用名称与容器内二进制名称不一致时，在应用环境变量中配置：

```text
BKMS_DEVMODE_BINARY_PATH=/usr/local/app/bin/server
```

配置后重新部署应用。tRPC 和 TAF 应用都会优先使用该路径，不再自动查找二进制。

未配置时，tRPC 按约定目录查找与应用同名的可执行文件；TAF 从运行中的业务进程识别可执行文件，因此执行发布时业务进程必须处于运行状态。

## 常见问题

### `cannot execute binary file`

二进制平台与目标容器不一致。以 Go 发布到 Linux amd64 为例：

```shell
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o <binary-name> .
```

### `Unauthorized: lost user`

用户 Token 已过期，重新执行 `bkms-cli login`。

### 找不到二进制

确认应用名称与二进制名称一致，或通过 `BKMS_DEVMODE_BINARY_PATH` 显式指定容器内路径，然后重新部署应用。
