## 自定义函数

「自定义函数」用于把可复用的业务处理逻辑封装为 SQL 函数。函数上线后，可在 Dataflow 的实时 SQL 中调用，用于字段标准化、脱敏、解析、聚合或一行展开多行等场景。

进入平台后，点击顶部导航栏的 **`任务`**，再点击左侧的 **`自定义函数`**。

### 查看函数列表

![自定义函数列表](../media/Task-custom-function-01-list.png)

列表支持按函数名称搜索，并可通过分类、状态和标签筛选。主要字段包括：

| 字段 | 说明 |
| --- | --- |
| 函数名称／别名 | SQL 中使用的函数标识及面向用户显示的名称 |
| 函数类型 | UDF、UDAF 或 UDTF |
| 分类／标签 | 函数用途和管理标签 |
| 状态 | 已上线或未上线 |
| 开发语言 | Python 或 Java |
| 版本 | 当前函数版本 |
| 关联任务 | 引用该函数的 Dataflow 数量或入口 |
| 创建／更新信息 | 创建人、创建时间和最近更新时间 |

已上线函数可以被任务引用；未上线函数只保留定义，不能作为稳定的生产依赖。修改函数前，应先查看关联任务和引用版本。

### 选择函数类型

点击 **`+ 函数`** 后，向导分为“基础信息 & 定义”“调试函数”“完成”3 步。

![新建函数与函数类型](../media/Task-custom-function-02-create-form.png)

平台提供 3 种函数类型：

| 类型 | 输入输出关系 | 适用场景 |
| --- | --- | --- |
| UDF（逐行处理） | `[A] → [B]`，一进一出 | 对每行数据进行转换或计算，例如手机号脱敏、从 JSON 中提取字段 |
| UDAF（聚合计算） | `[A, A, A...] → [B]`，多进一出 | 汇总多行数据，例如计算出现次数最多的标签 TOP 5 |
| UDTF（一行展多行） | `[A] → [B, B, B...]`，一进多出 | 把单行数据拆成多行，例如拆分逗号分隔的字符串 |

函数类型决定了代码接口和 SQL 调用方式，创建后不应通过修改代码强行改变输入输出关系。需要另一种处理模式时，应新建对应类型的函数。

### 填写基础信息

基础信息用于确定函数的标识、用途和 SQL 使用说明。

| 配置项 | 说明 |
| --- | --- |
| 函数名称 | 平台自动添加 `udf_` 前缀；名称应稳定、可读，避免包含短期环境信息 |
| 函数别名 | 面向用户显示的名称 |
| 所属分类 | 用于按业务用途筛选，例如文本处理、安全与隐私 |
| 标签 | 用于更细粒度的检索和治理 |
| 功能说明 | 说明函数做什么、输入是什么、用于什么场景 |
| 使用示例 | 必须包含当前函数名称的 SQL 示例 |
| 返回示例 | 展示典型返回值，帮助使用者理解结果格式 |

![完整的函数基础信息](../media/Task-custom-function-11-filled-definition.png)

使用示例应覆盖真实的参数顺序和数据类型。对于脱敏、加解密或解析类函数，还应在说明中写清空值、非法输入和异常值的处理方式。

### 定义输入与输出

「函数定义」中可配置一个或多个输入参数，以及函数的返回类型。

![输入输出与函数代码](../media/Task-custom-function-07-parameters-code.png)

每个输入参数包含：

- **参数名称**：与代码中的方法参数一一对应；

- **数据类型**：页面可选类型包括 `string`、`int`、`long`、`double`、`float` 等；

- **用途说明**：说明参数含义、格式和可接受的取值。

返回类型必须与代码实际返回值一致。参数数量、类型和顺序发生变化时，代码与所有调用 SQL 都要同步调整，否则调试或任务运行会失败。

### 编写函数逻辑

处理逻辑支持 **`代码模式`** 和 **`AI Agent 模式`**。代码模式支持 **Python（3.6.9）** 和 **Java（JDK 1.8）** 两种开发语言。

选择函数类型并配置输入输出参数后，页面会自动生成对应的代码框架。使用 AI Agent 模式时，也应逐项核对生成的参数、返回类型、异常处理和依赖包，最终以调试结果为准。

