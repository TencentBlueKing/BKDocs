# Template Files

Template files are an application deployment method added in version 1.30 and enhanced in version 1.31. Kubernetes resource manifests are maintained on the platform in folders, edited in a form or in YAML, versioned, and can be deployed to a namespace of any cluster.

Template files replace the previous template sets. The **TemplateSets** menu is marked as "Deprecated Soon"; switch to template files as soon as possible.

Entry: **Deploy > TemplateFile**.

## Concepts

| Concept | Description |
| --- | --- |
| Folder | The unit for organizing template files, usually corresponding to an application or module. Since version 1.31, sub-folders can be created in a folder, and folder names support Chinese characters |
| Template file | A template file can contain one or more Kubernetes resources (workloads, Services, ConfigMaps, and so on) |
| Version | Each release of a template file generates a version. Version numbers follow semantic versioning (major, minor, patch, and pre-release), and a version log can be entered |
| Draft | Edited content that has not been released as a version. You can save a draft and continue editing later |

## Manage Folders

In the folder list on the left, you can:

- **Create a folder**, create a sub-folder in a folder, **rename** a folder, and **delete** a folder (the folder and the template files in it are removed).
- **Add a folder to favorites** or remove it, and find folders quickly with search.
- **Clone**: Copy a folder and the template files in it. Template files themselves can also be cloned.
- **Import a file package**, **export a folder**, or **export all folders**: Import and export template files as `.tgz` or `.tar.gz` packages, which makes it easy to migrate between projects or environments.

> Note: Folder names and file names cannot contain the following characters: `\ / : * ? " < > |`.

## Create a Template File

1. Select a folder and click **Create Template File**.
2. Enter the template name and description.
3. Edit the template content. Two modes are supported, and you can switch between them:
    - **Form Mode**: Configure workloads, Services, and other resources in a form without writing YAML by hand.
    - **YAML Mode**: Edit the YAML directly. When the YAML contains content that the form cannot express, you cannot switch back to form mode, and the page shows the reason.
4. Click **Save Draft** to save temporarily, or click **Save** and **create a version**: select the version type (major, minor, patch, or pre-release), let the platform calculate the version number, enter the version log, and confirm.

### Use Variables

A template file can reference the variables defined in **Deploy > Variables**. At deployment time, confirm or enter their values under **Parameters** and **Other Variables**, so that the same template file can be deployed differently to different clusters and namespaces.

### Helm Templates

A template file can be **upgraded to a Helm template**, after which Helm template syntax can be used in it. Note that Helm templates do not support form mode for now, and that after saving, switching back to a non-Helm template is no longer supported. You can roll back the upgrade before saving.

## Version Management

Click **Version Management** in the template file list or details:

- View the version number, version log, updater, and update time of all versions. Drafts are shown with a "draft" tag.
- **Edit** based on a version to generate a new version. When editing a new version, you can load the content of a historical version with **Select Load Version**. A **version comparison** is shown before the new version is saved; if nothing changed, "No changes" is shown.
- **Deploy** a specified version, or **delete** versions that are no longer needed.

## Deploy Template Files

### Deploy a Single File

1. Click **Deploy Now** in the template file list (a template file without any saved version cannot be deployed).
2. In **Deployment Settings**, select the **template file version**, the target **cluster**, and the **namespace**, and enter the variable values.
3. Click **Preview and deploy**.

### Batch Deployment

Version 1.31 supports deploying several template files at once:

1. Click **Batch Deploy** in a folder.
2. Select template files on the left (multiple selection is supported), and select a version for each file under **Selected Template Files** on the right.
3. Select the cluster and namespace, and click **Preview and deploy**.

### Deployment Preview and Diff

Since version 1.31, clicking **Preview and deploy** opens the **Deployment Preview**: the platform compares the resources to be applied with the current resources in the cluster, and marks **added**, **changed**, and **deleted** content in different colors. "No changes" is shown when there is no difference. After confirming that the changes are as expected, click **Confirm Deployment**.

After a successful deployment, you can jump to the Dashboard to check the resource status, or return to the template file list.

> Note: Resources deployed from a template file carry the template name and version, and the creation source of a resource is shown in the resource list of the Dashboard.

## Migrate from Template Sets

Before template sets are removed, it is recommended to migrate to template files as follows:

1. Create a folder in template files for the original template set.
2. Create a template file for the YAML of each resource in the template set and release a version.
3. Compare the differences with the deployment preview, confirm that they match the online resources, and then deploy. Use template files for subsequent updates.
