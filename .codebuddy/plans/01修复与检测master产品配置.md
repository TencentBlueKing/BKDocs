---
name: 01修复与检测master产品配置
overview: 当用户说“01同步”“01操作”或“帮我操作01同步”时执行两步：① 以 config/master/version-map.yml 为基准，同步 config/master/language/ZH.yml 与 EN.yml 各版本段链接的产品版本号，按语言校验并修正可确定的简介页路径；② 将 config/master 下的 co-map.yml、template.yml、version-map.yml、language/ZH.yml、language/EN.yml 共 5 个文件全量覆盖到 config/prod-community 对应文件，保持一模一样；prod-community 的 version-map7-2.yml、language/ZH-7-2.yaml、language/EN-7-2.yaml 这 3 个文件始终不动（即使 master 删除对应文件也不动）。异常检测以 version-map.yml 为准：实际目录侧以 version-map 为基准，version-map 没有的实际目录忽略；配置侧写了 version-map 没有的产品，仍按「该产品 @config/master/version-map.yml 不存在」报异常；配置目录与 version-map key 不一致按「产品目录不一致」报异常；version-map key、ZH/EN.yml 配置路径里的产品目录名、ZH/EN 实际产品目录名必须逐字一致。最后分 ZH/EN 输出三列表格（行号/路径/异常原因）。版本同步只改链接第二列，不增删行，不改显示名/描述/图片/extra/注释。另以 `config/master/template.yml` 为基准做 ZH/EN.yml 的 key 对齐检查与大小写修复（区分大小写，只修正仅大小写写错且同区唯一匹配的 key，不增删任何行；ZH/EN.yml 存在而 template.yml 不存在的 key 报异常「ZH/EN配置与template配置不匹配」）。另对 ZH.yml、EN.yml、template.yml、version-map.yml 检测并自动修复会导致 YML 解析失败的语法性错误（仅语法性错误，保留行尾空格与占位符空白风格；为修复格式/语法性错误可增删行，如补齐缺失的括号/引号/`-` 列表项、删除多余空行等，其他内容部分不动）。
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
    content: 按语言分别校验链接（ZH.yml→ZH/、EN.yml→EN/）；以 version-map.yml 为准做三方产品目录一致检查；只修正能明确对应的简介页与明显笔误；以 config/master/template.yml 为基准做 key 对齐检查与大小写修复
    status: pending
    dependencies:
      - sync-versions
  - id: mirror-prod
    content: 将 config/master 的 co-map.yml、template.yml、version-map.yml、language/ZH.yml、language/EN.yml 共 5 个文件全量覆盖到 config/prod-community 对应文件，保持一模一样；prod-community 的 version-map7-2.yml、language/ZH-7-2.yaml、language/EN-7-2.yaml 始终不动
    status: pending
    dependencies:
      - fix-paths
  - id: report
    content: 复核版本一致性、行数与字段未变、5 个同步文件与 master 逐字节相同、3 个保护文件未改动；分 ZH/EN 输出三列表格（行号/路径/异常原因），不输出额外说明文字
    status: pending
    dependencies:
      - mirror-prod
---

## 产品概述

维护蓝鲸文档中心中英文站的语言配置：先用 `config/master/version-map.yml` 把 master 下 `language/ZH.yml`、`language/EN.yml` 的产品版本号与简介页路径同步到位，再把 master 的 5 个指定配置文件全量覆盖到 prod-community 对应文件使其一模一样；prod-community 另有 3 个文件为独立资产，始终不动。

## 触发方式

- 用户说“操作01”“帮我操作01”“01同步”“01操作”或等价指令时，直接按本文件执行，不再询问流程细节。
- 版本同步基准：`config/master/version-map.yml`（只读）；同步目标：`config/master/language/ZH.yml`、`config/master/language/EN.yml`。
- 第二步（master → prod-community）：**只处理这 5 个文件**——`co-map.yml`、`template.yml`、`version-map.yml`、`language/ZH.yml`、`language/EN.yml`，全量覆盖保持一模一样。其余任何文件一律不碰。
- **除这 5 个文件外，master 侧文件的任何增加、删除、修改都不跟随**：master 删除了某个文件（如 `version-map7-2.yml`），或新增了某个文件（如 `version-map7-3.yml`），prod-community 都不做对应的删除或新增，完全不感知。
- prod-community 的 `version-map7-2.yml`、`language/ZH-7-2.yaml`、`language/EN-7-2.yaml` 及其他所有非覆盖清单文件，始终不动——不删除、不覆盖、不改、不从 master 补齐。
- 用户本次另行指定基准或目标时，以本次指令为准，其余规则不变。

