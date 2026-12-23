### Request method

POST


### Request address

/api/c/compapi/v2/monitor_v3/update_partial_strategy_v2/


### Common parameters

| Field | Type | Required | Description |
|-----------|------------|--------|------------|
| bk_app_code | string | yes | application ID |
| bk_app_secret| string | Yes | Security key (application TOKEN), which can be obtained through BlueKing Developer Center -> Click on Application ID -> Basic Information |
| bk_token | string | No | Current user login status, bk_token and bk_username must be valid, bk_token can be obtained through Cookie |
| bk_username | string | No | User name of the current user, apply to applications in the login-free verification whitelist, use this field to specify the current user |


### Function description

Batch update policy local configuration

### Request parameters



#### Interface parameters

| Field | Type | Required | Description |
| -------- | ---- | ---- | --------------- |
| edit_data | dict | Yes | Data to be modified |
| ids | list | Yes | List of policy IDs to be modified |
| bk_biz_id | int | yes | business ID |

#### edit_data

| Field | Type | Required | Description |
| ------------------ | ------- | ---------- | ---------- |
| is_enabled | bool | no | enabled status |
| notice_group_list | list | No | Alarm group configuration |
| labels | dict | No | Pass an object such as `{"labels": ["production"]}` to `edit_data.labels`. The nested `strategy_config.labels` field takes a list of strings. |
| trigger_config | dict | no | trigger condition |
| recovery_config | dict | no | recovery conditions |
| alarm_interval | int | no | notification interval |
| send_recovery_alarm | bool | no | recovery notification |
| message_template | string | no | notification template |
| no_data_config | dict | no | no data configuration |
| target | list | no | monitoring target |
| strategy_config | dict | No | Update selected rule fields. Use this as the only field in `edit_data`. |

#### Update selected fields with strategy_config

Use `ids` to select the alert rules to update. Put the changes in `edit_data.strategy_config`. The same changes apply to every selected rule. When using `strategy_config`, omit all other fields from `edit_data`.

This example changes the name and notification groups of one alert rule. It shows only the operation parameters. Replace the business, rule, and group IDs with values from your business.

```json
{
  "bk_biz_id": 2,
  "ids": [1001],
  "edit_data": {
    "strategy_config": {
      "name": "APM service error",
      "notice": {"user_groups": [1, 2]}
    }
  }
}
```

| Field | Type | Update behavior |
| --- | --- | --- |
| `name` | string | The rule name must be unique within the business. |
| `scenario` | string | Monitoring scenario. |
| `items` | list[dict] | Update monitoring items by ID. Omitted items stay unchanged. An empty list leaves all items unchanged. |
| `detects` | list[dict] | Replace the entire detection configuration using the same structure as when saving a rule. |
| `notice` | dict | Only `user_groups` is supported. Use `{}` to leave the groups unchanged or `{"user_groups": []}` to clear them. Action packages remain unchanged. |
| `labels` | list[string] | Supply the complete list of labels to keep. Use `[]` to clear the labels. |
| `expected_labels` | list[string] | Optionally send the original label snapshot with `labels`. The update fails if the current labels differ. Comparison ignores order and leading or trailing `/` characters. |

The `id` of each entry in `items` must belong to the selected rule. You can omit `id` only if the rule and the request each have exactly one item. The other supported fields are `name`, `expression`, `functions`, `metric_type`, `query_configs`, and `algorithms`. Clear `expression` with an empty string and `functions` with `[]`. Supplying `query_configs` or `algorithms` replaces the corresponding configuration in full. The `query_configs` list cannot be empty. Algorithms and detection conditions must also pass validation for the complete rule.

Omitted fields keep their existing values. Do not use `null` to retain or clear a field. The rule, item, and notification objects reject unknown fields.

**Verify the update.** Read the original rules before submitting changes. Afterwards, retrieve each rule by ID. Check the new name and groups, and compare the untouched monitoring items, detection conditions, and action packages with their original values. Each rule is committed separately. If one update fails, earlier successful updates remain in place. Check which rules still need changes before retrying.

#### Example using the original edit_data fields

```json
{
     "bk_app_code": "xxx",
     "bk_app_secret": "xxxxx",
     "bk_token": "xxxx",
     "ids": [
         23121
     ],
     "edit_data": {
         "notice_group_list": [
             4644
         ]
     },
     "bk_biz_id": 883
}
```

### Response parameters

| Field | Type | Description |
| ------- | ------ | ------------------ |
| result | bool | Whether the request was successful |
| code | int | Returned status code |
| message | string | description information |
| data | list | Successfully updated policy id table |

#### Sample data

```json
{
   "result": true,
   "code": 200,
   "message": "OK",
   "data": [
     23121
   ]
}
```
