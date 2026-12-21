---
name: 01同步（version-map到ZH-EN.yml）
overview: 当用户说“01同步”“01操作”或“帮我操作01同步”时执行两步：① 以 config/master/version-map.yml 为基准，同步 config/master/language/ZH.yml 与 EN.yml 各版本段链接的产品版本号，按语言校验并修正可确定的简介页路径；② 将 config/master 下的 co-map.yml、template.yml、version-map.yml、language/ZH.yml、language/EN.yml 共 5 个文件全量覆盖到 config/prod-community 对应文件，保持一模一样；prod-community 的 version-map7-2.yml、language/ZH-7-2.yaml、language/EN-7-2.yaml 这 3 个文件始终不动（即使 master 删除对应文件也不动）。最后列出仍失败的 ZH/EN 文档路径。版本同步只改链接第二列，不增删行，不改显示名/描述/图片/extra/注释。
todos:
  - id: load-map
    content: 按原始文本解析 config/master/version-map.yml，构建「大版本段 → 产品 → 版本号」映射（保留字面值，如 1.30/3.10）
    status: pending
  - id: sync-versions
    content: 仅对 config/master/language/ZH.yml、EN.yml 逐段替换链接第二列中的产品版本号，Index 行与 Doc 行同步处理
    status: pending
    dependencies:
      - load-map
  - id: fix-paths
    content: 按语言分别校验链接（ZH.yml→ZH/、EN.yml→EN/）；只修正能明确对应的简介页与明显笔误
    status: pending
    dependencies:
      - sync-versions
  - id: mirror-prod
    content: 将 config/master 的 co-map.yml、template.yml、version-map.yml、language/ZH.yml、language/EN.yml 共 5 个文件全量覆盖到 config/prod-community 对应文件，保持一模一样；prod-community 的 version-map7-2.yml、language/ZH-7-2.yaml、language/EN-7-2.yaml 始终不动
    status: pending
    dependencies:
      - fix-paths
  - id: report
    content: 复核版本一致性、行数与字段未变、5 个同步文件与 master 逐字节相同、3 个保护文件未改动；列出剩余失效路径（文件、段、行号、key、链接）
    status: pending
    dependencies:
      - mirror-prod
---

## 产品概述

维护蓝鲸文档中心中英文站的语言配置：先用 `config/master/version-map.yml` 把 master 下 `language/ZH.yml`、`language/EN.yml` 的产品版本号与简介页路径同步到位，再把 master 的 5 个指定配置文件全量覆盖到 prod-community 对应文件使其一模一样；prod-community 另有 3 个文件为独立资产，始终不动。

## 触发方式

- 用户说“01同步”“01操作”“帮我操作01同步”或等价指令时，直接按本文件执行，不再询问流程细节。
- 版本同步基准：`config/master/version-map.yml`（只读）；同步目标：`config/master/language/ZH.yml`、`config/master/language/EN.yml`。
- 第二步（master → prod-community）：**只处理这 5 个文件**——`co-map.yml`、`template.yml`、`version-map.yml`、`language/ZH.yml`、`language/EN.yml`，全量覆盖保持一模一样。其余任何文件一律不碰。
- **除这 5 个文件外，master 侧文件的任何增加、删除、修改都不跟随**：master 删除了某个文件（如 `version-map7-2.yml`），或新增了某个文件（如 `version-map7-3.yml`），prod-community 都不做对应的删除或新增，完全不感知。
- prod-community 的 `version-map7-2.yml`、`language/ZH-7-2.yaml`、`language/EN-7-2.yaml` 及其他所有非覆盖清单文件，始终不动——不删除、不覆盖、不改、不从 master 补齐。
- 用户本次另行指定基准或目标时，以本次指令为准，其余规则不变。

## 核心功能