## 核心功能

- **按大版本段同步版本号**：以基准文件为只读依据，把 master 的 ZH.yml / EN.yml 中 6.2/7.0/7.1/7.2/7.3 各段链接里的产品版本号，替换为基准同段同产品的取值；Index/Doc 行同步改。
- **key 前缀自动修复**：每个大版本段内，`Index:` 行之后到 `Doc:` 行之前为 Index 区，其下所有行 key 必须以 `Index` 开头；`Doc:` 行之后为 Doc 区，其下所有行 key 必须以 `Doc` 开头。发现前缀写错时自动修复：先去掉 key 开头的错误前缀（`Index` 或 `Doc` 或其错拼，如 `Inde`、`Indx`、`Docx`），再补上本区正确前缀。例：Index 区 `IndeBKAIDev`→`IndexBKAIDev`；Doc 区的 `IndexBKBase`→`DocBKBase`（须完整去掉 `Index` 再加 `Doc`，不能得到 `DocxBKBase`）。修复只改 key 名，不改该行其他字段。修复点记入修正点表格。
- **重复行检测**：同一大版本段内、同一区（Index 区或 Doc 区）中，同一个 key 出现 2 次及以上即为「重复行」，命中后按异常原因「重复行」逐条输出（行号取重复出现的行）。跨版本段出现相同 key 属正常（各版本段都有同类导航项），不算重复行。重复行不自动删除，只报异常，是否去重由用户决定。
- **template 板块前缀自动纠正**：先检查并纠正 `config/master/template.yml` 自身——`{{ Index }}` 行至 `{{ Doc }}` 行之前为 Index 板块，其下所有 `{{ Xxx }}` 占位符必须以 `Index` 开头；`{{ Doc }}` 行之后为 Doc 板块，其下所有 `{{ Xxx }}` 占位符必须以 `Doc` 开头。发现前缀写错时自动纠正：去掉错误前缀（`Index`、`Doc` 或其错拼）再加本板块正确前缀，如 Doc 板块内 `{{ IndexBKMS }}`→`{{ DocBKMS }}`、Index 板块内 `{{ DocXxx }}`→`{{ IndexXxx }}`；只改占位符名，不改该行其他字段，不增删任何行，记入修正点表格（文件列取 `config/master/template.yml`）。纠正 template 后，再以纠正后的 template 为基准执行下述「template key 对齐检查与大小写修复」，去核对并修复 ZH/EN.yml。
- **template key 对齐检查与大小写修复**：以纠正后的 `config/master/template.yml` 为基准，解析其中 `{{ Index }}` 及其下所有 `{{ IndexXxx }}` 为 Index 区合法 key 集合、`{{ Doc }}` 及其下所有 `{{ DocXxx }}` 为 Doc 区合法 key 集合，集合去重，**区分大小写**。对 ZH.yml、EN.yml 每个大版本段逐行检查：Index 区 key 必须属于 Index 区合法集合、Doc 区 key 必须属于 Doc 区合法集合。若某 key 不在所属区合法集合中，但忽略大小写后能唯一匹配到同区合法集合中的某个 key（即仅大小写写错，如 `DocBkAidev`→`DocBKAIDev`、`IndexBkAidev`→`IndexBKAIDev`），则自动修复为该合法 key 的准确大小写（只改 key 名，不改该行其他字段），记入修正点表格；若忽略大小写后仍无法唯一匹配同区合法 key（即 ZH/EN.yml 存在而 template.yml 不存在该 key），按异常原因「ZH/EN配置与template配置不匹配」逐条输出（行号取 ZH.yml/EN.yml 行号，路径列填该 key 名）。**不增删 `config/master/template.yml`、`config/master/language/ZH.yml`、`config/master/language/EN.yml` 这三个文件的任何行**，只做大小写等写错 key 的原地修复。
- **YML 语法性错误检测与自动修复**：对 `config/master/language/ZH.yml`、`config/master/language/EN.yml`、`config/master/template.yml`、`config/master/version-map.yml` 检测会导致 YML 解析失败或不合规的语法性错误，包括 Tab 缩进（YAML 禁止用 Tab 缩进）、缩进层级错乱、值中含 `?` 等特殊字符未加引号（如含 `?` 的链接必须加引号）、引号/括号不配对、映射键值缺冒号或冒号后结构错误等；命中即自动修正为合法 YML 写法（Tab 改空格、补齐引号、修正缩进等），记入修正点表格。**仅语法性错误**：行尾空格、`{{ }}` 占位符内多余空格等不影响 YML 解析的风格不动；`template.yml` 的 `{% ... %}`、`{{ ... }}` 为模板标记，校验时须豁免、不得误判为语法错误；**为修复格式/语法性错误可增删行**（如补齐缺失的括号/引号、`-` 列表项标记、删除多余空行等），但只限格式性修复，不改任何其他内容。
- **三方产品目录一致检查**：以 `config/master/version-map.yml` 各段 key 为准做三方核对：version-map key、`ZH.yml` / `EN.yml` 链接第二列中的产品目录名、`ZH/` / `EN/` 下的实际产品目录名必须逐字一致。配置路径写了 version-map 对应段没有的产品：异常原因「该产品 @config/master/version-map.yml 不存在」；配置路径产品目录名与 version-map 对应段 key 逐字不一致：异常原因「产品目录不一致」。命中任一配置侧原因后该产品该行不再重复报路径类异常。目录侧对比以 version-map 为基准：只检查 version-map key 是否有同名实际目录；version-map 没有的实际目录一律忽略，不报多余目录。不做 alias、大小写、连字符变体归并。
- **路径校验**：按链接第二列第二段是否为版本号分流——非版本号的相对路径存在则不管、不存在列入异常（原因「路径不存在」）；超链接未违反规定则不管、违反列入异常（原因「超链接不合规」）。是版本号则按基准同步，同步后：version-map 有该 key、配置路径产品目录名与 key 一致，但实际路径不对（含版本目录不存在）→异常原因「路径不存在」；版本目录存在但指定简介文件找不到→异常原因「找不到简介文件」。校验基准为对应语言目录（`ZH.yml`→`ZH/`，`EN.yml`→`EN/`）；`null`、非路径值跳过。
- **EN「是否上传英文版」前置判断**（按大版本段单调性，仅作用于 EN 配置产品已存在于 version-map 且实际路径缺失的校验）：某产品在段 G「有英文文档」=`EN/产品名/version-map[G][产品]/` 目录（递归）下存在带索引条目的 SUMMARY.md（任意二级标题下有 `* [xxx](...)` / `- [xxx](...)`）。对缺失路径（段 G、产品 P）：若 P 在所有段都无英文文档→未上传→该产品所有缺失路径忽略、不输出；若存在更低段 H（H<G）使 P 在 H 段有英文文档→违反「低版本有则高版本必须有」→再按实际路径判定（版本目录不存在→「路径不存在」，版本目录在但指定简介文件找不到→「找不到简介文件」）；若只有更高段有英文文档（高版本有、低版本可无）→该缺失合法、忽略、不输出。配置产品不在 version-map、配置目录或实际产品目录名与 version-map key 不一致时不套用此前置判断。ZH 不做此判断。
- **只修正可确定的路径**：目标版本目录下存在更合适的简介页时，沿用原路径后半段或按同产品其他版本的命名推断；明显笔误（如 `.md.md`、`install-lesscod.md`）一并修正。
- **5 个文件全量覆盖到 prod-community**：把 `config/master` 下的 `co-map.yml`、`template.yml`、`version-map.yml`、`language/ZH.yml`、`language/EN.yml` 逐个全量覆盖到 `config/prod-community` 对应路径，覆盖后两者逐字节一致。
- **5 个文件之外一律不动**：第二步的范围严格等于上面 5 个文件，不做“目录对齐”。master 侧文件的任何增删改都不传导到 prod-community——master 删了 `version-map7-2.yml`、或新增 `version-map7-3.yml` 等，prod-community 一律不做删除或新增。prod-community 的 `version-map7-2.yml`、`language/ZH-7-2.yaml`、`language/EN-7-2.yaml` 及其他所有非清单文件全程跳过：不读取覆盖、不删除、不改动、不从 master 补齐。
- **失败项清单**：无法在对应语言目录找到文件且没有可靠替代的路径不强行猜测，保持链接不变；分 ZH/EN 逐条列出「行号 / 路径 / 异常原因」。

