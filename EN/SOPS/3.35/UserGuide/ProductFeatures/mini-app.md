# Mini-Apps

A Mini-App is a lightweight, SaaS-like shortcut generated from a flow template and published to the BlueKing Workbench / App Market. Integrated deeply with BlueKing PaaS, Mini-Apps let non-technical business users execute routine releases or changes simply by filling in required parameters.

![Mini-App List](../assets/image-20220915162759303.png)

## Create a Mini-App

Select a flow template (and optionally an execution scheme) to publish a Mini-App to the BlueKing Workbench / App Market.

- **Permission Requirements (IAM V4)**:
  - Entering the Mini-App page automatically verifies view and create capabilities; users lacking permissions are redirected to the IAM V4 permission request page.
  - Creating a Mini-App requires the **New Mini-App** (`flow_create_mini_app`) permission on the source flow template.
  - End users executing tasks through a Mini-App require **View Mini-App** (`mini_app_view`), **Create Task Using Mini-App** (`mini_app_create_task`), and **View Flow** (`flow_view`) on the linked template—or can be assigned the built-in **Mini-App User (`mini_app_user`)** role in IAM V4.

![Create Mini-App](../assets/image-20220915162840736.png)

## Edit a Mini-App

Hover over a Mini-App in the list and click the edit icon to update its name, description, execution scheme, or logo.

> Note: You cannot switch the linked flow template of an existing Mini-App. Delete the old Mini-App and create a new one instead.

![Edit Mini-App](../assets/image-20220915162930486.png)

## Delete a Mini-App

Select the target Mini-App, click the delete icon, and confirm. Deleting a Mini-App removes it from both Standard OPS and the BlueKing Workbench / App Market.
