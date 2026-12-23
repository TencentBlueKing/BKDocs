# Alarm group

The alarm group is the same as daily management. There will be a group of people responsible for a piece of content at the same time, receiving alarms and processing them together. Then this group of people belongs to an alarm group.

Functions are divided into operations, development, product, and testing. But in fact, operation and maintenance also involves group A operation and maintenance, and group B operation and maintenance, so the granularity of the alarm group is controlled by the management granularity.

## Preliminary steps

**Navigation path**: Navigation → Monitoring Configuration → Alarm Group

Choose the recipients for the group and configure the channels for each severity. See [Alert groups and on-call rotations](../../../ProductFeatures/alarm-configurations/alarm_group.md) for details.

## List of main functions

* Notification objects: support groups in CMDB, user groups in authority center, individuals
* Notification method: Configure according to alarm level. Notification channels are controlled by global configuration. To add notification channels, see [How to connect new notification channels](../../guide/notify_setting.md)
* Callback address: Supports alarm callback. For detailed usage, see [How to configure alarm callback](../../guide/http_callback.md)

<!-- FIGURE-PENDING EN-0497 -->
