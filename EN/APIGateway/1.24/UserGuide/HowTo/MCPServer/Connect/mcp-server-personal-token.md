# MCP Server Supports Personal Token

## Background

bkauth can generate a personal token. When creating a token, you can specify the MCP Servers and APIs that the token is allowed to call.

A personal token can call all MCP Servers and APIs authorized when the token was created.

## MCP Server configuration

When configuring an MCP Server, you can enable personal-token access.

![Enable personal-token access for an MCP Server](./media/mcp-server-personal-token-01.png)

If you synchronize gateway configuration with the apigw-manager SDK or image, see [apigw-manager MCP Server configuration](https://github.com/TencentBlueKing/bkpaas-python-sdk/blob/master/sdks/apigw-manager/docs/sync_apigateway.md#14-mcp-server-%E9%85%8D%E7%BD%AE%E8%AF%B4%E6%98%8E).

## Usage

### 1. Create a personal token

Open the bkauth personal-token page, and select the MCP Servers that the token is allowed to call.

![Configure the MCP Server authorization scope of a personal token](./media/mcp-server-personal-token-02.png)

![Copy the generated personal token](./media/mcp-server-personal-token-03.png)

Copy the generated token.

### 2. Call an MCP Server with the personal token

Copy the IDE configuration from **MCP Usage Guide**, and add the Bearer token to `headers`:

```text
Authorization: Bearer <personal_token>
```

The following Cursor configuration is an example. Adjust it for your environment:

```json
{
  "mcpServers": {
    "bk-demo-prod-test": {
      "url": "https://bkapi.example.com/api/bk-apigateway/prod/api/v2/mcp-servers/bk-demo-prod-test/mcp/",
      "headers": {
        "X-Bk-Tenant-Id": "system",
        "X-Bkapi-Allowed-Headers": "X-Bk-Tenant-Id",
        "Authorization": "Bearer <personal_token>"
      }
    }
  }
}
```

Save the configuration.

![Save the MCP Server configuration in Cursor](./media/mcp-server-personal-token-04.png)

## FAQ

### What should I do if an MCP Server does not support personal tokens

Contact the MCP Server or gateway owner to evaluate the requirement and enable personal-token access when appropriate.

> Note: Tools in the MCP Server must use user-context APIs before personal-token access is enabled. If a tool uses an application-context API, the system displays a risk warning, and the MCP Server or gateway owner must carefully evaluate the risk.

The long-term goal is to separate the following API types according to actual requirements:

- Application-context APIs for trusted systems and internal system-to-system calls.
- User-context APIs for individuals and agents.
- Application-and-user-context APIs for general SaaS applications and untrusted third parties.

### What should I do if an MCP Server is not listed

If an administrator marks an MCP Server as private, it is not shown in the list by default.

Contact the MCP Server administrator for its connection details, and enter them manually.

![Manually add a private MCP Server](./media/mcp-server-personal-token-05.png)

### Why does authorization start the OAuth2 public-client flow after a personal token expires

An MCP configuration that uses a personal token includes the `Authorization` header. An OAuth2 public-client configuration does not include this header.

Known client behavior:

- Cursor does not start the OAuth2 redirect flow.
- CodeBuddy IDE starts the OAuth2 redirect flow.

![CodeBuddy IDE starts the OAuth2 authorization flow](./media/mcp-server-personal-token-06.png)

The MCP Server uses the same endpoint for OAuth2 public-client access and personal-token access. When a token is invalid, the gateway does not have enough information to distinguish the two access methods, so it returns an HTTP `401` response with a `WWW-Authenticate` header.

Clients such as Cursor can distinguish credentials entered by the user from credentials obtained through an OAuth2 redirect. Therefore, they do not redirect when a personal token is invalid, expired, or malformed.

Clients such as CodeBuddy IDE do not check whether the user has already supplied an `Authorization` header, so they start the OAuth2 redirect flow whenever the token is invalid.

Workaround: If a redirect occurs while you are using a personal token, ignore it and check the IDE logs. Renew an expired token separately. If the token has been deleted, create a new one.
