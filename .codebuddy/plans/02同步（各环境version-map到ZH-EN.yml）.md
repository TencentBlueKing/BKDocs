---
name: 02同步（各环境version-map到ZH-EN.yml）
overview: 当用户说“02同步”时执行此流程：分别以 config/prod-cloud、config/prod-sg、config/prod-private 各自的 version-map.yml 为只读基准，同步到同一环境 language 下的 ZH.yml 与 EN.yml（共 6 个目标文件）中链接的产品版本号，按语言校验路径，修正可确定项，并把失效链接逐条列出、记入本文件。只改链接第二列，不增删行，不改显示名/描述/图片/extra/注释。除这 6 个目标文件外一律不动：各环境的 version-map7-2.yml、language/ZH-7-2.yaml、language/EN-7-2.yaml 及所有其他文件不覆盖、不删除、不修改、不补齐。检测逻辑与 01同步对齐：三方产品目录一致检查、EN 按大版本段单调性判断、异常原因分类、修正点表格（文件/行号/原值/新值）+ 异常清单（行号/路径/异常原因，按环境分 ZH/EN）。
todos:
  - id: load-maps
    content: 按原始文本分别解析三个环境的 version-map.yml，构建「环境 → 大版本段 → 产品 → 版本号」映射（保留字面值，如 1.30/3.10）
    status: pending
  - id: sync-versions
    content: 对每个环境的 ZH.yml / EN.yml 逐段替换链接第二列中的产品版本号，Index 行与 Doc 行同步处理；记录修正点
    status: pending
    dependencies:
      - load-maps
  - id: fix-paths
    content: 按语言分别校验链接（ZH.yml→ZH/、EN.yml→EN/）；三方产品目录一致检查；EN 按大版本段单调性判断「是否上传英文版」；只修正能明确对应的简介页与明显笔误
    status: pending
    dependencies:
      - sync-versions
  - id: report
    content: 复核版本一致性、行数与字段未变；先输出修正点四列表格（文件/行号/原值(错误值)/新值），再按环境分 ZH/EN 输出异常三列表格（行号/路径/异常原因）；失效路径记入本文件「已知失败项」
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
- 用户当次另行指定环境或目标文件时，以当次指令为准，其余规则不变。

## 核心功能

