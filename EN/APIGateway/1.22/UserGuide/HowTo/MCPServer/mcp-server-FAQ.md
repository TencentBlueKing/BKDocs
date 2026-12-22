# MCP Server FAQ

## 1. **When using the gateway's API to MCP, how can the backend service retrieve user information?**

The overall call chain for api-to-mcpserver is as follows:

![image.png](media/mcp-server-FAQ-01.png)

- The main gateway authentication request header is: `X-Bkapi-Authorization`. For details, see: [Authentication](../../Explanation/authorization.md)

- For the gateway JWT, see: [X-Bkapi-JWT](../../Explanation/jwt.md)

- MCP Server related request headers are as follows:

  `X-Bkapi-Mcp-Server-Id`: The source MCP Server ID that called the API

  `X-Bkapi-Mcp-Server-Name`: The source MCP Server name that called the API

Therefore, user information can be retrieved directly from the gateway's JWT data.

## 2. **Agent failed to retrieve MCP tools?**

![image.png](media/mcp-server-FAQ-02.png)

```json
{"result": false, "code": 500, "message": "\u83b7\u53d6MCP\u5de5\u5177\u5217\u8868\u5931\u8d25:  HTTPStatusError - Client error '400 Bad Request' for url 'https://bk-apigateway.apigw.xxx.com/prod/api/v2/mcp-servers/xxxx/mcp/'\nFor more information check: https://developer.mozilla.org/en-US/docs/Web/HTTP/Status/400", "data": null}
```

- Check whether the corresponding `app_code` has permission to access the MCP Server.

For issues with `access_token` expiration:

- Go to the enhanced service database and update the `bkoauth_access_token` table.
- Delete the `access_token`, then re-visit the agent to generate a new `access_token`.

## 3. **Tool parameters cannot be displayed properly in the IDE**

![image.png](media/mcp-server-FAQ-04.png)

**Cause:** The parameters are a nested JSON object. The relevant IDEs do not currently support displaying nested parameters.
