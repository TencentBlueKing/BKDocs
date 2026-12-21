# 为什么需要日志清洗

      当日志采集上报日志后，默认就可以进行全局关键字搜索，这种搜索适合于漫无目的日志检索，由于大海捞针式，其检索效率低下，适合于无规律的文本日志。

      在实际的应用日志生产场景中，日志往往具有明确的目的性，打日志是为了更好的观察系统的工作状态，所以，程序输出的日志往往具有可读性，可分析性。日志往往具有字段输出的规范性，因此，可以通过对这类日志进行清洗拆分字段，实现日志的更高效使用。比如某个关键字进行统计分析，将日志数据进行绘图展示。

    在日志平台中，支持JSON，分隔符，正则表达式这三种清洗。

![](media/27279303.png)

 

下面，我们先了解基础清洗功能中支持的3种类型清洗

# JSON格式清洗

如果原始日志是json格式，可以直接清洗成，数据如下

```json
{"@timestamp":"2021-11-28T07:22:33.064Z","source_host":"app-001","file":"LogUtils.java","method":"info","level":"INFO","line_number":"201","thread_name":"full_link_qos_sgame","@version":1,"logger_name":"connect.common.app","message":"processed 6524352 msgs, 84555833001 bytes in total, rt full_link_qos_sgame","class":"com.tencent.bkdata.connect.common.utils.LogUtils","mdc":{"code":"0","ip":"10.10.10.7"}}
```

清洗处出来的字段如下所示。

![](media/27279304.png)

 

那么检索的时候，就可以指定字段进行检索，比如**file:"LogUtils.java"**，从而达到更高检索的精确度和更快的检索速度。

# 分隔符

分割符支持的类型有：竖线，逗号，反引号，空格，分号，制表符，如满足这几种分割方式，则可以直接对字段进行拆分。

![](media/27279305.png)

 

原始日志

```bash
Nov 28 16:06:00 hubmgr-app crontab[001]: (root) LIST (root)
```

点击调试，则会按照**空格**进行字段提取后，观察符合预期，后续手动配置**字段名**，如下图所示。

![](media/27279306.png)

 

# 正则表达式

正则表达式提取日志，是使用标准的正则功能进行提取，原始日志如下

```
Nov 28 16:06:00 hubmgr-app crontab[001]: (root) LIST (root)
```

配置的正则如下

![](media/27279307.png)

```
(?P<syslog_timestamp>.*) (?P<syslog_hostname>.*) (?P<syslog_program>.*)\[(?P<syslog_pid>.*)\]: (?P<syslog_message>.*)
```

提取结果如下  
![](media/27279308.png)

 

正则提取的更多内容，请参考[正则提取](regex_example.md)

# 日志上下文查看的条件

上下文查看的字段组合条件有以下4种

```json
{"gseindex", "ip", "path", "_iteration_idx"},
{"gseindex", "container_id", "logfile", "_iteration_idx"},
{"gseIndex", "serverIp", "path", "_iteration_idx"},
{"gseIndex", "serverIp", "path", "iterationIndex"},
 其中gseindex，iterationIndex必须为数值，其他字段为字符
```

## 子文档导航

- [字段提取/日志清洗](log_simple_format.md)
- [正则提取](regex_example.md)
- [清洗模板](analysis_template.md)
- [自定义分词及大小写敏感](customize_analyzer.md)
- [日志脱敏](log_desensitization.md)
