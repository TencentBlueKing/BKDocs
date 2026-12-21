# OTLP SDK Reporting

## 1. Overview

By integrating the `OpenTelemetry SDK`, applications can ingest business logs into BlueKing Log Platform (BKLog) at low cost without deploying additional collectors.

Onboarding takes only two steps:

* 1. Create a data source: Log in to BlueKing Log Platform (BKLog), go to **Log Collection**, create a new log data source, and obtain the `Token` and reporting endpoint URL.
* 2. Configure SDK authentication: Configure the `Token` and reporting endpoint URL in your code to collect and report logs via the `OpenTelemetry SDK`.

**Note: Configuration values such as `Token` must be externalized (e.g., via configuration files or environment variables). Hardcoding is prohibited.**

## 2. Getting Started

### 2.1 Create a Custom Log Data Source

Follow these steps to create a custom log data source:

1. Log in to BlueKing Log Platform (BKLog) and go to the **Log Collection** page.
2. Click **Create** and configure the Collection Name, Data Category, Data Name, and Index Set (**Basic Information**), as shown on the left below.
3. Configure the Storage Cluster, Data Pipeline, and Storage Parameters (**Storage Settings**), as shown on the right below.
4. After submission, record the generated `Token` and reporting endpoint URL.

| Basic Information | Storage Settings |
| --- | --- |
| ![Custom Reporting Basic Information](media/en_24_manage_custom_report.png) | ![Custom Reporting Storage Settings](media/en_12_manage_storage_config.png) |

### 2.2 Reporting Rate Limit

Please note that OTLP log reporting has an API rate limit of 50,000 entries/s.

If your usage exceeds this limit, please contact your platform administrator for assistance.

## 3. Quick Start

### 3.1 Log Reporting Examples

* See [Python - Logs (OpenTelemetry SDK) Reporting](python_sdk.md).

* See [C++ - Logs (OpenTelemetry SDK) Reporting](cpp_sdk.md).

* See [Java - Logs (OpenTelemetry SDK) Reporting](java_sdk.md).

* See [Go - Logs (OpenTelemetry SDK) Reporting](go_sdk.md).

Alternatively, you can report custom logs via HTTP:

* See [Python - Logs (HTTP) Reporting](../integrations-http/python_http.md).

* See [C++ - Logs (HTTP) Reporting](../integrations-http/cpp_http.md).

* See [Java - Logs (HTTP) Reporting](../integrations-http/java_http.md).

* See [Go - Logs (HTTP) Reporting](../integrations-http/go_http.md).

### 3.2 View Data

Once logs are reported successfully, you can view them through either of the following entry points:

* **Log Collection page**: Go to **Log Collection → Collection Details → View Data** to jump to the Explore (Log Search) page (automatically switched to the corresponding Index Set), then enter keywords to view the reported logs.

* **Explore page**: Go to **BKLog → Explore**, manually select the corresponding Index Set in the search conditions, and enter keywords to view the reported logs.

![Custom Reporting Ingestion Details](media/en_24_manage_custom_report.png)
![Explore Reported Logs in BKLog](media/en_01_retrieve_overview.png)

> If no data appears within a short period, refer to the troubleshooting steps in [FAQ](#4-常见问题).

## 4. FAQ

### 4.1 Frequently Asked Questions

#### 4.1.1 Why are logs not visible on the page after HTTP returns success?

Q: The request returned success, so why are the logs not appearing on the page?

A: An HTTP success response only indicates that the ingestion side has accepted the request—it does not mean the data has been written to storage and indexed yet. Wait a moment and retry, and verify your `TOKEN`, `API_URL`, Data Pipeline, Index Set, and log timestamp field.

#### 4.1.2 How do I troubleshoot when no data appears after reporting?

Q: I completed SDK integration and reporting following the guide, but cannot find any log data on the page. What should I check?

A: Troubleshoot in the following order:

1. **Check `Token` and reporting endpoint URL**
   * Verify that `TOKEN` matches the Token generated when creating the data source on the console.
   * Verify that `API_URL` matches the reporting address provided in the console onboarding guide. OTLP HTTP reporting requires the `/v1/logs` path.

2. **Check timestamps**
   * Verify that `timeUnixNano` in the SDK code is set to a nanosecond timestamp near the current time; a large time skew will prevent logs from appearing in search results.
   * Examples for obtaining a nanosecond timestamp: `Python: int(time.time_ns())`, `Java: System.currentTimeMillis() * 1_000_000`, `Go: time.Now().UnixNano()`.

3. **Check Data Pipeline and network connectivity**
   * Verify that the Data Pipeline matches the console configuration. Test connectivity with: `curl -v "https://<API_URL>/v1/logs"`.
   * Confirm that network policies do not block communication between the SDK and the BKLog reporting endpoint. If a firewall or proxy is in place, add the endpoint to the allowlist.

4. **Check SDK configuration**
   * Confirm that the SDK's `log_level` configuration does not filter out logs of the target severity (for example, when set to `ERROR`, `INFO`-level logs will not be reported).
   * Check the SDK startup logs to ensure the SDK initialized properly and established a healthy connection to BKLog.

#### 4.1.3 When should I use Resources vs. Attributes?

Q: Both Resources and Attributes can hold fields. How should I choose between them?

A: Use **Resources** to describe the entity generating the logs, such as service name, environment, or Pod name. Use **Attributes** to describe the individual log event itself, such as API path, request method, or exception type.

### 4.2 More Issues

## 5. Learn More

Learn more about the following topics:

* Perform [Log Search](../data-visualization/query_log.md).

* Read the [Container Log Custom Reporting Guide](../integrations-k8s/container_custom_report.md).

* Learn about [Container Log Collector Installation](../integrations-k8s/container_collector_install.md).
