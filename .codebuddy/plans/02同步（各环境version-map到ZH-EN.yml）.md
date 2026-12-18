---
name: 02同步（各环境version-map到ZH-EN.yml）
overview: 当用户说“02同步”时执行此流程：分别以 config/prod-cloud、config/prod-sg、config/prod-private 各自的 version-map.yml 为版本基准，同步到同一环境 language 下的 ZH.yml 与 EN.yml（共 6 个目标文件）中链接的产品版本号，按语言校验路径，修正可确定项，并把失效链接逐条列出、记入本文件。只改链接第二列，不增删行，不改显示名/描述/图片/extra/注释。
todos:
  - id: load-maps
    content: 按原始文本分别解析三个环境的 version-map.yml，构建「环境 → 大版本段 → 产品 → 版本号」映射（保留字面值，如 1.30/3.10）
    status: pending
  - id: sync-versions
    content: 对每个环境的 ZH.yml / EN.yml 逐段替换链接第二列中的产品版本号，Index 行与 Doc 行同步处理
    status: pending
    dependencies:
      - load-maps
  - id: fix-paths
    content: 按语言分别校验链接（ZH.yml→ZH/、EN.yml→EN/）；只修正能明确对应的简介页与明显笔误
    status: pending
    dependencies:
      - sync-versions
  - id: report
    content: 复核版本一致性、行数与字段未变；把 ZH/EN 失效路径逐条列出并记入本文件「已知失败项」小节
    status: pending
    dependencies:
      - fix-paths
---

## 产品概述

维护 prod-cloud / prod-sg / prod-private 三个环境的语言配置，让各自的 `language/ZH.yml`、`language/EN.yml` 中产品链接版本号与该环境自己的 `version-map.yml` 保持一致，并让简介页路径指向对应语言包中真实存在的文档。

## 触发方式

- 用户说“02同步”或等价指令时，直接按本文件执行，不再询问流程细节。
- **每个环境只用自己目录下的 `version-map.yml`**，不要拿 master 的映射去套其它环境：
  - `config/prod-cloud/version-map.yml` → `config/prod-cloud/language/ZH.yml`、`config/prod-cloud/language/EN.yml`
  - `config/prod-sg/version-map.yml` → `config/prod-sg/language/ZH.yml`、`config/prod-sg/language/EN.yml`
  - `config/prod-private/version-map.yml` → `config/prod-private/language/ZH.yml`、`config/prod-private/language/EN.yml`
- `language/` 下还有 `ZH-7-2.yaml`、`EN-7-2.yaml` 等旧版文件，**本次不处理**，除非用户当次明确要求。
- 用户当次另行指定环境或目标文件时，以当次指令为准，其余规则不变。

## 核心功能

- **按段同步版本号**：以各环境自身 `version-map.yml` 为只读基准，将目标文件中对应段（这三个环境目前只有 `7.3` 段）的链接版本号，替换为基准同段同产品的取值。
- **原始文本解析基准**：按文本读取 `version-map.yml`（段头 `^\d+\.\d+:`、键值 `^    key: value`），去掉引号后按字面保存。**不要用 YAML 解析器**：`1.30`、`3.10` 会被解析成 `1.3`、`3.1`。
- **路径校验**：逐条检查链接第二列是否为对应语言目录（`ZH.yml`→`ZH/`，`EN.yml`→`EN/`）下真实存在的文件；外部 URL、`null`、非路径值跳过。
- **只修正可确定的路径**：目标版本目录下存在更合适的简介页时，沿用原路径后半段或按同产品其他版本命名推断；明显笔误（如 `.md.md`、`install-lesscod.md`）一并修正。
- **失败项清单**：无法在对应语言目录找到文件且无可靠替代的路径不强行猜测，保持链接不变；逐条列出「文件 / 大版本段 / 行号 / key / 链接」，并追加到本文件「已知失败项」。

## 结构约束

