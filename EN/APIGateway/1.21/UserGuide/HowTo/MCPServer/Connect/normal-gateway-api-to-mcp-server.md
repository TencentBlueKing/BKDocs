# Normal Gateway API to MCP Server

## Overview

A gateway administrator can create a new MCP Server and expose certain gateway APIs as tools of the MCP Server for consumers.

Application developers can find the corresponding MCP Server in the MCP Marketplace, apply for permissions in the Developer Center, and then configure it in their Agent.

### Steps

#### 1. Create an MCP Server (StreamableHTTP is recommended)

![image.png](media/normal-gateway-api-to-mcp-server-01.png)

![image.png](media/normal-gateway-api-to-mcp-server-02.png)

#### 2. Configure the tool list (required)

Select a published environment. All APIs in that environment will appear in the tool list. Select a set of APIs to serve as tools.

Note: MCP requires each API to provide OpenAPI request parameter and response parameter definitions. When selecting tools, the system will check whether these definitions have been configured. If not, you need to edit them in the resource list and re-publish the version before they can be selected.

It is recommended to use standard OpenAPI 3.0 format for parameter configuration.

Note: If you choose not to make the MCP Server public, it will not be published to the MCP Marketplace and will only be visible to yourself. You can configure permissions via active authorization.

![image.png](media/normal-gateway-api-to-mcp-server-03.png)

#### 3. Configure prompts (optional)

Currently, all configurable prompts for the gateway are sourced from the bkaidev marketplace.

![image.png](media/normal-gateway-api-to-mcp-server-04.png)

You can associate prompts here when editing an MCP Server.

![image.png](media/normal-gateway-api-to-mcp-server-05.png)

![image.png](media/normal-gateway-api-to-mcp-server-06.png)

#### 4. Configure custom usage guide (optional)

Click here to enter.

![image.png](media/normal-gateway-api-to-mcp-server-07.png)

Add a custom usage guide.

![image.png](media/normal-gateway-api-to-mcp-server-08.png)

![image.png](media/normal-gateway-api-to-mcp-server-09.png)

#### 5. Active Authorization

After the MCP Server is created, the gateway administrator can grant permissions proactively on the MCP Server detail page.

Application developers can apply for the corresponding MCP Server permissions in the BlueKing Developer Center. The gateway administrator can review and approve the requests in the **Permission Approval** section on the MCP Server detail page.

![image.png](media/normal-gateway-api-to-mcp-server-10.png)

#### 6. View in the MCP Marketplace

![image.png](media/normal-gateway-api-to-mcp-server-11.png)

- **Tool List**: Displays the tools provided by this MCP Server.
- **Usage Guide**: Developers can follow the documentation to configure the MCP Server in their Agent.

![image.png](media/normal-gateway-api-to-mcp-server-12.png)

#### 7. Configure and use in an Agent

- Click the permission application guide in the upper right corner and follow the instructions to apply for MCP Server permissions.
- Follow the usage guide and copy the configuration directly into the Agent.

![image.png](media/normal-gateway-api-to-mcp-server-13.png)

### FAQ

#### 1. Pure application ecosystem

If all the tool APIs of the MCP Server use application-level authentication, the Agent only needs to configure `bk_app_code + app_secret`.

![image.png](media/normal-gateway-api-to-mcp-server-14.png)

#### 2. the user indicated by auth parameter is not verified, verified by inner-jwt-verifier

**Cause:** The APIs corresponding to the MCP Server tools require user-level authentication, but the Agent is only configured with `bk_app_code + bk_app_secret` (application-level authentication) and is missing the user-level authentication configuration.

```json
{
  "params": {},
  "response": {
    "content": [
      {
        "type": "text",
        "text": "call tool:[name:anything_get,url:bkapi.bk-dev.woa.com/api/httpbin/prod/anything, method:GET] error:call tool err (status 400): {\"request_id\":\"7691f4b7-bc89-4a88-b656-45fcb92b0e92\",\"response_body\":{\"code\":1640001,\"code_name\":\"INVALID_ARGS\",\"data\":null,\"message\":\"Parameters error [reason=\\\"the user indicated by auth parameter is not verified, verified by inner-jwt-verifier\\\"]\",\"result\":false},\"status_code\":400}\n"
      }
    ],
    "isError": true
  }
}
```

![image.png](media/normal-gateway-api-to-mcp-server-15.png)

#### 3. How can the backend service determine which MCP Server a request comes from?

For requests originating from an MCP Server, you can identify the source using the following two request headers:

X-Bkapi-Mcp-Server-Id

X-Bkapi-Mcp-Server-Name

![image.png](media/normal-gateway-api-to-mcp-server-16.png)