### 各类函数开发指南

#### 通用开发规范与类型映射

开发前请遵循以下规范，避免编译、校验或运行失败：

- **运行环境版本**：Java 为 **JDK 1.8**，Python 为 **3.6.9**。
- **函数与类命名**：
  - 函数名称由平台自动添加 `udf_` 前缀，总长度为 5~80 个字符，仅允许小写英文字母、数字和单下划线（禁止连续下划线或以下划线结尾）。
  - Java 类名须为函数名对应的帕斯卡命名（例如函数名 `udf_concat_str` 对应类名 `UdfConcatStr`），且不要修改默认生成的 `package com.tencent.bk.base.dataflow.udf.functions;`、父类继承关系、默认 `import` 和入口方法名。
- **签名一致性**：代码中的输入参数个数、类型、顺序以及返回值类型，必须与页面配置保持一致。
- **数据类型映射**：

| 页面配置类型 | Java 入参类型 | Java 返回类型 | Python 类型 |
| --- | --- | --- | --- |
| `string` | `String` | `String` | `str` |
| `int` | `int` | `Integer` | `int` |
| `long` | `long` | `Long` | `int` |
| `float` | `float` | `Float` | `float` |
| `double` | `double` | `Double` | `float` |

- **安全校验约束**：
  - **Python**：调试前会进行语法与 AST 静态检查。代码必须包含对应函数类型的入口方法，不支持无模块名的相对导入，且禁止导入平台沙箱禁用列表中的高危模块（如 `os` 等）。
  - **Java**：调试前会在 `JavaSecurityManager` 沙箱中试运行校验，禁止文件系统读写、网络访问、进程执行等受限系统调用。
- **性能选型建议**：底层计算引擎基于 JVM 运行，Python 函数通过 JEP 跨语言执行存在额外调用开销。对吞吐量和延迟要求较高的实时计算场景，建议优先使用 Java 开发。

#### UDF（标量函数）

UDF（User-Defined Scalar Functions）将零个、一个或多个标量值映射为一个新的标量值（一进一出）。

**Java 开发**

继承 `AbstractUdf` 并实现 `call` 方法，返回值类型使用对应的装箱类型（如 `String`、`Integer`、`Long`、`Float`、`Double`）。以下示例实现两个字符串拼接（输入：`string`、`string`；输出：`string`）：

```java
package com.tencent.bk.base.dataflow.udf.functions;

import com.tencent.bk.base.dataflow.core.function.base.udf.AbstractUdf;

public class UdfConcatStr extends AbstractUdf {

  public String call(String a, String b) {
    if (a == null && b == null) {
      return null;
    }
    return (a == null ? "" : a) + (b == null ? "" : b);
  }
}
```

**Python 开发**

必须实现 `call` 方法，不能修改方法名。以下示例实现相同逻辑（输入：`string`、`string`；输出：`string`）：

```python
# -*- coding: utf-8 -*-
def call(a, b):
    if a is None and b is None:
        return None
    return ("" if a is None else str(a)) + ("" if b is None else str(b))
```

**SQL 调用示例**

```sql
SELECT
  udf_concat_str(field_a, field_b) AS merged_str
FROM <source_table>
```

#### UDTF（表函数）

UDTF（User-Defined Table Functions）将零个、一个或多个标量值作为输入，返回包含一列或多列、一行或多行的数据（一进多出）。

**Java 开发**

继承 `AbstractUdtf` 并实现 `public void call(...)` 方法，通过父类提供的 `collect(Object[] row)` 输出每一行结果。`Object[]` 的长度、元素顺序与类型必须与页面配置的返回参数列表一致。以下示例按指定分隔符拆分字符串，输出拆分后的字符串及其长度（输入：`string`、`string`；输出：`string`、`int`）：

```java
package com.tencent.bk.base.dataflow.udf.functions;

import com.tencent.bk.base.dataflow.core.function.base.udtf.AbstractUdtf;

public class UdfSplitStr extends AbstractUdtf {

  public void call(String str, String separator) {
    if (str == null || separator == null || separator.isEmpty()) {
      return;
    }
    for (String item : str.split(separator)) {
      Object[] row = new Object[2];
      row[0] = item;
      row[1] = item.length();
      collect(row);
    }
  }
}
```

