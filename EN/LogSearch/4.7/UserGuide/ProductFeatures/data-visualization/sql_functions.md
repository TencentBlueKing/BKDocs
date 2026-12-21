# SQL Functions Reference

### Aggregate Functions

| Function | Syntax | Description |
|:-:|:-:|:-:|
| `avg` | `avg(x)` | Calculates the arithmetic mean of `x`. |
| `count` | `count(*)` | Counts the total number of log entries. |
| `max` | `max(x)` | Returns the maximum value of `x`. |
| `max_by` | `max_by(x, y)` | Returns the value of `x` corresponding to the maximum value of `y`. |
| `min` | `min(x)` | Returns the minimum value of `x`. |
| `min_by` | `min_by(x, y)` | Returns the value of `x` corresponding to the minimum value of `y`. |
| `sum` | `sum(x)` | Calculates the sum of `x`. |
| `topn` | `topn(x, INT y, INT z)` | Returns the top `y` most frequent values of `x`, where `z` specifies precision (`100` provides the highest accuracy). |
| `PERCENTILE` | `PERCENTILE(x, y)` | Returns the `y`-th percentile value of `x`, where `y` is in the range `[0, 1]`. |
| `ARRAY_AGG` | `ARRAY_AGG(x)` | Aggregates all values in a column (including `NULL` values) into an array; useful for pivoting multiple rows into a single row. |

### String Functions
| Function | Syntax | Description |
|:-:|:-:|:-:|
| `concat` | `concat(x, y...)` | Concatenates multiple strings into a single string. Returns `NULL` if any argument is `NULL`. |
| `from_base64` | `from_base64(x)` | Decodes a Base64-encoded input string. Returns `NULL` if the input string is invalid (contains non-Base64 characters). |
| `length` | `length(x)` | Returns the length of the string. |
| `char_length` | `char_length('x')` | Returns the number of characters in the string (counts multi-byte characters individually; currently supports UTF-8 encoding only). |
| `lower` | `lower(x)` | Converts the string to lowercase. |
| `lpad` | `lpad(str, len, pad)` | Returns `str` padded on the left with `pad` to reach length `len` (measured from the first character). If `len` is greater than the length of `str`, `pad` is repeatedly prepended. |
| `ltrim` | `ltrim(x)` | Removes leading whitespace from the string. |
| `instr` | `instr(str, substr)` | Returns the 1-based position of the first occurrence of `substr` in `str`. Returns `0` if `substr` is not found. |
| `replace` | `replace(x, sub_string)` | Removes all occurrences of `sub_string` from the string `x`. |
| `replace` | `replace(x, sub_string, replace_string)` | Replaces all occurrences of `sub_string` in `x` with `replace_string`. |
| `rpad` | `rpad(str, len, pad)` | Returns `str` padded on the right with `pad` to reach length `len` (measured from the first character). If `len` is greater than the length of `str`, `pad` is repeatedly appended until length `len` is reached. |
| `rtrim` | `rtrim(x)` | Removes trailing whitespace from the string. |
| `split` | `split(x, delimiter)` | Splits the string using the specified delimiter and returns an array of substrings. |
| `split_limit` | `split(x, delimiter, limit)` | Splits the string using the specified delimiter up to `limit` parts and returns the resulting array of substrings. |
| `split_part` | `split_part(x, delimiter, part)` | Splits the string using the specified delimiter and returns the substring at the specified position. |
| `substr` | `substr(x, start)` | Returns the substring of `x` starting at position `start`. |
| `substr_len` | `substr(x, start, length)` | Returns the substring of `x` starting at position `start` with the specified `length`. |
| `sub_replace` | `sub_replace(str, new_str, start, len)` | Replaces a segment of `str` starting at `start` with length `len` using `new_str`. Returns `NULL` if `start` or `len` is negative; `len` defaults to the length of `new_str`. |
| `to_base64` | `to_base64(x)` | Encodes the input string into Base64 format. |
| `trim` | `trim(x)` | Removes both leading and trailing whitespace from the string. |
| `upper` | `upper(x)` | Converts the string to uppercase. |

### JSON Functions
| Function | Syntax | Description |
|:-:|:-:|:-:|
| `json_extract` | `json_extract(x, json_path)` | Extracts a JSON value (array, object, or scalar) from a JSON object or JSON array using `json_path`. |
| `json_format` | `json_format(x)` | Converts a JSON value to a string. |
| `json_parse` | `json_parse(x)` | Parses a string into a JSON value. |
| `json_size` | `json_size(x, json_path)` | Returns the number of elements in the JSON object or array at `json_path`. |

### Regular Expression Functions
| Function | Syntax | Description |
|:-:|:-:|:-:|
| `regexp_extract_all` | `regexp_extract_all(x, regular expression)` | Extracts all substrings matching the regular expression from the target string and returns them as an array. |
| | `regexp_extract_all(x, regular expression, n)` | Extracts all substrings matching the regular expression and returns an array of values matching capture group `n`. |
| `regexp_extract` | `regexp_extract(x, regular expression)` | Extracts and returns the first substring matching the regular expression from the target string. |
| | `regexp_extract(x, regular expression, n)` | Extracts substrings matching the regular expression and returns the first match for capture group `n`. |
| `regexp_like` | `regexp_like(x, regular expression)` | Evaluates whether the target string matches the regular expression. |
| `regexp_replace` | `regexp_replace(x, regular expression)` | Removes all substrings matching the regular expression from the target string and returns the remaining string. |
| | `regexp_replace(x, regular expression, replace string)` | Replaces all substrings matching the regular expression with `replace string` and returns the modified string. |
| `regexp_split` | `regexp_split(x, regular expression)` | Splits the target string using the regular expression as a delimiter and returns an array of substrings. |

### Cast Function
| Function | Syntax | Description |
|:-:|:-:|:-:|
| `cast` | `cast(x as Type)` | Converts the input expression `x` to the specified data `Type`. |