- **按段同步版本号**：以各环境自身 `version-map.yml` 为只读基准，将目标文件中对应段（这三个环境目前只有 `7.3` 段）的链接版本号，替换为基准同段同产品的取值；Index/Doc 行同步改。
- **key 前缀自动修复**：每个大版本段内，`Index:` 行之后到 `Doc:` 行之前为 Index 区，其下所有行 key 必须以 `Index` 开头；`Doc:` 行之后为 Doc 区，其下所有行 key 必须以 `Doc` 开头。发现前缀写错时自动修复：先去掉 key 开头的错误前缀（`Index` 或 `Doc` 或其错拼，如 `Inde`、`Indx`、`Docx`），再补上本区正确前缀。例：Index 区 `IndeBKAIDev`→`IndexBKAIDev`；Doc 区的 `IndexBKBase`→`DocBKBase`（须完整去掉 `Index` 再加 `Doc`，不能得到 `DocxBKBase`）。修复只改 key 名，不改该行其他字段。修复点记入修正点表格。
- **重复行检测**：同一大版本段内、同一区（Index 区或 Doc 区）中，同一个 key 出现 2 次及以上即为「重复行」，命中后按异常原因「重复行」逐条输出（行号取重复出现的行）。跨版本段出现相同 key 属正常（各版本段都有同类导航项），不算重复行。重复行不自动删除，只报异常，是否去重由用户决定。
- **原始文本解析基准**：按文本读取 `version-map.yml`（段头 `^\d+\.\d+:`、键值 `^    key: value`），去掉引号后按字面保存。**不要用 YAML 解析器**：`1.30`、`3.10` 会被解析成 `1.3`、`3.1`。
- **三方产品目录一致检查**：以各环境 `version-map.yml` 各段 key 为准做三方核对：version-map key、`ZH.yml` / `EN.yml` 链接第二列中的产品目录名、`ZH/` / `EN/` 下的实际产品目录名必须逐字一致。配置路径写了 version-map 对应段没有的产品：异常原因「该产品 @config/<env>/version-map.yml 不存在」；配置路径产品目录名与 version-map 对应段 key 逐字不一致：异常原因「产品目录不一致」。命中任一配置侧原因后该产品该行不再重复报路径类异常。目录侧对比以 version-map 为基准：只检查 version-map key 是否有同名实际目录；version-map 没有的实际目录一律忽略，不报多余目录。不做 alias、大小写、连字符变体归并。
- **链接第二列判定（按第二段是否为版本号分流）**：非版本号的相对路径→存在就不管、不存在列异常「路径不存在」；超链接（http/https）→未违反规定（含 `?` 必须加引号）就不管、违反则列异常「超链接不合规」。是版本号则按基准同步，同步后按配置产品是否在 version-map、三方产品目录一致检查、路径校验判定。
- **EN「是否上传英文版」前置判断**（按大版本段单调性，仅作用于 EN 配置产品已存在于 version-map 且实际路径缺失的校验）：某产品在段 G「有英文文档」=`EN/产品名/version-map[该环境][G][产品]/` 目录（递归）下存在带索引条目的 SUMMARY.md（任意二级标题下有 `* [xxx](...)` / `- [xxx](...)`）。对缺失路径（段 G、产品 P）：① 若 P 在所有段都无英文文档→未上传→该产品所有缺失路径忽略、不输出；② 若存在更低段 H（H<G）使 P 在 H 段有英文文档→违反「低版本有则高版本必须有」→再按实际路径判定（版本目录不存在→「路径不存在」，版本目录在但指定简介文件找不到→「找不到简介文件」）；③ 若只有更高段有英文文档（高版本有、低版本可无）→该缺失合法、忽略、不输出。配置产品不在 version-map、配置目录或实际产品目录名与 version-map key 不一致时不套用此前置判断。ZH 不做此判断。
- **只修正可确定的路径**：目标版本目录下存在更合适的简介页时，沿用原路径后半段或按同产品其他版本的命名推断；明显笔误（如 `.md.md`、`install-lesscod.md`）一并修正。
- **失败项清单**：无法在对应语言目录找到文件且没有可靠替代的路径不强行猜测，保持链接不变；逐条列出并记入本文件「已知失败项」。

## 结构约束

- 只改链接第二列的路径文本；显示名、描述、图片、`extra`、缩进、注释符、行序一律不动；SG 环境自定义的 iwiki 首页/接入指南链接保持原样。
- 不新增、不删除任何行；基准中有而目标中没有的产品行，默认不补，除非用户当次明确要求。
- 基准中版本值为空时，版本号位置填 `vvv`。
- 改动前先统计行数，改动后确认行数完全一致。
- **同步范围严格等于 6 个目标文件**（三个环境各自的 `language/ZH.yml`、`language/EN.yml`）；各环境的 `version-map.yml` 只作只读基准，不修改。除此之外所有文件一律不动——不覆盖、不删除、不修改、不补齐，不做目录对齐。

## 保护文件（始终不动）

各环境的以下文件及所有非目标文件全程跳过：不读取覆盖、不删除、不改动、不从其它环境或 master 补齐：

- `config/prod-cloud/version-map7-2.yml`、`config/prod-cloud/language/ZH-7-2.yaml`、`config/prod-cloud/language/EN-7-2.yaml`
- `config/prod-sg/version-map7-2.yml`、`config/prod-sg/language/ZH-7-2.yaml`、`config/prod-sg/language/EN-7-2.yaml`
- `config/prod-private/version-map7-2.yml`、`config/prod-private/language/ZH-7-2.yaml`、`config/prod-private/language/EN-7-2.yaml`
- 其余任何文件（如 `co-map.yml`、`template.yml`）

## 目录结构

- `config/<env>/version-map.yml`：[参考/只读] 各自环境的版本基准。
- `config/<env>/language/ZH.yml`、`config/<env>/language/EN.yml`：[MODIFY] 六个同步目标。
- 上述保护文件：[PROTECT] 始终不动。
- `ZH/`、`EN/`：[只读] 按语言校验简介页存在性与查找基准，不修改；不要用 `ZH/` 校验 EN 配置。

