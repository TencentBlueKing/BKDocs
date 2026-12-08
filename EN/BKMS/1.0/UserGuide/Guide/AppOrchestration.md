# Application Orchestration

Open the application details → **Configuration** on the left → **Application Orchestration**.

Application Orchestration maintains this application's Values files. A Chart deployment must specify a Values file. Values shipped with the Chart are only the defaults. Differences between environments, image-tag references, and overlay fragments are maintained here.

Creating an application only fills in the Chart source. Add Values files on this page after the application is created. See [Onboard a Helm Application](../QuickStart/HelmOnboarding.md).

![Application orchestration](../assets/67212392.png)

## File Type and Source

When you add a file, you set the type and the content source. **Neither can be changed after creation:**

| | Values | Difference |
| --- | --- | --- |
| Type | Normal / Overlay | An overlay must name an existing normal file of this application as its base Values |
| Content source | Edited locally / BSCP (service configuration center) | A BSCP file is read-only on this page. Change the content in the service configuration center |

## Overlay Merge Rules

An overlay writes only the diff against the base Values. What is saved is that fragment itself. Each time the file is read or deployed, the platform merges it with the base Values into a full configuration. This fits a case such as "the test environment only changes the replica count and the image, and everything else follows the baseline."

**Merge rules:**

- Deep merge, level by level. A field the overlay does not mention keeps the base Values.
- To delete a key, set it to `null` in the overlay.
- Arrays are not appended item by item. An array of scalars is replaced as a whole. An array of objects is merged item by item on a key that identifies the element (such as `name`). If no such key exists, the array is replaced as a whole. Rewriting the whole array is the safest way to change its contents.
- An empty overlay is the same as no change. The merge result is the base Values.

```yaml
# Change only the tag. repository keeps the base Values. Also delete the resources key
image:
  tag: "1.21"
resources: null
```

**Two forms:** The default is the simple form. The whole overlay is one diff YAML. You can also write multiple patches. The platform applies them in the order of `patches`, and a later patch overrides an earlier one:

```yaml
overlayVersion: "2"
patches:
  - deployment:
      replicas: 3
  - service:
      port: 8080
```

- `overlayVersion` supports only `"1"` (the default, and it can be omitted) and `"2"`. Any other value is an error.
- If `"2"` is declared but `patches` is missing or an empty array, the merge result is the base Values.

**When the merge happens:** The merge happens on read and on deploy, not on save. After the base Values change, the overlay does not need to change with it. The next deployment merges against the new base. To confirm the result, open **Full Values** of the overlay file. It is computed live and is not a separately stored copy. **Default Values** is the comparison against the configurable items shipped with the Chart.

An overlay is not applied automatically by environment. The platform does not pick an overlay because of the environment. The file you select at deploy time is the file that is used.

## Reference Variables in Values

Values can reference two kinds of variables, written as `${{ bkms.<variable name> }}` and `${{ env.<Key> }}`. The **Variables** panel in the editor lists what is available.

| Variable | Meaning |
| --- | --- |
| `ARTIFACT_IMAGE` | Full image address (registry / image name / tag) |
| `ARTIFACT_IMAGE_NAME` | Image name |
| `ARTIFACT_IMAGE_TAG` | Image tag |
| `ARTIFACT_IMAGE_REGISTRY` | Image registry address |
| `ARTIFACT_IMAGE_REPOSITORY` | Repository name inside the image registry |
| `APP_IMAGE_PULL_SECRET` | Image-pull Secret the platform generates for this deployment |

Image variables come from the build artifact selected for this deployment. Environment variables come from the variables in effect on the **target environment**.

At deploy time the platform writes image credentials into a Secret. Reference it in Values before the image can be pulled:

```yaml
imagePullSecret:
  - name: ${{ bkms.APP_IMAGE_PULL_SECRET }}
```

**Rendering rules:**

- Only variable substitution. Template syntax such as `if`, `for`, and filters is not supported.
- **A missing variable is not an error. It renders as an empty string, and it does not block deployment.** The preview before deployment lists the missing variable names.
- In the preview, sensitive environment variables are masked. The real value is injected at deploy time.

> **Security:** Before a production deployment, resolve every missing variable, especially credentials, TLS, image pull, and access control. Do not use `${{ env.Key }}` to render a sensitive variable into Values. Reference a Kubernetes Secret instead.

## Versions and Concurrent Edits

Each save creates a new version number (V1, V2, and so on). Historical versions are kept. You can **Roll back to this version**, **Compare versions**, or delete a version.

- **Rollback also creates a new version.** History is not overwritten, and you can roll forward again.
- **The version currently in effect cannot be deleted.** Deleting a file also deletes every version of that file.
- Version comparison is only between two versions of the same file.

## Files from BSCP

- This page can only view them. Change the content in the service configuration center.
- **A deployment pulls the latest fully published version of that service, not the snapshot from when the file was added.** After you change and publish in the service configuration center, deploy directly. You do not sync anything on this page.
- These files do not support a version list on this page.
- Save fails if the service has no fully published version, the current account has no permission on that service, or the content is not valid YAML.

## Scope

Only applications deployed from a Chart have an **Application Orchestration** page. Platform-managed applications do not. Their matching configuration is under **Application Configuration → Framework Configuration File**. See [Application Configuration](AppConfig.md).

---

## FAQ

**Q: I changed Values. Why is the Pod in the cluster still the old one?**

A: Saving is not deploying. Update that environment in Deployment Management, and confirm that the file you just changed is the one selected.

**Q: The overlay contains a variable, but the deployed value is empty.**

A: A missing variable renders as empty and does not raise an error. Check the missing-variable list in the deployment preview, and confirm the spelling and that the variable is defined on that environment.

**Q: The overlay and the base file differ in many fields. Which one wins?**

A: **Full Values** is the source of truth. An overlay only needs the diff. Fields it does not mention follow the base Values.

**Q: Why can't this file be edited, and why is Save disabled?**

A: A file whose source is BSCP can only be viewed on this page. Change it in the service configuration center, or create a new file with **Edited locally**.

**Q: Save says the configuration was updated by someone else.**

A: Someone else changed this file while you were editing. Refresh to get the latest version, then edit and save again.

**Q: I rolled back in deployment history. Why did the file here not change?**

A: Rollback changes the Release in the cluster. It does not change the file. To revert the configuration, roll the file back to the matching version here, then deploy once.
