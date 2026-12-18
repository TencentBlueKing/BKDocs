---
name: 01同步（version-map到ZH.yml）
overview: 当用户说“01同步”或“帮我操作01同步”时执行此流程：以 config/master/version-map.yml 为版本基准，同步 config/master 与 config/prod-community 下 language/ZH.yml、language/EN.yml 中各版本段链接的产品版本号，校验并修正可确定的简介页路径，最后分别列出仍失败的 ZH/EN 文档路径。只改链接第二列，不增删行，不改显示名/描述/图片/extra/注释。
todos:
  - id: load-map
    content: 按原始文本解析 config/master/version-map.yml，构建「大版本段 → 产品 → 版本号」映射（保留字面值，如 1.30/3.10）
    status: pending
  - id: sync-versions
    content: 对四个目标 ZH.yml / EN.yml 逐段替换链接第二列中的产品版本号，Index 行与 Doc 行同步处理
    status: pending
    dependencies:
      - load-map
  - id: fix-paths
    content: 按语言分别校验链接（ZH.yml→ZH/、EN.yml→EN/）；只修正能明确对应的简介页与明显笔误
    status: pending
    dependencies:
      - sync-versions
  - id: report
    content: 复核版本一致性、行数与字段未变；列出剩余失败路径（文件、段、行号、key、链接）
    status: pending
    dependencies:
      - fix-paths
---

## 产品概述

维护蓝鲸文档中心中文与英文站的语言配置，让各环境 `language/ZH.yml`、`language/EN.yml` 中产品跳转链接的版本号与版本映射表保持一致，并让简介页路径指向对应语言包中真实存在的文档。

## 触发方式

- 用户说“01同步”（也包括“帮我操作01同步”）或等价指令时，直接按本文件执行，不再询问流程细节。
- 默认基准：`config/master/version-map.yml`；默认目标：`config/master/language/ZH.yml`、`config/prod-community/language/ZH.yml`、`config/master/language/EN.yml`、`config/prod-community/language/EN.yml`。
- 用户本次另行指定基准或目标文件时，以用户本次指令为准，其余规则不变。

## 核心功能

- **按大版本段同步版本号**：以基准文件为只读依据，将目标文件中 6.2/7.0/7.1/7.2/7.3 各段链接里的产品版本号，替换为基准文件同段同产品的取值。
- **原始文本解析基准**：必须按文本读取 `version-map.yml`（段头 `^\d+\.\d+:`、键值 `^    key: value`），去掉引号后按字面保存。**不要用 YAML 解析器**：`1.30`、`3.10` 会被解析成 `1.3`、`3.1`，导致误判。
- **路径校验**：逐条检查链接第二列是否为对应语言目录（`ZH.yml`→`ZH/`，`EN.yml`→`EN/`）下真实存在的文件；外部 URL、`null`、非路径值跳过。
- **只修正可确定的路径**：目标版本目录下存在更合适的简介页时，沿用原路径后半段或按同产品其他版本的命名推断；明显笔误（如 `.md.md`、`install-lesscod.md`）一并修正。
- **失败项清单**：无法在对应语言目录（`ZH/` 或 `EN/`）找到文件且没有可靠替代的路径不强行猜测，保持链接不变，在结果中逐条列出「文件 / 大版本段 / 行号 / key / 链接」。

## 结构约束

- 只改链接第二列的路径文本；显示名、描述、图片、`extra`、缩进、注释符、行序一律不动。
- 所有段均**不新增、不删除**任何行；基准中有而目标中没有的产品行，默认不补，除非用户当次明确要求。
- 基准中版本值为空时，版本号位置填 `vvv`。
- 改动前先统计行数，改动后确认行数完全一致。

## 目录结构

- `config/master/version-map.yml`：[参考/只读] 各产品各版本段版本号基准。
- `config/master/language/ZH.yml`、`config/prod-community/language/ZH.yml`：[MODIFY] 中文同步目标。
- `config/master/language/EN.yml`、`config/prod-community/language/EN.yml`：[MODIFY] 英文同步目标（只有 7.2/7.3 段）。
- `ZH/`、`EN/`：[只读] 分别作为对应语言配置的简介页存在性校验与查找基准，不修改；不要用 `ZH/` 校验 EN 配置。

## 执行步骤

1. 读取基准文件，按段构建映射；记录各段产品版本值（字面字符串）。
2. 逐行处理四个目标文件：识别当前段，取链接第二列 `产品目录/版本号/后续路径`，按产品比对并替换版本号段。
3. 全量检查路径：`ZH.yml` 用 `ZH/` 校验，`EN.yml` 用 `EN/` 校验；按「只修正可确定的路径」规则处理，其余保留。
4. 复核：版本不一致数必须为 0，行数不变；把 ZH 与 EN 剩余失败路径分别列出反馈给用户。
5. 未经用户要求不提交 Git。

## 已知失败项（2026-12 本次执行结果，仅供核对，不作为固定结论）

