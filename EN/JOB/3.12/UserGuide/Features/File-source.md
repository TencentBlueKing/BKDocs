# File Sources

A file source connects object storage and other third-party storage to Job, so a file transfer can select remote files directly instead of uploading them to a jump server or from the local browser first.

Containerized deployment enables this by default. Binary deployment shows the File-Source menu only after `job.features.fileManage` is turned on.

## File source list

Path: Job → File-Source → File Sources.

![image-20261013200610](media/image-20261013200610.png)

The list shows Alias, ID, States, Type, Last modified by, and Last modified at. You can search by file source name. When States is not OK (for example, an access point is unavailable), the alias cannot be opened to browse files.

A file source can be shared as public storage. Set that when creating it.

## Create a file source

Click **New**. The drawer title is **New file source**:

![image-20261013200710](media/image-20261013200710.png)

- File source ID

  Unique ID. After creation it is used by the system and by APIs

- File source alias

  Display name, at most 32 characters

- Type

  Currently `Object storage`

- Plugin

  An object-storage implementation already connected to the platform

- Plugin parameters

  Fields under Plugin follow the selected plugin, such as endpoint, bucket, or region

- Public storage

  Check `Set to public storage` to share this file source. Then set **Share With**: select businesses, or check **All**

- Ticket

  Required. Choose a ticket created under [Tickets](Credentials.md) that the current user is allowed to use

- Suffix

  Optional. The default is `UUID`, used to avoid same-name conflicts

## Browse files

Click an available alias to open the directory browser. You can walk the path and search by keyword. Choosing **File Sources** in a transfer step uses the same tree.

## Relation to file transfer

On File Transfer, **File source** offers `Remote file`, `File Sources`, and `Local file`. During transfer, the file gateway schedules an access point to download a file-source file, then the execution engine sends it to the target.
