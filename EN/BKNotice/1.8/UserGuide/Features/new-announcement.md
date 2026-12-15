# Publish a New Announcement

![image-20240805163550394](../Quick-Starts/media/image-20240805163550394.png)

- **Subject**
  The subject of this announcement (used for identification and search in the history list, not displayed as a body heading), for example: `IDC regular network maintenance`.

- **Announcement type**
  Determines how the announcement is displayed in target applications:
  - **Platform Announcement**: Intended for critical events such as releases, scheduled maintenance, and service incidents. Displayed as a marquee pinned to the top of the page; users can only dismiss it for the current page view and cannot permanently close it.
  - **Activity Announcement**: Intended for non-urgent notices such as product campaigns and feature highlights. Displayed as a pop-up window when a user visits the application for the first time on a device (or after clearing browser cache), and can be closed by the user.

- **Announcement content**
  The message body displayed in the marquee or pop-up window, with multi-language support. Because a marquee displays on a single line without line breaks, keep Platform Announcement text concise. Pop-up windows offer more space for longer or richer content.

- **Announcement scope**
  Target applications for this announcement (multiple selection supported). Checking **All platforms** publishes the announcement to every application integrated with BKNotice.

- **Effective time and time zone**
  Start and end times during which the announcement is active. Click **Time zone settings** at the bottom of the time picker to choose a publishing time zone. The effective time is interpreted in the selected time zone, while the historical announcement list displays times in the current user's time zone.

  ![timezone-picker](../Quick-Starts/media/timezone-picker.png)

- **Actions**
  - **Submit**: Create and publish the announcement.
  - **Preview**: Preview how the announcement will appear on the current page.
  - **Cancel**: Discard changes and return to the historical announcement list.
