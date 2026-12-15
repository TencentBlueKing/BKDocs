# Product Architecture

BKNotice consists of the management console, open APIs, data storage, and BlueKing base services:

- **Management console**: publish announcements, view history, select time zones, preview, revoke, and apply for permissions. Announcement times in the list are displayed in the current user's time zone.
- **Open APIs**: provided through the BlueKing API Gateway to get current announcements, get user announcements, register applications, and publish announcements.
- **Data storage**: MySQL stores announcements, integrated applications, and announcement-application relations; database cache stores short-lived data such as login sessions and user time zone information.
- **BlueKing base services**: PaaS3 provides application metadata, User Management provides user and time zone information, and the permission center provides IAM v4 authorization.

For the deployment structure, call flows, and permission model, see the Development Architecture document.
