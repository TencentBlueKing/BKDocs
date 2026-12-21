# 通配符说明

在配置主机或容器日志采集路径时，蓝鲸日志平台支持使用标准通配符批量匹配多个目录或日志文件。本文介绍各类通配符语法及常见日志路径配置示例。

## 一、通配符语法速查表

| 符号 | 含义 | 匹配示例 |
| --- | --- | --- |
| `*` | 匹配任意长度的任意字符（包含 0 个字符），不跨目录层级 | `/var/log/nginx/*.log` 匹配 `/var/log/nginx/access.log`、`/var/log/nginx/error.log` |
| `?` | 匹配单个任意字符 | `/data/logs/app_?.log` 匹配 `app_1.log`、`app_a.log`，不匹配 `app_10.log` |
| `[list]` | 匹配 `list` 中列出的任意**单个**字符 | `/data/logs/node[123].log` 匹配 `node1.log`、`node2.log`、`node3.log` |
| `[!list]` | 匹配**不在** `list` 中的任意单个字符 | `/data/logs/app_[!0].log` 匹配 `app_1.log`，不匹配 `app_0.log` |
| `[c1-c2]` | 匹配从 `c1` 到 `c2` 范围内的任意单个字符（如 `[0-9]`、`[a-z]`） | `/data/logs/worker_[0-9].log` 匹配 `worker_0.log` ~ `worker_9.log` |
| `{string1,string2,...}` | 匹配花括号中任意一个完整的子字符串（用英文逗号分隔，不要加空格） | `/var/log/nginx/{access,error}_*.log` 同时匹配 `access_*.log` 与 `error_*.log` |

## 二、常见日志路径配置示例

| 业务场景 | 推荐路径写法 | 说明 |
| --- | --- | --- |
| 采集目录下所有 `.log` 文件 | `/data/logs/order/*.log` | 仅匹配该目录一级文件，建议明确后缀避免采到临时文件或压缩包 |
| 按日期滚动的日志文件 | `/data/logs/app/server_202*.log` 或 `/data/logs/app/server_*.log` | 配合日志按天/按小时切割自动发现新文件 |
| 采集多个微服务子目录的日志 | `/data/logs/service-*/app.log` | `*` 可用于中间目录名，匹配所有 `service-` 开头的子目录 |
| 同时采集两类固定前缀日志 | `/data/logs/nginx/{access,error}.log` | 一条路径覆盖多个明确命名的日志文件 |
| 按编号区分的多进程日志 | `/data/logs/worker_[0-9]?.log` | 匹配两位编号进程日志（如 `worker_01.log` ~ `worker_99.log`） |

## 三、使用注意事项

1. **必须填写绝对路径**：Linux 路径需以 `/` 开头（如 `/data/logs/app/*.log`），Windows 路径需包含盘符（如 `D:\logs\app\*.log`）。
2. **避免匹配压缩包与二进制文件**：尽量不要直接写 `/data/logs/*`，应精确到后缀（如 `*.log`、`*.txt`），或在采集配置的 **路径黑名单** 中使用正则排除（例如排除 `.gz`、`.tar`、`.zip` 等归档文件：`.*\.(gz|zip|tar)$`）。
3. **控制单机匹配文件数量**：通配符若匹配到过多历史冷文件会增加采集端文件句柄与扫描开销，建议结合业务日志定期清理策略或按日期精确匹配。
4. **多条路径支持分开配置**：若不同目录结构差异较大，建议在采集配置的 **日志路径** 右侧点击 `+` 添加多条独立路径，可读性更高也更易于排查。
