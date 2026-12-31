---
name: 02修复与检测master产品配置
overview: 当用户说“02同步”“02操作”或“帮我操作02同步”时执行两步：① 以 config/master/version-map.yml 为基准，同步 config/master/language/ZH.yml 与 EN.yml 各版本段链接的产品版本号，按语言校验并修正可确定的简介页路径；② 将 config/master 下的 co-map.yml、template.yml、version-map.yml、language/ZH.yml、language/EN.yml 共 5 个文件全量覆盖到 config/prod-community 对应文件，保持一模一样；prod-community 的 version-map7-2.yml、language/ZH-7-2.yaml、language/EN-7-2.yaml 这 3 个文件始终不动（即使 master 删除对应文件也不动）。异常检测以 version-map.yml 为准：以 `config/master/version-map.yml` 各版本段为基准，与 `config/master/language/ZH.yml`、`EN.yml` 同版本段链接第二列的产品目录名（路径第一段）做双向核对，两种对不上均按「@config/master/version-map.yml 和ZH/EN对不上」报异常：① 配置有而 version-map 对应段没有该产品目录名（ZH/EN 有而 version-map 无）；② version-map 对应段有该 key 而 ZH/EN 该段未引用（version-map 有而 ZH/EN 无）；配置路径里的产品目录名与 version-map 对应段 key 仅大小写/拼写不一致时，先以 `config/master/version-map.yml` 为准自动修复配置路径产品目录名（记入修正点表格、不报异常）再核对；实际目录侧（ZH/、EN/ 下）以 version-map 为基准，version-map 对应段 key 在对应语言实际目录下无同名实际产品目录时按「产品目录不一致」报异常，对上了就不提示；version-map 没有的实际目录忽略；超链接（http/https）、`null` 等非产品目录值跳过核对。另对 ZH/EN.yml 全部蓝鲸版本段做「Index/Doc 显示名一致性检查」：同段内 `IndexXxx` 与 `DocXxx` 去掉板块前缀后核心名相同、但数组第一列显示名逐字不一致时，按每一对 Index/Doc 合并为一条「Index与Doc显示名不一致」异常（行号同时列出配对的 Index 行与 Doc 行，如 `54, 65`；排除 `Index:`、`Doc:` 板块头行，只报异常不自动修复）。最后分 ZH/EN 输出四列表格（行号/路径/异常点/异常原因），其中「异常点」填简短类别、「异常原因」解释该异常点的具体原因。版本同步只改链接第二列，不增删行，不改显示名/描述/图片/extra/注释。另以 `config/master/template.yml` 为基准做 ZH/EN.yml 的 key 对齐检查与大小写修复（区分大小写，只修正仅大小写写错且同区唯一匹配的 key，不增删任何行；ZH/EN.yml 存在而 template.yml 不存在的 key 报异常「ZH/EN配置与template配置不匹配」）。另对 ZH.yml、EN.yml、template.yml、version-map.yml 检测并自动修复会导致 YML 解析失败的语法性错误（仅语法性错误，保留行尾空格与占位符空白风格；为修复格式/语法性错误可增删行，如补齐缺失的括号/引号/`-` 列表项、删除多余空行等，其他内容部分不动）。另以 `config/master/template.yml` 占位符自上而下首次出现的顺序（树的前序，重复占位符取首次出现位置）为基准，对 `config/master/language/ZH.yml`、`config/master/language/EN.yml` **两者**的**每个版本段**内 key 行重排（ZH、EN 各自所有版本段逐段全排），使每个拥有 children 的节点整体顺序与 template.yml 一致、每个 children 下子节点顺序与 template.yml 一致；template.yml 有而 ZH/EN.yml 没有的 key 忽略不补行，ZH/EN.yml 有而 template.yml 没有的 key 不删行（另报异常）；只移动整行顺序，不增删行、不改任何行内容。再以已按 template.yml 重排的 `config/master/language/ZH.yml` 为顺序源，**每个版本段都重排**：严格对照 ZH.yml 同版本段（段号一一对应，不跨段套用）**Index 区**（`Index:` 行之后至 `Doc:` 行之前）各行链接第二列产品目录名（路径第一段）首次出现顺序，重排 `config/master/version-map.yml` 对应段的产品 key 行顺序，不参考 Doc 区（Doc 区所有目录均为 Index 区已有）；version-map.yml 有而 ZH 该段 Index 区未引用的 key 保持原有相对顺序排在段尾；只移动整行、不增删行、不改任何行内容（版本号不动）。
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
    content: 按语言分别校验链接（ZH.yml→ZH/、EN.yml→EN/）；以 version-map.yml 为准做三方产品目录一致检查，配置产品目录名大小写/拼写差异按 version-map.yml 自动修复、实际目录与 version-map 对不上时提示「产品目录不一致」；做 Index/Doc 显示名一致性检查；只修正能明确对应的简介页与明显笔误；以 config/master/template.yml 为基准做 key 对齐检查与大小写修复
    status: pending
    dependencies:
      - sync-versions
  - id: reorder-by-template
    content: 以 config/master/template.yml 占位符自上而下首次出现的顺序为基准，重排 config/master/language/ZH.yml、EN.yml 各版本段内 key 行行序；只移动整行，不增删行、不改行内容
    status: pending
    dependencies:
      - fix-paths
  - id: reorder-version-map
    content: 以已按 template.yml 重排的 config/master/language/ZH.yml 各版本段 Index 区链接第二列产品目录名首次出现顺序为基准（不参考 Doc 区），重排 config/master/version-map.yml 对应段产品 key 行顺序；只移动整行，不增删行、不改行内容
    status: pending
    dependencies:
      - reorder-by-template
  - id: mirror-prod
    content: 将 config/master 的 co-map.yml、template.yml、version-map.yml、language/ZH.yml、language/EN.yml 共 5 个文件全量覆盖到 config/prod-community 对应文件，保持一模一样；prod-community 的 version-map7-2.yml、language/ZH-7-2.yaml、language/EN-7-2.yaml 始终不动
    status: pending
    dependencies:
      - reorder-version-map
  - id: report
    content: 复核版本一致性、行数与字段未变、5 个同步文件与 master 逐字节相同、3 个保护文件未改动；分 ZH/EN 输出四列表格（行号/路径/异常点/异常原因），不输出额外说明文字
    status: pending
    dependencies:
      - mirror-prod
