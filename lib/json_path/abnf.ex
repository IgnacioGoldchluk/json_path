defmodule JSONPath.ABNF do
  @moduledoc false

  import Bitwise

  use AbnfParsec,
    abnf_file: "priv/jsonpath.abnf",
    skip: [
      "normalized-path",
      "normal-index-segment",
      "normal-selector",
      "normal-name-selector",
      "normal-single-quoted",
      "normal-unescaped",
      "normal-escapable",
      "normal-hexchar",
      "normal-HEXDIG",
      "normal-index-selector"
    ],
    ignore: ["S", "B", "ESC"],
    unwrap: ["start", "end", "step"],
    unbox: [
      "jsonpath-query",
      "segments",
      "root-identifier",
      "selector",
      "name-selector",
      "string-literal",
      "double-quoted",
      "single-quoted",
      "unescaped",
      "escapable",
      "hexchar",
      "non-surrogate",
      "high-surrogate",
      "low-surrogate",
      "wildcard-selector",
      "index-selector",
      "int",
      "DIGIT1",
      "slice-selector",
      "filter-selector",
      "logical-expr",
      "logical-or-expr",
      "logical-and-expr",
      "basic-expr",
      "paren-expr",
      "logical-not-op",
      "test-expr",
      "filter-query",
      "rel-query",
      "current-node-identifier",
      "comparison-expr",
      "literal",
      "comparable",
      "comparison-op",
      "singular-query",
      "rel-singular-query",
      "abs-singular-query",
      "singular-query-segments",
      "name-segment",
      "index-segment",
      "number",
      "frac",
      "exp",
      "true",
      "false",
      "null",
      "function-name",
      "function-name-first",
      "function-name-char",
      "LCALPHA",
      "function-expr",
      "function-argument",
      "segment",
      "child-segment",
      "bracketed-selection",
      "member-name-shorthand",
      "name-first",
      "name-char",
      "descendant-segment"
    ],
    transform: %{
      "root-identifier" => {:replace, :root},
      "current-node-identifier" => {:replace, :current_node},
      "wildcard-selector" => {:replace, :wildcard},
      "logical-not-op" => {:replace, :not},
      "true" => {:replace, true},
      "false" => {:replace, false},
      "null" => {:replace, nil},
      "non-surrogate" => {:reduce, {JSONPath.ABNF, :hex_to_codepoint, []}},
      "high-surrogate" => {:reduce, {JSONPath.ABNF, :hex_to_codepoint, []}},
      "low-surrogate" => {:reduce, {JSONPath.ABNF, :hex_to_codepoint, []}},
      "hexchar" => {:reduce, {JSONPath.ABNF, :decode_hexchar, []}},
      "escapable" => {:reduce, {JSONPath.ABNF, :decode_escape, []}},
      "string-literal" => {:reduce, {JSONPath.ABNF, :decode_string, []}},
      "name-selector" => {:map, {JSONPath.ABNF, :to_property, []}},
      "member-name-shorthand" => {:reduce, {JSONPath.ABNF, :to_shorthand, []}},
      "int" => {:reduce, {JSONPath.ABNF, :to_integer, []}},
      "index-selector" => {:map, {JSONPath.ABNF, :to_index, []}},
      "slice-selector" => {:reduce, {JSONPath.ABNF, :to_slice, []}},
      "filter-selector" => {:reduce, {JSONPath.ABNF, :to_filter, []}},
      "bracketed-selection" => {:reduce, {JSONPath.ABNF, :to_bracketed, []}},
      "child-segment" => {:reduce, {JSONPath.ABNF, :to_child_segment, []}},
      "descendant-segment" => {:reduce, {JSONPath.ABNF, :to_descendant_segment, []}},
      "name-segment" => {:reduce, {JSONPath.ABNF, :to_singular_segment, []}},
      "index-segment" => {:reduce, {JSONPath.ABNF, :to_singular_segment, []}},
      "jsonpath-query" => {:reduce, {JSONPath.ABNF, :to_query, []}},
      "rel-query" => {:reduce, {JSONPath.ABNF, :to_query, []}},
      "rel-singular-query" => {:reduce, {JSONPath.ABNF, :to_query, []}},
      "abs-singular-query" => {:reduce, {JSONPath.ABNF, :to_query, []}},
      "frac" => {:reduce, {List, :to_string, []}},
      "exp" => {:reduce, {List, :to_string, []}},
      "number" => {:reduce, {JSONPath.ABNF, :to_number, []}},
      "literal" => {:map, {JSONPath.ABNF, :to_literal, []}},
      "comparison-op" => {:reduce, {JSONPath.ABNF, :to_comparison_op, []}},
      "comparison-expr" => {:reduce, {JSONPath.ABNF, :to_comparison, []}},
      "paren-expr" => {:reduce, {JSONPath.ABNF, :to_paren, []}},
      "test-expr" => {:reduce, {JSONPath.ABNF, :to_test_expr, []}},
      "logical-and-expr" => {:reduce, {JSONPath.ABNF, :to_logical_and, []}},
      "logical-or-expr" => {:reduce, {JSONPath.ABNF, :to_logical_or, []}},
      "function-name" => {:reduce, {JSONPath.ABNF, :to_function_name, []}},
      "function-expr" => {:reduce, {JSONPath.ABNF, :to_function, []}}
    }

  def parse(text), do: jsonpath_query(text)

  def hex_to_codepoint(tokens), do: tokens |> List.to_string() |> String.to_integer(16)

  def decode_hexchar([codepoint]), do: codepoint

  def decode_hexchar([high, "\\", ?u, low]) do
    0x10000 + ((high - 0xD800) <<< 10) + (low - 0xDC00)
  end

  def decode_escape([?b]), do: ?\b
  def decode_escape([?f]), do: ?\f
  def decode_escape([?n]), do: ?\n
  def decode_escape([?r]), do: ?\r
  def decode_escape([?t]), do: ?\t
  def decode_escape(["/"]), do: ?/
  def decode_escape(["\\"]), do: ?\\
  def decode_escape([?u, codepoint]), do: codepoint

  def decode_string([_open | rest]), do: rest |> drop_last() |> List.to_string()

  defp drop_last([_last]), do: []
  defp drop_last([head | tail]), do: [head | drop_last(tail)]

  def to_property(name), do: {:property, name}

  def to_shorthand(tokens), do: {:property, List.to_string(tokens)}

  def to_integer(tokens), do: tokens |> List.to_string() |> String.to_integer()

  def to_index(index), do: {:index, index}

  def to_slice(tokens) do
    {start, stop, step} =
      Enum.reduce(tokens, {nil, nil, 1}, fn
        {:start, v}, {_s, e, st} -> {v, e, st}
        {:end, v}, {s, _e, st} -> {s, v, st}
        {:step, v}, {s, e, _st} -> {s, e, v}
        _, acc -> acc
      end)

    {:slice, start, stop, step}
  end

  def to_filter(["?", expr]), do: {:filter, expr}

  def to_bracketed(["[" | rest]), do: extract_selectors(rest)

  defp extract_selectors([selector, "]"]), do: [selector]
  defp extract_selectors([selector, "," | rest]), do: [selector | extract_selectors(rest)]

  def to_child_segment([selectors]) when is_list(selectors), do: {:child, selectors}
  def to_child_segment([".", selector]), do: {:child, [selector]}

  def to_descendant_segment(["..", selectors]) when is_list(selectors),
    do: {:descendant, selectors}

  def to_descendant_segment(["..", selector]), do: {:descendant, [selector]}

  def to_singular_segment(["[", selector, "]"]), do: {:child, [selector]}
  def to_singular_segment([".", selector]), do: {:child, [selector]}

  def to_query([node]), do: {:selectors, node, :full}

  def to_query([node | segments]) do
    Enum.reduce(segments, {:selectors, node, :full}, fn
      {:child, selectors}, {:selectors, ^node, :full} -> {:selectors, node, selectors}
      {:child, selectors}, acc -> {:selectors, acc, selectors}
      {:descendant, selectors}, acc -> {:descendant_segment, acc, selectors}
    end)
  end

  def to_number([int]) when is_integer(int), do: int
  def to_number(["-0"]), do: 0

  def to_number([head | rest]) do
    str = IO.iodata_to_binary([to_string(head) | rest])

    case Float.parse(str) do
      {float, ""} -> float
      _ -> {:invalid_number, str}
    end
  end

  def to_literal(value), do: {:literal, value}

  def to_comparison_op(["=="]), do: :eq
  def to_comparison_op(["!="]), do: :neq
  def to_comparison_op(["<="]), do: :lte
  def to_comparison_op([">="]), do: :gte
  def to_comparison_op(["<"]), do: :lt
  def to_comparison_op([">"]), do: :gt

  def to_comparison([left, op, right]), do: {op, left, right}

  def to_paren(["(", expr, ")"]), do: expr
  def to_paren([:not, "(", expr, ")"]), do: {:not, expr}

  def to_test_expr([expr]), do: expr
  def to_test_expr([:not, expr]), do: {:not, expr}

  def to_logical_and([expr]), do: expr
  def to_logical_and([left, "&&", right | rest]), do: to_logical_and([{:and, left, right} | rest])

  def to_logical_or([expr]), do: expr
  def to_logical_or([left, "||", right | rest]), do: to_logical_or([{:or, left, right} | rest])

  def to_function_name(tokens) do
    case List.to_string(tokens) do
      "length" -> :length
      "count" -> :count
      "match" -> :match
      "search" -> :search
      "value" -> :value
      unknown -> {:unknown_function, unknown}
    end
  end

  def to_function([name, "(" | rest]) do
    {:function, name, extract_args(rest)}
  end

  defp extract_args([")"]), do: []
  defp extract_args([arg, ")"]), do: [arg]
  defp extract_args([arg, "," | rest]), do: [arg | extract_args(rest)]
end
