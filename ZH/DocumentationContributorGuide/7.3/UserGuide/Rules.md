# 文档规范

本文档旨在降低工作成本，规范蓝鲸官网所有对外文档的基本格式与风格。所有文档须遵从标准 Markdown 语法，并遵守蓝鲸文档规范。

## Markdown 语法规范

蓝鲸文档使用 Markdown 编写，且完全遵从其规范，具体请参考：

- [Markdown 基本语法（中文）](https://markdown.p2hp.com/basic-syntax/)

- [Markdown Basic Syntax（英文）](https://www.markdownguide.org/basic-syntax/)

## 蓝鲸文档规范

以下为蓝鲸文档在通用 Markdown 语法之上额外约定的规范。

### 层级规范

1. 必须英文命名每一个文件夹和文件名。

2. 目录从一级开始，最多可到第四级（四级以上的标题不符合常规阅读需求，请拆分或使用标题内的列表进行相应处理）。

3. 目录及文件命名需做到简洁，尽量见名知意。

4. 目录不能为空，不要创建只有目录名而没有正文的内容。

### 产品目录规范

参考以下模板：

```text
support-docs
─EN
│  └─CMDB
│      ├─GithubContributorGuide.md
│      ├─3.10
│      │  ├─SUMMARY.md
│      │  ├─APIDocs
│      │  ├─Architecture
│      │  ├─assets
│      │  ├─DevelopTools
│      │  ├─IntegrateGuide
│      │  ├─Operation
│      │  ├─ReleaseNote
│      │  ├─Troubleshooting
│      │  └─UserGuide
│      ├─3.11
│      │  ├─SUMMARY.md
│      │  ├─APIDocs
│      │  ├─Architecture
│      │  ├─assets
│      │  ├─DevelopTools
│      │  ├─IntegrateGuide
│      │  ├─Operation
│      │  ├─ReleaseNote
│      │  ├─Troubleshooting
│      │  └─UserGuide
│      ├─3.2
│      │  ├─SUMMARY.md
│      │  ├─APIDocs
│      │  ├─Architecture
│      │  ├─assets
│      │  ├─DevelopTools
│      │  ├─IntegrateGuide
│      │  ├─Operation
│      │  ├─ReleaseNote
│      │  ├─Troubleshooting
│      │  └─UserGuide
│      ├─3.9
│      │  ├─SUMMARY.md
│      │  ├─APIDocs
│      │  ├─Architecture
│      │  ├─assets
│      │  ├─DevelopTools
│      │  ├─IntegrateGuide
│      │  ├─Operation
│      │  ├─ReleaseNote
│      │  ├─Troubleshooting
│      │  └─UserGuide
│      └─ErrorCode
│          ├─xxx.md    
│
└─ZH
    └─CMDB
        ├─GithubContributorGuide.md
        ├─3.10
        │  ├─SUMMARY.md
        │  ├─APIDocs
        │  ├─Architecture
        │  ├─assets
        │  ├─DevelopTools
        │  ├─IntegrateGuide
        │  ├─Operation
        │  ├─ReleaseNote
        │  ├─Troubleshooting
        │  └─UserGuide
        ├─3.11
        │  ├─SUMMARY.md
        │  ├─APIDocs
        │  ├─Architecture
        │  ├─assets
        │  ├─DevelopTools
        │  ├─IntegrateGuide
        │  ├─Operation
        │  ├─ReleaseNote
        │  ├─Troubleshooting
        │  └─UserGuide
        ├─3.2
        │  ├─SUMMARY.md
        │  ├─APIDocs
        │  ├─Architecture
        │  ├─assets
        │  ├─DevelopTools
        │  ├─IntegrateGuide
        │  ├─Operation
        │  ├─ReleaseNote
        │  ├─Troubleshooting
        │  └─UserGuide
        ├─3.9
        │  ├─SUMMARY.md
        │  ├─APIDocs
        │  ├─Architecture
        │  ├─assets
        │  ├─DevelopTools
        │  ├─IntegrateGuide
        │  ├─Operation
        │  ├─ReleaseNote
        │  ├─Troubleshooting
        │  └─UserGuide
        └─ErrorCode
           ├─xxx.md    
```

### 文档内容规范

#### 文案风格

1. 务必仔细检查，确保没有错别字。即使是流行语中的谐音错别字也不要使用，比如“墙裂”、“童鞋”、“程序猿”等。

2. 段落开头 **不要留出空白字符**。

3. 删除对表达意思没有明显作用的字、词、句，在不影响表达效果的前提下尽量精简文案。

4. 避免口语，使用规范的书面语，例如避免使用“么”、“喔”、“挂掉”等口语词汇。

5. 尽量避免中英文混杂。

6. 请特别注意“的”、“地”、“得”的用法。

7. 第一人称：推荐使用“蓝鲸”、“我们”，不推荐使用“小编”、“笔者”。

8. 避免多介词的复合长句，注意句子成分要齐全。

9. 产品名称一致性：产品名称应与官网首页导航保持一致，不可随意书写。

10. 内容顺序：各类列表中的排序需符合惯例，不可随意排列，应与官网首页导航顺序保持一致。

11. 命名合理性：概念命名要通俗易懂，避免产生歧义。

12. 文档中引用的文档链接必须在对应的 SUMMARY.md 中存在；未在 SUMMARY.md 中引用的链接不可访问。

#### 中文、英文、数字混排时空格的使用

1. **中英文之间需要增加空格**，如：包管理 SaaS，它采用了类似 Git 的版本管理理念。

2. **中文与数字之间需要增加空格**，如：企业标准版拥有 7*24 小时的专属服务。

3. **数字与单位之间需要增加空格**，如：0-100 台服务需要的系统配置至少是 4 核 8 G，/data 盘至少 50 G。

4. **中文符号与其他字符之间不加空格**，如：蓝鲸智云日志检索产品是为了解决运维场景中查询日志难的问题而推出的一款 SaaS，基于业界主流的……

#### 标点符号相关

1. 纯中文或中英文混排时，一律使用中文 / 全角标点。

2. 中英文混排中若出现整句英文，则该句使用英文 / 半角标点。

3. 省略号：请使用“……”标准用法，请勿使用“。。。”。

4. 感叹号：请勿使用“！！”。尽量避免使用“！”。请先冷静下来再坐电脑前敲键盘。

5. 波浪号：请勿在文章内使用“~”，活泼地卖萌有很多其他的表达方式。

#### 名词的正确用法

1. 专有名词大小写，如：GitHub，而不是 github、Github 或者 GITHUB。

2. 使用正确的缩写，如：JavaScript、HTML5，而不是 Js、h5。

### 导航菜单写法规范

- `SUMMARY.md`

    1. 首行为一级标题 Summary。

    2. 第二行为空行。

    3. 第三行为二级标题（产品名称）。

    4. 第四行开始写页面标题，与第三行之间不能有空行。

    5. 标题前面必须带 `* [xx](xx/xx.md)`。

    6. 若为 `* [xx]()` 形式，则必须在下一行空四格后再写 `* [xx](xx/xx.md)`。

    7. SUMMARY.md 只能存在于「产品/版本/」目录下，同产品下其他位置不能存在，否则代码会报错。

    8. 新文档绝对路径从对应产品下的版本号开始写。

    9. 整体绝对路径以 ZH 或 EN 为起点。

### 特殊符号规范

#### {{ }} / {% %}

上述两个标记为特殊语法符号，用于环境变量赋值以实现路径补充，请谨慎使用。
<br/>
例如 `{{ BK_DOCS_MD_URL }} + ZH/xxx/xxx.md`，可在文档中跳转访问其他产品对应的文件。

### 其他规范

- 修改已发布文档的路径时，需确认是否有产品引用了该文档；如有引用，请同步更新引用路径，避免出现跳转至文档 404。
