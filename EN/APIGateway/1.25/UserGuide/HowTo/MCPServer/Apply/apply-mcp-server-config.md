# MCP Server Configuration and Usage Guide

## Prerequisites

Make sure to grant authorization to the corresponding `bk_app_code`. You need to check the authentication method for all tools.

- If any tool uses both application authentication and user authentication, use the URL shown directly on the page. The API call must pass `bk_app_code + bk_app_secret + bk_token` or a user-level `access_token`.
- If only application authentication is used, you can append `/application/` to the URL (indicating that user authentication is not required). The API call only needs to pass `bk_app_code + bk_app_secret` or an application-level `access_token`.

![image.png](media/apply-mcp-server-config-01.png)

## Configuration Examples

### 1. **cherry-studio**

```json
{
    "mcpServers": {
      "httpbin-prod-demo": {
        "type": "http",
        "url": "https://xxxx.apigw.xxx.com/prod/api/v2/mcp-servers/xxxxx/mcp/",
        "description": "http mcp demo"
      }
    }
}
```

Authentication headers for cherry-studio can only be configured on the page UI.

![image.png](media/apply-mcp-server-config-02.png)

Result:

![image.png](media/apply-mcp-server-config-03.png)

### 2. cursor

```json
{
  "mcpServers": {
    "httpbin-prod-demo": {
      "type": "http",
      "url": "https://xxxx.apigw.xxx.com/prod/api/v2/mcp-servers/xxxxx/mcp/",
      "description": "http mcp demo",
      "headers": {
        "X-Bkapi-Authorization": "{\"bk_app_code\": \"xxxxxxx\", \"bk_app_secret\": \"xxxxxx\"}",
        "Content-Type": "application/json"
      }
    }
  }
}
```

### 3. CoddeBuddy

```json
{
  "mcpServers": {
    "httpbin-prod-demo": {
      "url": "https://xxxx.apigw.xxx.com/prod/api/v2/mcp-servers/xxxxx/mcp/",
      "timeout": 20000,
      "headers": {
        "X-Bkapi-Authorization": "{\"bk_app_code\": \"xxxx\", \"bk_app_secret\": \"xxxxx\"}"
      },
      "disabled": false
    }
  }
}
```

Result:

![image.png](media/apply-mcp-server-config-04.png)



The API call must pass `bk_app_code + bk_app_secret + bk_token` or a user-level `access_token`.

#### FAQ

1. Getting HTTP 405 when using Streamable HTTP protocol MCP in the Codebuddy plugin?

![image.png](media/apply-mcp-server-config-05.png)

You can add the following protocol field to the configuration:

```json
"transportType": "streamable-http"
```
