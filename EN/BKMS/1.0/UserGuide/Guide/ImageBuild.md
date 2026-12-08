# Image Build

An image can be built from three sources: a code repository, a custom pipeline, or an image registry.

The source is chosen when the application is created, and can later be changed under **Configuration → Basic Information → Build Configuration**. A platform-managed application can use a code repository or a pipeline. An application deployed from a Chart can use a code repository or an image registry.

**Note:** Whichever source you use, an image deployed to a production environment must be promoted by hand in **Artifact Management** first.

## Build Methods

### Code Repository (recommended)

After you choose a code repository, the platform creates a default pipeline in the BK-CI project of the workspace. On the **Build Management** page, select a branch, enter an image tag, and trigger the build.

![Build from a code repository](../assets/39768557.png)

**Note:** Complete OAuth authorization for the Git repository in BK-CI before the code can be pulled.

A code-repository source needs the repository, the default branch, and the build directory. The build directory is the subdirectory of the application. Leave it empty to use the repository root. It cannot start with `/`. Then choose how to build:

| Build method | When to use it |
| --- | --- |
| Dockerfile in the repository | The repository already maintains a Dockerfile, and the build should follow it exactly |
| Platform build | You do not want to write and maintain a Dockerfile. The platform builds it for a standard framework |

#### Dockerfile in the Repository

Enter the Dockerfile path. The path is relative to the build directory. If it is empty, the file named `Dockerfile` in the build directory is used. The platform does not generate the Dockerfile. The build follows the files in the repository.

#### Platform Build

**Note:** If the language is C++, use **Dockerfile in the repository** instead.

This method needs two images:

- **Build image**: The image used in the compile stage.
- **Runtime image**: The base image of the final runtime stage.

Each can be a **platform-recommended image** (choose the image and tag from the list) or a **custom image** (enter the image name and tag; the prefix is the workspace image registry, and the workspace credentials are reused).

![Platform build image configuration](../assets/67206033.png)

##### Advanced Build Commands

These add to or replace the platform's default build steps. All of them are optional.

| Field | Stage | Description |
| --- | --- | --- |
| Pre-compile command | builder | Runs before `go build`, for example code generation or installing tools |
| Compile command | builder | Replaces the platform default compile command. If empty, the default is `go build -o /out/<application name> .` |
| Extra files to pack | runner | One file or directory path per line, relative to the build directory |
| Runtime environment command | runner | Configures the runtime image, for example `apk add --no-cache ca-certificates` |
| Image entry command | runner | Written as the image `ENTRYPOINT` and baked into the image at build time |

**Note:** The build output must be the file `/out/<application name>`. The runner stage copies only that file into the runtime image. The command form does not matter (`go build -o`, `cp`, and so on), as long as the final artifact lands on that path. If you customize the compile command, you are responsible for that.

**Note:** Extra files are packed into `/app` in the runtime image by relative path. For example, `config/default.yaml` becomes `/app/config/default.yaml`. Do not pack private keys, passwords, tokens, or other sensitive files into the image. Mount them at runtime from a Kubernetes Secret.

**Note:** The image entry command is the image's default start command. At deploy time it can still be overridden by the run command under **Application Configuration → Deployment Configuration**.

### Custom Pipeline

If you already have a build pipeline, the build source can be that pipeline.

**Note:** The pipeline must be in the BK-CI project of the workspace.

#### Parameters the Platform Passes

When a build is triggered on the platform, these parameters are added automatically:

| Parameter | Description |
| --- | --- |
| `BKMS_REPO_REVISION` | Code branch or tag. An empty string if it was not filled in |
| `BKMS_REPO_CHECKOUT_BY` | How the code is checked out. Currently defaults to `branch` |
| `BKMS_IMAGE_TAG` | Artifact version entered at build time. An empty string if it was not filled in |
| `BKMS_IMAGE_REGISTRY` | Image registry address of the workspace |
| `BKMS_IMAGE_NAME` | Image name (the application name) |
| `BKMS_IMAGE_CREDENTIAL` | Image-registry credential. The platform creates the image-registry credential in BK-CI credentials |

![Custom pipeline configuration](../assets/39768599.png)

#### Pipeline Requirements

- **Image artifact**: The pipeline's final artifact must be a Docker image.
- **Image registry address**: Push the image to the artifact repository linked to the workspace. Add the variable `BKMS_IMAGE_REGISTRY` in the pipeline and use it as the registry address.
- **Image name**: The image name must be the application name. Add the variable `BKMS_IMAGE_NAME` in the pipeline and use it as the image name.
- **Image tag**: Add the variable `BKMS_IMAGE_TAG` in the pipeline. At build time, the **Version (tag)** entered on the page is passed as that variable.
- **Code branch**: Add the variable `BKMS_REPO_REVISION` in the pipeline. At build time, the **Branch** entered on the page is passed as that variable.

![Pipeline variable example](../assets/39768618.png)

**Note:** The platform also injects the source-repository credential. The pipeline does not need a separate code-repository account.

### Image Registry

An application deployed from a Chart can set the image source to an image registry directly. Enter the registry address (without a tag) and the image credential. The platform only syncs and deploys. After this source is selected, an external pipeline maintains the image, and **Build Management** on the platform is no longer involved.

Images of a platform-managed application are produced by a code-repository or pipeline build. An image already built elsewhere can be used for deployment after it is pushed to the workspace image registry and you click **One-click sync** under **Artifact Management → Container Images**.

## FAQ

**Q: The image was built outside the platform. Can it be deployed?**

A: Yes, as long as the image is pushed to the application's image registry. Linking the image-build pipeline to the platform is still recommended, so it can be managed in one place later.

**Q: Why is an image tag missing in production?**

A: A production environment accepts only a promoted image. Find the tag under **Artifact Management → Container Images** and click **Promote**. If the image has not been deployed to any test environment, verify it in test before you promote it.

**Q: I changed the build configuration (a custom image, extra files, and so on). Do running instances change?**

A: No. Build configuration affects only builds triggered after the change. Build a new image tag, then deploy that tag.