## 输出格式

- 输出分两部分：修正点表格、异常清单。
- 有修正点（版本号同步改动、可确定笔误修正、key 前缀修复等实际改写目标 ZH.yml/EN.yml 的地方）时，先输出修正点表格，五列：`环境` | `文件` | `行号` | `原值(错误值)` | `新值`；`环境` 取 prod-cloud / prod-sg / prod-private；`文件` 取 `config/<env>/language/ZH.yml` 或 `config/<env>/language/EN.yml`；无修正点时不输出。修正点必须带环境列，便于定位是哪个环境目录出错。
- 异常清单按环境分块，每块分 ZH、EN 两段；每段只输出三列表格：`行号` | `路径` | `异常原因`；没有异常写「无」。
- 不输出段、key、文件、历史说明、修正历史、举例；失效路径同时记入本文件「已知失败项」。

## 异常原因

- `产品目录不一致`：version-map.yml 的 key 与 `ZH.yml` / `EN.yml` 链接第二列中的产品目录名逐字不一致。
- `该产品 @config/<env>/version-map.yml 不存在`：`ZH.yml` / `EN.yml` 链接第二列中的产品目录名不在对应环境 version-map 对应段 key 中。
- `路径不存在`：version-map 有对应 key，配置路径产品目录名与 key 一致，但实际路径不对（含版本目录不存在）；非版本号相对路径不存在也用此原因。
- `找不到简介文件`：版本目录存在但指定简介文件找不到。
- `超链接不合规`：超链接违反 `ZH.yml` / `EN.yml` 规定（含 `?` 的链接必须加引号）。
- `重复行`：同一大版本段内、同一区（Index 区或 Doc 区）中同一个 key 出现 2 次及以上。

## 执行步骤

1. 分别读取三个环境的 `version-map.yml`，按段构建各自映射；记录版本值（字面字符串）。
2. 逐行处理六个目标文件：识别当前段，取链接第二列 `产品目录/版本号/后续路径`，按产品比对并替换版本号段（Index/Doc 同步）。
3. 全量检查路径：`ZH.yml` 用 `ZH/` 校验，`EN.yml` 用 `EN/` 校验；先按 version-map 做配置产品校验与三方产品目录一致检查，EN 套用「是否上传英文版」单调性前置判断，再按「只修正可确定的路径」规则处理，其余保留。
4. 复核：每个文件版本不一致数必须为 0，行数不变；先输出修正点表格，再按环境分 ZH/EN 输出异常三列表格，并写入本文件「已知失败项」。
5. 未经用户要求不提交 Git。

## 已知失败项（02同步执行后逐条记入）

### 2026-12-22 第十二次执行（用户再次要求 02 后执行）

六文件版本不一致均为 0，行数与执行前一致，无修正点，无重复行异常。按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。

#### prod-cloud

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud EN L19、prod-sg EN L19、prod-private EN L19（均为 `VersionLog/7.3/v72.md`）。
找不到类似简介页的文件：`VersionLog/7.3/v72.md`（EN 三个环境）无对应文件。EN 的 `AITSM/4.0/` 无英文文档，按 EN 段单调性前置判断忽略。
ZH.yml / EN.yml 注释违规：无。

### 2026-12-22 第十一次执行（用户要求 02 后执行）

六文件版本不一致均为 0，行数与执行前一致，无修正点。按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。重复行只在异常表格中以「重复行」原因逐条输出，不单独提示；是否去重由用户决定。

#### prod-cloud

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH（2 条）：
- L64 / `DocBkAidev` / 重复行
- L65 / `DocBkAidev` / 重复行

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud EN L19、prod-sg EN L19、prod-private EN L19（均为 `VersionLog/7.3/v72.md`）。
找不到类似简介页的文件：`VersionLog/7.3/v72.md`（EN 三个环境）无对应文件。EN 的 `AITSM/4.0/` 无英文文档，按 EN 段单调性前置判断忽略。
ZH.yml / EN.yml 注释违规：无。