**Python 开发**

需保留代码框架生成的 `_result_rows`、`collect(row)` 与 `get_result()` 方法，并在 `call(...)` 中调用 `collect(row)` 收集每行结果。传给 `collect` 的 `row` 必须是包含单行各列值的 `list` 或 `tuple`，元素个数、顺序与返回类型配置一致；`get_result()` 用于向引擎返回并清空当次结果，请勿删除或改名。以下示例实现相同逻辑（输入：`string`、`string`；输出：`string`、`int`）：

```python
# -*- coding: utf-8 -*-
_result_rows = []


def collect(row):
    if not isinstance(row, (list, tuple)):
        raise TypeError("collect 的参数必须为包含一行字段值的 list 或 tuple")
    _result_rows.append(list(row))


def get_result():
    global _result_rows
    result = _result_rows
    _result_rows = []
    return result


def call(text, separator):
    if text is None or not separator:
        return
    for item in str(text).split(separator):
        collect([item, len(item)])
```

**SQL 调用示例**

调用 UDTF 时需配合 `LATERAL TABLE` 语法使用，支持 `CROSS JOIN` 和 `LEFT JOIN`：

- **CROSS JOIN**：左表每一行与 UDTF 产出的每一行关联；若 UDTF 未产出任何数据，该行不会输出。

```sql
SELECT sss, word, word_len
FROM <source_table>, LATERAL TABLE(udf_split_str(sss, '-')) AS T(word, word_len)
```

- **LEFT JOIN**：若 UDTF 未产出任何数据，展开列以 `NULL` 填充，语句末尾必须添加 `ON TRUE`。

```sql
SELECT sss, word, word_len
FROM <source_table>
LEFT JOIN LATERAL TABLE(udf_split_str(sss, '-')) AS T(word, word_len) ON TRUE
```

> 说明：`LEFT JOIN LATERAL TABLE(...) ON TRUE` 的具体可用范围取决于对应计算节点引擎支持情况，建议在目标节点中先通过调试验证。

#### UDAF（聚合函数）

UDAF（User-Defined Aggregate Functions）将多行数据（一列或多列）聚合为单个标量值（多进一出）。

**Java 开发**

继承 `AbstractUdaf<Map<K, V>, ReturnType>`，以 `Map` 作为累加器容器，并实现以下 5 个方法：

- `createAccumulator()`：初始化累加器 `Map`；
- `accumulate(Map<K, V> acc, ...)`：处理每条到达的数据并更新累加器；
- `merge(Map<K, V> acc, Map<K, V> other)`：合并分布式计算中不同分区的累加器；
- `getValue(Map<K, V> acc)`：根据累加器计算最终返回值；
- `resetAccumulator(Map<K, V> acc)`：计算周期结束后重置累加器。

注意：**不允许定义内部类**，累加器统一使用 `Map` 存储状态。以下示例计算 `long` 字段的平均值（输入：`long`；输出：`double`）：

```java
package com.tencent.bk.base.dataflow.udf.functions;

import com.tencent.bk.base.dataflow.core.function.base.udaf.AbstractUdaf;
import java.util.HashMap;
import java.util.Map;

public class UdfCalcAvg extends AbstractUdaf<Map<String, Long>, Double> {

  public Map<String, Long> createAccumulator() {
    Map<String, Long> acc = new HashMap<String, Long>();
    acc.put("sum", 0L);
    acc.put("count", 0L);
    return acc;
  }

  public Double getValue(Map<String, Long> acc) {
    if (acc == null || acc.get("count") == null || acc.get("count") == 0L) {
      return null;
    }
    return (double) acc.get("sum") / acc.get("count");
  }

  public void accumulate(Map<String, Long> acc, long value) {
    acc.put("sum", acc.get("sum") + value);
    acc.put("count", acc.get("count") + 1L);
  }

  public void merge(Map<String, Long> acc, Map<String, Long> other) {
    acc.put("sum", acc.get("sum") + other.get("sum"));
    acc.put("count", acc.get("count") + other.get("count"));
  }

  public void resetAccumulator(Map<String, Long> acc) {
    acc.put("sum", 0L);
    acc.put("count", 0L);
  }
}
```