## 结构约束

- **增删行总则**：仅「修复格式/YML 语法性错误」时允许增删行（如补齐缺失的括号/引号、`-` 列表项标记、删除多余空行等）；除此之外的一切内容（版本号同步、路径修正、key 对齐与大小写修复、板块前缀纠正、显示名、描述、图片、`extra`、注释符、行序等）一律不增删行、不动。
- 版本同步只改链接第二列的路径文本；显示名、描述、图片、`extra`、缩进、注释符、行序一律不动。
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
3. 全量检查路径：`ZH.yml` 用 `ZH/` 校验，`EN.yml` 用 `EN/` 校验；先按 version-map 做配置产品校验与三方产品目录一致检查，再按「只修正可确定的路径」规则处理，其余保留。
3.4 先纠正 `config/master/template.yml` 自身 Doc/Index 板块前缀写错的占位符（如 Doc 板块的 `{{ IndexBKMS }}`→`{{ DocBKMS }}`），只改占位符名，不增删任何行。
3.5 以纠正后的 `config/master/template.yml` 为基准做 key 对齐检查与大小写修复：区分大小写核对各段 Index 区/Doc 区 key；仅大小写写错且同区唯一匹配的原地修复，ZH/EN 存在而 template 不存在的 key 报「ZH/EN配置与template配置不匹配」；不增删任何行。
3.6 对 ZH.yml、EN.yml、template.yml、version-map.yml 检测并自动修复 YML 语法性错误（Tab、缩进、特殊字符引号、括号、`-` 列表项、多余空行等），豁免 template.yml 的 `{% ... %}` / `{{ ... }}` 模板标记，保留行尾空格与占位符空白风格；为修复格式可增删行，其他内容不动。
4. 复核 master 两个同步文件：版本不一致数必须为 0，行数不变。
5. 将 `config/master` 的 `co-map.yml`、`template.yml`、`version-map.yml`、`language/ZH.yml`、`language/EN.yml` 共 5 个文件逐个全量覆盖到 `config/prod-community` 对应路径，保持一模一样。**除此 5 个文件外，对 prod-community 不做任何操作**：不删除、不新增、不修改任何其他文件；master 侧删了 `version-map7-2.yml` 或新增 `version-map7-3.yml` 等都不跟随。
6. 复核：5 个同步文件与 master 逐字节一致；其余所有文件（含 `version-map7-2.yml`、`language/ZH-7-2.yaml`、`language/EN-7-2.yaml`）保持原样、未被改动或删除；按输出格式分 ZH/EN 列出异常。
7. 未经用户要求不提交 Git。