---

## 产品概述

维护蓝鲸文档中心中英文站的语言配置：先用 `config/master/version-map.yml` 把 master 下 `language/ZH.yml`、`language/EN.yml` 的产品版本号与简介页路径同步到位，再把 master 的 5 个指定配置文件全量覆盖到 prod-community 对应文件使其一模一样；prod-community 另有 3 个文件为独立资产，始终不动。

## 触发方式

- 用户说“操作02”“帮我操作02”“02同步”“02操作”或等价指令时，直接按本文件执行，不再询问流程细节。
- 版本同步基准：`config/master/version-map.yml`（只读）；同步目标：`config/master/language/ZH.yml`、`config/master/language/EN.yml`。
- 第二步（master → prod-community）：**只处理这 5 个文件**——`co-map.yml`、`template.yml`、`version-map.yml`、`language/ZH.yml`、`language/EN.yml`，全量覆盖保持一模一样。其余任何文件一律不碰。
- **除这 5 个文件外，master 侧文件的任何增加、删除、修改都不跟随**：master 删除了某个文件（如 `version-map7-2.yml`），或新增了某个文件（如 `version-map7-3.yml`），prod-community 都不做对应的删除或新增，完全不感知。
- prod-community 的 `version-map7-2.yml`、`language/ZH-7-2.yaml`、`language/EN-7-2.yaml` 及其他所有非覆盖清单文件，始终不动——不删除、不覆盖、不改、不从 master 补齐。
- 用户本次另行指定基准或目标时，以本次指令为准，其余规则不变。

## 核心功能

