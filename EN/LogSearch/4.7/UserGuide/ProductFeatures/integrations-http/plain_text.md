# Plain Text Log Reporting

> **Use Case**
>
> For scenarios where a log collector cannot be installed (such as build machines), logs can be reported directly over HTTP.

## 1. Obtain the Reporting Token

Go to BKLog (**Manage → Custom Reporting**)

1. Apply for a log reporting DataID on the console:
![BKLog Custom Reporting (English)](media/en_24_manage_custom_report.png)

2. After submission, open **Collection Details** to obtain the reporting Token:
![BKLog Custom Reporting (English)](media/en_24_manage_custom_report.png)

## 2. Report Data

Example request:

```
curl -H 'X-BK-TOKEN: $TOKEN' -d 'this is a test message' http://<ENDPOINT>/v1/logpush
```

- For the actual reporting endpoint in your environment, refer to the ingestion guide under **Manage → Custom Reporting** in BKLog.
- Multiple log entries can be pushed in a single request and are split by newline characters by default. After reporting data, you can perform Log Parsing debugging in BlueKing Log Platform (BKLog).
