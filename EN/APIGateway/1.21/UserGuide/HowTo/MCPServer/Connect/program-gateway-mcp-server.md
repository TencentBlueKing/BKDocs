# Program Gateway Using MCP Server

Through the programmable gateway, you can achieve configuration-driven MCP Server setup, enabling MCP Server registration and publishing via code configuration.

### Prerequisites

[Programmable Gateway](https://github.com/TencentBlueKing/bk-apigateway-framework/blob/master/docs/design.md)


### Configuration

After creating the programmable gateway, make sure to set `BK_APIGW_STAGE_ENABLE_MCP_SERVERS=True` to enable the MCP Server feature.


### **API To MCP Declaration Definition**

#### Python

When declaring an API, enable MCP functionality by setting `enable_mcp=True`, and make sure to confirm the request parameters.

```python
class DemoRetrieveApi(generics.RetrieveAPIView):
    ......
    @extend_schema(
       extensions=gen_apigateway_resource_config(
             # Whether to enable MCP
            enable_mcp=True,
             # Whether there are request parameters. Not needed if parameters or requestBody are already declared.
             none_schema=True,
        )
    )
    def get(self, request, id, *args, **kwargs):
         ......
```

For a concrete demo, see: [https://github.com/TencentBlueKing/bk-apigateway-framework/tree/master/templates/python/%7B%7Bcookiecutter.project_name%7D%7D](https://github.com/TencentBlueKing/bk-apigateway-framework/tree/master/templates/python/{{cookiecutter.project_name}})


#### Go

When registering API routes, enable MCP functionality via `basicConfig.WithMcpEnable(true)`.

```go
util.RegisterBkAPIGatewayRouteWithGroup(
		userRouter, "POST", "",
		model.NewAPIGatewayResourceConfig(basicConfig, basicConfig.WithAuthConfig(
			model.AuthConfig{
				UserVerifiedRequired: false, // User authentication
				AppVerifiedRequired:  true,  // Application authentication
			}),
			basicConfig.WithPluginConfig(headerWriterPlugin),
			basicConfig.WithBackend(model.BackendConfig{
				Timeout: 10,
				Path:    "/api/v1/users",
			}),
			// Enable MCP
			basicConfig.WithMcpEnable(true),
			// Confirm parameter schema
			basicConfig.WithMcpEnable(true),
		),
		handler.CreateUser,
	)
```

For a concrete demo, see: https://github.com/TencentBlueKing/bk-apigateway-sdks/tree/main/gin_contrib/example
