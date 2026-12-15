# Personal Token

BlueKing bkauth supports generating personal tokens.

URL: https://bkauth.example.com (replace `example.com` with the primary domain of your BlueKing environment).

A Personal Access Token (PAT) is an access credential that represents you as a user. It is labeled "Personal Token" in the UI. Use it in IDEs, scripts, and other non-browser scenarios to call authorized MCP Servers or gateway APIs as yourself.

## Creation and Usage

1. Open the URL for your environment and click "New Personal Token".
2. Enter a name, select an expiration time, select the MCP Servers / APIs that the token is allowed to access, and click "Generate Token".
3. Copy the token value from the dialog. The value is displayed only once when the token is created and cannot be viewed again after you close the dialog.

MCP configuration example (prerequisite: the MCP Server must support personal tokens):

```json
{
  "mcpServers": {
    "your-mcp-server": {
      "url": "<copy from the usage guide on the target MCP Server page>",
      "headers": {
        "Authorization": "Bearer <your-personal-token>"
      }
    }
  }
}
```

Call a gateway API (prerequisites: user authentication and personal-token support must be enabled for the API, and the configuration must be published to the target environment):

```bash
curl -H "Authorization: Bearer <your-personal-token>" \
  "https://bkapi.example.com/api/<gateway>/prod/<api>"
```

Capitalize the first letter of `Bearer` and include one space between `Bearer` and the token. Copy the URL from the target MCP Server / API page; do not use the example URLs in this document.

## Notes

- The token value is visible only when it is created. If you lose it, revoke the token and create a new one.
- A token represents your personal identity. Do not share it or include it in chats, documents, or tickets.
- Select only the permissions you need. Revoke the token immediately if you suspect it has been leaked.
- Renewing a token does not change its value. Each user can have at most 20 valid tokens.
