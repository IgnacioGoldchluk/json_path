# Changelog

All notable changes to this project will be documented in this file.

## Unreleased
- remove deprecated `JSONPath.evaluate/3` and `JSONPath.evaluate!/3` functions
- fix: conform to I-RegExp (RFC-9485) syntax
- fix: return error when single-selector contains leading/trailing whitespaces in comparison, such as `"$[@[ 'a' ] == 1]`. Note that `$[  'a']` is valid, but the RFC-9535 is inconsistent in this regard and we have to honor the specification.
- fix: return error for double negation `!!`
- fix: return error for comparison filters where one of the expressions is parenthesized. For example `"$[?(@.a)==1]"`

## 0.4.4 [2026-10-25]
- fix: format control characters when returning paths, such as `<<31>> -> \0x001f`

## 0.4.3 [2026-10-25]
- fix: malformed queries such as `$.first-name`, `$[*`, `$[?]` or `""` return `{:error, %JSONPath.Error{}}` instead of raising `FunctionClauseError`, `MatchError` or `CaseClauseError`

## 0.4.2 [2026-10-09]
- fix: `.` incorrectly matching carriage return (`'\r'`) character

## 0.4.1 [2026-08-28]
- fix: slice/index access incorrectly discarding null values

## 0.4.0 [2026-06-09]
`JSONPath.evaluate/3` has been deprecated. Use the following new functions instead based on the previous value of the `returning` argument:
- `:values` -> `JSONPath.values/2`
- `:paths` -> `JSONPath.paths/2`
- `:values_and_paths` -> `JSONPath.value_paths/2`

Same applies for `JSONPath.evaluate!/3`

## 0.3.0 [2026-06-07]
- feat: Add optional `returning` argument to `JSONPath.evaluate` function, which can be one of the following:
    - `:values` (default) - The node values are returned, same behavior as previous versions
    - `:paths` - Normalized paths are returned instead. See [normalized paths](https://www.rfc-editor.org/info/rfc9535/#name-normalized-paths)
    - `:values_and_paths` - List of two-element tuples with format `{node_value, normalized_path}`

## 0.2.0 [2026-05-29]
- fix: `match` function returning false when a substring is also valid
- feat: Add `JSONPath.build!/1` and `JSONPath.evaluate!/2`
- internal: pre-compile regular expressions in `match` and `search` when a string is provided for better performance

## 0.1.2 [2026-05-26]
- fix: `match` function where regex contains capturing groups

## 0.1.1 [2026-05-24]
- fix: allow for any comparison in filters, including literals on both sides, for example `$[?(1 == 1)]`

## 0.1.0 [2026-05-24]
- Initial working version