- **按大版本段同步版本号**：以基准文件为只读依据，把 master 的 ZH.yml / EN.yml 中 6.2/7.0/7.1/7.2/7.3 各段链接里的产品版本号，替换为基准同段同产品的取值；Index/Doc 行同步改。
- **key 前缀自动修复**：每个大版本段内，`Index:` 行之后到 `Doc:` 行之前为 Index 区，其下所有行 key 必须以 `Index` 开头；`Doc:` 行之后为 Doc 区，其下所有行 key 必须以 `Doc` 开头。发现前缀写错时自动修复：先去掉 key 开头的错误前缀（`Index` 或 `Doc` 或其错拼，如 `Inde`、`Indx`、`Docx`），再补上本区正确前缀。例：Index 区 `IndeBKAIDev`→`IndexBKAIDev`；Doc 区的 `IndexBKBase`→`DocBKBase`（须完整去掉 `Index` 再加 `Doc`，不能得到 `DocxBKBase`）。修复只改 key 名，不改该行其他字段。修复点记入修正点表格。
- **重复行检测**：同一大版本段内、同一区（Index 区或 Doc 区）中，同一个 key 出现 2 次及以上即为「重复行」，命中后按异常点「重复行」逐条输出（行号取重复出现的行，异常原因说明该 key 在同一区重复出现）。跨版本段出现相同 key 属正常（各版本段都有同类导航项），不算重复行。重复行不自动删除，只报异常，是否去重由用户决定。
- **Index/Doc 显示名一致性检查**：对 `config/master/language/ZH.yml`、`EN.yml` 的**每个大版本段**（覆盖全部蓝鲸版本，6.2/7.0/7.1/7.2/7.3 逐段检查）做同段配对：将 Index 区 `IndexXxx` 与 Doc 区 `DocXxx` 去掉板块前缀 `Index` / `Doc` 后得到核心名 `Xxx`，核心名相同（即同一索引）且非空（排除板块头 `Index:`、`Doc:` 行）时，比较两行数组第一列（显示名）；若逐字不一致，**按每一对 `IndexXxx` / `DocXxx` 合并为一条输出**，不拆成 A 行、B 行两条：行号列同时列出该配对的 Index 行与 Doc 行行号（升序，如 `54, 65`），路径列填 `IndexXxx/DocXxx`，异常点列填「Index与Doc显示名不一致」，异常原因列写明两侧显示名（如 `Index 显示名「SaaS场景层」与 Doc 显示名「SAAS场景层」不一致`）。只报异常，不自动修复、不增删行、不改任何行内容；跨版本段不配对。
- **template 板块前缀自动纠正**：先检查并纠正 `config/master/template.yml` 自身——`{{ Index }}` 行至 `{{ Doc }}` 行之前为 Index 板块，其下所有 `{{ Xxx }}` 占位符必须以 `Index` 开头；`{{ Doc }}` 行之后为 Doc 板块，其下所有 `{{ Xxx }}` 占位符必须以 `Doc` 开头。发现前缀写错时自动纠正：去掉错误前缀（`Index`、`Doc` 或其错拼）再加本板块正确前缀，如 Doc 板块内 `{{ IndexBKMS }}`→`{{ DocBKMS }}`、Index 板块内 `{{ DocXxx }}`→`{{ IndexXxx }}`；只改占位符名，不改该行其他字段，不增删任何行，记入修正点表格（文件列取 `config/master/template.yml`）。纠正 template 后，再以纠正后的 template 为基准执行下述「template key 对齐检查与大小写修复」，去核对并修复 ZH/EN.yml。
- **template key 对齐检查与大小写修复**：以纠正后的 `config/master/template.yml` 为基准，解析其中 `{{ Index }}` 及其下所有 `{{ IndexXxx }}` 为 Index 区合法 key 集合、`{{ Doc }}` 及其下所有 `{{ DocXxx }}` 为 Doc 区合法 key 集合，集合去重，**区分大小写**。对 ZH.yml、EN.yml 每个大版本段逐行检查：Index 区 key 必须属于 Index 区合法集合、Doc 区 key 必须属于 Doc 区合法集合。若某 key 不在所属区合法集合中，但忽略大小写后能唯一匹配到同区合法集合中的某个 key（即仅大小写写错，如 `DocBkAidev`→`DocBKAIDev`、`IndexBkAidev`→`IndexBKAIDev`），则自动修复为该合法 key 的准确大小写（只改 key 名，不改该行其他字段），记入修正点表格；若忽略大小写后仍无法唯一匹配同区合法 key（即 ZH/EN.yml 存在而 template.yml 不存在该 key），按异常点「ZH/EN配置与template配置不匹配」逐条输出（行号取 ZH.yml/EN.yml 行号，路径列填该 key 名，异常原因说明该 key 在所属区的 template.yml 合法 key 集合中不存在）。**不增删 `config/master/template.yml`、`config/master/language/ZH.yml`、`config/master/language/EN.yml` 这三个文件的任何行**，只做大小写等写错 key 的原地修复。
- **YML 语法性错误检测与自动修复**：对 `config/master/language/ZH.yml`、`config/master/language/EN.yml`、`config/master/template.yml`、`config/master/version-map.yml` 检测会导致 YML 解析失败或不合规的语法性错误，包括 Tab 缩进（YAML 禁止用 Tab 缩进）、缩进层级错乱、值中含 `?` 等特殊字符未加引号（如含 `?` 的链接必须加引号）、引号/括号不配对、映射键值缺冒号或冒号后结构错误等；命中即自动修正为合法 YML 写法（Tab 改空格、补齐引号、修正缩进等），记入修正点表格。**仅语法性错误**：行尾空格、`{{ }}` 占位符内多余空格等不影响 YML 解析的风格不动；`template.yml` 的 `{% ... %}`、`{{ ... }}` 为模板标记，校验时须豁免、不得误判为语法错误；**为修复格式/语法性错误可增删行**（如补齐缺失的括号/引号、`-` 列表项标记、删除多余空行等），但只限格式性修复，不改任何其他内容。
- **按 template.yml 顺序重排行序**：以 `config/master/template.yml` 中所有 `{{ Xxx }}` 占位符自上而下首次出现的顺序（即树的前序，重复占位符取首次出现位置）为基准顺序——该顺序同时满足「每个拥有 children 的节点整体顺序与 template.yml 一致」及「每个 children 下的子节点顺序与 template.yml 一致」。`config/master/language/ZH.yml` 与 `config/master/language/EN.yml` **两者都要重排**，且**每个大版本段都要重排**（ZH、EN 各自有多少个版本段就逐段全排，不限于某一段）：将每个段内所有 `key: [...]` 行按此基准顺序重排：只移动整行，不改任何行内容（显示名、链接、描述、图片、`extra`、缩进、注释符一律不动），段内行数不变，不增删任何行；template.yml 有而该段没有的 key 忽略（不补行）；该段有而 template.yml 没有的 key（异常「ZH/EN配置与template配置不匹配」）保持相对顺序排在段尾、不删除。段外的段头、注释、空行、`title` 行位置不动。重排产生的行序变动记入修正点表格。
- **按 ZH 新顺序重排 version-map.yml 行序**：在 ZH.yml、EN.yml 均按 template.yml 重排完成后，以 `config/master/language/ZH.yml` 为顺序源，**每个大版本段都要重排**（version-map.yml 有多少个版本段就逐段全排，不遗漏任何一段）：严格取 `config/master/language/ZH.yml` **同版本段**（段号一一对应，不得跨段套用）**Index 区**（`Index:` 行之后至 `Doc:` 行之前）各行链接第二列的产品目录名（路径第一段）首次出现的顺序为基准，**不参考 Doc 区**（Doc 区所有目录均为 Index 区已有），重排 `config/master/version-map.yml` 对应段的产品 `key: 版本号` 行顺序：ZH 该段 Index 区引用的目录按首次出现顺序排在前面（仅保留 version-map.yml 中存在的 key），version-map.yml 有而 ZH 该段 Index 区未引用的 key 保持原有相对顺序排在段尾。只移动整行，不改任何行的 key、版本号、引号、缩进等内容，段内行数不变，不增删任何行；段头行不动。重排产生的行序变动记入修正点表格。
- **三方产品目录一致检查（双向）**：以 `config/master/version-map.yml` 各版本段为基准，与 `ZH.yml` / `EN.yml` 同版本段链接第二列的产品目录名（路径第一段）做**双向核对**，不做 alias、大小写、连字符变体归并；`http/https` 超链接、`null` 等非产品目录值跳过。先执行下述「配置路径产品目录名自动修复」，再核对以下两种不一致，均按异常点「@config/master/version-map.yml 和ZH/EN对不上」逐条输出：① **配置有而 version-map 无**——ZH.yml / EN.yml 该段链接第二列出现的产品目录名在 version-map 对应段无同名 key（行号取配置行，路径列填该目录名，异常原因说明配置引用了该目录但 version-map 对应段无同名 key）；② **version-map 有而配置无**——version-map 对应段某 key 在 ZH.yml / EN.yml 同段链接第二列均未出现（行号取该段段头行，路径列填该 key 名，异常原因说明 version-map 对应段有该 key 但配置未引用）。命中任一情形后该产品该行不再重复报路径类异常。**配置路径产品目录名自动修复**：配置路径产品目录名与 version-map 对应段 key 逐字不一致、但忽略大小写/拼写后能唯一对应到 version-map 对应段某 key（即仅大小写或拼写差异，如 `BKNetwork`→`BKnetwork`、`Nodeman`→`NodeMan`）时，以 `config/master/version-map.yml` 为准自动把配置路径（链接第二列第一段）修正为该 key，**记入修正点表格、不报异常**；Index/Doc 行同步，只改产品目录名、不增删行、不改该行其他字段。**实际目录侧提示**：version-map 对应段 key 在对应语言实际目录（`ZH.yml`→`ZH/`、`EN.yml`→`EN/`）下无同名实际产品目录时，才按异常点「产品目录不一致」报异常（异常原因说明该 key 在对应语言实际目录下无同名实际产品目录，对上了就不提示）；version-map 没有的实际目录一律忽略，不报多余目录。
- **路径校验**：按链接第二列第二段是否为版本号分流——非版本号的相对路径存在则不管、不存在列入异常（异常点「路径不存在」，异常原因说明该相对路径在对应语言目录下不存在）；超链接未违反规定则不管、违反列入异常（异常点「超链接不合规」，异常原因说明违反的具体规定，如含 `?` 的链接未加引号）。是版本号则按基准同步，同步后：version-map 有该 key、配置路径产品目录名与 key 一致，但实际路径不对（含版本目录不存在）→异常点「路径不存在」（异常原因说明实际路径/版本目录不存在）；版本目录存在但指定简介文件找不到→异常点「找不到简介文件」（异常原因说明版本目录存在但指定简介文件找不到）。校验基准为对应语言目录（`ZH.yml`→`ZH/`，`EN.yml`→`EN/`）；`null`、非路径值跳过。
- **EN「是否上传英文版」前置判断**（按大版本段单调性，仅作用于 EN 配置产品已存在于 version-map 且实际路径缺失的校验）：某产品在段 G「有英文文档」=`EN/产品名/version-map[G][产品]/` 目录（递归）下存在带索引条目的 SUMMARY.md（任意二级标题下有 `* [xxx](...)` / `- [xxx](...)`）。对缺失路径（段 G、产品 P）：若 P 在所有段都无英文文档→未上传→该产品所有缺失路径忽略、不输出；若存在更低段 H（H<G）使 P 在 H 段有英文文档→违反「低版本有则高版本必须有」→再按实际路径判定（版本目录不存在→「路径不存在」，版本目录在但指定简介文件找不到→「找不到简介文件」）；若只有更高段有英文文档（高版本有、低版本可无）→该缺失合法、忽略、不输出。配置产品不在 version-map、配置目录或实际产品目录名与 version-map key 不一致时不套用此前置判断。ZH 不做此判断。
- **只修正可确定的路径**：目标版本目录下存在更合适的简介页时，沿用原路径后半段或按同产品其他版本的命名推断；明显笔误（如 `.md.md`、`install-lesscod.md`）一并修正。
- **5 个文件全量覆盖到 prod-community**：把 `config/master` 下的 `co-map.yml`、`template.yml`、`version-map.yml`、`language/ZH.yml`、`language/EN.yml` 逐个全量覆盖到 `config/prod-community` 对应路径，覆盖后两者逐字节一致。
- **5 个文件之外一律不动**：第二步的范围严格等于上面 5 个文件，不做“目录对齐”。master 侧文件的任何增删改都不传导到 prod-community——master 删了 `version-map7-2.yml`、或新增 `version-map7-3.yml` 等，prod-community 一律不做删除或新增。prod-community 的 `version-map7-2.yml`、`language/ZH-7-2.yaml`、`language/EN-7-2.yaml` 及其他所有非清单文件全程跳过：不读取覆盖、不删除、不改动、不从 master 补齐。
- **失败项清单**：无法在对应语言目录找到文件且没有可靠替代的路径不强行猜测，保持链接不变；分 ZH/EN 逐条列出「行号 / 路径 / 异常点 / 异常原因」。

