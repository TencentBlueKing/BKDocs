# Configure a General HTTP Data Source

A general HTTP data source syncs users and organizations from APIs that the enterprise provides. Prepare the service address, the API paths for user data and organization data, the authentication settings, and the response fields.

1. On **Settings → Data Source Configuration**, add a **General HTTP Data Source** and enter its name.
2. Choose the authentication method. The form supports **Bearer Token**, **Basic Auth**, and **Bk Apigateway**. For the BlueKing API Gateway option, enter `gateway_name` and `gateway_stage`.

   ![Authentication and service settings for a general HTTP data source](../assets/data-source-http.png)

3. Enter the user data API path and the department data API path. Set paging, timeout, and retry as needed. For Bearer Token or Basic Auth, also enter the service address. Use **Connectivity test** to check the settings.
4. Click **Next step**. Set the field mapping, sync interval, sync timeout, and username conflict rule, then submit.
5. Start a sync if you need the data now. Open **Data Change Logs** and review the result on **Data Update Record**, then check the synced users and organizations in **Organization**.
