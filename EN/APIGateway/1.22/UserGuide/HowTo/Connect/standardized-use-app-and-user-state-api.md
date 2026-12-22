# Migration: Standardized Use of Application-Level and User-Level Interfaces

## Previous Issues with BlueKing API Gateway and ESB

System A provides an interface `/api/v1/foo` with both application authentication and user authentication enabled simultaneously.
This means callers are required to pass both:

1. `bk_app_code + bk_app_secret + bk_token`

2. `access_token` (which is essentially obtained by exchanging `bk_app_code + bk_app_secret + bk_token`)

In this context:

- System B needs to call System A's interface as the `admin` superuser. Since it cannot provide the admin user state, it requests a manual configuration to be added to the user-authentication exemption whitelist.

- System C needs to call System A's interface on behalf of a real user (i.e., the user using System C). In certain scenarios, it cannot provide the user state, so it also requests to be added to the user-authentication exemption whitelist.

- System D finds obtaining user state or managing `access_token` too cumbersome, and also requests to be added to the user-authentication exemption whitelist.

Over the years, this `user-authentication exemption whitelist` has become untraceable, unauditable, and it is impossible to ensure that future maintainers of each system use it correctly. This makes it impossible to further reduce risk.

For example, after Systems C and D are whitelisted, they can call System A's interface as `admin` at any time and perform dangerous operations, such as deleting all business data.

Therefore, the requirement for a `user-authentication exemption whitelist` is itself unreasonable and should not be supported. A moment of convenience brings enormous risk.

## Decision

When each system integrates with the BlueKing API Gateway, please re-review API authorization and upstream/downstream dependencies according to the specifications. The gateway will not provide any automated means of bypassing user authentication.

There will be no more `user-authentication exemption whitelists` going forward, and existing ones will be gradually phased out!

There will be no more `user-authentication exemption whitelists` going forward, and existing ones will be gradually phased out!

There will be no more `user-authentication exemption whitelists` going forward, and existing ones will be gradually phased out!

## For API Providers

It is necessary to distinguish between the callers of the API and the calling scenarios.

### 1. For SaaS

If the caller of the interface is a SaaS application or an upper-level system with a product page, these systems can obtain the user's login state or exchange it for an `access_token`. In this case, it is recommended that the API enable both application authentication and user authentication simultaneously (same as before).

Examples:

1. Your own SaaS and the underlying services.
2. A third-party SaaS or system that needs to call your API.

![image.png](./media/standardized-use-app-and-user-state-api-01.png)

### 2. For Trusted System

If your system is a cornerstone of another System A (System A cannot operate without your system), and System A is an **internal system** that is **trusted**, it is recommended that the API enable only `application authentication`, meaning `bk_username` is trusted. (This is equivalent to the previous approach of `application authentication + user authentication + user-authentication exemption whitelist`.)

Examples:

1. SOPS (Standard OPS) depends on JOB; JOB should provide application-level interfaces to SOPS.
2. JOB depends on GSE; GSE should provide application-level interfaces to JOB.

![image.png](./media/standardized-use-app-and-user-state-api-02.png)

### 3. Both

If the same API `/api/v1/foo` needs to serve both regular/third-party SaaS and internal systems, the single backend service API should be registered in the gateway as two separate APIs:

1. `/api/system/v1/foo` — enable `application authentication` only; permission source: active authorization or application-submitted permission approval.
2. `/api/open/v1/foo` — enable both `application authentication + user authentication`; permission source: permission application in the Developer Center.

![image.png](./media/standardized-use-app-and-user-state-api-03.png)

Additionally, system-level interfaces can be set to non-public (not visible in gateway documentation) / not open for permission applications (not visible in Developer Center cloud API permissions), and permissions can only be added through active authorization (via a page or the automatically registered [definition.yaml](https://github.com/TencentBlueKing/bkpaas-python-sdk/tree/master/sdks/apigw-manager#1-definitionyaml)).

![image.png](./media/standardized-use-app-and-user-state-api-04.png)

![image.png](./media/standardized-use-app-and-user-state-api-05.png)

## For API Callers

### 1. SaaS or Upper-Level Systems with a Product Page

The user's login state `bk_token` can be obtained and used directly for API calls.

![image.png](./media/standardized-use-app-and-user-state-api-06.png)

### 2. Upper-Level Systems

It is strongly recommended to clarify the dependencies and push downstream providers to handle this properly.

Require your cornerstone systems to provide application-level interfaces and configure active authorization in each environment and in the self-service integration configuration, then call them directly.

Note:

- You must ensure that `bk_username` on your side has been verified, and you need to guard against potential vulnerabilities (e.g., `bk_username` should be an internal system user and should not be user-fillable).
- Detailed flow logs / audit logs should be maintained.
- There should be no privilege escalation tricks, such as using `bk_username=admin` to call an interface that should only be called with `bk_username=regular_user`.

![image.png](./media/standardized-use-app-and-user-state-api-07.png)

### 3. Microservice Systems

A system with a product page may also have multiple underlying modules that need to call APIs but cannot directly obtain the login state; or the underlying systems run asynchronous/scheduled tasks without any login state at runtime. (They cannot obtain the login state themselves, have discarded it, and then require the callee to skip login state validation.)

In this case, the system should have one module that centrally manages users' `access_token`:

1. When a user logs in, exchange the login state `bk_token` for an `access_token`, store it, and maintain a `bk_username - access_token` mapping.

2. All other modules retrieve the `access_token` using `bk_username` when calling APIs.

3. This module needs a scheduled task to manage the lifecycle of `access_token` (renew via `refresh_token`). If `refresh_token` has also expired, the user needs to log in again. (Alternatively, regenerate the `access_token` on every user login to maximize its validity period / renewable period.)

![image.png](./media/standardized-use-app-and-user-state-api-08.png)

## Related Documentation

- [Concept: Authentication](../../Explanation/authorization.md)

- [Concept: access_token](../../Explanation/access-token.md)

- [Concept: Application-Level Interface vs User-Level Interface](../../Explanation/app-and-user-state-api.md)

- [Automated Integration: apigw-manager SDK](https://github.com/TencentBlueKing/bkpaas-python-sdk/tree/master/sdks/apigw-manager)
