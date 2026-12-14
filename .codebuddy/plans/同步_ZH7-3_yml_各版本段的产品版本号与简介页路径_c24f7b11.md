---
name: 同步 ZH7-3.yml 各版本段的产品版本号与简介页路径
overview: 以 config/version-map7-3.yml 为版本基准，逐段（6.2/7.0/7.1/7.2/7.3）修正 config/language/ZH7-3.yml 中各产品跳转链接里的版本号，并校验修正简介页路径；空版本号用 vvv 占位；只改值不删行。
todos:
  - id: build-map
    content: 使用 [skill:bkdoc] 梳理文件1各段版本映射，确认各产品简介页候选路径与缺失项
    status: completed
  - id: sync-early
    content: 同步 6.2、7.0、7.1 三段的产品版本号与简介页路径
    status: completed
    dependencies:
      - build-map
  - id: sync-72
    content: 同步 7.2 段的产品版本号与简介页路径
    status: completed
    dependencies:
      - sync-early
  - id: sync-73
    content: 同步 7.3 段版本号与简介页路径，空版本填 vvv
    status: completed
    dependencies:
      - sync-72
  - id: verify
    content: 复核各段版本一致性、行数与注释完整，汇总待确认项
    status: completed
    dependencies:
      - sync-73
---

## 产品概述

维护蓝鲸文档中心中文站的语言配置，让产品跳转链接的版本号与版本映射表保持一致，并指向正确的产品简介首页。

## 核心功能

- **按大版本段同步版本号**：以 `version-map7-3.yml`（文件1）为基准，将 `ZH7-3.yml`（文件2）中 6.2/7.0/7.1/7.2/7.3 各段的产品版本号，替换为文件1对应大版本段的取值（1 的 6.2→2 的 6.2，以此类推）。
- **修正简介页路径**：校验每条跳转链接是否指向所标版本目录下真实存在的简介首页；不正确时改指向该版本目录下英文命名的简介页（含 intro/introduction/introduce/overview/readme 语义）。
- **空版本号占位**：文件1中版本为空的产品（如 7.3 段 Devops/DBM/LogSearch/Monitor），版本号位置用 `vvv` 填充。
- **结构约束（用户强调）**：6.2/7.0/7.1/7.2 段严格**不新增、不删除**任何行，仅修改链接中的版本号与路径；**仅 7.3 段允许新增**文件1有而文件2缺失的产品行，且同样不删除任何现有行。注释行仍保持注释状态；显示名、描述、图片、extra 不动。

## 技术栈

- 纯 YAML 配置文件文本维护：`config/version-map7-3.yml`（只读基准）、`config/language/ZH7-3.yml`（唯一修改文件）。
- 借助 [skill:bkdoc] 查询 support-docs 文档包的产品版本目录与简介页，配合 read_file / search_file / list_dir 定位真实文件。

## 实现方式

策略：解析文件1构建「大版本 → 产品 → 版本号」映射表，逐行处理文件2链接的第二列。链接形如 `产品目录/版本号/后续路径`，按产品定位目录名、替换版本号段，再校验并修正简介页路径。

关键决策：

- 只改链接第二列，其余字段与缩进、注释符一律不动；6.2/7.0/7.1/7.2 段不增行不删行，7.3 段只增行不删行。
- 产品目录名以 `ZH/` 下实际目录为准，处理 key 与目录名不一致情况：`BK-Base`↔`BKBase`/`BK-Base`、`NodeMgr`↔`NodeMan`/`NodeMgr`。同一产品的 Index 行与 Doc 行需同步改。
- 简介页识别：目录与文件名为英文且含 intro/introduction/introduce/overview/readme 语义；优先沿用现有路径后半段（如 `UserGuide/Introduce/Overview.md`），仅当该文件在目标版本目录下不存在时，按 `UserGuide/Introduce/{README.md,Overview.md,introduce.md}` → `UserGuide/Introduction/*` → 版本根 `README.md` → `SUMMARY.md` 优先级选取。
- 空版本号统一填 `vvv`（如 `DBM/vvv/UserGuide/...`）。
- 仅在 7.3 段处理缺失产品：文件1的7.3段存在但文件2的7.3段无对应行时（如 BKAIDev、BKFara、BKVision、BKAudit、DBM 等），按现有格式补 Index/Doc 行；其余段遇到缺失产品一律跳过、不新增。

性能与可靠性：文件约 463 行、产品链接百余条，采用「批量 search 匹配简介页 + 逐条存在性校验」，避免重复遍历；改动集中在单文件第二列，影响面可控。

## 目录结构

- `config/version-map7-3.yml`：[参考/只读] 各产品各版本段版本号基准。
- `config/language/ZH7-3.yml`：[MODIFY] 唯一改动文件，按段替换链接中的版本号与简介页路径；仅 7.3 段可新增行。
- `ZH/`、`EN/`：[只读] 简介页存在性校验与查找基准，不修改。

## 执行注意（特殊情形）

- 文件1部分版本在 `ZH/` 暂无对应目录（如 7.3 段 BKFlow 3.12、ITSM 4.0，实际仅见 BKFlow 1.8/1.12、ITSM 2.5/2.6/2.7）：保留文件1版本号，路径参照同产品介绍页结构推断，并汇总为「待人工确认项」反馈。
- 已确认简介页命名不统一（CMDB 3.15 为 `UserGuide/Introduce/Overview.md`，IAM 4.0 为 `UserGuide/Introduce/README.md`，BKFlow 1.8 为 `UserGuide/Introduce/introduce.md`），须逐产品逐版本核对。
- 注释行（如 `# IndexBKAudit`、`# DocDBM`、`# IndexBKBase`）同样需改值但保持注释。
- 每个大版本段处理完成后，核对行数：6.2/7.0/7.1/7.2 段行数必须与修改前完全一致；7.3 段行数只能增加不能减少。

## Agent Extensions

### Skill

- **bkdoc**
- Purpose: 查询 support-docs 文档包中各产品的版本目录、SUMMARY 层级与简介页文件，定位每个版本正确的简介首页路径。
- Expected outcome: 输出「大版本段/产品/版本号/简介页相对路径」核对结果，含版本目录缺失项，用于逐行修正链接。