- 只改链接第二列的路径文本；显示名、描述、图片、`extra`、缩进、注释符、行序一律不动；SG 环境自定义的 iwiki 首页/接入指南链接保持原样。
- 不新增、不删除任何行；基准中有而目标中没有的产品行，默认不补，除非用户当次明确要求。
- 基准中版本值为空时，版本号位置填 `vvv`。
- 改动前先统计行数，改动后确认行数完全一致。

## 目录结构

- `config/prod-cloud/version-map.yml`、`config/prod-sg/version-map.yml`、`config/prod-private/version-map.yml`：[参考/只读] 各自环境的版本基准。
- `config/<env>/language/ZH.yml`、`config/<env>/language/EN.yml`：[MODIFY] 六个同步目标。
- `ZH/`、`EN/`：[只读] 按语言校验简介页存在性与查找基准，不修改；不要用 `ZH/` 校验 EN 配置。

## 执行步骤

1. 分别读取三个环境的 `version-map.yml`，按段构建各自映射；记录版本值（字面字符串）。
2. 逐行处理六个目标文件：识别当前段，取链接第二列 `产品目录/版本号/后续路径`，按产品比对并替换版本号段。
3. 全量检查路径：`ZH.yml` 用 `ZH/` 校验，`EN.yml` 用 `EN/` 校验；按「只修正可确定的路径」规则处理，其余保留。
4. 复核：每个文件版本不一致数必须为 0，行数不变；把失效路径逐条列出并写入本文件「已知失败项」，同时在回复中完整列出。
5. 未经用户要求不提交 Git。

## 已知失败项（02同步执行后逐条记入）

2026-12 执行结果：六个文件版本不一致均为 0，行数不变。修正可确定路径共 39 处；剩余失效路径按环境记录如下（格式：行号 / 段 / key / 路径；“首页”表示 Index 行）。

### prod-cloud

ZH（6 条，首页 3）：
- L25 / 7.3 / IndexMonitor（首页）: `Monitor/8.0/UserGuide/Overview/README.md`
- L26 / 7.3 / IndexLogSearch（首页）: `LogSearch/8.0/UserGuide/Intro/README.md`
- L48 / 7.3 / IndexDevops（首页）: `Devops/8.0/UserGuide/intro/README.md`
- L58 / 7.3 / DocMonitor: `Monitor/8.0/UserGuide/Overview/README.md`
- L59 / 7.3 / DocLogSearch: `LogSearch/8.0/UserGuide/Intro/README.md`
- L79 / 7.3 / DocDevops: `Devops/8.0/UserGuide/intro/README.md`