两个目标文件各有 6 条失败路径：

- `[6.2] IndexFrameWork`: `PaaS/DevelopTools/DevGuideV3/BaseGuide/topics/company_tencent/python_framework_usage.md`（无对应版本目录，未改）
- `[7.3] IndexDeploymtGuides`: `DeploymentGuides/7.3/index.md`（7.3 目录无 index.md）
- `[7.3] DocBCSDeploy`: `DeploymentGuides/7.3/install-bcs.md`
- `[7.3] DocLessCodeDeploy`: `DeploymentGuides/7.3/install-lesscode.md`
- `[7.3] DocUninstall`: `DeploymentGuides/7.3/uninstall.md`
- `[7.3] DocFAQ`: `DeploymentGuides/7.3/faq.md`

`DeploymentGuides/7.3` 目前只提供 install-bkce / install-co-suite / install-ci-suite 等安装文档，缺少上述页面；需等文档补齐后再修正链接。

英文配置（两个 `EN.yml`）本次各有 **60 条**失败路径。两个 EN 文件的失败项**行号与路径完全一致**，原因是 `EN/` 文档包普遍缺少配置引用的版本目录：DeploymentGuides 16、BestPractices 10、BlueKingFamily 6、BCS 2、DevelopGuide 4、OnlineGuide 4、QuickStart 4、ReleaseNotes 4、downloads 4、VersionLog 2、AITSM 2（EN 仅有 AITSM 1.0）、DocumentationContributorGuide 2。均保留原链接，不强行改路径。

### 失败路径逐条清单（2026-12）

行号取 `config/master/...`；`config/prod-community/...` 中 ZH 行号略有偏移，已在括号中标注，EN 行号一致。

#### ZH（master / prod-community，各 6 条）

| 行号(master / prod-community) | 段 | key | 路径 |
|---|---|---|---|
| 24 / 24 | 6.2 | IndexFrameWork | `PaaS/DevelopTools/DevGuideV3/BaseGuide/topics/company_tencent/python_framework_usage.md` |
| 360 / 361 | 7.3 | IndexDeploymtGuides | `DeploymentGuides/7.3/index.md` |
| 435 / 437 | 7.3 | DocBCSDeploy | `DeploymentGuides/7.3/install-bcs.md` |
| 438 / 440 | 7.3 | DocLessCodeDeploy | `DeploymentGuides/7.3/install-lesscode.md` |
| 439 / 441 | 7.3 | DocUninstall | `DeploymentGuides/7.3/uninstall.md` |
| 440 / 442 | 7.3 | DocFAQ | `DeploymentGuides/7.3/faq.md` |

#### EN（master 与 prod-community 完全相同，各 60 条）