### 2026-12-22 第十次执行（用户要求 02 修正点带环境目录列后执行）

六文件版本不一致均为 0，行数与执行前一致。修正点 2 处（prod-private ZH.yml key 前缀修复），修正点表格（带环境列）：

| 环境 | 文件 | 行号 | 原值(错误值) | 新值 |
| --- | --- | --- | --- | --- |
| prod-private | config/prod-private/language/ZH.yml | 70 | DoPaaS | DocPaaS |
| prod-private | config/prod-private/language/ZH.yml | 72 | IndexUserManage | DocUserManage |

按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。重复行只在异常表格中以「重复行」原因逐条输出，不单独提示；是否去重由用户决定。

#### prod-cloud

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH（2 条）：
- L64 / `DocBkAidev` / 重复行
- L65 / `DocBkAidev` / 重复行

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud EN L19、prod-sg EN L19、prod-private EN L19（均为 `VersionLog/7.3/v72.md`）。
找不到类似简介页的文件：`VersionLog/7.3/v72.md`（EN 三个环境）无对应文件。EN 的 `AITSM/4.0/` 无英文文档，按 EN 段单调性前置判断忽略。
ZH.yml / EN.yml 注释违规：无。

### 2026-12-22 第九次执行（用户 01/02 新增「重复行」异常原因后执行）

六文件版本不一致均为 0，行数与执行前一致；无重复行异常。修正点 1 处（prod-private EN.yml L80：key `IndexBKBase` 位于 Doc 区，自动修复为 `DocBKBase`），修正点表格（带环境列）：

| 环境 | 文件 | 行号 | 原值(错误值) | 新值 |
| --- | --- | --- | --- | --- |
| prod-private | config/prod-private/language/EN.yml | 80 | IndexBKBase | DocBKBase |

按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。

#### prod-cloud

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud EN L19、prod-sg EN L19、prod-private EN L19（均为 `VersionLog/7.3/v72.md`）。
找不到类似简介页的文件：`VersionLog/7.3/v72.md`（EN 三个环境）无对应文件。EN 的 `AITSM/4.0/` 无英文文档，按 EN 段单调性前置判断忽略。
ZH.yml / EN.yml 注释违规：无。

### 2026-12-22 第八次执行（用户要求 02 也加入 key 前缀检查修复功能后执行）

已将「key 前缀自动修复」规则写入本计划（核心功能第 2 条），并对三个环境 6 个文件执行 key 前缀检查：0 处错误（当前均正确）。六文件版本不一致均为 0，行数与执行前一致，无修正点。按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。

#### prod-cloud

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud EN L19、prod-sg EN L19、prod-private EN L19（均为 `VersionLog/7.3/v72.md`）。
找不到类似简介页的文件：`VersionLog/7.3/v72.md`（EN 三个环境）无对应文件。EN 的 `AITSM/4.0/` 无英文文档，按 EN 段单调性前置判断忽略。
ZH.yml / EN.yml 注释违规：无。

### 2026-12-22 第七次执行（用户再次要求操作02；以当前工作区文件为准）

六文件版本不一致均为 0，行数与执行前一致。修正点 3 处（prod-private ZH.yml L34/L66：BKMS 版本号 1.5→1.0，简介页路径 UserGuide/Introduce/README.md→UserGuide/Introduction/Overview.md，按 prod-sg/prod-cloud 同产品命名与实际存在的简介页修正）。按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。

#### prod-cloud

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L102 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud EN L19、prod-sg EN L19、prod-private EN L19（均为 `VersionLog/7.3/v72.md`）。
找不到类似简介页的文件：`VersionLog/7.3/v72.md`（EN 三个环境）无对应文件；prod-private 的 BKMS 简介页已按其他环境修正为 `UserGuide/Introduction/Overview.md`（真实存在）。EN 的 `AITSM/4.0/` 无英文文档，按 EN 段单调性前置判断忽略。
ZH.yml / EN.yml 注释违规：无。

### 2026-12-22 第六次执行（用户再次要求操作02；以当前工作区文件为准）

