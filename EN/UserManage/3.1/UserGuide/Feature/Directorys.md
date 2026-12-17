# Data Source Configuration

Open **Settings → Data Source Configuration** to see each data source's name, type, and login method, and to manage data sources you have permission for. Before you create one, decide which system maintains the users and organizations.

![Data source list](../assets/data-sources.png)

| Need | Data source |
| --- | --- |
| Maintain accounts and organizations in BlueKing, including manual entry and Excel import | [Local Data Source](../QuickStart/AddLocalDirectory.md) |
| Read users and organizations from HTTP APIs the enterprise provides | [General HTTP Data Source](../QuickStart/AddHttpDirectory.md) |
| Read users and organizations from OpenLDAP, or from Microsoft Active Directory through LDAP | [LDAP Data Source](../QuickStart/AddLdapDirectory.md) |

The types you can add follow the data source plugins enabled in this deployment. Use the data source name to tell sources of the same type apart.

![Local, general HTTP, and LDAP types in the add menu](../assets/data-source-types.png)

## Username conflicts

When you create a data source, decide which username people should use to sign in. If you keep the original name, handle duplicates as the page prompts. The option is **No configuration, manual processing when conflict**. If you choose **Add prefix and suffix to new data source**, usernames are generated with that rule. For example, with the prefix `ext_`, the original username `alice` becomes `ext_alice`. When more than one data source is enabled, confirm each source's naming rule before you import or sync.

## Sync and check

An external data source syncs on its configured interval, and you can also start a sync manually. Click **Data Change Logs** and review the result on the **Data Update Record** page that opens. If a sync fails, read the failure reason, check connectivity, authentication, and field mapping, then sync again.

Open **Login Configuration** on a data source to change how that source signs in, or maintain identity sources together in [Login Settings](LoginSettings.md).
