# Query Syntax Guide

Log Search uses standard Elasticsearch QueryString syntax and supports virtually all of its features. Below is an introduction to the core query syntax.

# Introduction to QueryString

Log Search uses Elasticsearch QueryString syntax, enabling structured queries according to specific rules. For example, to find logs where the `log` field contains `2189988 of user`, use the query statement:

`log: "2189988 of user"`, where `log` is the field name in the log record, `:` specifies the field query syntax, and the characters inside double quotes are the target search phrase.

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

For simple searches, this format works directly. However, for complex queries containing special characters, entering raw keywords will not match as expected. Refer to the sections below for a deeper understanding of query behavior.

Log Search uses Elasticsearch's default analyzer (**Standard Analyzer**), which splits text on whitespace and punctuation and lowercases all terms. Special characters such as **+ - = && || >< ! ( ) { } [ ] ^ " ~ * ? : \ /** (detailed below) are not indexed as searchable tokens.

# Search Syntax — `query_string` Query Syntax

Note: Because most log collections store message content in the `log` field, the examples below use `log`.

When no field name is specified in a query, Elasticsearch searches the `_all` field (all field values) by default. This scans a much wider scope and reduces query performance, so specifying target fields is strongly recommended for faster searches.

## Rule 1: Keyword Search

`field_name: tokenized_keyword`

**`log: ERROR`** — searches for logs where the `log` field contains `ERROR`.

## Rule 2: Exact Phrase Search (Double Quotes)

`field_name: "exact phrase to match"`

**`log: "ERROR MSG"`** — searches for logs where the `log` field contains the exact phrase `"ERROR MSG"`.

## Rule 3: Boolean Queries (`AND`, `OR`)

`field_name: (keyword1 OR keyword2)` — defaults to `OR`; parentheses `()` can be omitted.

`field_name: (keyword1 keyword2)` — defaults to `OR`.

`field_name: (keyword1 AND keyword2)` — matches when both `keyword1` and `keyword2` are present.

`field_name: (keyword1 AND keyword2 AND NOT keyword3)` — matches when both `keyword1` and `keyword2` are present, while `keyword3` is absent.

**`log: (ERROR OR INFO)`** — equivalent to **`log: ERROR OR log: INFO`**

**`log: (ERROR INFO)`** — equivalent to **`log: ERROR OR log: INFO`**

**`log: (ERROR AND INFO)`** — equivalent to **`log: ERROR AND log: INFO`**

**`log: (ERROR AND INFO AND NOT panic)`** — equivalent to **`log: ERROR AND log: INFO NOT log: panic`**

Note: `AND` can be written as `&&`, `OR` as `||`, and `NOT` as `!`, e.g., **`log: (ERROR && INFO && !panic)`**.

## Rule 4: Boolean Queries (`+` Must Exist, `-` Must Not Exist)

`field_name: keyword1 keyword2 +keyword3 -keyword4` — matches logs where `keyword3` must exist, `keyword4` must not exist, and optionally `keyword1` or `keyword2` exists.

Equivalent to: `((keyword1 AND keyword3) OR (keyword2 AND keyword3) OR keyword3) AND NOT keyword4`

## Rule 5: Field Names Containing Spaces

If a field name contains a space, escape it with a backslash:

**`first\ name: Alice`**

## Rule 6: Nested Fields

To search across nested fields, use `*` as a wildcard. For example, to match `ERROR` or `INFO` in `msg.title`, `msg.content`, or `msg.date`:

**`msg.*: (ERROR OR INFO)`**

## Rule 7: Field Existence

To search for logs in which a specific field exists (has a non-null value):

**`_exists_: cloudId`**

## Rule 8: Wildcards

Supported wildcards are **`?`** and **`*`**:

- **`?`** matches any single character.
- **`*`** matches zero or more characters.

Note: Wildcards consume substantial Elasticsearch memory and execute slowly. Placing `*` at the beginning of a term severely degrades query performance—use with caution.

## Rule 9: Fuzzy Search

