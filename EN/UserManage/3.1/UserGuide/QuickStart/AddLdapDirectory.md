# Configure an LDAP Data Source

An LDAP data source connects to an enterprise directory that speaks LDAP, including OpenLDAP and Microsoft Active Directory. Prepare the service address, a bind account that can read the directory, and the object classes and attributes for users and organizations.

1. On **Settings → Data Source Configuration**, add an **LDAP Data Source** and give it a name you can recognize.
2. Enter the **LDAP service address**, **Bind DN**, **Bind DN password**, and **Root directory (Base DN)**. Fill in the **UUID Property**, **User Object Class**, and **Department Object Class** to match the directory. To sync more than one tree, enter each user or department Base DN.

   ![Service address, bind account, and base DN for an LDAP data source](../assets/data-source-ldap.png)

3. Use **Connectivity test** to check the service and directory settings, then go to the next step.
4. Map User Management fields to directory attributes. Configure user-group or leader data, the sync interval, the sync timeout, and the username conflict rule as needed, then submit.
5. On the success page, choose **Synchronize Now**, or start the sync later from **Data Source Configuration**. Open **Data Change Logs** and check **Data Update Record**, then review the synced users and organizations in **Organization**.

To sync from Microsoft Active Directory, use the LDAP data source entry. Object classes, Base DN, and attribute mapping follow the AD directory. An LDAP data source syncs users and organizations. How those users sign in is configured separately in [Login Settings](../Feature/LoginSettings.md).
