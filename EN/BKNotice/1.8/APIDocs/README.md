# API Documentation

BKNotice open APIs are provided through the BlueKing API Gateway. Applications must first apply for gateway permissions in the Developer Center, and then call the APIs with an application or user identity.

## General

### Authentication

| Authentication | Applicable APIs | Description |
| --- | --- | --- |
| Application identity | Get current announcements, register application | Use `bk_app_code` + `bk_app_secret` |
| User identity | Get user announcements | Use the user login session; CORS is enabled for front-end SDK calls |
| Application + User identity | Publish announcement | Requires both application and user verification; when user verification is exempted by gateway whitelist, pass `publisher` in the request body |

## API list

| API | Method | Path | Authentication |
| --- | --- | --- | --- |
| Get current announcements | GET | `/apigw/v1/announcement/get_current_announcements/` | Application |
| Get user announcements | GET | `/apigw/v1/get_user_announcement/` | User |
| Register application | POST | `/apigw/v1/register/` | Application |
| Publish announcement | POST | `/apigw/v1/publish_announcement/` | Application + User |

## Get current announcements

### Request parameters

| Field | Type | Required | Description |
| --- | --- | --- | --- |
| `platform` | string | Yes | Application ID (`bk_app_code`) |
| `language` | string | No | Response language: `zh-cn` or `en`; falls back to request cookie or default language if omitted |
| `limit` | int | No | Number of records per page |
| `offset` | int | No | Start position of the result |

### Response example

```json
{
  "result": true,
  "code": 0,
  "data": [
    {
      "id": 1,
      "title": "Maintenance notice",
      "content": "The platform will be maintained tonight.",
      "content_list": [
        {
          "language": "en",
          "content": "The platform will be maintained tonight."
        }
      ],
      "announce_type": "event",
      "start_time": "2026-11-11 10:00:00 +0800",
      "end_time": "2026-11-12 10:00:00 +0800"
    }
  ],
  "message": "success"
}
```

`content` is the announcement text matched for the requested `language` (falls back to `en` if not found, or otherwise the first item).

## Get user announcements

The parameters and response structure are the same as "Get current announcements", except that it is called with the user login session and supports CORS for front-end SDK calls inside BlueKing pages.

## Register application

### Request parameters

No request body parameters are required. BKNotice reads the authenticated caller's application ID (`bk_app_code`) from the API Gateway and synchronizes its Chinese and English names from PaaS3.

### Response example

```json
{
  "result": true,
  "code": 0,
  "data": {
    "code": "bk_sops",
    "name": "Standard OPS"
  },
  "message": "success"
}
```

## Publish announcement

### Request parameters

| Field | Type | Required | Description |
| --- | --- | --- | --- |
| `publisher` | string | Conditional | Publisher. Can be omitted when the user is obtained from a user-mode call; required when user verification is exempted by gateway whitelist |
| `title` | string | Yes | Announcement title, up to 200 characters |
| `announce_type` | string | Yes | `announce` (platform announcement) or `event` (activity announcement) |
| `content_list` | list | Yes | Content list; each item contains `language` (`zh-cn` or `en`) and `content` |
| `start_time` | string | Yes | Start time with time zone offset, e.g. `2026-11-11 22:00:00+0800` |
| `end_time` | string | Yes | End time with time zone offset, e.g. `2026-11-12 02:00:00+0800` |
| `is_all_platform` | bool | Yes | Whether to publish to all platforms. When `true`, `received_platforms` must be empty; cannot be empty at the same time as `received_platforms` |
| `received_platforms` | list | Yes | List of application IDs |

### Request example

```json
{
  "publisher": "admin",
  "title": "Platform maintenance",
  "announce_type": "announce",
  "content_list": [
    {
      "content": "The platform will be maintained at 22:00 tonight. Please save your work in advance.",
      "language": "en"
    }
  ],
  "start_time": "2026-11-11 22:00:00+0800",
  "end_time": "2026-11-12 02:00:00+0800",
  "is_all_platform": false,
  "received_platforms": ["bk_sops"]
}
```

### Response example

```json
{
  "result": true,
  "code": 0,
  "data": {
    "title": "Platform maintenance",
    "announce_type": "announce",
    "content_list": [
      {
        "content": "The platform will be maintained at 22:00 tonight. Please save your work in advance.",
        "language": "en"
      }
    ],
    "start_time": "2026-11-11 22:00:00+0800",
    "end_time": "2026-11-12 02:00:00+0800",
    "is_all_platform": false,
    "received_platforms": ["bk_sops"],
    "publisher": "admin"
  },
  "message": "success"
}
```

## Errors

`code` is `0` on success and non-zero on failure. See `message` for details. Common errors include:

- No permission to publish announcements for the target application.
- An application in `received_platforms` is not registered in BKNotice.
- `is_all_platform` and `received_platforms` are both empty or both set.
- The start time is later than or equal to the end time.
