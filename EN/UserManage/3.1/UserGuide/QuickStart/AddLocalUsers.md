# Add Local Users

A tenant administrator can enter users directly in a local data source, or import them from Excel. Confirm the target data source and organization first. To create a data source, see [Create a Local Data Source](AddLocalDirectory.md).

## Add a child organization

1. Open **Organization** and find the target local data source in the tree.
2. Open the more menu next to the data source or parent organization and choose **Add sub-organization**.
3. Enter the organization name. After you confirm, the new node appears in the tree.

![Organization name on the add child organization dialog](../assets/organization-add-department.png)

## Quick entry

1. Select the target local organization and click **Quick entry**.
2. Enter user information in the field order shown in the dialog. Separate fields with commas, put each user on one line, and enter at most 100 users at a time.

   ![Quick entry dialog with the input format and text box](../assets/organization-add-user.png)

3. Click **Next step**, check the users on **Appointment confirmation**, and confirm the entry.
4. Return to the user list and confirm the new users and their account status.

The fields you enter are decided by **Settings → Field Settings**. If the data source adds a prefix or suffix, use the username shown in the list.

## Bulk import

1. In **Organization**, select the target local data source and open **Import**.
2. Download the current template and fill in user profiles and their organizations as the template describes.
3. Upload an Excel file no larger than 10 MB. Select **Allows overwriting updates for users with the same name** only when you need to update users who already have that username.

   ![Excel import, template download, and overwrite option for a local data source](../assets/organization-import.png)

4. Start the import and correct any failed rows from the result. After a successful import, check the users and their organizations in **Organization**.

Before the new users can sign in, confirm in [Login Settings](../Feature/LoginSettings.md) that the data source is inside the effective scope of the login method you want them to use.
