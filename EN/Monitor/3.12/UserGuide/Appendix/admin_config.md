# Global settings

In the system tenant (`system`), use an authorized account to open the settings menu in the upper-right corner and select **Global settings**. The menu hides this entry in other tenants.

Global settings affect the monitoring platform across businesses. Check the impact on other businesses before changing a setting.

<!-- FIGURE-PENDING EN-0004 -->

## Open global settings

Review the current values for retention, chart watermarks, notification channels, excluded filesystems, and message delivery.

<!-- FIGURE-PENDING EN-0005 -->

### Data retention

Choose the retention period for each data type. Longer retention requires more storage. Check storage capacity before increasing the period and allow for the scheduled retention update.

### Chart watermark

The site-wide watermark displays the current user name on charts by default. Changing the switch affects charts throughout the site.

### Alert notification channels

The platform obtains notification channels from the ESB. See [Add a notification channel](../ProductFeatures/alarm-configurations/notify_setting.md).

Choose which channels can be selected for alert groups. This choice leaves existing group settings unchanged. Use `["__all__"]` for all channels. Individual channel identifiers include `sms`, `weixin`, `voice`, and `mail`.

### Exclude filesystem types from disk alerts

For disk-full and read-only filesystem rules, specify the filesystem types to exclude.

Example list — `["iso9660", "tmpfs", "udf"]`.

### Message queue delivery

Configure a queue if another application needs to process alert events. Select the rules whose alerts should be sent to the queue in the alert rule configuration.

Use a connection string in the format `redis://:${password}@${host}:${port}/${db}`.

Keep the password private and check the destination database before enabling delivery.

## Edit a setting in the administration interface

1. Open `${BK_PAAS_HOST}/o/bk_monitor/admin/bkmonitor/globalconfig/` using an account with administrative access.

<!-- FIGURE-PENDING EN-0006 -->

2. Select the setting to edit. Check its current value and expected data type.

3. Enter a valid JSON value of the expected type. Examples include an integer (`1234`), a string (`"example"`), a Boolean (`true`), a list (`["example", 321]`), or an object (`{"key": "value"}`).

4. Select **Save** in the lower-right corner. If validation fails, check the JSON syntax and data type, reopen the setting, and resubmit the corrected value.

> Cached configuration changes can take up to five minutes to appear.