- **按大版本段同步版本号**：以基准文件为只读依据，把 master 的 ZH.yml / EN.yml 中 6.2/7.0/7.1/7.2/7.3 各段链接里的产品版本号，替换为基准同段同产品的取值；Index/Doc 行同步改。
- **原始文本解析基准**：按文本读取 `version-map.yml`（段头 `^\d+\.\d+:`、键值 `^    key: value`），去掉引号后按字面保存。**不要用 YAML 解析器**：`1.30`、`3.10` 会被解析成 `1.3`、`3.1`，导致误判。
- **路径校验**：按链接第二列第二段是否为版本号分流——是版本号（如 `DevelopGuide/7.2`）则按基准同步，同步后找不到简介文件列入异常（原因「找不到简介文件」）；非版本号的相对路径存在则不管、不存在列入异常（原因「路径不存在」）；超链接未违反规定则不管、违反列入异常（原因「超链接不合规」）。校验基准为对应语言目录（`ZH.yml`→`ZH/`，`EN.yml`→`EN/`）；`null`、非路径值跳过。所有异常逐条输出给用户确认。
- **只修正可确定的路径**：目标版本目录下存在更合适的简介页时，沿用原路径后半段或按同产品其他版本的命名推断；明显笔误（如 `.md.md`、`install-lesscod.md`）一并修正。
- **5 个文件全量覆盖到 prod-community**：把 `config/master` 下的 `co-map.yml`、`template.yml`、`version-map.yml`、`language/ZH.yml`、`language/EN.yml` 逐个全量覆盖到 `config/prod-community` 对应路径，覆盖后两者逐字节一致。因此 prod-community 对应文件的原有差异（如 ZH.yml 独有的 `DocLessCode` 行、`BK-Base` 命名、旧版本号）会被 master 内容替换。
- **5 个文件之外一律不动**：第二步的范围严格等于上面 5 个文件，不做“目录对齐”。master 侧文件的任何增删改都不传导到 prod-community——master 删了 `version-map7-2.yml`、或新增 `version-map7-3.yml` 等，prod-community 一律不做删除或新增。prod-community 的 `version-map7-2.yml`、`language/ZH-7-2.yaml`、`language/EN-7-2.yaml` 及其他所有非清单文件全程跳过：不读取覆盖、不删除、不改动、不从 master 补齐。
- **失败项清单**：无法在对应语言目录找到文件且没有可靠替代的路径不强行猜测，保持链接不变，逐条列出「文件 / 大版本段 / 行号 / key / 链接」。

## 结构约束

- 版本同步只改链接第二列的路径文本；显示名、描述、图片、`extra`、缩进、注释符、行序一律不动。
- 版本同步所有段均**不新增、不删除**任何行；基准中有而目标中没有的产品行默认不补。
- 基准中版本值为空时，版本号位置填 `vvv`。
- 版本同步改动前先统计行数，改动后确认行数完全一致。
- 第二步只覆盖 5 个指定文件，不受“不增删行”约束；**不复制、不创建、不删除、不修改任何其他文件**。master 侧文件的增减（删 `version-map7-2.yml`、新增 `version-map7-3.yml` 等）一概不跟随。
- prod-community 的 `version-map7-2.yml`/`language/ZH-7-2.yaml`/`language/EN-7-2.yaml` 及所有非清单文件绝不改动、绝不删除、不补齐，即使 master 侧对应文件存在或不存在。

## 目录结构

- `config/master/version-map.yml`：[参考/只读] 各产品各版本段版本号基准。
- `config/master/language/ZH.yml`、`config/master/language/EN.yml`：[MODIFY] 版本同步目标。
- `config/master/co-map.yml`、`config/master/template.yml`、`config/master/version-map.yml`、`config/master/language/ZH.yml`、`config/master/language/EN.yml`：[READ] 第二步的 5 个覆盖源。
- `config/prod-community/co-map.yml`、`template.yml`、`version-map.yml`、`language/ZH.yml`、`language/EN.yml`：[MODIFY] 第二步的 5 个覆盖目标，覆盖后与 master 对应文件一模一样。
- `config/prod-community/version-map7-2.yml`、`config/prod-community/language/ZH-7-2.yaml`、`config/prod-community/language/EN-7-2.yaml`：[PROTECT] 始终不动，即使 master 删除对应文件也不动。
- `ZH/`、`EN/`：[只读] 分别作为对应语言配置的简介页存在性校验与查找基准，不修改；不要用 `ZH/` 校验 EN 配置。

## 执行步骤

1. 读取基准文件，按段构建映射；记录各段产品版本值（字面字符串）。
2. 逐行处理 `config/master/language/ZH.yml`、`EN.yml`：识别当前段，取链接第二列 `产品目录/版本号/后续路径`，按产品比对并替换版本号段（Index/Doc 同步）。
3. 全量检查路径：`ZH.yml` 用 `ZH/` 校验，`EN.yml` 用 `EN/` 校验；按「只修正可确定的路径」规则处理，其余保留。
4. 复核 master 两个同步文件：版本不一致数必须为 0，行数不变。
5. 将 `config/master` 的 `co-map.yml`、`template.yml`、`version-map.yml`、`language/ZH.yml`、`language/EN.yml` 共 5 个文件逐个全量覆盖到 `config/prod-community` 对应路径，保持一模一样。**除此 5 个文件外，对 prod-community 不做任何操作**：不删除、不新增、不修改任何其他文件；master 侧删了 `version-map7-2.yml` 或新增 `version-map7-3.yml` 等都不跟随。
6. 复核：5 个同步文件与 master 逐字节一致；其余所有文件（含 `version-map7-2.yml`、`language/ZH-7-2.yaml`、`language/EN-7-2.yaml`）保持原样、未被改动或删除；列出剩余失效路径反馈给用户。
7. 未经用户要求不提交 Git。

