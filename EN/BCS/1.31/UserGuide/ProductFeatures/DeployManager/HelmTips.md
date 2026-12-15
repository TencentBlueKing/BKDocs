# Helm Tips

## Use BCS Variables in a Chart

### Helm Variables Provided by BCS

- These variables can be referenced in a Helm chart as `{{ .Values.__BCS__.Key }}`.
- Note: If **Native Helm** (new in 1.31) is selected at deployment time, the platform does not inject any BCS-related information and the `__BCS__` variables are unavailable. See [Deploy Helm Charts](./HelmReleases.md).

| Key | Example value | Description |
| ------------- | ------------- | ------------- |
| SYS_JFROG_DOMAIN | xxx | Repository domain |
| SYS_CLUSTER_ID | BCS-K8S-XXX | Cluster ID |
| SYS_PROJECT_ID | xxx | Project ID |
| SYS_CC_APP_ID | 1 | Business ID |
| SYS_NAMESPACE | default | Namespace |

The following two usages also work for charts that contain subcharts.

#### Method 1: Use Directly in the Chart

```bash
{{ default "127.0.0.1" $.Values.global.__BCS__.SYS_JFROG_DOMAIN }}
```

#### Method 2: Use Through a Template

```bash
{{/*
domain template
*/}}
{{- define "bcsDomain" -}}
    {{- $default := "127.0.0.1" -}}
    {{- $values := .Values }}
    {{- if $values -}}

        {{- $global := $values.global }}
        {{- if $global -}}

            {{- $bcs := $global.__BCS__ -}}
            {{- if $bcs -}}

                {{- if $bcs.SYS_JFROG_DOMAIN -}}
                    {{- $bcs.SYS_JFROG_DOMAIN -}}
                {{- else -}}
                    {{- $default -}}
                {{- end -}}

            {{- else -}}
                {{- $default -}}
            {{- end -}}

        {{- else -}}
            {{- $default -}}
        {{- end -}}

    {{- else -}}
        {{- $default -}}
    {{- end -}}
{{- end -}}
```

Use it in the chart as follows:

```bash
{{ template "bcsDomain" $ }}
```

## Form and values.yaml Parameters When Creating a Helm Release

- When creating a Helm release, you can pass parameters to the chart by filling in a form or by editing `values.yaml` directly.
- The form is a technique introduced to improve the input experience (and avoid incorrect input). Its values are eventually passed to the `helm template` command with `--set` (string values are passed with `--set-string`).
- The default content of the `values.yaml` edited on the page is the content of the `values.yaml` file in the chart. When it is used to generate a Helm release, it does not replace the `values.yaml` file in the chart; it is passed to the `helm template` command with the `--values` parameter.
- Priority
    + To avoid confusion about parameter priority, a two-way synchronization technique synchronizes the most recently modified input source to the other one. For example, if you change the image tag in the form, the tag is synchronized to `values.yaml` when the form loses focus. Likewise, if you then edit `values.yaml`, the change in the text is automatically reflected in the form.
