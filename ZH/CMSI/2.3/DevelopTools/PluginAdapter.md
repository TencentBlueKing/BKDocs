# 适配器插件开发指南

当内置渠道（`builtin`）与回调转发（`custom_channel_url`）无法满足企业定制需求时（例如按用户数据源区分投递地址类型、透传调用方凭据、对接企业内部消息平台），可以为 `bk-cmsi` 开发独立的适配器插件并通过 Kubernetes ConfigMap 外挂加载，无需重新构建基础镜像。

## 一、目录结构

假设开发名为 `fox` 的适配器插件，插件需组织为独立 Python 包目录并挂载到容器的 `/app/bkcmsi/plugins/fox`：

```text
bkcmsi/plugins/
├── base.py           # ChannelAdapter 基类
├── registry.py       # register_adapter 注册入口
├── models.py         # AdapterContext / AdapterSendResult / DeliveryItem / Address
├── constants.py      # AddressType / RecipientFailureReason
├── exceptions.py     # BaseAdapterError / UnsupportedChannelError
├── builtin/          # 内置适配器（SMTP / 腾讯云 / 微信）
└── fox/              # 自定义插件目录
    ├── __init__.py   # 调用 register_adapter 注册插件
    ├── adapter.py    # FoxAdapter 实现
    ├── sms.py        # 按渠道拆分的 Handler（可选）
    └── exceptions.py # 插件异常定义（可选）
```

## 二、核心协议概念

### 1. `ChannelAdapter` 基类

每个适配器必须继承 `ChannelAdapter`，声明全局唯一的 `id` 与各渠道接受的地址类型 `accepted_address_types`，并实现 `send` 方法：

```python
from abc import ABC, abstractmethod
from bkcmsi.plugins.constants import AddressType
from bkcmsi.plugins.models import AdapterContext, AdapterSendResult, DeliveryItem


class ChannelAdapter(ABC):
    id: str
    accepted_address_types: dict[str, AddressType]

    @classmethod
    def get_credential_headers(cls) -> dict[str, str]:
        """可选：声明需要从 HTTP 请求头提取的调用方凭据"""
        return {}

    @abstractmethod
    def send(
        self,
        channel_type: str,
        channel_settings: dict,
        items: list[DeliveryItem],
        message_data: dict,
        context: AdapterContext | None = None,
    ) -> AdapterSendResult:
        pass
```

### 2. 地址解析与能力声明

核心层在调用 `send` 前，会统一把收件人解析为 `DeliveryItem`（包含标识收件人的 `key` 和已确定的 `address`，类型为 `email`、`phone`、`login_name` 或 `weixin_id`，手机号额外携带 `country_code`）：

- **蓝鲸用户（`receiver__username`）**：核心层从 `bk-user` 用户资料中提取适配器声明的地址字段；缺失时在本地判定为 `INVALID_RECEIVER`，不调用适配器。
- **直传联系方式（`receiver`）**：地址类型由渠道固定决定（邮件为 `email`，短信和语音为 `phone`，微信为 `weixin_id`，企业微信为 `login_name`）；与适配器声明不一致时在本地判定为 `CHANNEL_ERROR`。
- 未在 `accepted_address_types` 中声明的渠道视为不支持，`configure_route` 保存路由时也会按此校验。

### 3. 调用上下文与返回结果

- **`AdapterContext`**：
  - `extra_credentials`：框架按 `get_credential_headers()` 声明从请求头提取的调用方凭据。
  - `sender`：按 `(tenant_id, app_code, channel_type)` 查到的应用级发送方绑定（`Sender(value, type)`），未绑定时为 `None`。
- **`AdapterSendResult`**：按 `item.key` 返回成败：
  - `succeeded: list[str]`：成功的 `item.key` 列表。
  - `failed: dict[str, RecipientFailureReason]`：失败的 `item.key` 到失败原因的映射。
  - `message: str`：结果说明。

### 4. 整批失败异常

配置缺失、下游不可用等导致整批无法投递时，抛出 `BaseAdapterError` 子类并指定 `code`（`RecipientFailureReason`），框架仅将本批次标记失败，不影响同次请求中的其他适配器批次：

| 失败原因（`RecipientFailureReason`） | 说明 |
| --- | --- |
| `SEND_FAILED` | 发送失败（默认兜底） |
| `CONFIG_ERROR` | 配置缺失或无效 |
| `REQUEST_ERROR` | 下游 API 请求失败 |
| `INVALID_RECEIVER` | 接收人无效 |
| `CHANNEL_ERROR` | 渠道不支持或不可用 |

## 三、最小实现示例

### 1. 实现适配器（`adapter.py`）

```python
from bkcmsi.plugins.base import ChannelAdapter
from bkcmsi.plugins.constants import AddressType, RecipientFailureReason
from bkcmsi.plugins.exceptions import BaseAdapterError, UnsupportedChannelError
from bkcmsi.plugins.models import AdapterContext, AdapterSendResult, DeliveryItem


class FoxConfigError(BaseAdapterError):
    code = RecipientFailureReason.CONFIG_ERROR


class FoxAdapter(ChannelAdapter):
    id = "fox"
    accepted_address_types = {"sms": AddressType.PHONE}

    @classmethod
    def get_credential_headers(cls) -> dict[str, str]:
        return {"fox_api_key": "X-Bk-Cmsi-Fox-Api-Key"}

    def send(
        self,
        channel_type: str,
        channel_settings: dict,
        items: list[DeliveryItem],
        message_data: dict,
        context: AdapterContext | None = None,
    ) -> AdapterSendResult:
        if channel_type not in self.accepted_address_types:
            raise UnsupportedChannelError(f"FoxAdapter does not support channel: {channel_type}")

        api_key = (
            context.extra_credentials.get("fox_api_key") if context else None
        ) or channel_settings.get("api_key")
        if not api_key:
            raise FoxConfigError("Missing api_key")

        # 调用下游服务发送消息（address.value 为手机号，address.country_code 为区号）
        mobiles = [f"+{item.address.country_code} {item.address.value}" for item in items]
        _ = mobiles, message_data.get("content", "")
        return AdapterSendResult(succeeded=[item.key for item in items], message="ok")
```

### 2. 注册插件（`__init__.py`）

```python
from bkcmsi.plugins.registry import register_adapter

from .adapter import FoxAdapter

register_adapter(FoxAdapter)
```

## 四、打包、挂载与路由生效

### 1. 生成 ConfigMap

将插件目录打包为 Kubernetes ConfigMap（不包含密钥与敏感配置）：

```bash
kubectl create configmap bk-cmsi-plugin-fox \
  --from-file=fox/ \
  --dry-run=client -o yaml > bk-cmsi-plugin-fox.yaml

kubectl apply -f bk-cmsi-plugin-fox.yaml -n blueking
```

### 2. 在 Helm values 中只读挂载

```yaml
extraVolumes:
  - name: plugin-fox
    configMap:
      name: bk-cmsi-plugin-fox
extraVolumeMounts:
  - name: plugin-fox
    mountPath: /app/bkcmsi/plugins/fox
    readOnly: true
```

更新 ConfigMap 后需要滚动重启 `bk-cmsi` Pod，进程启动时会自动扫描并注册插件。

### 3. 配置路由指向新适配器

```bash
python manage.py configure_route default --data-source-id=3 --adapter-id=fox
```

更多路由与治理说明见 [发送路由与治理](../UserGuide/Feature/Governance.md)。
