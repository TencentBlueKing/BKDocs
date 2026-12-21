# Nginx 日志正则提取参考

原始日志：

```
10.0.1.10 - - [30/Nov/2019:20:57:54 +0800] "POST /api/v3/auth/verify HTTP/1.0" "200" 1184 "https://example.com/" "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_14_6) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/78.0.3904.108 Safari/537.36" "14.17.22.33" "-" 0.017 1421 1224
```

正则提取

```js
(?P<request_ip>\d+\.\d+\.\d+\.\d+) - - \[(?P<datetime>[\s\S]+)\][\s"]+(?P<request>[A-Z]+) (?P<url>[\S]*) (?P<protocol>[\S]+)["] ["](?P<code>\d+)["] (?P<sendbytes>\d+) ["](?P<refferer>[\S]*)["] ["](?P<useragent>[\S\s]+)["]
```

效果

![](media/27279332.png)

 

正则表达式参考语法样例

```bash
([^\s]*)              # 匹配 $http_host
(\d+\.\d+\.\d+\.\d+)  # 匹配 $server_addr,$remote_addr
(\"\d+\.\d+\.\d+\.\d+\,\s\d+\.\d+\.\d+\.\d+\"|\"\d+\.\d+\.\d+\.\d+\") #匹配 "$http_x_forwarded_for"
(\[[^\[\]]+\])        #匹配[$time_local]
(\"(?:[^"]|\")+|-\")  # 匹配"$request","$http_referer"，"$http_user_agent"
(\d{3})               # 匹配$status
(\d+|-)               # 匹配$body_bytes_sent
(\d*\.\d*|\-)         # 匹配$request_time,$upstream_response_time'
^                     # 匹配每行数据的开头
$                     # 匹配每行数据的结局
```

![15795124339602.jpeg](media/27279333.jpg)

# json 正则提取

```bash
2020-01-20T09:02:22,723 INFO [qtp1677319673-193] org.apache.druid.java.util.emitter.core.LoggingEmitter - {"feed":"metrics","timestamp":"2020-01-20T09:02:22.723Z","service":"druid/broker","host":"druid-public-broker-01:8082","version":"0.16.0-incubating","metric":"sqlQuery/time","value":558,"dataSource":"[]","id":"0454b907-f313-430a-b509-5b1ee065d020","nativeQueryIds":"[]","remoteAddress":"10.1.1.1","success":"true"}

```

获取 json 中的字段 timestamp service host version metric value。

```bash
.*timestamp":"(?P<datetime>[^"]+).*service":"(?P<service>[^"]+).*host":"(?P<host>[^"]+).*version":"(?P<version>[^"]+).*metric":"(?P<metric_name>[^"]+).*value":(?P<metric_value>\d+)
```

![](media/27279334.png)

 

# 更多例子

## 原始日志1

```bash
10.10.10.10 XNIO-2 task-6 "-" [20011128163656.982] "GET /api/4.* HTTP/1.1" 200 110 9818 "-" "myhttp/3.14.9"
```

正则

```bash
(?P<source_ip>\d+\.\d+\.\d+\.\d+)[ ]+(?P<thread>[^ ]+)[ ]+(?P<task>[^ ]+)[ ]+\"(?P<user>[^ ]+)\" \[(?P<logdate>[^ ]+)\] \"(?P<method>[^ ]+) (?P<request_url>[^ ]+) (?P<version>[^ ]+)\" (?P<status>\d+) (?P<ms>\d+) (?P<body_size>\d+) \"(?P<referer>[^ ]+)\" \"(?P<client_info>.*)\"
```

![](media/27279335.png)

 

## 原始日志2

```bash
2021.11.28 16:39:03,796|bizId-r36fd34e-d59d-4498-b2a8-bf7a6cd4d023| [IO-2 task-74]  INFO c.t.d.c.a.a.BS          84   [app|com.demo.com.BSServiceCode@999999|PIPELINE_DEFAULT|myname-bizmid|p-930a0ebd56ea43c09accd3f2dd2d2cd2|VIEW] BSAuthPermissionApi url:http://anc.demo.com/user/verfiy?access_token=BOMXXXXX
```

正则

```bash
(?P<logdatetime>\d+\.\d+\.\d+ \d+\:\d+\:\d+\,\d+)\|(?P<bizid>.*)\| \[(?P<threadname>[\s\S]+)\][ ]+(?P<level>[\S]+)[ ]+(?P<class>[^ ]+)[ ]+(?P<numberline>\d+)[ ]+(?P<logmessage>[\s\S]+)
```

![](media/27279336.png)