| 行号 | 段 | key | 路径 |
|---|---|---|---|
| 8 | 7.2 | IndexQuickStart | `QuickStart/7.2/quick-start-v7.0-info.md` |
| 9 | 7.2 | IndexDeploymtGuides | `DeploymentGuides/7.2/index.md` |
| 10 | 7.2 | IndexBestPractices | `BestPractices/7.3/readme.md` |
| 11 | 7.2 | IndexDevelopGuide | `DevelopGuide/7.2/DevelopGuide.md` |
| 16 | 7.2 | IndexWhatBlueking | `BlueKingFamily/7.3/UserGuide/intro.md` |
| 17 | 7.2 | IndexOnlineGuide | `OnlineGuide/7.0/README.md` |
| 18 | 7.2 | IndexBKNews | `ReleaseNotes/7.0/Release.md` |
| 20 | 7.2 | IndexDownloads | `downloads/7.3/PPT.md` |
| 43 | 7.2 | IndexBCS | `BCS/1.29/UserGuide/Overview.md` |
| 48 | 7.2 | DocBrandConcept | `BlueKingFamily/7.3/UserGuide/intro.md` |
| 49 | 7.2 | DocBlueKingFamily | `BlueKingFamily/7.3/UserGuide/Solution/solution.md` |
| 71 | 7.2 | DocBCS | `BCS/1.29/UserGuide/Overview.md` |
| 75 | 7.2 | DocQuickStart | `QuickStart/7.2/quick-start-v7.0-info.md` |
| 76 | 7.2 | DocOnlineGuide | `OnlineGuide/7.0/README.md` |
| 78 | 7.2 | DocBasicPlan | `BestPractices/7.3/BASIC/CMDB-HowToCreateTopo.md` |
| 79 | 7.2 | DocMBPlan | `BestPractices/7.3/Monitor/Monitor-HowCanHostBasicBeMonitoring.md` |
| 80 | 7.2 | DocBCSPlan | `BestPractices/7.3/CD/BCS/Bcs_deploy_nginx_cluster.md` |
| 81 | 7.2 | DocCIPlan | `BestPractices/7.3/CI/Java-Maven.md` |
| 85 | 7.2 | DocErrorCode | `DevelopGuide/7.2/ErrorCodeIndex.md` |
| 87 | 7.2 | DocBasicMenuDeployment | `DeploymentGuides/7.2/install-bkce.md` |
| 88 | 7.2 | DocBCSDeploy | `DeploymentGuides/7.2/install-bcs.md` |
| 89 | 7.2 | DocMonitorDeploy | `DeploymentGuides/7.2/install-co-suite.md` |
| 90 | 7.2 | DocDevopsDeploy | `DeploymentGuides/7.2/install-ci-suite.md` |
| 91 | 7.2 | DocLessCodeDeploy | `DeploymentGuides/7.2/install-lesscode.md` |
| 92 | 7.2 | DocUninstall | `DeploymentGuides/7.2/uninstall.md` |
| 93 | 7.2 | DocFAQ | `DeploymentGuides/7.2/faq.md` |
| 95 | 7.2 | DocNews | `ReleaseNotes/7.0/Release.md` |
| 97 | 7.2 | DocDownloadResources | `downloads/7.3/PPT.md` |
| 98 | 7.2 | DocDocumentationContributorGuide | `DocumentationContributorGuide/7.0/overwrite.md` |
| 102 | 7.3 | IndexQuickStart | `QuickStart/7.3/quick-start-v7.0-info.md` |
| 103 | 7.3 | IndexDeploymtGuides | `DeploymentGuides/7.3/index.md` |
| 104 | 7.3 | IndexBestPractices | `BestPractices/7.3/readme.md` |
| 105 | 7.3 | IndexDevelopGuide | `DevelopGuide/7.3/DevelopGuide.md` |
| 110 | 7.3 | IndexWhatBlueking | `BlueKingFamily/7.3/UserGuide/intro.md` |
| 111 | 7.3 | IndexOnlineGuide | `OnlineGuide/7.0/README.md` |
| 112 | 7.3 | IndexBKNews | `ReleaseNotes/7.0/Release.md` |
| 113 | 7.3 | IndexVersionLog | `VersionLog/7.3/v73.md` |
| 114 | 7.3 | IndexDownloads | `downloads/7.3/PPT.md` |
| 118 | 7.3 | IndexITSM | `AITSM/4.11/UserGuide/Introduce/README.md` |
| 141 | 7.3 | DocBrandConcept | `BlueKingFamily/7.3/UserGuide/intro.md` |
| 142 | 7.3 | DocBlueKingFamily | `BlueKingFamily/7.3/UserGuide/Solution/solution.md` |
| 146 | 7.3 | DocITSM | `AITSM/4.11/UserGuide/Introduce/README.md` |
| 166 | 7.3 | DocQuickStart | `QuickStart/7.3/quick-start-v7.0-info.md` |
| 167 | 7.3 | DocOnlineGuide | `OnlineGuide/7.0/README.md` |
| 169 | 7.3 | DocBasicPlan | `BestPractices/7.3/BASIC/CMDB-HowToCreateTopo.md` |
| 170 | 7.3 | DocMBPlan | `BestPractices/7.3/Monitor/Monitor-HowCanHostBasicBeMonitoring.md` |
| 171 | 7.3 | DocBCSPlan | `BestPractices/7.3/CD/BCS/Bcs_deploy_nginx_cluster.md` |
| 172 | 7.3 | DocCIPlan | `BestPractices/7.3/CI/Java-Maven.md` |
| 176 | 7.3 | DocErrorCode | `DevelopGuide/7.3/ErrorCodeIndex.md` |
| 178 | 7.3 | DocBasicMenuDeployment | `DeploymentGuides/7.3/install-bkce.md` |
| 179 | 7.3 | DocBCSDeploy | `DeploymentGuides/7.3/install-bcs.md` |
| 180 | 7.3 | DocMonitorDeploy | `DeploymentGuides/7.3/install-co-suite.md` |
| 181 | 7.3 | DocDevopsDeploy | `DeploymentGuides/7.3/install-ci-suite.md` |
| 182 | 7.3 | DocLessCodeDeploy | `DeploymentGuides/7.3/install-lesscode.md` |
| 183 | 7.3 | DocUninstall | `DeploymentGuides/7.3/uninstall.md` |
| 184 | 7.3 | DocFAQ | `DeploymentGuides/7.3/faq.md` |
| 186 | 7.3 | DocNews | `ReleaseNotes/7.0/Release.md` |
| 187 | 7.3 | DocVersionLog | `VersionLog/7.3/v73.md` |
| 188 | 7.3 | DocDownloadResources | `downloads/7.3/PPT.md` |
| 189 | 7.3 | DocDocumentationContributorGuide | `DocumentationContributorGuide/7.0/overwrite.md` |

## 执行注意

- 同一产品的 Index 行与 Doc 行必须同步改，避免首页与文档页版本不一致。
- 以下三类问题必须在结果中单独提示用户：
  1. 首页路径是失效路径；
  2. 找不到类似简介页的文件；
  3. `ZH.yml` / `EN.yml` 中注释违反规定。