## 已知失败项（2026-12 本次执行结果，仅供核对，不作为固定结论）

中文配置 `ZH.yml` 有 **2 条**失败路径（1 条首页路径 + 1 条文档路径）：`PaaS/DevelopTools/...` 无版本目录；`DeploymentGuides/7.3` 缺少 install-ci-suite.md（`install-bkce`/`install-co-suite`/`install-bcs`/`index`/`maintenance` 已补齐，故旧清单中的 install-bcs.md、index.md、uninstall.md、faq.md 不再失败；uninstall/faq 行已不存在）。master 侧 7.3 段的 3 行 LessCode（IndexLessCode/DocLessCode/DocLessCodeDeploy）已被外部删除，故 ZH 不再有产品键缺失异常。均保留原链接。

英文配置 `EN.yml` 有 **60 条**失败路径（19 条首页 + 39 条文档 + 2 条产品键缺失）。原因是 `EN/` 文档包普遍缺少配置引用的版本目录：仅 ReleaseNotes 保留 7.0、OnlineGuide/DevelopGuide/DocumentationContributorGuide 只有单文件 `1.md`、AITSM 仅有 1.0，其余版本目录均缺失；另有 7.3 段 `LessCode/1.1/...` 目录存在但 `config/master/version-map.yml` 的 7.3 段无 LessCode 键。均保留原链接，不强行改路径。

步骤②覆盖后 `config/prod-community` 的 ZH.yml / EN.yml 与 master 完全一致，失败项与行号亦相同。

三类问题提示：1) 首页路径是失效路径——ZH 1 条（`IndexFrameWork`），EN 19 条；2) 找不到类似简介页的文件——上述失败项均无可靠替代，未修正；3) `ZH.yml` / `EN.yml` 注释违反规定——本次为 0 条。另有 2 条产品键缺失异常（EN 7.3 段 LessCode），原因「该产品 @config/master/version-map.yml 不存在」。

### 失败路径逐条清单（2026-12）

行号取 `config/master/language/...`；步骤②覆盖后 `config/prod-community/language/...` 行号一致。

#### ZH（2 条）

| 行号 | 段 | key | 路径 | 异常原因 |
|---|---|---|---|---|
| 24 | 6.2 | IndexFrameWork | `PaaS/DevelopTools/DevGuideV3/BaseGuide/topics/company_tencent/python_framework_usage.md` | 路径不存在 |
| 435 | 7.3 | DocDevopsDeploy | `DeploymentGuides/7.3/install-ci-suite.md` | 找不到简介文件 |

#### EN（60 条）