EN（33 条，首页 10）：
- L10 / 7.3 / IndexBestPractices（首页）: `BestPractices/7.3/readme.md`
- L11 / 7.3 / IndexDevelopGuide（首页）: `DevelopGuide/7.3/DevelopGuide.md`
- L16 / 7.3 / IndexWhatBlueking（首页）: `BlueKingFamily/7.3/UserGuide/intro.md`
- L17 / 7.3 / IndexOnlineGuide（首页）: `OnlineGuide/7.0/README.md`
- L18 / 7.3 / IndexBKNews（首页）: `ReleaseNotes/7.0/Release.md`
- L19 / 7.3 / IndexVersionLog（首页）: `VersionLog/7.3/v72.md`
- L20 / 7.3 / IndexDownloads（首页）: `downloads/7.3/PPT.md`
- L25 / 7.3 / IndexMonitor（首页）: `Monitor/8.0/UserGuide/Overview/README.md`
- L26 / 7.3 / IndexLogSearch（首页）: `LogSearch/8.0/UserGuide/Intro/README.md`
- L48 / 7.3 / IndexDevops（首页）: `Devops/8.0/UserGuide/intro/README.md`
- L52 / 7.3 / DocBrandConcept: `BlueKingFamily/7.3/UserGuide/intro.md`
- L53 / 7.3 / DocBlueKingFamily: `BlueKingFamily/7.3/UserGuide/Solution/solution.md`
- L58 / 7.3 / DocMonitor: `Monitor/8.0/UserGuide/Overview/README.md`
- L59 / 7.3 / DocLogSearch: `LogSearch/8.0/UserGuide/Intro/README.md`
- L79 / 7.3 / DocDevops: `Devops/8.0/UserGuide/intro/README.md`
- L82 / 7.3 / DocQuickStart: `QuickStart/7.3/quick-start-v7.0-info.md`
- L83 / 7.3 / DocOnlineGuide: `OnlineGuide/7.0/README.md`
- L85 / 7.3 / DocBasicPlan: `BestPractices/7.3/BASIC/CMDB-HowToCreateTopo.md`
- L86 / 7.3 / DocMBPlan: `BestPractices/7.3/Monitor/Monitor-HowCanHostBasicBeMonitoring.md`
- L87 / 7.3 / DocBCSPlan: `BestPractices/7.3/CD/BCS/Bcs_deploy_nginx_cluster.md`
- L88 / 7.3 / DocCIPlan: `BestPractices/7.3/CI/Java-Maven.md`
- L92 / 7.3 / DocErrorCode: `DevelopGuide/7.3/ErrorCodeIndex.md`
- L94 / 7.3 / DocBasicMenuDeployment: `DeploymentGuides/7.2/install-bkce.md`
- L95 / 7.3 / DocBCSDeploy: `DeploymentGuides/7.2/install-bcs.md`
- L96 / 7.3 / DocMonitorDeploy: `DeploymentGuides/7.2/install-co-suite.md`
- L97 / 7.3 / DocDevopsDeploy: `DeploymentGuides/7.2/install-ci-suite.md`
- L98 / 7.3 / DocLessCodeDeploy: `DeploymentGuides/7.2/install-lesscod.md`
- L99 / 7.3 / DocUninstall: `DeploymentGuides/7.2/uninstall.md`
- L100 / 7.3 / DocFAQ: `DeploymentGuides/7.2/faq.md`
- L102 / 7.3 / DocNews: `ReleaseNotes/7.0/Release.md`
- L103 / 7.3 / DocVersionLog: `VersionLog/7.3/v72.md`
- L104 / 7.3 / DocDownloadResources: `downloads/7.3/PPT.md`
- L105 / 7.3 / DocDocumentationContributorGuide: `DocumentationContributorGuide/7.0/overwrite.md`

### prod-sg

ZH（6 条，首页 3）：与 prod-cloud ZH 相同的 6 条（Monitor/LogSearch/Devops 的 8.0 路径），行号 L25、L26、L49（首页）、L59、L60、L80。

EN（33 条，首页 10）：与 prod-cloud EN 相同的 33 条，行号 L10、L11、L16、L17、L18、L19、L20、L25、L26、L49（首页）及对应 Doc 行 L53、L54、L59、L60、L80、L83、L84、L86、L87、L88、L89、L93、L95、L96、L97、L98、L99、L100、L101、L103、L104、L105、L106。

### prod-private

ZH（6 条，首页 3）：与 prod-cloud ZH 相同的 6 条（Monitor/LogSearch/Devops 的 8.0 路径），行号 L25、L26、L48（首页）、L57、L58、L78。

EN（35 条，首页 12）：比 prod-cloud EN 多 `QuickStart/7.3/quick-start-v7.0-info.md`（L8，首页）与 `DeploymentGuides/7.2/index.md`（L9，首页），其余 33 条相同（行号对应 L10~L105）。

## 执行注意

- 同一产品的 Index 行与 Doc 行必须同步改，避免首页与文档页版本不一致。
- 三个环境的 `version-map.yml` 与 master 的差异较大（例如 7.3 段 `Devops`/`LogSearch`/`Monitor` 仍是 `8.0`、`DeploymentGuides` 是 `7.2`），必须以各自环境文件为准，不要从 master 复制版本号。
- 以下三类问题必须在结果中单独提示用户：
  1. 首页路径是失效路径；
  2. 找不到类似简介页的文件；
  3. `ZH.yml` / `EN.yml` 中注释违反规定。