## 输出格式

- 严格按以下固定结构输出，带标签行：`修正点：`、`异常点：`、`ZH：`、`EN：`。
- `修正点：` 下输出修正点表格（版本号同步改动、可确定笔误修正、key 前缀纠正、template 板块前缀纠正、template key 大小写修复等实际改写 master 文件的地方），四列：`文件` | `行号` | `原值(错误值)` | `新值`；文件取 `config/master/template.yml`、`config/master/language/ZH.yml` 或 `config/master/language/EN.yml`；无修正点时不输出表格。
- `异常点：` 单独一行作为父标题，与其下的 `ZH：`、`EN：` 之间空一行分隔，体现 ZH/EN 均隶属于异常点；`ZH：`、`EN：` 两段之间也空一行。
- 每段只输出三列表格：`行号` | `路径` | `异常原因`。
- 不输出段、key、文件、历史说明、修正历史、举例；没有异常时该段写「无」。

## 异常原因

- `产品目录不一致`：version-map.yml 的 key 与 `ZH.yml` / `EN.yml` 链接第二列中的产品目录名逐字不一致。
- `该产品 @config/master/version-map.yml 不存在`：`ZH.yml` / `EN.yml` 链接第二列中的产品目录名不在 version-map 对应段 key 中。
- `路径不存在`：version-map 有对应 key，配置路径产品目录名与 key 一致，但实际路径不对（含版本目录不存在）；非版本号相对路径不存在也用此原因。
- `找不到简介文件`：版本目录存在但指定简介文件找不到。
- `超链接不合规`：超链接违反 `ZH.yml` / `EN.yml` 规定（含 `?` 的链接必须加引号）。
- `重复行`：同一大版本段内、同一区（Index 区或 Doc 区）中同一个 key 出现 2 次及以上。
- `ZH/EN配置与template配置不匹配`：ZH.yml / EN.yml 中某 key 在所属区（Index 区或 Doc 区）的 `config/master/template.yml` 合法 key 集合中不存在（区分大小写，且忽略大小写后也无法唯一匹配同区合法 key）。