A fuzzy search determines matches based on the **edit distance** (Levenshtein Distance) between the search term and indexed tokens. An edit distance of 1 corresponds to a single-character change:

- Substituting one character (e.g., `box` → `fox`)
- Deleting one character (e.g., `black` → `lack`)
- Inserting one character (e.g., `sic` → `sick`)
- Transposing two adjacent characters (e.g., `act` → `cat`)

During a fuzzy search, Elasticsearch generates variations within the specified edit distance and returns exact matches for those variations. By default, terms of length 0–2 require an exact match; terms of length 3–5 allow a maximum edit distance of **1**; **terms longer than 5 allow a maximum edit distance of 2**.

Use the `~` operator for fuzzy matching, which uses Damerau–Levenshtein distance to find all terms within at most two edits (single-character insertion, deletion, substitution, or transposition of two adjacent characters).

Example dataset matching **`log: bl* AND log`**:

```
bl log search
blu log search
blue log search
bluek log search
blueki log search
bluekin log search
blueking log search
```

**`blue~2`** matches terms within an edit distance of 2 from `blue` (`bl`, `blu`, `blue`, `bluek`, `blueki`):

**`log: blue~2 AND log`**

Matched results:

```
bl log search
blu log search
blue log search
bluek log search
blueki log search
```

**`log: blue~4 AND log`** produces the same results as **`log: blue~2 AND log`**, because the maximum supported edit distance is 2.

Similarly, **`blue~`** matches `blu`, `blue`, and `bluek` (edit distance of 1, equivalent to **`log: blue~1 AND log`**), since for terms of length 3–5 the default maximum edit distance is **1**:

**`log: blue~ AND log`**

```
blu log search
blue log search
bluek log search
```

For terms longer than 5 characters, the default maximum edit distance is **2**, so **`log: bluekin~ AND log`** is equivalent to **`log: bluekin~2 AND log`**:

**`log: bluekin~ AND log`**

```
bluek log search
blueki log search
bluekin log search
blueking log search
```

Because the maximum allowed edit distance is capped at 2, **`log: bluekin~3 AND log`** returns the exact same matches:

```
bluek log search
blueki log search
bluekin log search
blueking log search
```

## Rule 10: Proximity Search

Proximity search allows query terms to appear in a different order or with intervening words compared to the original log.

For example, given the raw log `blueking log search`:

Searching **`log: "log blueking"`** will not return a match, whereas a proximity search matches despite the reversed order.

Queries that **match**:

**`log: "log blueking"~2`**

**`log: "search blueking"~3`**

Queries that **do not match**:

**`log: "log blueking"~1`**

**`log: "search blueking"~2`**

## Rule 11: Regular Expression Matching

Regular expression patterns can be embedded directly in a QueryString by wrapping the pattern in forward slashes (`/`).

For example, to match the string `Mozilla` in the `log` field:

**`log: /[L-N].*z*l{2}a/`**

