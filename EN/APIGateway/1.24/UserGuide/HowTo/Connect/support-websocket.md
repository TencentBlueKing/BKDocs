# WebSocket Support

## Background

Starting from BlueKing APIGateway version 1.15, we provide support for WebSocket.

If the backend service supports WebSocket, enabling this feature allows the gateway to proxy WebSocket traffic while reusing the gateway's authentication, traffic control, and other capabilities.

Note: If the backend service does not support WebSocket, this switch will have no effect.

## How to Configure

When creating a resource, enable the **Enable WebSocket** toggle.

![image.png](./media/support-websocket-01.png)

Then **generate a new version and publish it to the environment** [takes effect after publishing].

WebSocket access URL: \[http/https/ws/wss\]://bkapi.xxx.com/api/{gateway_name}/{stage_name}/*

## Verify that It Takes Effect

Using curl:

```bash
curl --http1.1 -i -N  \ 
     -H 'Sec-Websocket-Version: 13' \ 
     -H 'Sec-Websocket-Key: QUo86XL2bHszCCpigvKqHg==' \ 
     -H "Connection: Upgrade" \ 
     -H "Upgrade: websocket" \ 
     -H 'X-Bkapi-Authorization: {"bk_app_code": "x", "bk_app_secret": "y", "bk_token": "z"}' \ 
"https://bkapi.o.woa.com/api/{gateway_name}/{stage_name}/{your_ws_path}/"
```

Using a Python script:

Depends on [websocket-client](https://github.com/websocket-client/websocket-client): pip install websocket-client

```python
# -*- coding: utf-8 -*-
import json
import websocket
import time

def on_message(ws, message):
    print(f"Received: {message}")

def on_error(ws, error):
    print(f"Error: {error}")

def on_close(ws, close_status_code, close_msg):
    print("Connection closed")

def on_open(ws):
    print("Connection opened")

if __name__ == "__main__":
    header = {
	"X-Bkapi-Authorization": json.dumps({"bk_app_code": "x", "bk_app_secret": "y", "bk_token": "z"})
    }
    ws = websocket.WebSocketApp(url="wss://bkapi.o.woa.com/api/{gateway_name}/{stage_name}/{your_ws_path}/",
	                        header=header,
                                on_open=on_open,
                                on_message=on_message,
                                on_error=on_error,
                                on_close=on_close)

    # Send PING every 10 seconds and expect PONG within 5 seconds
    ws.run_forever(ping_interval=10, ping_timeout=5)
```

## Recommendations

### 1. Client Supports Reconnection

- By default, if no data is transmitted for 60 seconds, the connection will be closed. A reconnection mechanism must be implemented.
- When the gateway data plane is published/updated, WebSocket connections will be disconnected. Callers need to add a reconnection mechanism.

### 2. Client Supports Heartbeat

- In certain scenarios, the client can use a default heartbeat to keep the connection alive and avoid disconnection due to inactivity. [Note: Use with caution to avoid generating too many idle connections.]
- Without a heartbeat, the connection will be closed by default after 60 seconds of no data transmission.