六文件版本不一致均为 0，行数与执行前一致；无修正点，无可确定的简介页修正。用户已删除三个环境 ZH.yml 中剩余的失效路径行（install-lesscode/uninstall/faq），ZH 全部无异常。仅 EN 保留 VersionLog 失效路径。按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。

#### prod-cloud

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L102 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH：无

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud EN L19、prod-sg EN L19、prod-private EN L19（均为 `VersionLog/7.3/v72.md`）。
找不到类似简介页的文件：`VersionLog/7.3/v72.md`（EN 三个环境）；ZH 的 install-lesscode/uninstall/faq 失效路径已从三个环境 ZH.yml 删除。EN 的 `AITSM/4.0/` 无英文文档，按 EN 段单调性前置判断忽略。
ZH.yml / EN.yml 注释违规：无。

### 2026-12-22 第五次执行（用户再次要求操作02；以当前工作区文件为准）

六文件版本不一致均为 0，行数与执行前一致；无修正点，无可确定的简介页修正。用户在 ZH.yml 中删除了部分失效路径行（prod-cloud 删 install-ci-suite/install-lesscode，prod-sg 与 prod-private 删 install-ci-suite），行号相应偏移。按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。

#### prod-cloud

ZH（2 条）：
- L92 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L93 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH（3 条）：
- L92 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L93 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L94 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L102 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH（3 条）：
- L89 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L90 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L91 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud EN L19、prod-sg EN L19、prod-private EN L19（均为 `VersionLog/7.3/v72.md`）。
找不到类似简介页的文件：`DeploymentGuides/7.3/install-lesscode.md`、`uninstall.md`、`faq.md`（ZH）及 `VersionLog/7.3/v72.md`（EN）；`install-ci-suite.md` 已从三个环境的 ZH.yml 删除。EN 的 `AITSM/4.0/` 无英文文档，按 EN 段单调性前置判断忽略。
ZH.yml / EN.yml 注释违规：无。

### 2026-12-22 第四次执行（用户再次要求操作02；以当前工作区文件为准）

六文件版本不一致均为 0，行数与执行前一致；无修正点，无可确定的简介页修正。按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。

#### prod-cloud

ZH（4 条）：
- L95 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L96 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L97 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L98 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH（4 条）：
- L96 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L97 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L98 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L99 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L102 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH（4 条）：
- L93 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L94 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L95 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L96 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud EN L19、prod-sg EN L19、prod-private EN L19（均为 `VersionLog/7.3/v72.md`）。
找不到类似简介页的文件：`DeploymentGuides/7.3/install-lesscode.md`、`uninstall.md`、`faq.md`（ZH 三个环境）及 `VersionLog/7.3/v72.md`（EN 三个环境）；`install-ci-suite.md` 仅在 `alpha/` 下有同名文件但不在版本目录根部，未自动修正。EN 的 `AITSM/4.0/` 无英文文档，按 EN 段单调性前置判断忽略。
ZH.yml / EN.yml 注释违规：无。

### 2026-12-22 第三次执行（用户再次要求操作02；以当前工作区文件为准）

六文件版本不一致均为 0，行数与执行前一致；仅改链接第二列，其他字段未变。修正点 1 处（`config/prod-cloud/language/ZH.yml` L56：`AITSM/2.7/` → `AITSM/4.0/`），无可确定的简介页修正。按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。

#### prod-cloud

ZH（4 条）：
- L95 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L96 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L97 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L98 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH（4 条）：
- L96 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L97 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L98 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L99 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L102 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH（4 条）：
- L93 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L94 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L95 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L96 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud EN L19、prod-sg EN L19、prod-private EN L19（均为 `VersionLog/7.3/v72.md`）。
找不到类似简介页的文件：`DeploymentGuides/7.3/install-lesscode.md`、`uninstall.md`、`faq.md`（ZH 三个环境）及 `VersionLog/7.3/v72.md`（EN 三个环境）；`DeploymentGuides/7.3/install-ci-suite.md` 在 `alpha/` 下有同名文件但不在版本目录根部，未自动修正。EN 的 `AITSM/4.0/` 无英文文档，按 EN 段单调性前置判断忽略。
ZH.yml / EN.yml 注释违规：无。

