# Secret

A Secret stores sensitive data such as passwords, tokens, and certificates. It is used in a similar way to a ConfigMap.

Entry: **Configuration > Secrets** in the Dashboard.

## List and Details

The list shows the Secrets in the scope of the selected view. Click a name to view the details, including the type, data, labels, annotations, and YAML.

## Create

Click **Create**. Form mode and YAML mode are supported. Common Secret types include:

| Type | Purpose |
| --- | --- |
| Opaque | Arbitrary key-value data |
| kubernetes.io/dockerconfigjson | Credentials for pulling images from a registry |
| kubernetes.io/tls | TLS certificate and private key |

## Update and Delete

- **Update**: Modify the data and submit. As with ConfigMaps, Pods that reference a Secret as environment variables must be restarted for the change to take effect.
- **Delete**: Before deleting, make sure no workload or Ingress still references the Secret.

> Note: The data in a Secret is only Base64-encoded, not encrypted. Control the permission to view Secrets strictly through BlueKing IAM.
