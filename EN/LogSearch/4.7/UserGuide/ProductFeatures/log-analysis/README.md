# Why Log Parsing Is Needed

Once logs are collected and reported, global keyword search is available by default. While this works for ad-hoc, exploratory searches across unstructured text logs, it is essentially looking for a needle in a haystack and offers low query efficiency.

In real-world production environments, application logs are written with a clear purpose: to observe system behavior and operational state. As a result, program output is typically readable, analyzable, and follows structured field conventions. By parsing these logs into structured fields, you can use log data much more effectively—for example, running statistical analysis on specific keywords or plotting log metrics in charts.

BlueKing Log Platform (BKLog) supports three parsing methods: JSON, Delimiter, and Regular Expression.

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

Below is an overview of the three parsing types supported by basic log parsing.

# JSON Parsing

If the raw log is in JSON format, it can be parsed directly. Sample raw log data:

```json
{"@timestamp":"2021-11-28T07:22:33.064Z","source_host":"app-001","file":"LogUtils.java","method":"info","level":"INFO","line_number":"201","thread_name":"full_link_qos_sgame","@version":1,"logger_name":"connect.common.app","message":"processed 6524352 msgs, 84555833001 bytes in total, rt full_link_qos_sgame","class":"com.tencent.bkdata.connect.common.utils.LogUtils","mdc":{"code":"0","ip":"10.10.10.7"}}
```

The parsed fields are shown below.

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

When searching, you can filter by specific fields—for example, **file:"LogUtils.java"**—to achieve higher precision and faster search speeds.

# Delimiter Parsing

Supported delimiter types include: pipe (`|`), comma (`,`), backtick (`` ` ``), space, semicolon (`;`), and tab. If your logs are separated by any of these delimiters, you can split them directly into fields.

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

Raw log:

```bash
Nov 28 16:06:00 hubmgr-app crontab[001]: (root) LIST (root)
```

Click **Debug** to extract fields using **Space** as the delimiter. After verifying that the split matches your expectations, manually configure each **Field Name**, as shown below.

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

# Regular Expression Parsing

Regular expression parsing extracts fields from logs using standard regex syntax. Sample raw log:

```
Nov 28 16:06:00 hubmgr-app crontab[001]: (root) LIST (root)
```

Configured regular expression:

![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

```
(?P<syslog_timestamp>.*) (?P<syslog_hostname>.*) (?P<syslog_program>.*)\[(?P<syslog_pid>.*)\]: (?P<syslog_message>.*)
```

Extraction result:  
![BKLog Field Extraction & Tokenization Editor (English)](media/en_26_manage_parsing_edit.png)

For more details on regex extraction, see [Regex Extraction](regex_example.md).

# Conditions for Viewing Log Context

There are four field combination conditions supported for viewing log context:

```json
{"gseindex", "ip", "path", "_iteration_idx"},
{"gseindex", "container_id", "logfile", "_iteration_idx"},
{"gseIndex", "serverIp", "path", "_iteration_idx"},
{"gseIndex", "serverIp", "path", "iterationIndex"},
 其中gseindex，iterationIndex必须为数值，其他字段为字符
```

## Sub-documentation

- [Field Extraction & Log Parsing](log_simple_format.md)
- [Regex Extraction](regex_example.md)
- [Parsing Templates](analysis_template.md)
- [Custom Tokenization & Case Sensitivity](customize_analyzer.md)
- [Log Desensitization](log_desensitization.md)
