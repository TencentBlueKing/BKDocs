# Tickets

A ticket stores the identity used to access a file source, and is referenced by that file source. It does not take part in script execution or file transfer by itself.

Path: Job → File-Source → Tickets. This menu is controlled by the same `fileManage` feature flag as file sources.

## Ticket list

![image-20261013200810](media/image-20261013200810.png)

The list shows ID, Name, Type, Description, Related, Last modified by, and Last modified at. Related is how many file sources use the ticket. Search by name, description, created by, or last modified by.

Types shown on the list include `Only password` and `Username + Password`.

## Create a ticket

Click **New**. The drawer title is **New Ticket**:

![image-20261013200910](media/image-20261013200910.png)

- Name

  Display name of the ticket

- Type

  The secret fields follow the selected type. For a password-only ticket the form label is `Password only`, and the field below is **Password**. The list shows the same type as `Only password`

- Description

  Optional, up to 100 characters

## Notes

- Creating a file source requires a ticket the current user is allowed to use
- After a ticket is changed, file sources that reference it use the new identity
- Before deleting a ticket, confirm that no file source still references it. The Related column is the quick check