| 行号 | 段 | key | 路径 | 异常原因 |
|---|---|---|---|---|
| 8 | 7.2 | IndexQuickStart | `QuickStart/7.2/quick-start-v7.0-info.md` | 找不到简介文件 |
| 9 | 7.2 | IndexDeploymtGuides | `DeploymentGuides/7.2/index.md` | 找不到简介文件 |
| 10 | 7.2 | IndexBestPractices | `BestPractices/7.3/readme.md` | 找不到简介文件 |
| 11 | 7.2 | IndexDevelopGuide | `DevelopGuide/7.3/DevelopGuide.md` | 找不到简介文件 |
| 16 | 7.2 | IndexWhatBlueking | `BlueKingFamily/7.3/UserGuide/intro.md` | 找不到简介文件 |
| 17 | 7.2 | IndexOnlineGuide | `OnlineGuide/7.3/README.md` | 找不到简介文件 |
| 18 | 7.2 | IndexBKNews | `ReleaseNotes/7.3/Release.md` | 找不到简介文件 |
| 20 | 7.2 | IndexDownloads | `downloads/7.3/PPT.md` | 找不到简介文件 |
| 43 | 7.2 | IndexBCS | `BCS/1.29/UserGuide/Overview.md` | 找不到简介文件 |
| 48 | 7.2 | DocBrandConcept | `BlueKingFamily/7.3/UserGuide/intro.md` | 找不到简介文件 |
| 49 | 7.2 | DocBlueKingFamily | `BlueKingFamily/7.3/UserGuide/Solution/solution.md` | 找不到简介文件 |
| 71 | 7.2 | DocBCS | `BCS/1.29/UserGuide/Overview.md` | 找不到简介文件 |
| 75 | 7.2 | DocQuickStart | `QuickStart/7.2/quick-start-v7.0-info.md` | 找不到简介文件 |
| 76 | 7.2 | DocOnlineGuide | `OnlineGuide/7.3/README.md` | 找不到简介文件 |
| 78 | 7.2 | DocBasicPlan | `BestPractices/7.3/BASIC/CMDB-HowToCreateTopo.md` | 找不到简介文件 |
| 79 | 7.2 | DocMBPlan | `BestPractices/7.3/Monitor/Monitor-HowCanHostBasicBeMonitoring.md` | 找不到简介文件 |
| 80 | 7.2 | DocBCSPlan | `BestPractices/7.3/CD/BCS/Bcs_deploy_nginx_cluster.md` | 找不到简介文件 |
| 81 | 7.2 | DocCIPlan | `BestPractices/7.3/CI/Java-Maven.md` | 找不到简介文件 |
| 85 | 7.2 | DocErrorCode | `DevelopGuide/7.3/ErrorCodeIndex.md` | 找不到简介文件 |
| 87 | 7.2 | DocBasicMenuDeployment | `DeploymentGuides/7.2/install-bkce.md` | 找不到简介文件 |
| 88 | 7.2 | DocBCSDeploy | `DeploymentGuides/7.2/install-bcs.md` | 找不到简介文件 |
| 89 | 7.2 | DocMonitorDeploy | `DeploymentGuides/7.2/install-co-suite.md` | 找不到简介文件 |
| 90 | 7.2 | DocDevopsDeploy | `DeploymentGuides/7.2/install-ci-suite.md` | 找不到简介文件 |
| 91 | 7.2 | DocLessCodeDeploy | `DeploymentGuides/7.2/install-lesscode.md` | 找不到简介文件 |
| 92 | 7.2 | DocUninstall | `DeploymentGuides/7.2/uninstall.md` | 找不到简介文件 |
| 93 | 7.2 | DocFAQ | `DeploymentGuides/7.2/faq.md` | 找不到简介文件 |
| 95 | 7.2 | DocNews | `ReleaseNotes/7.3/Release.md` | 找不到简介文件 |
| 97 | 7.2 | DocDownloadResources | `downloads/7.3/PPT.md` | 找不到简介文件 |
| 98 | 7.2 | DocDocumentationContributorGuide | `DocumentationContributorGuide/7.3/overwrite.md` | 找不到简介文件 |
| 102 | 7.3 | IndexQuickStart | `QuickStart/7.3/quick-start-v7.0-info.md` | 找不到简介文件 |
| 103 | 7.3 | IndexDeploymtGuides | `DeploymentGuides/7.3/index.md` | 找不到简介文件 |
| 104 | 7.3 | IndexBestPractices | `BestPractices/7.3/readme.md` | 找不到简介文件 |
| 105 | 7.3 | IndexDevelopGuide | `DevelopGuide/7.3/DevelopGuide.md` | 找不到简介文件 |
| 110 | 7.3 | IndexWhatBlueking | `BlueKingFamily/7.3/UserGuide/intro.md` | 找不到简介文件 |
| 111 | 7.3 | IndexOnlineGuide | `OnlineGuide/7.3/README.md` | 找不到简介文件 |
| 112 | 7.3 | IndexBKNews | `ReleaseNotes/7.3/Release.md` | 找不到简介文件 |
| 113 | 7.3 | IndexVersionLog | `VersionLog/7.3/v73.md` | 找不到简介文件 |
| 114 | 7.3 | IndexDownloads | `downloads/7.3/PPT.md` | 找不到简介文件 |
| 118 | 7.3 | IndexITSM | `AITSM/4.0/UserGuide/Introduce/README.md` | 找不到简介文件 |
| 129 | 7.3 | IndexLessCode | `LessCode/1.1/UserGuide/intro.md` | 该产品 @config/master/version-map.yml 不存在 |
| 141 | 7.3 | DocBrandConcept | `BlueKingFamily/7.3/UserGuide/intro.md` | 找不到简介文件 |
| 142 | 7.3 | DocBlueKingFamily | `BlueKingFamily/7.3/UserGuide/Solution/solution.md` | 找不到简介文件 |
| 146 | 7.3 | DocITSM | `AITSM/4.0/UserGuide/Introduce/README.md` | 找不到简介文件 |
| 154 | 7.3 | DocLessCode | `LessCode/1.1/UserGuide/intro.md` | 该产品 @config/master/version-map.yml 不存在 |
| 166 | 7.3 | DocQuickStart | `QuickStart/7.3/quick-start-v7.0-info.md` | 找不到简介文件 |
| 167 | 7.3 | DocOnlineGuide | `OnlineGuide/7.3/README.md` | 找不到简介文件 |
| 169 | 7.3 | DocBasicPlan | `BestPractices/7.3/BASIC/CMDB-HowToCreateTopo.md` | 找不到简介文件 |
| 170 | 7.3 | DocMBPlan | `BestPractices/7.3/Monitor/Monitor-HowCanHostBasicBeMonitoring.md` | 找不到简介文件 |
| 171 | 7.3 | DocBCSPlan | `BestPractices/7.3/CD/BCS/Bcs_deploy_nginx_cluster.md` | 找不到简介文件 |
| 172 | 7.3 | DocCIPlan | `BestPractices/7.3/CI/Java-Maven.md` | 找不到简介文件 |
| 176 | 7.3 | DocErrorCode | `DevelopGuide/7.3/ErrorCodeIndex.md` | 找不到简介文件 |
| 178 | 7.3 | DocBasicMenuDeployment | `DeploymentGuides/7.3/install-bkce.md` | 找不到简介文件 |
| 179 | 7.3 | DocBCSDeploy | `DeploymentGuides/7.3/install-bcs.md` | 找不到简介文件 |
| 180 | 7.3 | DocMonitorDeploy | `DeploymentGuides/7.3/install-co-suite.md` | 找不到简介文件 |
| 181 | 7.3 | DocDevopsDeploy | `DeploymentGuides/7.3/install-ci-suite.md` | 找不到简介文件 |
| 182 | 7.3 | DocLessCodeDeploy | `DeploymentGuides/7.3/install-lesscode.md` | 找不到简介文件 |
| 184 | 7.3 | DocNews | `ReleaseNotes/7.3/Release.md` | 找不到简介文件 |
| 185 | 7.3 | DocVersionLog | `VersionLog/7.3/v73.md` | 找不到简介文件 |
| 186 | 7.3 | DocDownloadResources | `downloads/7.3/PPT.md` | 找不到简介文件 |
| 187 | 7.3 | DocDocumentationContributorGuide | `DocumentationContributorGuide/7.3/overwrite.md` | 找不到简介文件 |