## 结构约束

- **增删行总则**：仅「修复格式/YML 语法性错误」时允许增删行（如补齐缺失的括号/引号、`-` 列表项标记、删除多余空行等）；除此之外的一切内容（版本号同步、路径修正、key 对齐与大小写修复、板块前缀纠正、显示名、描述、图片、`extra`、注释符等）一律不增删行、不动。行序仅在「按 template.yml 顺序重排行序」及「按 ZH 新顺序重排 version-map.yml 行序」时允许调整（只移动整行，不增删行、不改行内容、段内行数不变），其余一律不动。
- 版本同步只改链接第二列的路径文本；显示名、描述、图片、`extra`、缩进、注释符、行序一律不动（行序按「按 template.yml 顺序重排行序」单独调整）。
- template key 对齐修复只改 key 名的大小写/拼写；不增删 `config/master/template.yml`、`config/master/language/ZH.yml`、`config/master/language/EN.yml` 三个文件的任何行。
- YML 语法性错误修复只改导致解析失败的语法（Tab、缩进、引号、括号、`-` 列表项、多余空行等）；行尾空格与 `{{ }}` 占位符空白风格不动；为修复格式可增删行，但其他内容部分一律不动。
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
3. 全量检查路径：`ZH.yml` 用 `ZH/` 校验，`EN.yml` 用 `EN/` 校验；先按 version-map 做配置产品校验与三方产品目录一致检查，再按「只修正可确定的路径」规则处理，其余保留；另对各版本段做「Index/Doc 显示名一致性检查」（同段去掉前缀同名但数组第一列显示名不一致时报「Index与Doc显示名不一致」）。
3.4 先纠正 `config/master/template.yml` 自身 Doc/Index 板块前缀写错的占位符（如 Doc 板块的 `{{ IndexBKMS }}`→`{{ DocBKMS }}`），只改占位符名，不增删任何行。
3.5 以纠正后的 `config/master/template.yml` 为基准做 key 对齐检查与大小写修复：区分大小写核对各段 Index 区/Doc 区 key；仅大小写写错且同区唯一匹配的原地修复，ZH/EN 存在而 template 不存在的 key 报「ZH/EN配置与template配置不匹配」；不增删任何行。
3.6 对 ZH.yml、EN.yml、template.yml、version-map.yml 检测并自动修复 YML 语法性错误（Tab、缩进、特殊字符引号、括号、`-` 列表项、多余空行等），豁免 template.yml 的 `{% ... %}` / `{{ ... }}` 模板标记，保留行尾空格与占位符空白风格；为修复格式可增删行，其他内容不动。
3.7 以 `config/master/template.yml` 占位符自上而下首次出现的顺序为基准，对 ZH.yml、EN.yml **两者的每个版本段**重排 key 行行序（逐段全排），使每个拥有 children 的节点整体顺序与 template.yml 一致、每个 children 下顺序与 template.yml 一致；只移动整行，不增删行、不改行内容，段内行数不变，记入修正点表格。
3.8 以已按 template.yml 重排的 `config/master/language/ZH.yml` 为顺序源，**每个版本段都重排**：严格取 ZH.yml 同版本段（段号一一对应，不跨段套用）**Index 区**（`Index:` 行之后至 `Doc:` 行之前）链接第二列产品目录名首次出现顺序（不参考 Doc 区），重排 `config/master/version-map.yml` 对应段产品 key 行顺序；version-map.yml 有而 ZH 该段 Index 区未引用的 key 保持原相对顺序排在段尾；只移动整行、不增删行、不改行内容，段内行数不变，记入修正点表格。
4. 复核 master 两个同步文件及 version-map.yml：版本不一致数必须为 0，行数不变，ZH/EN 行序与 template.yml 一致，version-map.yml 段内行序与 ZH 同版本段 Index 区目录顺序一致。
5. 将 `config/master` 的 `co-map.yml`、`template.yml`、`version-map.yml`、`language/ZH.yml`、`language/EN.yml` 共 5 个文件逐个全量覆盖到 `config/prod-community` 对应路径，保持一模一样。**除此 5 个文件外，对 prod-community 不做任何操作**：不删除、不新增、不修改任何其他文件；master 侧删了 `version-map7-2.yml` 或新增 `version-map7-3.yml` 等都不跟随。
6. 复核：5 个同步文件与 master 逐字节一致；其余所有文件（含 `version-map7-2.yml`、`language/ZH-7-2.yaml`、`language/EN-7-2.yaml`）保持原样、未被改动或删除；按输出格式分 ZH/EN 列出异常。
7. 未经用户要求不提交 Git。