### 2026-12-22 第二次执行（用户再次要求操作02；以当前工作区文件为准）

六文件版本不一致均为 0，行数与执行前一致；仅改链接第二列，其他字段未变。修正点 9 处（`AITSM/2.7/` → `AITSM/4.0/`），无可确定的简介页修正。此前超链接不合规、ITSM/LessCode 首页等问题已由用户在此次执行前修正，不再列出。按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。

#### prod-cloud

ZH（6 条）：
- L56 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L69 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L96 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L97 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L98 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L99 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH（4 条）：
- L96 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L97 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L98 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L99 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L102 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH（4 条）：
- L93 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L94 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L95 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L96 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（2 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L101 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud EN L19、prod-sg EN L19、prod-private EN L19（均为 `VersionLog/7.3/v72.md`）。
找不到类似简介页的文件：`DeploymentGuides/7.3/install-lesscode.md`、`uninstall.md`、`faq.md`（ZH 三个环境）及 `VersionLog/7.3/v72.md`（EN 三个环境）；`DeploymentGuides/7.3/install-ci-suite.md` 在 `alpha/` 下有同名文件但不在版本目录根部，未自动修正。EN 的 `AITSM/4.0/` 无英文文档，按 EN 段单调性前置判断忽略。
ZH.yml / EN.yml 注释违规：无。

### 2026-12-22 执行结果（基准为各环境当前 version-map.yml，按 02同步 规则）

六文件版本不一致均为 0，行数不变；仅改链接第二列，其他字段未变。修正点 112 处（版本号同步），无可确定的简介页笔误修正。按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。

#### prod-cloud

ZH（9 条）：
- L13 / `https://bk.tencent.com/s-mart/community/question/2194?type=answer` / 超链接不合规
- L24 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L39 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L57 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L70 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L97 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L98 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L99 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L100 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（8 条）：
- L13 / `https://bk.tencent.com/s-mart/community/question/2194?type=answer` / 超链接不合规
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L24 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L39 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L57 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L70 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH（7 条）：
- L13 / `https://bk.tencent.com/s-mart/community/question/2194?type=answer` / 超链接不合规
- L40 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L71 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L98 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L99 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L100 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L101 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（7 条）：
- L13 / `https://bk.tencent.com/s-mart/community/question/2194?type=answer` / 超链接不合规
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L24 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L40 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L58 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L71 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L104 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH（8 条）：
- L24 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L39 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L56 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L69 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L95 / `DeploymentGuides/7.3/install-ci-suite.md` / 找不到简介文件
- L96 / `DeploymentGuides/7.3/install-lesscode.md` / 找不到简介文件
- L97 / `DeploymentGuides/7.3/uninstall.md` / 找不到简介文件
- L98 / `DeploymentGuides/7.3/faq.md` / 找不到简介文件

EN（6 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L24 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L39 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L57 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L70 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

首页失效路径：prod-cloud ZH L24/L39、prod-cloud EN L19/L24/L39、prod-sg ZH L40、prod-sg EN L19/L24/L40、prod-private ZH L24/L39、prod-private EN L19/L24/L39。
找不到类似简介页的文件：`DeploymentGuides/7.3/install-lesscode.md`、`uninstall.md`、`faq.md`（ZH 三个环境）及 `VersionLog/7.3/v72.md`（EN 三个环境）；`DeploymentGuides/7.3/install-ci-suite.md` 在 `alpha/` 下有同名文件但不在版本目录根部，未自动修正。
ZH.yml / EN.yml 注释违规：无（顶部 `?` 出现在规则说明注释中，非跳转链接）。

### 2026-12-21 执行结果（按新检测规则：三方一致/EN 段单调性/超链接合规）

六文件版本不一致均为 0，行数不变。修正点 1 处（prod-cloud EN.yml L22 IndexSOPS 3.33→3.35）。按环境分 ZH/EN，每行格式为「行号 / 路径 / 异常原因」。

#### prod-cloud