**Python 开发**

Python UDAF 必须定义 `init`、`get_value`、`accumulate`、`merge`、`reset_accumulator` 五个入口函数，并遵循以下要求：

- 保留系统自动生成的 `from <func_name>_util import convert_dict` 及 `@convert_dict` 装饰器（用于将 Java `Map` 累加器转换为 Python `dict`），切勿删除；
- `init()` 返回的字典中，所有 key 的类型必须一致，所有 value 的类型也必须一致；
- `accumulate`、`merge`、`reset_accumulator` 执行完毕后，必须返回更新后的累加器字典。

以下示例计算 `long` 字段的平均值（假设函数名为 `udf_calc_avg`，输入：`long`；输出：`double`）：

```python
# -*- coding: utf-8 -*-
from udf_calc_avg_util import convert_dict


def init():
    return {"sum": 0, "count": 0}


@convert_dict
def get_value(accumulator):
    if accumulator.get("count", 0) == 0:
        return None
    return float(accumulator.get("sum", 0)) / accumulator.get("count")


@convert_dict
def accumulate(accumulator, value):
    if value is not None:
        accumulator["sum"] += value
        accumulator["count"] += 1
    return accumulator


@convert_dict
def merge(accumulator1, accumulator2):
    accumulator1["sum"] += accumulator2["sum"]
    accumulator1["count"] += accumulator2["count"]
    return accumulator1


@convert_dict
def reset_accumulator(accumulator):
    accumulator["sum"] = 0
    accumulator["count"] = 0
    return accumulator
```

**SQL 调用示例**

```sql
SELECT
  category,
  udf_calc_avg(amount) AS avg_amount
FROM <source_table>
GROUP BY category
```

### 配置依赖包

函数定义页支持按开发语言配置依赖：Java 函数支持配置 Maven 依赖，Python 函数仅支持使用平台运行环境中已预装的预设包。

![依赖包配置](../media/Task-custom-function-05-dependency-table.png)

**Python 依赖规则**：

- **仅支持平台预设包**：Python 运行时不会动态执行 `pip install` 下载自定义第三方包，仅可使用内置标准库及平台沙箱预装的预设包（具体可用包及版本以页面「预设包」列表为准，例如 `jieba`、`numpy`、`pandas`、`scipy` 等）；
- `json`、`re`、`math`、`datetime` 等 Python 标准库已内置，无需额外添加（受平台沙箱安全策略限制的高危模块如 `os` 等会在调试校验阶段被禁止导入）；
- 可在页面从预设包列表中选择或批量添加预设包用于声明与记录依赖，依赖表展示来源、包名、版本、说明和操作；
- 如需新增平台未预装的第三方 Python 库，请联系平台管理员在运行环境中统一预装。

**Java 依赖规则**：

- 支持在依赖配置中填写 Maven 坐标，包括 `groupId`、`artifactId` 和 `version`；
- Maven 坐标不允许包含 `<`、`>`、`&` 等特殊字符；
- 打包编译时系统会自动将所配依赖注入构建配置并从平台 Maven 仓库拉取，建议指定明确版本以保证构建可复现；添加前应确认包来源、许可证及安全风险。

### 调试函数

完成定义后进入「调试函数」。页面通过 SQL 直接调用当前函数，并在执行前完成 SQL、参数和函数代码校验。

![自定义函数 SQL 调试](../media/Task-custom-function-12-debug-sql.png)

调试 SQL 的基本形式如下：

```sql
SELECT
  udf_doc_upper_trim_20260902(CAST(event_title AS STRING)) AS standardized_text
FROM 1_nek_ramdom_event_data
```

调试时应注意：

1. 函数名称必须与当前定义一致；

2. 参数个数、顺序和类型必须与输入参数定义一致；

3. 源字段类型不匹配时，应使用 `CAST` 显式转换；