## 输出格式

- 严格按以下固定结构输出，带标签行：`修正点：`、`异常点：`、`ZH：`、`EN：`。
- `修正点：` 下输出修正点表格（版本号同步改动、配置产品目录名按 version-map.yml 自动修复、可确定笔误修正、key 前缀纠正、template 板块前缀纠正、template key 大小写修复、按 template.yml 顺序重排行序、按 ZH 新顺序重排 version-map.yml 行序等实际改写 master 文件的地方），四列：`文件` | `行号` | `原值(错误值)` | `新值`；文件取 `config/master/template.yml`、`config/master/language/ZH.yml`、`config/master/language/EN.yml` 或 `config/master/version-map.yml`；无修正点时不输出表格。
- `异常点：` 单独一行作为父标题，与其下的 `ZH：`、`EN：` 之间空一行分隔，体现 ZH/EN 均隶属于异常点；`ZH：`、`EN：` 两段之间也空一行。
- 每段只输出**四列表格**：`行号` | `路径` | `异常点` | `异常原因`。`异常点` 填简短类别（如 `产品目录不一致`、`@config/master/version-map.yml 和ZH/EN对不上`、`Index与Doc显示名不一致`），`异常原因` 解释该异常点的具体原因。
- 「Index与Doc显示名不一致」按每一对 `IndexXxx`/`DocXxx` 合并为一行：行号列写配对的 Index 行与 Doc 行两个行号（升序，如 `54, 65`），路径列填 `IndexXxx/DocXxx`（不附显示名括注），异常点列填 `Index与Doc显示名不一致`，异常原因列写明两侧显示名（如 `Index 显示名「SaaS场景层」与 Doc 显示名「SAAS场景层」不一致`）；绝不拆成「A 行不一致」「B 行不一致」两条。
- 异常表格按「路径」分组排序：相同路径的行连续放在一起，组内按行号升序（合并行号按最小行号），组间按该组最小行号升序（最小行号相同时按路径首次出现顺序）。特别是「Index与Doc显示名不一致」异常中跨版本段重复出现的同一路径（如 `IndexSaaSService/DocSaaSService` 在 L47、L132、L221、L308、L400），须连续排在一起，不按行号被其它路径插开。
- 不输出段、key、文件、历史说明、修正历史、举例；没有异常时该段写「无」。

