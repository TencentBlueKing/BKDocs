# Uri Blocker

## Background

Use regular expressions to block requests by URI. This can stop crawler traffic, security scans, and similar requests before they reach the backend.

## Configuration

### 1. Select a resource

Add the **URI Blocker** plugin to a resource.

Navigation: **Resource Management > Resource Configuration > Select a resource > Click the plugin name or plugin count > Add Plugin**.

![Add the URI Blocker plugin to a resource](./media/uri-blocker-01.png)

### 2. Configure the plugin

Enter the following example rules:

```text
^/internal(?:/.*)?$
.*\.php(?:\?.*)?$
```

- Case-insensitive matching: `true`
- Rejection status code: `403`
- Rejection message: `URI is blocked`

![Configure URI blocking rules](./media/uri-blocker-02.png)