## 执行注意

- 同一产品的 Index 行与 Doc 行必须同步改，避免首页与文档页版本不一致。
- 链接第二列第二段是版本号时，先按 version-map 同步版本号，再按配置产品是否在 version-map、三方产品目录一致检查、路径校验判定；配置产品不在 version-map 用「该产品 @config/master/version-map.yml 不存在」，配置目录与 version-map key 不一致用「产品目录不一致」，EN 命中任一配置侧原因或实际产品目录名不一致时不套用「是否上传英文版」前置判断。
- 链接第二列第二段是非版本号相对路径时，只校验路径是否存在。
- 链接第二列第二段是超链接时，只校验是否符合 `ZH.yml` / `EN.yml` 规定。
- version-map 中没有的实际目录忽略；但 `ZH.yml` / `EN.yml` 配置了 version-map 没有的产品，或配置目录与 version-map key 不一致时，必须输出对应异常原因。
- 重复行只在按 ZH/EN 分段的异常三列表格中以「重复行」原因逐条输出，不单独提示用户；是否去重由用户决定。
- 先纠正 `config/master/template.yml` 自身 Doc/Index 板块前缀写错的占位符，再以纠正后的 template 为基准做 template key 对齐（区分大小写）：ZH/EN.yml 存在而 template.yml 不存在的 key 报「ZH/EN配置与template配置不匹配」，仅大小写写错且同区唯一匹配的原地修复，不增删任何行。

## 已知失败项

### 失败路径逐条清单（2026-12-23，version-map 7.2 段 Monitor 改回 3.9、7.3 段改为 3.12 后执行）

修正点 8 处（版本同步）：7.2 段 `Monitor/3.12/` → `Monitor/3.9/`，7.3 段 `Monitor/3.9/` → `Monitor/3.12/`。ZH L285 `IndexMonitor`、L312 `DocMonitor`（7.2 段），L374 `IndexMonitor`、L404 `DocMonitor`（7.3 段）；EN L25 `IndexMonitor`、L52 `DocMonitor`（7.2 段），L114 `IndexMonitor`、L144 `DocMonitor`（7.3 段）。5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动；行数不变（ZH 445、EN 185、template 317、version-map 153）；语法性错误 0。

| 文件 | 行号 | 原值(错误值) | 新值 |
| --- | --- | --- | --- |
| config/master/language/ZH.yml | 285 | Monitor/3.12/UserGuide/Overview/README.md | Monitor/3.9/UserGuide/Overview/README.md |
| config/master/language/ZH.yml | 312 | Monitor/3.12/UserGuide/Overview/README.md | Monitor/3.9/UserGuide/Overview/README.md |
| config/master/language/ZH.yml | 374 | Monitor/3.9/UserGuide/Overview/README.md | Monitor/3.12/UserGuide/Overview/README.md |
| config/master/language/ZH.yml | 404 | Monitor/3.9/UserGuide/Overview/README.md | Monitor/3.12/UserGuide/Overview/README.md |
| config/master/language/EN.yml | 25 | Monitor/3.12/UserGuide/Overview/README.md | Monitor/3.9/UserGuide/Overview/README.md |
| config/master/language/EN.yml | 52 | Monitor/3.12/UserGuide/Overview/README.md | Monitor/3.9/UserGuide/Overview/README.md |
| config/master/language/EN.yml | 114 | Monitor/3.9/UserGuide/Overview/README.md | Monitor/3.12/UserGuide/Overview/README.md |
| config/master/language/EN.yml | 144 | Monitor/3.9/UserGuide/Overview/README.md | Monitor/3.12/UserGuide/Overview/README.md |

