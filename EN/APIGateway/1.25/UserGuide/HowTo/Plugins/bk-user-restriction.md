# User Restriction

## Gateway Version

bk-apigateway >= 1.19.x

## Background

Similar to IP access control, user access control supports configuring a user whitelist or blacklist, allowing only whitelisted users to call the interface, or blocking blacklisted users from calling it.

Use cases:

1. During small-scale canary releases, open the interface to only a subset of users.
2. When abnormal traffic is detected, quickly disable certain users from calling the interface.

## Prerequisites

- The interface must have **user authentication** enabled ([related documentation](../../Explanation/authorization.md)).
- Other: Requests that call the interface via the app exemption whitelist (bypassing user authentication) will not be affected by this plugin, as their users are not authenticated; they will simply be ignored.

## Configuration Example

![image.png](./media/bk-user-restriction-01.png)

![image.png](./media/bk-user-restriction-02.png)

## Response for Matched Requests

Status code: 403

```json
{
  "code_name": "BK_USER_NOT_ALLOWED",
  "message": "Request rejected by user restriction",
  "result": false,
  "data": null,
  "code": 1640303
}
```
