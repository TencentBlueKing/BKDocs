---
name: 分析 version-map 未被任何蓝鲸版本使用的产品版本
overview: 读取 config/version-map.yml，将 6.2/7.0/7.1/7.2/7.3 各段引用的产品版本视为“已用”，逐个对照 ZH/ 与 EN/ 产品目录下的版本子目录，列出目录存在但未被任何蓝鲸版本使用的产品版本，按产品输出表格，并将结论记入长期记忆。
todos:
  - id: parse-map
    content: 读取并解析 version-map.yml，构建「蓝鲸版本 → 产品 → 版本号」映射，汇总每个产品的已用版本集合
    status: completed
  - id: scan-dirs
    content: 扫描 ZH/ 与 EN/ 各产品目录的数字版本子目录，处理 YAML key 与目录名不一致的情况（BK-Base↔BKBase 等）
    status: completed
    dependencies:
      - parse-map
  - id: diff-versions
    content: 计算差集：目录版本 - 已用版本 = 未使用版本；已用版本 - 目录版本 = 反向不一致
    status: completed
    dependencies:
      - scan-dirs
  - id: report-tables
    content: 输出 ZH 主表、EN 主表（同结构）、未出现在映射中的产品表，以及反向不一致清单
    status: completed
    dependencies:
      - diff-versions
  - id: persist
    content: 将分析结论写入长期记忆，清理临时分析脚本
    status: completed
    dependencies:
      - report-tables
---

## 产品概述

核对文档中心的版本映射配置与实际文档目录是否一致：找出那些在文档目录中存在、但没有任何蓝鲸版本（6.2/7.0/7.1/7.2/7.3）引用的产品版本，便于后续确认是冗余目录还是漏配的版本。

## 核心功能

- **解析版本映射**：以 `config/version-map.yml` 为唯一基准，逐段读取 5 个蓝鲸版本下的产品→版本号取值，去除引号后汇总为每个产品的“已用版本集合”。
- **扫描实际目录**：遍历 `ZH/<产品>/`、`EN/<产品>/` 下的直接子目录，仅把形如 `3.10`、`1.0` 的纯数字点分目录视为版本目录，忽略 `ErrorCode`、`ReleaseNotes`、`downloads` 等非版本目录。
- **双向差集**：正向输出“目录中有、映射里没用”的未使用版本；反向输出“映射里配了、目录里没有”的缺目录版本，作为数据不一致提示。
- **分语言出表**：ZH、EN 各输出一张结构一致的四列表（产品 / 目录中的版本 / version-map 已用版本 / 未被任何蓝鲸版本使用），另附未配置产品的补充表。
- **结果持久化**：结论写入长期记忆（`version-map.yml 未使用产品版本分析结论`），本计划归档供复盘。

## 技术栈

- Python 3.6.8 临时脚本：正则解析 YAML 文本（无需 PyYAML）、`os.listdir` 扫描目录、按数字元组排序版本号。
- 文件工具：`read_file` / `list_dir` / `write_to_file` / `delete_file`。
- `update_memory`：保存分析结论供后续会话直接复用。

## 实现方式

策略：先把 YAML 中每个产品的所有取值收成集合，再以产品为单位与目录版本集合做差集；产品名与目录名不一致时，用“去连字符”规则映射（`BK-Base` → `BKBase`，EN 下则直接用 `BK-Base`）。

关键决策：

- 只比较平台上已有目录的产品；YAML 中配置了但完全没有目录的产品单独标注。
- 版本号统一去引号、按数值排序；`7.10` 这类多位数字按数字元组排序，不做字符串排序。
- 不把 `FAQs`、`FTA`、`GSEKit` 这类“目录中存在但 YAML 未配置”的产品排除：它们的全部版本天然属于“未被任何蓝鲸版本使用”，单列补充表。
- EN 表沿用 ZH 表结构；EN 中大量产品缺少配置引用的版本目录（尤其 7.3 的 8.0 系列），单独以反向不一致清单呈现，避免与真正的“未使用版本”混淆。
- 分析脚本为一次性用途，取数完成后删除，不留在 `script/` 目录。

## 目录结构

- `config/version-map.yml`：[参考/只读] 版本基准，包含 5 个蓝鲸版本段、39 个产品键。
- `ZH/`、[只读] 中文文档目录，各产品下的数字版本子目录为对比基准。
- `EN/`：[只读] 英文文档目录，结构与 ZH 不完全一致，单独统计。
- `.codebuddy/plans/`：[归档] 本计划文件。

## 执行注意（结论摘要）

- ZH 共 20 个配置内产品存在未使用版本，典型如 `CMDB 3.9/3.14`、`APIGateway 1.13~1.24`、`BCS 6.0/6.1`、`Devops 6.0`、`SOPS 3.6`、`VersionLog 6.0/6.1`；另有 `FAQs 6.0/6.1`、`FTA 5.2`、`GSEKit 1.0` 完全未出现在映射中。
- EN 仅 5 个产品有未使用版本：`AITSM 1.0`、`APIGateway 1.13~1.24`、`BSCP 1.29`、`CMDB 3.14`、`PaaS 1.7`；EN 的 `FAQs`、`FTA` 无版本子目录。
- 反向不一致在 EN 更普遍：`Devops/DBM/LogSearch/Monitor` 的 `8.0` 等版本在 EN 无对应目录，ZH 也有同类情况。
- 产品名映射：`BK-Base` 在 ZH 对应目录 `BKBase`，在 EN 对应目录 `BK-Base`；`NodeMgr` 与 `NodeMan` 为不同产品。

## Agent Extensions

### Memory

- **用途**：保存“未被任何蓝鲸版本使用的产品版本”分析结论（知识 ID 88494936），后续同类问题无需重新扫描目录。
- **Expected outcome**：用户再问版本使用情况时，可直接给出 ZH/EN 差异与未使用版本清单。
