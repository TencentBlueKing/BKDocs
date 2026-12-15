# Project Management Overview

A project is the top-level management entry of BCS. All resources and operations are organized and managed around projects.

## Create a Project

### Prerequisites

Before creating a project, make sure that:

- You have logged in to BlueKing.
- The current user has been granted the **project create** permission of BCS (bk_bcs_app) in BlueKing IAM.

### Create a Project Without Any Project Permission

When you enter the platform without any project permission, a welcome page is displayed. Click the **Create Project** shortcut to start creating a project.

### Create a Project from the Project Management Page

If you already have project permissions:

- Expand the project list in the project selector in the navigation bar and click **Project Management**.
- Click **Create Project** on the page.

### Enter Basic Project Information

- **Project name**: 2 to 64 characters. Chinese characters, letters, digits, and special characters (such as spaces and underscores) are allowed.
- **Project code**: 2 to 32 characters. Only lowercase letters, digits, and hyphens are allowed, and it must start with a lowercase letter.
- **Description**: A detailed description that helps team members understand the background and goals of the project.

Click **Confirm** to submit. The system creates the project and grants the creator the custom **project view** and **project edit** permissions.

## Enable the Container Service

### Prerequisites

- You have logged in to BlueKing.
- The user has the **project view** and **project edit** permissions of the project in BCS.
- The user has the business maintainer role in the CMDB business to be associated.

### Associate a CMDB Business and Enable the Service

After entering the project, select and bind the CMDB business associated with the project. The business provides the server resources needed later when creating clusters and adding nodes in Cluster Management.

## Join an Existing Project

The project management page and the project selector list all projects by default. If you do not have permission on a project:

- Clicking the project name prompts you to apply for the custom **project view** permission of that project.
- Clicking **Edit Project** prompts you to apply for the custom **project edit** permission of that project.

After the application is approved, you can enter the project with the **project view** permission.

## View Project Information

After entering a project, go to **Project > Project Info** to view its basic information:

- **Project name**, **project code**, and **description**
- **Project ID**: the unique identifier of the project, which may be needed when calling APIs or applying for permissions
- **Business ID**: the CMDB business associated with the project

## Multi-tenancy

Version 1.31 supports deployment in multi-tenant mode. When multi-tenancy is enabled, projects, clusters, and other resources are isolated by tenant. Users can only see and operate resources in their own tenant, and the page workflow is the same as in single-tenant mode. Whether multi-tenancy is enabled is determined by the `tenant` setting at deployment time. See [Release Notes](../../ReleaseNote.md).
