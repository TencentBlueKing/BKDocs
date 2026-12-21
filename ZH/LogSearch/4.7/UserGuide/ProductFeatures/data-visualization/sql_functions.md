# SQL 函数指引

### 聚合函数

|函数名 |函数用法 |函数说明 |
|:-:|:-:|:-:|
|avg函数|avg(x)|计算x的算术平均值。|
|count函数|count(*)|统计所有的日志条数。|
|max函数|max(x)|查询x中的最大值。|
|max_by函数|max_by(x, y)|查询y为最大值时对应的x值。|
|min函数|min(x)|查询x中最小值。|
|min_by函数|min_by(x, y)|查询y为最小值时对应的x值。|
|sum函数|sum(x)|计算x的总值。|
|TOPN函数|topn(x, INT y, INT z)|统计 x 的 Top y 的值，z为精度，100为最精准|
|PERCENTILE函数|PERCENTILE(x, y)|返回百分比第 y 个的 x 值。y 取值为[0-1]|
|ARRAY_AGG|ARRAY_AGG(x)|将一列中的值（包括空值 null）串联成一个数组，可以用于多行转一行（行转列）。|

### 字符串函数
|函数名 |函数用法 |函数说明 |
|:-:|:-:|:-:|
|concat函数|concat(x, y...)|将多个字符串拼接成一个字符串。如果参数中任意一个值是 NULL，那么返回的结果就是 NULL|
|from_base64函数|from_base64(x)|返回对输入的字符串进行Base64解码后的结果，当输入字符串不正确时（出现非Base64编码后可能出现的字符）将会返回NULL|
|length函数|length(x)|计算字符串的长度。|
|char_length|char_length('x')|返回字符串的长度，对于多字节字符，返回字符数, 目前仅支持utf8 编码。|
|lower函数|lower(x)|将字符串转换为小写形式。|
|lpad函数|lpad(str, len, pad)|返回 str 中长度为 len（从首字母开始算起）的字符串.如果 len 大于 str 的长度，则在 str 的前面不断补充 pad 字符|
|ltrim函数|ltrim(x)|删除字符串开头的空格。|
|instr函数|instr(str, substr)|返回 substr 在 str 中第一次出现的位置（从1开始计数）。如果 substr 不在 str 中出现，则返回0。|
|replace函数|replace(x, sub_string )|删除字符串中匹配的字符。|
| replace函数|replace(x, sub_string, replace_string)|将字符串中所匹配的字符替换为其他指定字符。|
|rpad函数|rpad(str, len, pad)|返回 str 中长度为 len（从首字母开始算起）的字符串。如果 len 大于 str 的长度，则在 str 的后面不断补充 pad 字符，直到该字符串的长度达到 len 为止。|
|rtrim函数|rtrim(x)|删除字符串中结尾的字符。|
|split函数|split(x, delimeter)|使用指定的分隔符拆分字符串，并返回子串集合。|
| split_limit函数|split(x, delimeter, limit)|通过指定的分隔符拆分字符串并使用limit限制字符串拆分的个数，然后返回拆分后的子串集合。|
|split_part函数|split_part(x, delimeter, part)|使用指定的分隔符拆分字符串，并返回指定位置的内容。|
|substr函数|substr(x, start)|返回字符串中指定位置的子串。|
|substr_len函数|substr(x, start, length)|返回字符串中指定位置的子串，并指定子串长度。|
|sub_replace|sub_replace(str, new_str, star,len)|返回用new_str字符串替换str中从start开始长度为len的新字符串。 其中start,len为负整数，返回NULL, 且len的默认值为new_str的长度。|
|to_base64函数|to_base64(x)|返回对输入的字符串进行Base64编码后的结果|
|trim函数|trim(x)|删除字符串中开头和结尾的空格。|
|upper函数|upper(x)|将字符串转化为大写形式。|

### JSON 函数
|函数名 |函数用法 |函数说明 |
|:-:|:-:|:-:|
|json_extract函数|json_extract(x, json_path)|从JSON对象或JSON数组中提取一组JSON值（数组或对象）。|
|json_format函数|json_format(x)|把JSON类型转换为字符串类型。|
|json_parse函数|json_parse(x)|把字符串类型转换为JSON类型。|
|json_size函数|json_size(x, json_path)|计算JSON对象或数组中元素的数量。|

### 正则语法
|函数名 |函数用法 |函数说明 |
|:-:|:-:|:-:|
|regexp_extract_all函数|regexp_extract_all(x, regular expression)|提取目标字符串中符合正则表达式的子串，并返回所有子串的集合。|
| |regexp_extract_all(x, regular expression, n)|提取目标字符串中符合正则表达式的子串，然后返回与目标捕获组匹配的子串集合。|
|regexp_extract函数|regexp_extract(x, regular expression)|提取并返回目标字符串中符合正则表达式的第一个子串。|
| |regexp_extract(x, regular expression, n)|提取目标字符串中符合正则表达式的子串，然后返回与目标捕获组匹配的第一个子串。|
|regexp_like函数|regexp_like(x, regular expression)|判断目标字符串是否符合正则表达式。|
|regexp_replace函数|regexp_replace(x, regular expression)|删除目标字符串中符合正则表达式的子串，返回未被删除的子串。|
| |regexp_replace(x, regular expression, replace string)|替换目标字符串中符合正则表达式的子串，返回被替换后的字符串。|
|regexp_split函数|regexp_split(x, regular expression)|使用正则表达式分割目标字符串，返回被分割后的子串集合。|

### cast 函数
|函数名 |函数用法 |函数说明 |
|:-:|:-:|:-:|
|cast|cast (x as Type)|将 input 转成 指定的 Type类型|