## 异常点与异常原因

> 表格第三列为「异常点」（简短类别），第四列为「异常原因」（解释为什么命中该异常点）。以下列出各异常点及其对应异常原因写法。

- `产品目录不一致`：异常原因说明 version-map.yml 对应段 key 在对应语言实际目录（`ZH/` 或 `EN/`）下无同名实际产品目录（实际目录与 version-map.yml 对不上）；对上了不提示。配置链接产品目录名与 version-map key 仅大小写/拼写差异的按 version-map.yml 自动修复、不报此异常。
- `@config/master/version-map.yml 和ZH/EN对不上`：异常原因说明双向核对不一致的具体情形——① 配置有而 version-map 对应段无同名 key；② version-map 对应段有该 key 而配置该段未引用。仅大小写/拼写差异的先自动修复、不报此异常。
- `路径不存在`：异常原因说明实际路径不对（含版本目录不存在）；非版本号相对路径不存在也用此异常点。
- `找不到简介文件`：异常原因说明版本目录存在但指定简介文件找不到。
- `超链接不合规`：异常原因说明超链接违反 `ZH.yml` / `EN.yml` 规定（如含 `?` 的链接必须加引号）。
- `重复行`：异常原因说明同一大版本段内、同一区（Index 区或 Doc 区）中同一个 key 出现 2 次及以上。
- `ZH/EN配置与template配置不匹配`：异常原因说明 ZH.yml / EN.yml 中某 key 在所属区（Index 区或 Doc 区）的 `config/master/template.yml` 合法 key 集合中不存在（区分大小写，且忽略大小写后也无法唯一匹配同区合法 key）。
- `Index与Doc显示名不一致`：异常原因写明 Index 显示名与 Doc 显示名各是什么、逐字不一致（同一大版本段内，Index 区 `IndexXxx` 与 Doc 区 `DocXxx` 去掉板块前缀后核心名相同、但两行数组第一列显示名逐字不一致；排除 `Index:`、`Doc:` 板块头行；覆盖全部蓝鲸版本段）。按配对合并为一行，行号列同时列出两侧行号。