ZH：无

EN：无

### 失败路径逐条清单（2026-12-23，version-map 7.2 段 Monitor 改为 3.12 后执行）

修正点 4 处（版本同步）：7.2 段 `Monitor/3.9/` → `Monitor/3.12/`（`ZH/Monitor/3.12/` 已建立且含对应简介页），ZH L285 `IndexMonitor`、L312 `DocMonitor`，EN L25 `IndexMonitor`、L52 `DocMonitor`。5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动；行数不变（ZH 445、EN 185、template 317、version-map 153）；语法性错误 0。

| 文件 | 行号 | 原值(错误值) | 新值 |
| --- | --- | --- | --- |
| config/master/language/ZH.yml | 285 | Monitor/3.9/UserGuide/Overview/README.md | Monitor/3.12/UserGuide/Overview/README.md |
| config/master/language/ZH.yml | 312 | Monitor/3.9/UserGuide/Overview/README.md | Monitor/3.12/UserGuide/Overview/README.md |
| config/master/language/EN.yml | 25 | Monitor/3.9/UserGuide/Overview/README.md | Monitor/3.12/UserGuide/Overview/README.md |
| config/master/language/EN.yml | 52 | Monitor/3.9/UserGuide/Overview/README.md | Monitor/3.12/UserGuide/Overview/README.md |

ZH：无

EN：无

### 失败路径逐条清单（2026-12-23，version-map 7.2 段 DevelopGuide 改为 7.2 后执行）

修正点 4 处（版本同步）：7.2 段 `DevelopGuide/7.3/` → `DevelopGuide/7.2/`，ZH L271 `IndexDevelopGuide`、L340 `DocErrorCode`，EN L11 `IndexDevelopGuide`、L80 `DocErrorCode`。5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动；行数不变（ZH 445、EN 185、template 317、version-map 153）；语法性错误 0。

| 文件 | 行号 | 原值(错误值) | 新值 |
| --- | --- | --- | --- |
| config/master/language/ZH.yml | 271 | DevelopGuide/7.3/DevelopGuide.md | DevelopGuide/7.2/DevelopGuide.md |
| config/master/language/ZH.yml | 340 | DevelopGuide/7.3/ErrorCodeIndex.md | DevelopGuide/7.2/ErrorCodeIndex.md |
| config/master/language/EN.yml | 11 | DevelopGuide/7.3/DevelopGuide.md | DevelopGuide/7.2/DevelopGuide.md |
| config/master/language/EN.yml | 80 | DevelopGuide/7.3/ErrorCodeIndex.md | DevelopGuide/7.2/ErrorCodeIndex.md |

ZH：无

EN：无

### 失败路径逐条清单（2026-12-23，增删行总则补充后执行）

修正点 3 处：`config/master/template.yml` L57/L62/L155 删除列表项间多余空行（格式修复，按「增删行总则」允许增删行）。修复后 template.yml 317 行、无空行、列表缩进结构合法；5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动；语法性错误 0。

| 文件 | 行号 | 原值(错误值) | 新值 |
| --- | --- | --- | --- |
| config/master/template.yml | 57 | 列表项间多余空行 | 删除 |
| config/master/template.yml | 62 | 列表项间多余空行 | 删除 |
| config/master/template.yml | 155 | 列表项间多余空行 | 删除 |

ZH：无

EN：无

### 失败路径逐条清单（2026-12-23，template.yml 缩进层级错乱修复后执行）

修正点 6 处：`config/master/template.yml` L63/L98/L115/L189/L206/L208 的 `- ` 列表项缩进层级错乱（14/16/24/26 空格 → 12 空格，YML 语法性错误，不增删行）。修复后模板列表缩进结构合法、占位符集合与 HEAD 一致；5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动；行数不变（ZH 445、EN 185、template 320、version-map 153）；语法性错误 0。

