# Login Settings

A data source supplies users and organizations. An identity source decides which way those users can sign in. Create the data source first, then configure the login method and its effective scope.

## View and edit a login method

1. Open **Settings → Login Settings** and select a login method.

   ![Login methods and whether they are enabled](../assets/login-settings.png)

2. Enable the identity source as prompted and set **Effective Scope**. Only data sources in that scope can use this login method.

   ![Enabled state and effective scope on a login method](../assets/login-scope.png)

3. For a third-party identity source such as WeCom, set **Login Authentication Matching** for each data source. For example, match the email on the WeCom side to the email in User Management. Choose a field that identifies the user reliably, and check that the matches are what you expect.
4. After you save, check that the identity source is enabled and review its effective scope.

**Account Password Login** applies to local data sources that have the password feature enabled. The third-party methods you can use depend on the authentication plugins and settings in this deployment.

## Configure login from a data source

- **After creation.** On the success page, select the login methods you need. A local data source that supports passwords can use **Use Password Login**. If a WeCom identity source already exists, select **Use WeCom Login** and configure field matching. If that identity source does not exist yet, create it in **Login Settings** first.
- **An existing data source.** On **Settings → Data Source Configuration**, find the data source, open **Login Configuration**, adjust the login method and matching rules, and save.

![Login configuration dialog for an existing data source](../assets/data-source-quick-login.png)

The success page saves the quick login settings you changed before it runs the next action. **Synchronize Now** applies to an external data source and starts one sync after the settings are saved. You can review the login method and effective scope again in **Login Settings**. The login configuration dialog for a data source that already exists is separate from the shortcuts on the success page.

## Account validity and personal settings

**Settings → Account Settings** maintains the account validity period for the tenant. For a limited period, configure the expiry reminder and notification method as the page prompts. From the account menu in the top bar, open **Personal Settings** to view identity information and change the language and time zone.

![Identity information, language, and time zone in personal settings](../assets/personal-center.png)