## 执行注意

- 同一产品的 Index 行与 Doc 行必须同步改，避免首页与文档页版本不一致。
- 链接第二列第二段是版本号时，先按 version-map 同步版本号，再按三方产品目录一致检查（双向）、路径校验判定；配置产品目录名与 version-map 对应段 key 仅大小写/拼写差异的按 version-map.yml 自动修复、不报异常；配置有而 version-map 无、或 version-map 有而配置无（双向核对不一致）用「@config/master/version-map.yml 和ZH/EN对不上」；version-map 对应段 key 在对应语言实际目录下无同名实际产品目录（实际目录与 version-map.yml 对不上）用「产品目录不一致」，对上了就不提示；EN 命中任一配置侧原因或实际产品目录名不一致时不套用「是否上传英文版」前置判断。
- 链接第二列第二段是非版本号相对路径时，只校验路径是否存在。
- 链接第二列第二段是超链接时，只校验是否符合 `ZH.yml` / `EN.yml` 规定。
- version-map 中没有的实际目录忽略；以 version-map 各段为基准与 ZH.yml / EN.yml 同段产品目录名双向核对：配置有而 version-map 无、或 version-map 有而配置无时输出「@config/master/version-map.yml 和ZH/EN对不上」；配置路径产品目录名与 version-map key 仅大小写/拼写差异的按 version-map.yml 自动修复、不报异常；version-map 对应段 key 在对应语言实际目录下无同名实际产品目录时输出「产品目录不一致」。
- 重复行只在按 ZH/EN 分段的异常四列表格中以「重复行」为异常点逐条输出，不单独提示用户；是否去重由用户决定。
- 先纠正 `config/master/template.yml` 自身 Doc/Index 板块前缀写错的占位符，再以纠正后的 template 为基准做 template key 对齐（区分大小写）：ZH/EN.yml 存在而 template.yml 不存在的 key 报「ZH/EN配置与template配置不匹配」，仅大小写写错且同区唯一匹配的原地修复，不增删任何行。

## 已知失败项

> 仅滚动保留最近 5 条执行记录：每次执行后写入新记录并删除更早条目；历史清单仅作存档，不参与任何检测/修复逻辑。新写入的异常表格统一采用四列表格（行号/路径/异常点/异常原因），「Index与Doc显示名不一致」按配对合并为一行并列出两侧行号；以下早期存档表格保留其原始格式，不作改动。

### 失败路径逐条清单（2026-12-31，执行 02）

无修正点。版本不一致 0、语法性错误 0、template 板块前缀问题 0、重复行 0、template key 对齐问题 0、配置目录名大小写/拼写差异 0、实际目录侧「产品目录不一致」0；ZH/EN 各版本段行序与 template.yml 一致，version-map.yml 各段行序与 ZH 同版本段 Index 区目录顺序一致；行数（ZH 447、EN 187、template 321、version-map 139）；5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动。异常 5 条（ZH 5、EN 0）。

ZH：

| 行号 | 路径 | 异常点 | 异常原因 |
| --- | --- | --- | --- |
| 438 | DeploymentGuides/7.3/maintenance.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 maintenance.md 找不到 |
| 439 | DeploymentGuides/7.3/install-bkce.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bkce.md 找不到 |
| 440 | DeploymentGuides/7.3/install-bcs.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bcs.md 找不到 |
| 441 | DeploymentGuides/7.3/install-co-suite.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-co-suite.md 找不到 |
| 442 | DeploymentGuides/7.3/install-bkaidev.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bkaidev.md 找不到 |

EN：无

### 失败路径逐条清单（2026-12-29，执行 02）

无修正点。版本不一致 0、语法性错误 0、template 板块前缀问题 0、重复行 0、template key 对齐问题 0、配置目录名大小写/拼写差异 0、实际目录侧「产品目录不一致」0；ZH/EN 各版本段行序与 template.yml 一致，version-map.yml 各段行序与 ZH 同版本段 Index 区目录顺序一致；行数（ZH 447、EN 187、template 321、version-map 139）；本次覆盖将 prod-community EN.yml 7.3 段 IndexITSM/DocITSM 显示名「ITSM」同步为 master 的「AITSM」；5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动。异常 5 条（ZH 5、EN 0）。

