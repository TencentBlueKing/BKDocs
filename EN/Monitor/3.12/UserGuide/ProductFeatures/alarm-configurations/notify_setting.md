# Add a notification channel

BlueKing Monitor uses the notification channels configured in BlueKing PaaS. First configure the channel in PaaS, then check that it is available in Monitor and selected for the intended alert group.

For independently deployed Enterprise or Community editions, an administrator configures the ESB notification component in the developer center.

## Configure the ESB notification component

In the PaaS administration interface, open the notification settings for message management. Configure the delivery channel, then verify delivery to a test recipient.

<!-- FIGURE-PENDING EN-0163 -->

For channel-specific settings, see the BlueKing PaaS documentation.

- [How to configure notification channels, such as email, WeChat, SMS, etc.?](../../../../../APIGateway/1.10/UserGuide/component/reference/cmsi-components.md)
- [Experience Sharing-Testing whether the email service is normal](http://bk.tencent.com/s-mart/community/question/95#/)

## Make the channel available in Monitor

Open [global settings](../../Appendix/admin_config.md) and check that the notification channel is included in the allowed methods.

<!-- FIGURE-PENDING EN-0164 -->

## Select the channel in the alert group

Edit the [alert group](./alarm_group.md), select the channel, and confirm its recipients. Check that the intended alert rule uses this group.

<!-- FIGURE-PENDING EN-0165 -->
