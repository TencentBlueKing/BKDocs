# tRPC Development Mode

Development mode lets you update the business binary inside a container through the CLI, without rebuilding the image or the Pod. It is only for development, test, and staging environments. It cannot be turned on for a production environment.

After it is enabled, the platform injects a supervisor script and runs it as PID 1. The script:

- Starts the business process and forwards Kubernetes signals
- Tries to start the business process again if it exits unexpectedly
- Replaces the binary and restarts the business process during package publish
- Keeps debug artifacts such as panics and coredumps

> **Security:** Development mode allows writing and executing code in a running container. Grant it only to people who need to debug, and turn it off when validation is done. Do not use it for production hotfixes or to bypass the image release process.

## Enable

1. Open **Configuration → Application Configuration → Deployment Configuration**.
2. Switch to the target environment, turn on **Development Mode**, and save.
3. Redeploy that environment from **Deployment Management** so the supervisor script takes effect.

![Enable development mode](../assets/39931691.png)

## Use

Upload a local binary to the target Pod with `bkms-cli`. See [CLI Package Publish](../CLI/PackagePublish.md).

## Disable

1. Turn off **Development Mode** in the deployment configuration of the target environment, and save.
2. Redeploy that environment to remove the development-mode configuration completely.