4. 调试使用流式 SQL 规则，页面会拒绝不支持的子句，例如当前调试场景不支持 `LIMIT`；

5. 输出列应使用清晰的别名，便于核对返回值；

6. 调试数据可能包含敏感信息，应只选择必要字段，并避免把原始值复制到不受控位置。

点击 **`执行`** 后，应根据页面反馈检查 SQL 校验、代码运行、返回类型和输出值。只有调试通过后，「仅创建」和「创建并上线」才可用于完成函数创建。

### 创建方式

调试通过后，可根据使用计划选择：

- **仅创建**：保存函数定义但不立即上线，适合继续评审或准备后续版本；

- **创建并上线**：创建函数并使其进入可引用状态，适合定义、依赖和调试结果已经确认的场景。

上线前应确认函数名称、类型、参数、返回值、依赖版本、异常处理和 SQL 示例。生产任务已经引用同名函数时，还应核对版本兼容性。

### 查看函数详情

点击函数名称进入详情页，可查看状态、版本和完整定义，并执行编辑、下载、下线等管理操作。

![自定义函数详情](../media/Task-custom-function-08-detail.png)

详情页的「基本信息」包括：

- 函数名称、别名、分类、标签和说明；

- 函数类型、开发语言、状态和当前版本；

- 输入参数、返回类型和函数代码；

- SQL 使用示例与返回示例；

- 创建和更新信息。

使用示例可以直接帮助 Dataflow 开发者确认调用格式。例如，脱敏函数可按字段和敏感类型传参，并返回掩码后的结果。复制示例后仍要根据目标字段类型和函数版本进行调整。

### 查看版本记录

![自定义函数版本记录](../media/Task-custom-function-09-version-record.png)

「版本记录」展示版本号、版本说明、操作人、关联任务和可用操作。查看旧版本时，应重点比较：

- 输入参数是否新增、删除或调整顺序；

- 参数和返回类型是否变化；

- 代码逻辑及空值、异常值处理是否变化；

- 第三方依赖及版本约束是否变化；

- 是否仍有 Dataflow 引用该版本。

改变函数签名属于不兼容变更。若无法同时更新全部调用方，应新建函数或保留兼容版本。

### 查看关联任务

![自定义函数关联任务](../media/Task-custom-function-10-related-tasks.png)

「关联任务」展示引用该函数的 Dataflow、任务类型、引用版本、运行状态和更新时间。编辑、下线或删除函数前，必须先检查此处，确认所有调用方都已完成兼容性评估。

### 在 Dataflow 中调用函数

已上线函数可在实时 SQL 节点中直接调用。

![Dataflow 中调用自定义函数](../media/Task-dataflow-05-realtime-sql-config.png)

调用时应遵循以下顺序：

1. 在自定义函数详情中确认函数名称、上线状态和版本；

2. 在 Dataflow 的实时 SQL 节点中查看输入字段 Schema；

3. 按函数定义传入参数，必要时使用 `CAST` 转换类型；

4. 为函数返回值设置清晰的字段别名；

5. 保存并上线 Flow 后，通过任务日志确认函数执行没有异常；

6. 在下游结果表中抽样核对输出格式，但不要传播敏感原始值。

### 函数维护建议

- 函数名称和参数应保持稳定，避免给调用方造成不必要的兼容成本；

- 代码中显式处理空值、非法输入和边界值；

- 依赖包使用受控来源，并固定可复现的版本范围；

- 上线新版本前，使用与生产字段类型一致的样例完成 SQL 调试；

- 重新发布并上线自定义函数后，重启已引用该函数的 Dataflow 任务即可生效（若函数签名有变更，需先调整并保存对应 SQL 节点后再重启）；

- 切换函数类型（UDF/UDTF/UDAF）后，若已手动编写代码，页面不会自动覆盖已有代码，请按目标类型的开发规范调整代码结构；

- 通过版本记录和关联任务判断变更影响；

- 下线函数前，先停止新增引用，并确认所有关联任务已经迁移；

- 删除函数会移除可复用定义，且可能导致依赖任务无法编辑或重启。删除前应完成影响确认、备份和审批，并以关联任务为空为必要条件。
