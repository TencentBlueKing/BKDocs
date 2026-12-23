# How to add a new notification channel

The notification channel uses the PaaS notification ESB component. The independent deployment version of BlueKing needs to be set up in the developer center backend.

## Configure the notification channel in the notification ESB component

<!-- FIGURE-PENDING EN-0673 -->
Configure the required delivery channel in the notification component of the BlueKing integration platform (PaaS).

For detailed settings, please visit the settings documentation provided by BlueKing PaaS.

- [How to configure notification channels, such as email, WeChat, SMS, etc.?](../../../PaaS Platform/Product White Paper/Scenario Case/noticeWay.md)
- [Experience Sharing-Testing whether the email service is normal](http://bk.tencent.com/s-mart/community/question/95#/)

## Determine the notification method in global configuration

In the global notification settings, verify that the channel configured in PaaS is available to the monitoring platform.

<!-- FIGURE-PENDING EN-0674 -->


## Alarm notification setting entrance

Open the alarm team used by the rule. Check that the required notification channel is selected for the severity that triggered the alert.

<!-- FIGURE-PENDING EN-0675 -->

## Pay attention to the activation matters of WeChat

When WeChat does not receive an alert, pay attention to check whether it has been turned on.

<!-- FIGURE-PENDING EN-0676 -->