| 文件 | 行号 | 原值(错误值) | 新值 |
| --- | --- | --- | --- |
| config/master/template.yml | 63 | 14 空格缩进 `- ` | 12 空格缩进 `- ` |
| config/master/template.yml | 98 | 16 空格缩进 `- ` | 12 空格缩进 `- ` |
| config/master/template.yml | 115 | 24 空格缩进 `- ` | 12 空格缩进 `- ` |
| config/master/template.yml | 189 | 26 空格缩进 `-` | 12 空格缩进 `-` |
| config/master/template.yml | 206 | 26 空格缩进 `- ` | 12 空格缩进 `- ` |
| config/master/template.yml | 208 | 26 空格缩进 `- ` | 12 空格缩进 `- ` |

ZH：无

EN：无

### 失败路径逐条清单（2026-12-23，version-map 7.2 段删除 BKAIDev/BKFara/BKMS 后执行）

无修正点；5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动；行数不变（ZH 445、EN 187、template 317、version-map 153）；语法性错误 0。

ZH：无

EN：

| 行号 | 路径 | 异常原因 |
| --- | --- | --- |
| 56 | BKAIDev/1.0/UserGuide/Introduce/README.md | 该产品 @config/master/version-map.yml 不存在 |
| 57 | BKFara/1.0/UserGuide/Introduce/README.md | 该产品 @config/master/version-map.yml 不存在 |

### 失败路径逐条清单（2026-12-23，新增 template 板块前缀自动纠正后执行）

修正点 1 处：`config/master/template.yml` L158 Doc 板块 `{{ IndexBKMS }}` → `{{ DocBKMS }}`（板块前缀写错自动纠正，不增删行）。纠正后以 template 为基准核对，master ZH/EN 及三环境 ZH/EN 的 key 全部匹配，`DocBKMS` 异常消除。5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动；行数不变。

ZH：无

EN：无

### 失败路径逐条清单（2026-12-23，再次执行 01）

用户已删除 `config/master/language/ZH.yml` 原 L164 的 `DocKeSBead` 行（上条 template 不匹配异常项），master ZH.yml 现 445 行、EN.yml 187 行；5 个覆盖文件已重新全量覆盖到 prod-community，逐字节一致；保护文件未动；无修正点、无异常。

ZH：无

EN：无

### 失败路径逐条清单（2026-12-23，执行 01 检测与修复）

修正点 4 处：`config/master/template.yml` L158 `{{ DoBKMS }}` → `{{ DocBKMS }}`（template 板块前缀纠正）；`config/master/language/ZH.yml` L412 `IndexBKFara` → `DocBKFara`、L433 `IndexCIPlan` → `DocCIPlan`（key 前缀纠正）、L420 `CMDB/3.15/UserGuide/Introdue/Overview.md` → `CMDB/3.15/UserGuide/Introduce/Overview.md`（可确定笔误修正）。5 个覆盖文件已全量覆盖到 prod-community，逐字节一致；保护文件未动；行数不变（ZH 447、EN 187、template 317、version-map 156）；语法性错误 0。

ZH：

| 行号 | 路径 | 异常原因 |
| --- | --- | --- |
| 396 | IndexDevops | 重复行 |
| 396 | BKData/3.0/UserGuide/Introduce/README.md | 该产品 @config/master/version-map.yml 不存在 |
| 397 | IndexDevop | ZH/EN配置与template配置不匹配 |
| 397 | BKData/3.0/UserGuide/Introduce/README.md | 该产品 @config/master/version-map.yml 不存在 |

EN：无

### 失败路径逐条清单（2026-12-23，新增 template key 对齐规则后执行）

修正点 1 处：`config/master/language/EN.yml` L56 `DocBkAidev` → `DocBKAIDev`（template key 大小写修复）。5 个覆盖文件已重新同步到 prod-community，逐字节一致；保护文件未动；行数不变。

ZH：

| 行号 | 路径 | 异常原因 |
| --- | --- | --- |
| 164 | DocKeSBead | ZH/EN配置与template配置不匹配 |

EN：无
