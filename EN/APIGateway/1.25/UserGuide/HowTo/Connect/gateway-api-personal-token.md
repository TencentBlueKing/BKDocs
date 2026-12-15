# Gateway Api Supports Personal Token

## Background

bkauth can generate a personal token. When creating a token, you can specify the MCP Servers and APIs that the token is allowed to call.

A personal token can call all MCP Servers and APIs authorized when the token was created.

## API configuration

When configuring an API, you can enable **Personal Token** if **User Authentication** is enabled.

![Enable personal tokens for an API](./media/gateway-api-personal-token-01.png)

If you synchronize gateway configuration with the apigw-manager SDK or image, see [apigw-manager resources.yaml configuration](https://github.com/TencentBlueKing/bkpaas-python-sdk/blob/master/sdks/apigw-manager/docs/sync_apigateway.md#12-resourcesyaml).

> Note: User authentication must be enabled before personal tokens can be enabled.

## Usage

### 1. Create a personal token

Open the bkauth personal-token page and select the APIs that the token is allowed to call.

You can select an entire gateway or, following the principle of least privilege, select only specific APIs under the gateway. If an API is private, enter it manually.

![Configure the API authorization scope of a personal token](./media/gateway-api-personal-token-02.png)

![Copy the generated personal token](./media/gateway-api-personal-token-03.png)

Copy the generated token.

### 2. Call an API with the personal token

Pass the personal token as a Bearer token in the `Authorization` header:

```bash
curl -H "Authorization: Bearer <personal_token>" \
  https://bkapi.example.com/api/httpbin/prod/anything
```

## FAQ

### What should I do if a gateway or API does not support personal tokens

Contact the gateway owner to evaluate the requirement and enable personal-token access when appropriate.

> Note: An API must be a user-context API with user authentication enabled before personal-token access can be enabled.

The long-term goal is to separate the following API types according to actual requirements:

- Application-context APIs for trusted systems and internal system-to-system calls.
- User-context APIs for individuals and agents.
- Application-and-user-context APIs for general SaaS applications and untrusted third parties.