ZH（18 条）：
- L13 / `https://bk.tencent.com/s-mart/community/question/2194?type=answer` / 超链接不合规
- L17 / `OnlineGuide/7.0/README.md` / 路径不存在
- L18 / `ReleaseNotes/7.0/Release.md` / 路径不存在
- L24 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L25 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L26 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L39 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L48 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L49 / `BKBase/4.0/UserGuide/Introduction/What-is-BKBase.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L57 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L58 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L59 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L70 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L79 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L80 / `BKBase/4.0/UserGuide/Introduction/What-is-BKBase.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L83 / `OnlineGuide/7.0/README.md` / 路径不存在
- L102 / `ReleaseNotes/7.0/Release.md` / 路径不存在
- L105 / `DocumentationContributorGuide/7.0/overwrite.md` / 路径不存在

EN（15 条）：
- L13 / `https://bk.tencent.com/s-mart/community/question/2194?type=answer` / 超链接不合规
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L24 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L25 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L26 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L39 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L48 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L49 / `BKBase/4.0/UserGuide/Introduction/What-is-BKBase.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L57 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L58 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L59 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L70 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L79 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L80 / `BKBase/4.0/UserGuide/Introduction/What-is-BKBase.md` / 该产品 @config/prod-cloud/version-map.yml 不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-sg

ZH（16 条）：
- L13 / `https://bk.tencent.com/s-mart/community/question/2194?type=answer` / 超链接不合规
- L17 / `OnlineGuide/7.0/README.md` / 路径不存在
- L18 / `ReleaseNotes/7.0/Release.md` / 路径不存在
- L25 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L26 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L40 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L49 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L50 / `BKBase/4.0/UserGuide/Introduction/What-is-BKBase.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L59 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L60 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L71 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L80 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L81 / `BKBase/4.0/UserGuide/Introduction/What-is-BKBase.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L84 / `OnlineGuide/7.0/README.md` / 路径不存在
- L103 / `ReleaseNotes/7.0/Release.md` / 路径不存在
- L106 / `DocumentationContributorGuide/7.0/overwrite.md` / 路径不存在

EN（15 条）：
- L13 / `https://bk.tencent.com/s-mart/community/question/2194?type=answer` / 超链接不合规
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L24 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L25 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L26 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L40 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L49 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L50 / `BKBase/4.0/UserGuide/Introduction/What-is-BKBase.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L58 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L59 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L60 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L71 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L80 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L81 / `BKBase/4.0/UserGuide/Introduction/What-is-BKBase.md` / 该产品 @config/prod-sg/version-map.yml 不存在
- L104 / `VersionLog/7.3/v72.md` / 路径不存在

#### prod-private

ZH（15 条）：
- L17 / `OnlineGuide/7.0/README.md` / 路径不存在
- L18 / `ReleaseNotes/7.0/Release.md` / 路径不存在
- L24 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L25 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L26 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L39 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L48 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L56 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L57 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L58 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L69 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L78 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L81 / `OnlineGuide/7.0/README.md` / 路径不存在
- L100 / `ReleaseNotes/7.0/Release.md` / 路径不存在
- L103 / `DocumentationContributorGuide/7.0/overwrite.md` / 路径不存在

EN（14 条）：
- L19 / `VersionLog/7.3/v72.md` / 路径不存在
- L24 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L25 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L26 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L39 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L48 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L49 / `BKBase/4.0/UserGuide/Introduction/What-is-BKBase.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L57 / `ITSM/2.7/UserGuide/Introduce/README.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L58 / `Monitor/8.0/UserGuide/Overview/README.md` / 路径不存在
- L59 / `LogSearch/8.0/UserGuide/Intro/README.md` / 路径不存在
- L70 / `LessCode/1.1/UserGuide/intro.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L79 / `Devops/8.0/UserGuide/intro/README.md` / 路径不存在
- L80 / `BKBase/4.0/UserGuide/Introduction/What-is-BKBase.md` / 该产品 @config/prod-private/version-map.yml 不存在
- L103 / `VersionLog/7.3/v72.md` / 路径不存在

### 历史记录（2026-12，旧检测规则，仅路径校验）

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
- 重复行不属于上述单独提示项：重复行是检测出的异常，只在按环境分 ZH/EN 的异常表格中以「重复行」原因逐条输出，不额外单独提示用户；是否去重由用户决定。
