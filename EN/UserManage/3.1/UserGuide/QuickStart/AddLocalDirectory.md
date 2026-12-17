# Create a Local Data Source

A local data source lets you maintain users and organizations directly, and you can enable username-and-password login when you need it. Use an account that can configure data sources.

1. Open **Settings → Data Source Configuration**, click **Add**, and choose **Local Data Source**.
2. Enter the data source name and set the **Username Conflict Rule**. You can keep the original username and handle conflicts manually, or add a prefix or suffix for every username from this data source. Check the rule before you create the data source. After creation, the rule is read-only.

   ![Basic information and username conflict settings for a local data source](../assets/data-source-local.png)

3. Click **Next step**. The data source is created and the import step opens. Import an Excel file with the template, or click **Skip** and import later.
4. If this data source needs username-and-password login, enable **Password Rules** and set the password length, initial password, login restrictions, and validity period as needed. Click **Submit** to save. Click **Set Up Later** to leave the password settings for later.
5. On the success page, [configure login](../Feature/LoginSettings.md) if you need it now, then open **Organization** to see the data source and any imported users.

Later, open the data source from **Data Source Configuration** and maintain it on the **Basic Information**, **Import Data**, and **Password Rules** tabs.