For full regular expression syntax details, see the [Regular Expression Syntax](#regular-expression-syntax) section below.

## Rule 12: Range Queries

Range queries apply to date/time, numeric, and string fields. The range delimiters are `[]` (inclusive) and `{}` (exclusive).

Match `code` between 200 and 600 (inclusive):

**`code: [200 TO 600]`**

Match `code` greater than or equal to 200:

**`code: [200 TO *]`**

Match `code` less than or equal to 600:

**`code: [* TO 600]`**

Match a timestamp range:

**`timestamp: [2021-08-01T19:56:00 TO 2021-08-01T22:00:00]`**

Match `bytes` from 8823 (inclusive) to 9057 (exclusive):

**`bytes: [8823 TO 9057}`**

For unbounded ranges on one side, you can also use comparison operators:

`code: > 200`

`code: >= 200`

`code: < 500`

`code: <= 500`

## Rule 13: Grouping Conditions

Use parentheses `()` to group clauses and control evaluation precedence:

`((keyword1 AND keyword3) OR (keyword2 AND keyword3) OR keyword3) AND NOT keyword4`

## Rule 14: Special Characters

Special characters—such as **`+ - = && || > < ! ( ) { } [ ] ^ " ~ * ? : \ /`**—have reserved query meanings and cannot be searched directly as ordinary keywords because the default analyzer strips them during tokenization (see the Tokenization section below):

- `+` denotes an `AND` (must) operation
- `|` denotes an `OR` operation
- `-` denotes negation (must not)
- `"` encloses a phrase
- `*` after a token performs prefix matching
- `()` controls grouping precedence
- `~N` after a token sets the maximum edit distance (`fuzziness`) for fuzzy search
- `~N` after a phrase sets the `slop` value for proximity matching
- `[]` defines an inclusive range query (includes start and end)
- `{}` defines an exclusive range query (excludes start and end)
- `//` encloses a regular expression match

# Tokenization

Tokenization splits log text into individual terms for fast indexing and retrieval. An *analyzer* takes a string as input, breaks it into discrete words or *tokens* (typically discarding punctuation and certain symbols), and outputs a *token stream*.

Raw log:

**`blueking@foo-bar.com|[abc] &`**

Resulting tokens:

- **`blueking`**
- **`foo`**
- **`bar.com`**
- **`abc`**

The special characters **`@ | ] [ &`** are discarded during tokenization and therefore cannot be matched by search queries.

As another example, consider the following raw log:

`"ERROR [2022-01-05 15:04:43] /data/bkee/bknodeman/nodeman/apps/backend/subscription/tasks.py 430 wrapper 18302 140333498185536 [3800009] 订阅任务实例为空，不再创建订阅任务 Traceback (most recent call last): File \"/data/bkee/bknodeman/nodeman/apps/backend/subscription/tasks.py\", line 428, in wrapper func_result = func(subscription, subscription_task, *args, **kwargs) File \"/data/bkee/bknodeman/nodeman/apps/backend/subscription/tasks.py\", line 555, in run_subscription_task_and_create_instance subscription, subscription_task, instances, instance_actions, preview_only=preview_only File \"/data/bkee/.envs/bknodeman-nodeman/lib/python3.6/site-packages/celery/local.py\", line 191, in __call__ return self._get_current_object()(*a, **kw) File \"/data/bkee/.envs/bknodeman-nodeman/lib/python3.6/site-packages/celery/app/trace.py\", line 705, in __protected_call__ return orig(self, *args, **kwargs) File \"/data/bkee/.envs/bknodeman-nodeman/lib/python3.6/site-packages/celery/app/task.py\", line 393, in __call__ return self.run(*args, **kwargs) File \"/data/bkee/bknodeman/nodeman/apps/backend/subscription/tasks.py\", line 213, in wrapper raise err File \"/data/bkee/bknodeman/nodeman/apps/backend/subscription/tasks.py\", line 206, in wrapper func_return = create_task_func(subscription, subscription_task, *args, **kwargs) File \"/data/bkee/bknodeman/nodeman/apps/backend/subscription/tasks.py\", line 375, in create_task raise SubscriptionInstanceEmpty() apps.backend.subscription.errors.SubscriptionInstanceEmpty: [3800009] 订阅任务实例为空，不再创建订阅任务"`

Tokens produced by the **`standard`** analyzer (only these tokens are searchable; anything not listed cannot be matched directly):

`error, 2022, 01, 05, 15, 04, 43, data, bkee, bknodeman, nodeman, apps, backend, subscription, tasks.py, 430, wrapper, 18302, 140333498185536, 3800009, 订, 阅, 任, 务, 实, 例, 为, 空, 不, 再, 创, 建, 订, 阅, 任, 务, traceback, most, recent, call, last, file, data, bkee, bknodeman, nodeman, apps, backend, subscription, tasks.py, line, 428, in, wrapper, func_result, func, subscription, subscription_task, args, kwargs, file, data, bkee, bknodeman, nodeman, apps, backend, subscription, tasks.py, line, 555, in, run_subscription_task_and_create_instance, subscription, subscription_task, instances, instance_actions, preview_only, preview_only, file, data, bkee, envs, bknodeman, nodeman, lib, python3.6, site, packages, celery, local.py, line, 191, in, __call__, return, self, _get_current_object, a, kw, file, data, bkee, envs, bknodeman, nodeman, lib, python3.6, site, packages, celery, app, trace.py, line, 705, in, __protected_call__, return, orig, self, args, kwargs, file, data, bkee, envs, bknodeman, nodeman, lib, python3.6, site, packages, celery, app, task.py, line, 393, in, __call__, return, self.run, args, kwargs, file, data, bkee, bknodeman, nodeman, apps, backend, subscription, tasks.py, line, 213, in, wrapper, raise, err, file, data, bkee, bknodeman, nodeman, apps, backend, subscription, tasks.py, line, 206, in, wrapper, func_return, create_task_func, subscription, subscription_task, args, kwargs, file, data, bkee, bknodeman, nodeman, apps, backend, subscription, tasks.py, line, 375, in, create_task, raise, subscriptioninstanceempty, apps.backend.subscription.errors.subscriptioninstanceempty, 3800009, 订, 阅, 任, 务, 实, 例, 为, 空, 不, 再, 创, 建, 订, 阅, 任, 务`

As shown above, special characters **`+ - = && || >< ! ( ) { } [ ] ^ " ~ * ? : \ /`** are ignored by the **`standard`** analyzer, whereas periods (`.`) and underscores (`_`) within identifiers are kept as part of the token.

Search query:

`log: "/data/bkee/bknodeman/nodeman/apps/backend/subscription/tasks.py"`

Search result:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

Special tokenization edge case—raw log:

`I'm blueking 'log'.`

After **`standard`** tokenization:

- `i'm`
- `blueking`
- `log`

If you have access to an Elasticsearch environment, you can inspect analyzer output via the `_analyze` API (notice the trailing period is stripped, which is the default behavior of **`standard`**):

```json
GET _analyze
{
  "analyzer": "standard",
  "text": "I'm blueking 'log'."
}
```

# How to Tell Whether a Field Is Tokenized

When a field's type is **Text**, it is tokenized and must be queried following tokenization rules.

## Text Field Search

A **Text** type indicates the field is tokenized and supports token-based keyword searches; special symbols are not matched directly:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

Hover or click on a word in the log—if the word highlights as a clickable token, it can be used directly for keyword search:

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

## String Field Search

![BKLog Explore Overview (English)](media/en_01_retrieve_overview.png)

A **String** type indicates the field is not tokenized (stored verbatim), so special characters can be searched directly:

Using double quotes:

**`path: "/data/bkee/logs/nginx/paas_api_access.log"`**

Escaping special characters:

**`path: \/data\/bkee\/logs\/nginx\/paas_api_access.log`**

Escaping combined with a `*` wildcard:

**`path: \/data\/bkee\/logs\/nginx\/paas_api_access*`**

Using a regular expression to match `[a-z]`:

**`path: /\/data\/bkee\/logs\/nginx\/paas_api_access.[a-z]og/`**

## Queries That Will Not Match

Placing `*` inside double quotes does not act as a wildcard, because double quotes enforce exact literal matching:

**`path: "/data/bkee/logs/nginx/paas_api_access*"`**

Omitting both double quotes and backslash escaping produces invalid query syntax and fails to match:

**`path: /data/bkee/logs/nginx/paas_api_access.log`**

# Regular Expression Syntax

Regular expression queries are supported by both `regexp` and `query_string` queries. The **Lucene** regular expression engine is not Perl-compatible, and supports a smaller set of operators.

## Anchoring

Most regular expression engines allow matching any substring unless explicitly anchored with **`^`** (start) or **`$`** (end).

**Lucene** patterns are always anchored—the pattern must match the entire string. For the string *"abcde"*:

```
ab.*     # match
abcd     # no match
```

## Allowed Characters

Any **Unicode** character may be used in a pattern, but reserved characters must be escaped. The standard reserved characters are:

`. ? + * | { } [ ] ( ) " \`

If optional features are enabled, the following characters are also reserved:

`# @ & < > ~`

Any reserved character can be escaped with a backslash `\`, including a literal backslash itself (`\\`).

Additionally, any character (except double quotes) enclosed in double quotes is interpreted literally:

`john"@smith.com"`

## Matching Any Character

The period **`.`** matches any single character. For the string *"abcde"*:

```
ab...   # match
a.c.e   # match
```

## Matching One or More

The plus sign **`+`** matches the preceding shortest pattern one or more times. For the string *"aaabbb"*:

```
a+b+        # match
aa+bb+      # match
a+.+        # match
aa+bbb+     # match
```

## Matching Zero or More

The asterisk **`*`** matches the preceding shortest pattern zero or more times. For the string *"aaabbb"*:

```
a*b*        # match
a*b*c*      # match
.*bbb.*     # match
aaa*bbb*    # match
```

## Matching Zero or One

The question mark **`?`** makes the preceding pattern optional (zero or one occurrence). For the string *"aaabbb"*:

```
aaa?bbb?    # match
aaaa?bbbb?  # match
.....?.?    # match
aa?bb?      # no match
```

## Minimum and Maximum Repetitions

Curly braces **`{}`** specify the minimum and (optional) maximum number of times the preceding pattern can repeat:

```
{5}     # repeat exactly 5 times
{2,5}   # repeat at least 2 times and at most 5 times
{2,}    # repeat at least 2 times
```

For example, against the string *"aaabbb"*:

```
a{3}b{3}        # match
a{2,4}b{2,4}    # match
a{2,}b{2,}      # match
.{3}.{3}        # match
a{4}b{4}        # no match
a{4,6}b{4,6}    # no match
a{4,}b{4,}      # no match
```

## Grouping

Parentheses **`()`** form sub-patterns. Quantifiers apply to the shortest preceding pattern, which can be a parenthesized group. For the string *"ababab"*:

```
(ab)+       # match
ab(ab)+     # match
(..)+       # match
(...)+      # no match
(ab)*       # match
abab(ab)?   # match
ab(ab)?     # no match
(ab){3}     # match
(ab){1,2}   # no match
```

## Alternation

The pipe symbol **`|`** acts as an **OR** operator—the match succeeds if either the left or right pattern matches. Alternation applies to the **longest pattern**, not the shortest. For the string *"aabb"*:

```
aabb|bbaa   # match
aacc|bb     # no match
aa(cc|bb)   # match
a+|b+       # no match
a+b+|b+a+   # match
a+(b|c)+    # match
```

## Character Classes

Ranges of allowed characters are expressed as character classes enclosed in square brackets **`[]`**. A leading **`^`** negates the character class:

```
[abc]   # 'a' or 'b' or 'c'
[a-c]   # 'a' or 'b' or 'c'
[-abc]  # '-' or 'a' or 'b' or 'c'
[abc\-] # '-' or 'a' or 'b' or 'c'
[^abc]  # any character except 'a' or 'b' or 'c'
[^a-c]  # any character except 'a' or 'b' or 'c'
[^-abc] # any character except '-' or 'a' or 'b' or 'c'
[^abc\-]# any character except '-' or 'a' or 'b' or 'c'
```

Note that a dash (`-`) denotes a character range unless it appears first or is escaped with a backslash.

For example, against the string `"abcd"`:

```
ab[cd]+  # match
[a-d]+   # match
[^a-d]+  # no match
```

For further reference:

- Query String Syntax: [https://www.elastic.co/guide/en/elasticsearch/reference/current/query-dsl-query-string-query.html#_field_names](https://www.elastic.co/guide/en/elasticsearch/reference/current/query-dsl-query-string-query.html#_field_names)
- Regular Expression Syntax: [https://www.elastic.co/guide/en/elasticsearch/reference/current/regexp-syntax.html](https://www.elastic.co/guide/en/elasticsearch/reference/current/regexp-syntax.html)