ZH：

| 行号 | 路径 | 异常点 | 异常原因 |
| --- | --- | --- | --- |
| 438 | DeploymentGuides/7.3/maintenance.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 maintenance.md 找不到 |
| 439 | DeploymentGuides/7.3/install-bkce.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bkce.md 找不到 |
| 440 | DeploymentGuides/7.3/install-bcs.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bcs.md 找不到 |
| 441 | DeploymentGuides/7.3/install-co-suite.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-co-suite.md 找不到 |
| 442 | DeploymentGuides/7.3/install-bkaidev.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bkaidev.md 找不到 |

EN：无

### 失败路径逐条清单（2026-12-29，执行 02）

无修正点。版本不一致 0、语法性错误 0、template 板块前缀问题 0、重复行 0、template key 对齐问题 0、配置目录名大小写/拼写差异 0、实际目录侧「产品目录不一致」0；ZH/EN 各版本段行序与 template.yml 一致，version-map.yml 各段行序与 ZH 同版本段 Index 区目录顺序一致；行数（ZH 447、EN 187、template 321、version-map 139）；本次覆盖将 prod-community EN.yml 的 DocQuickUse 显示名「Quickly use」同步为 master 的「Quick use」；5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动。异常 5 条（ZH 5、EN 0）。

ZH：

| 行号 | 路径 | 异常点 | 异常原因 |
| --- | --- | --- | --- |
| 438 | DeploymentGuides/7.3/maintenance.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 maintenance.md 找不到 |
| 439 | DeploymentGuides/7.3/install-bkce.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bkce.md 找不到 |
| 440 | DeploymentGuides/7.3/install-bcs.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bcs.md 找不到 |
| 441 | DeploymentGuides/7.3/install-co-suite.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-co-suite.md 找不到 |
| 442 | DeploymentGuides/7.3/install-bkaidev.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bkaidev.md 找不到 |

EN：无

### 失败路径逐条清单（2026-12-29，复核执行 02）

master ZH.yml 7.3 段 IndexDevelopGuide 显示名「开发南」已改回「开发指南」，显示名不一致清零；本次覆盖将 prod-community ZH.yml 的「开发南」同步为「开发指南」。无修正点。版本不一致 0、语法性错误 0、template 板块前缀问题 0、重复行 0、template key 对齐问题 0、配置目录名大小写/拼写差异 0、实际目录侧「产品目录不一致」0；ZH/EN 各版本段行序与 template.yml 一致，version-map.yml 各段行序与 ZH 同版本段 Index 区目录顺序一致；行数（ZH 447、EN 187、template 321、version-map 139）；5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动。异常 5 条（ZH 5、EN 0）。

ZH：

| 行号 | 路径 | 异常点 | 异常原因 |
| --- | --- | --- | --- |
| 438 | DeploymentGuides/7.3/maintenance.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 maintenance.md 找不到 |
| 439 | DeploymentGuides/7.3/install-bkce.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bkce.md 找不到 |
| 440 | DeploymentGuides/7.3/install-bcs.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bcs.md 找不到 |
| 441 | DeploymentGuides/7.3/install-co-suite.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-co-suite.md 找不到 |
| 442 | DeploymentGuides/7.3/install-bkaidev.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bkaidev.md 找不到 |

EN：无

### 失败路径逐条清单（2026-12-29，执行 02）

无修正点。版本不一致 0、语法性错误 0、template 板块前缀问题 0、重复行 0、template key 对齐问题 0、配置目录名大小写/拼写差异 0、实际目录侧「产品目录不一致」0；ZH/EN 各版本段行序与 template.yml 一致，version-map.yml 各段行序与 ZH 同版本段 Index 区目录顺序一致；行数（ZH 447、EN 187、template 321、version-map 139）；5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动。异常 6 条（ZH 6、EN 0）。

ZH：

| 行号 | 路径 | 异常点 | 异常原因 |
| --- | --- | --- | --- |
| 360, 434 | IndexDevelopGuide/DocDevelopGuide | Index与Doc显示名不一致 | Index 显示名「开发南」与 Doc 显示名「开发指南」不一致 |
| 438 | DeploymentGuides/7.3/maintenance.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 maintenance.md 找不到 |
| 439 | DeploymentGuides/7.3/install-bkce.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bkce.md 找不到 |
| 440 | DeploymentGuides/7.3/install-bcs.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bcs.md 找不到 |
| 441 | DeploymentGuides/7.3/install-co-suite.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-co-suite.md 找不到 |
| 442 | DeploymentGuides/7.3/install-bkaidev.md | 找不到简介文件 | 版本目录 ZH/DeploymentGuides/7.3/ 存在但指定简介文件 install-bkaidev.md 找不到 |

EN：无
