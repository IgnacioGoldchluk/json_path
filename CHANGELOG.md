# Changelog

All notable changes to this project will be documented in this file.

## 0.5.0 [2026-12-19]
This version introduces a full rewrite of the tokenizer and parser to strictly match the `RFC-9535` specification and replaces the default regular expression engine from Elixir's built-in Regex to [I-RegExp](https://www.rfc-editor.org/rfc/rfc9485.html).

Versions `0.4` of this library were more permissive, allowing for syntax such as double negation (`!!`), redundant parentheses (`$[?(@.a)==1]`) and using Elixir's Regex engine rather than I-RegExp among others.

The goal of this library is to provide **strict** RFC-9535 compliance and 100% passing rate of the [JSON Path Compliance Test Suite](https://github.com/jsonpath-standard/jsonpath-compliance-test-suite), which unfortunately means rejecting JSON Path queries that make sense logically but are considered illegal by the standard.

For regular expressions specifically, existing queries relying on Elixir/PCRE syntax (such as `\d+`, `^`, or `$`) can opt out of I-RegExp by passing `regex_format: :pcre`.

### Changes
- feat: add `:regex_format` option to `JSONPath.build/2`, `JSONPath.values/3`, `JSONPath.paths/3` and `JSONPath.value_paths/3`
- remove deprecated `JSONPath.evaluate/3` and `JSONPath.evaluate!/3` functions
- bump minimum required Elixir version to `~> 1.17`
- fix: conform to I-RegExp (RFC-9485) syntax
- fix: return error when single-selector contains leading/trailing whitespaces in comparison, such as `"$[?@[ 'a' ] == 1]"`. Note that `$[  'a']` is valid, but the RFC-9535 is inconsistent in this regard and we have to honor the specification.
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