## 执行注意

- 同一产品的 Index 行与 Doc 行必须同步改，避免首页与文档页版本不一致。
- **链接第二列的判定规则**（以 `目录/后续` 中第二段是否为版本号为准）：
  - 目录后面是**版本号**（如 `DevelopGuide/7.2/...`）：按基准同步该版本号。同步后若对应简介文件在语言目录找不到，列入异常，异常原因填「找不到简介文件」。
  - 目录后面是**版本号**、产品在 `ZH/` 或 `EN/` 下存在版本目录，但 `config/master/version-map.yml` 对应段**没有该产品键**（如 7.3 段 `LessCode/1.1/...`，`ZH/LessCode/1.1`、`EN/LessCode/1.1` 目录存在但 7.3 段无 LessCode 键）：列入异常，异常原因填「该产品 @config/master/version-map.yml 不存在」。Alias：`BK-Base` 与 `BKBase` 视为同一产品。
  - 目录后面是**非版本号**且为**不带版本号的路径**（如 `PaaS/DevelopTools/DevGuideV3/...`）：路径存在就不管；不存在则列入异常，异常原因填「路径不存在」。
  - 目录后面是**非版本号**且为**超链接**（`http://` / `https://`）：未违反 `ZH.yml` / `EN.yml` 规定（含 `?` 的链接必须加引号）就不管；违反规定则列入异常，异常原因填「超链接不合规」。
  - 以上所有异常最终都要逐条输出给用户确认。
- 以下三类问题必须在结果中单独提示用户（每条异常在清单中须带「异常原因」列：路径不存在 / 超链接不合规 / 找不到简介文件 / 该产品 @config/master/version-map.yml 不存在）：
  1. 首页路径是失效路径；
  2. 找不到类似简介页的文件；
  3. `ZH.yml` / `EN.yml` 中注释违反规定（含超链接不合规）。
