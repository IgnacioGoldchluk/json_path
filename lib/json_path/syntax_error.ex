defmodule JSONPath.SyntaxError do
  @moduledoc false

  alias JSONPath.ABNF

  @blank [?\s, ?\t, ?\n, ?\r]
  @comparison_ops ["==", "!=", "<=", ">=", "<", ">"]

  @spec from_error(String.t(), String.t()) :: JSONPath.Error.t()
  def from_error("", _message) do
    error("must start with '$'")
  end

  def from_error(<<ws, _::binary>> = rest, _message) when ws in @blank do
    error("leading whitespace is not allowed", rest)
  end

  def from_error(rest, _message) do
    error("must start with '$'", rest)
  end

  @spec from_leftover(String.t()) :: JSONPath.Error.t()
  def from_leftover(leftover) do
    trimmed = trim_blank(leftover)

    cond do
      trimmed == "" ->
        error("trailing whitespace is not allowed", leftover)

      String.starts_with?(trimmed, "..") ->
        diagnose_descendant(binary_part(trimmed, 2, byte_size(trimmed) - 2))

      String.starts_with?(trimmed, ".") ->
        diagnose_dot(binary_part(trimmed, 1, byte_size(trimmed) - 1))

      String.starts_with?(trimmed, "[") ->
        diagnose_bracketed(binary_part(trimmed, 1, byte_size(trimmed) - 1))

      true ->
        error("unexpected token after the query", trimmed)
    end
  end

  defp diagnose_descendant(""), do: error("empty descendant segment")

  defp diagnose_descendant(<<ws, _::binary>> = rest) when ws in @blank do
    error("whitespace is not allowed after '..'", rest)
  end

  defp diagnose_descendant("[" <> rest), do: diagnose_bracketed(rest)

  defp diagnose_descendant(<<d, _::binary>> = rest) when d in ?0..?9 do
    error("shorthand notation cannot start with a digit", rest)
  end

  defp diagnose_descendant(rest), do: error("invalid descendant segment", rest)

  defp diagnose_dot(""), do: error("empty child segment")

  defp diagnose_dot(<<ws, _::binary>> = rest) when ws in @blank do
    error("whitespace is not allowed after '.'", rest)
  end

  defp diagnose_dot(<<d, _::binary>> = rest) when d in ?0..?9 do
    error("shorthand notation cannot start with a digit", rest)
  end

  defp diagnose_dot(rest), do: error("invalid child segment", rest)

  defp diagnose_bracketed(rest) do
    case trim_blank(rest) do
      "" -> error("unterminated selector, expected ']'")
      "]" <> _ -> error("empty bracketed selection", "[]")
      trimmed -> diagnose_selectors(trimmed)
    end
  end

  defp diagnose_selectors(rest) do
    case ABNF.selector(rest) do
      {:ok, _sel, after_sel, _, _, _} when byte_size(after_sel) < byte_size(rest) ->
        diagnose_after_selector(rest, after_sel)

      _ ->
        diagnose_failed_selector(rest)
    end
  end

  defp diagnose_after_selector(rest, after_sel) do
    case trim_blank(after_sel) do
      "" ->
        error("unterminated selector, expected ']'")

      "," <> more ->
        case trim_blank(more) do
          "" -> error("unterminated selector, expected ']'")
          "]" <> _ -> error("trailing comma in bracketed selection", ",")
          next -> diagnose_selectors(next)
        end

      trimmed ->
        diagnose_unexpected_after_selector(rest, after_sel, trimmed)
    end
  end

  defp diagnose_unexpected_after_selector("?" <> expr_rest, _after_sel, _trimmed) do
    diagnose_filter(expr_rest)
  end

  defp diagnose_unexpected_after_selector(<<c, _::binary>> = rest, after_sel, trimmed)
       when c in [?:, ?-] or c in ?0..?9 do
    if after_sel == trimmed or String.starts_with?(trimmed, ":") do
      diagnose_index_or_slice(rest)
    else
      error("expected ',' or ']' after a selector", trimmed)
    end
  end

  defp diagnose_unexpected_after_selector(_rest, _after_sel, trimmed) do
    error("expected ',' or ']' after a selector", trimmed)
  end

  defp diagnose_failed_selector("?" <> rest), do: diagnose_filter(rest)

  defp diagnose_failed_selector(<<q, _::binary>> = rest) when q in [?", ?'],
    do: diagnose_string(rest)

  defp diagnose_failed_selector(<<c, _::binary>> = rest)
       when c in [?:, ?-, ?+] or c in ?0..?9 do
    diagnose_index_or_slice(rest)
  end

  defp diagnose_failed_selector(rest) do
    error("unexpected token in selector", rest)
  end

  defp diagnose_string(<<q, rest::binary>>) when q in [?", ?'] do
    scan_string(rest, q)
  end

  defp scan_string("", _q), do: error("unterminated string literal")

  defp scan_string(<<?\\>>, _q), do: error("unterminated escape sequence in string literal")

  defp scan_string(<<?\\, ?u, rest::binary>>, q) do
    case validate_unicode_escape(rest) do
      {:ok, remaining} -> scan_string(remaining, q)
      {:error, err} -> err
    end
  end

  defp scan_string(<<?\\, c::utf8, rest::binary>>, q) do
    if c in [?b, ?f, ?n, ?r, ?t, ?/, ?\\, q] do
      scan_string(rest, q)
    else
      error("invalid escape sequence", "\\" <> <<c::utf8>>)
    end
  end

  defp scan_string(<<q, _rest::binary>>, q), do: error("invalid string literal")

  defp scan_string(<<c::utf8, _rest::binary>>, _q) when c in 0x00..0x1F do
    %JSONPath.Error{
      type: :invalid_unicode,
      expression: <<c::utf8>>,
      message: "control character must be escaped"
    }
  end

  defp scan_string(<<_c::utf8, rest::binary>>, q), do: scan_string(rest, q)

  defp scan_string(rest, _q), do: error("invalid string literal", rest)

  defp validate_unicode_escape(<<h1, h2, h3, h4, rest::binary>>) do
    hex = <<h1, h2, h3, h4>>

    case Integer.parse(hex, 16) do
      {cp, ""} when cp in 0xD800..0xDBFF ->
        validate_low_surrogate(rest, hex)

      {cp, ""} when cp in 0xDC00..0xDFFF ->
        {:error,
         %JSONPath.Error{
           type: :invalid_unicode,
           expression: "\\u" <> hex,
           message: "unpaired low surrogate escape"
         }}

      {_cp, ""} ->
        {:ok, rest}

      _ ->
        {:error,
         %JSONPath.Error{
           type: :invalid_unicode,
           expression: "\\u" <> hex,
           message: "invalid unicode escape sequence"
         }}
    end
  end

  defp validate_unicode_escape(rest) do
    {:error,
     %JSONPath.Error{
       type: :invalid_unicode,
       expression: "\\u" <> rest,
       message: "invalid unicode escape sequence"
     }}
  end

  defp validate_low_surrogate(<<?\\, ?u, l1, l2, l3, l4, rest::binary>>, high_hex) do
    low_hex = <<l1, l2, l3, l4>>

    case Integer.parse(low_hex, 16) do
      {cp, ""} when cp in 0xDC00..0xDFFF ->
        {:ok, rest}

      _ ->
        {:error,
         %JSONPath.Error{
           type: :invalid_unicode,
           expression: "\\u#{high_hex}\\u#{low_hex}",
           message: "invalid surrogate pair"
         }}
    end
  end

  defp validate_low_surrogate(_rest, high_hex) do
    {:error,
     %JSONPath.Error{
       type: :invalid_unicode,
       expression: "\\u" <> high_hex,
       message: "unpaired high surrogate escape"
     }}
  end

  defp diagnose_index_or_slice(rest) do
    chunk = rest |> String.split([",", "]"], parts: 2) |> hd() |> trim_blank()

    if String.contains?(chunk, ":") do
      diagnose_slice(chunk)
    else
      diagnose_index(chunk)
    end
  end

  defp diagnose_slice(chunk) do
    parts = chunk |> String.split(":") |> Enum.map(&trim_blank/1)

    cond do
      length(parts) > 3 ->
        error("invalid slice format", chunk)

      Enum.any?(parts, &String.starts_with?(&1, "+")) ->
        %JSONPath.Error{
          type: :invalid_number,
          expression: chunk,
          message: "unnecessary '+' in slice"
        }

      Enum.any?(parts, &(&1 == "-0")) ->
        %JSONPath.Error{
          type: :invalid_number,
          expression: "-0",
          message: "negative zero is not allowed in slice"
        }

      true ->
        error("invalid slice format", chunk)
    end
  end

  defp diagnose_index(chunk) do
    cond do
      String.starts_with?(chunk, "+") ->
        %JSONPath.Error{
          type: :invalid_number,
          expression: chunk,
          message: "unnecessary '+' in index"
        }

      chunk == "-0" ->
        %JSONPath.Error{
          type: :invalid_number,
          expression: "-0",
          message: "negative zero is not allowed as index"
        }

      true ->
        %JSONPath.Error{
          type: :invalid_number,
          expression: chunk,
          message: "invalid index"
        }
    end
  end

  defp diagnose_filter(rest) do
    case trim_blank(rest) do
      "" ->
        error("unterminated filter expression")

      "]" <> _ ->
        error("expected a literal, a query, a function or '(' in filter", "]")

      trimmed ->
        diagnose_logical_expr(trimmed)
    end
  end

  defp diagnose_logical_expr(rest) do
    case ABNF.logical_expr(rest) do
      {:ok, _ast, after_expr, _, _, _} when byte_size(after_expr) < byte_size(rest) ->
        matched = binary_part(rest, 0, byte_size(rest) - byte_size(after_expr)) |> trim_blank()
        diagnose_after_logical_expr(matched, trim_blank(after_expr))

      _ ->
        diagnose_failed_logical_expr(rest)
    end
  end

  defp diagnose_after_logical_expr(_matched, ""), do: error("unterminated selector, expected ']'")

  defp diagnose_after_logical_expr(_matched, "&&" <> more) do
    case trim_blank(more) do
      "" -> error("unterminated '&&' expression")
      next -> diagnose_logical_expr(next)
    end
  end

  defp diagnose_after_logical_expr(_matched, "||" <> more) do
    case trim_blank(more) do
      "" -> error("unterminated '||' expression")
      next -> diagnose_logical_expr(next)
    end
  end

  defp diagnose_after_logical_expr(matched, after_expr) do
    case split_comparison_op(after_expr) do
      {_op, rhs} ->
        diagnose_comparison(matched, trim_blank(rhs))

      :none ->
        diagnose_trailing_filter_token(matched, after_expr)
    end
  end

  defp diagnose_trailing_filter_token(matched, after_expr) do
    case ABNF.filter_query(matched) do
      {:ok, _, "", _, _, _} -> diagnose_query_trailing(after_expr)
      _ -> diagnose_non_query_trailing(after_expr)
    end
  end

  defp diagnose_query_trailing("[" <> _ = rest), do: from_leftover(rest)
  defp diagnose_query_trailing("." <> _ = rest), do: from_leftover(rest)
  defp diagnose_query_trailing(rest), do: diagnose_non_query_trailing(rest)

  defp diagnose_non_query_trailing(<<c, _::binary>> = rest)
       when c in ?0..?9 or c in [?., ?e, ?E] do
    %JSONPath.Error{
      type: :invalid_number,
      expression: rest |> String.split([",", "]", " ", ")"], parts: 2) |> hd(),
      message: "invalid number literal"
    }
  end

  defp diagnose_non_query_trailing(rest) do
    error("expected ',' or ']' after a selector", rest)
  end

  defp diagnose_comparison(lhs, rhs) do
    cond do
      String.starts_with?(lhs, "(") ->
        error("parenthesized expression cannot be compared", lhs)

      not valid_full_comparable?(lhs) ->
        error("comparison operator requires single value queries", lhs)

      true ->
        diagnose_comparable(rhs)
    end
  end

  defp valid_full_comparable?(expr) do
    case ABNF.comparable(expr) do
      {:ok, _, "", _, _, _} -> true
      _ -> false
    end
  end

  defp diagnose_comparable(""), do: error("expected comparable expression after operator")

  defp diagnose_comparable("(" <> inner) do
    if String.contains?(inner, ")") do
      error("parenthesized expression cannot be compared", "(" <> inner)
    else
      error("unterminated parenthesis, expected ')'")
    end
  end

  defp diagnose_comparable(<<q, _::binary>> = rhs) when q in [?", ?'], do: diagnose_string(rhs)

  defp diagnose_comparable(<<c, _::binary>> = rhs) when c in [?@, ?$] do
    case ABNF.filter_query(rhs) do
      {:ok, _, after_query, _, _, _} when byte_size(after_query) < byte_size(rhs) ->
        matched = binary_part(rhs, 0, byte_size(rhs) - byte_size(after_query)) |> trim_blank()
        error("comparison operator requires single value queries", matched)

      _ ->
        error("invalid query in comparison", rhs)
    end
  end

  defp diagnose_comparable(<<c, _::binary>> = rhs) when c in [?-, ?+, ?.] or c in ?0..?9 do
    chunk = rhs |> String.split([",", "]", " ", ")", "&", "|"], parts: 2) |> hd()

    %JSONPath.Error{
      type: :invalid_number,
      expression: chunk,
      message: "invalid number literal"
    }
  end

  defp diagnose_comparable(rhs) do
    error("expected a comparable expression", rhs)
  end

  defp diagnose_failed_logical_expr("!" <> after_not) do
    case trim_blank(after_not) do
      "" ->
        error("unterminated negation expression")

      "!" <> _ ->
        error("invalid double negation '!!'", "!!")

      "(" <> inner ->
        diagnose_paren(inner)

      trimmed ->
        diagnose_negated_expr(trimmed)
    end
  end

  defp diagnose_failed_logical_expr("(" <> inner), do: diagnose_paren(inner)

  defp diagnose_failed_logical_expr(rest) do
    case match_function_call_head(rest) do
      {:ok, args_rest} ->
        diagnose_function_args(trim_blank(args_rest))

      :none ->
        diagnose_failed_primary(rest)
    end
  end

  defp diagnose_negated_expr(trimmed) do
    case ABNF.literal(trimmed) do
      {:ok, _, after_lit, _, _, _} when byte_size(after_lit) < byte_size(trimmed) ->
        matched =
          binary_part(trimmed, 0, byte_size(trimmed) - byte_size(after_lit)) |> trim_blank()

        error("value in filter must be used in comparison expression", "!(#{matched})")

      _ ->
        diagnose_logical_expr(trimmed)
    end
  end

  defp diagnose_paren(inner) do
    case trim_blank(inner) do
      "" ->
        error("unterminated parenthesis, expected ')'")

      ")" <> _ ->
        error("empty parenthesized expression", "()")

      trimmed ->
        diagnose_paren_body(trimmed)
    end
  end

  defp diagnose_paren_body(trimmed) do
    case ABNF.logical_expr(trimmed) do
      {:ok, _, after_inner, _, _, _} when byte_size(after_inner) < byte_size(trimmed) ->
        matched =
          binary_part(trimmed, 0, byte_size(trimmed) - byte_size(after_inner)) |> trim_blank()

        diagnose_after_paren_body(matched, trim_blank(after_inner))

      _ ->
        diagnose_logical_expr(trimmed)
    end
  end

  defp diagnose_after_paren_body(_matched, ""),
    do: error("unterminated parenthesis, expected ')'")

  defp diagnose_after_paren_body(_matched, "&&" <> more),
    do: diagnose_logical_expr(trim_blank(more))

  defp diagnose_after_paren_body(_matched, "||" <> more),
    do: diagnose_logical_expr(trim_blank(more))

  defp diagnose_after_paren_body(matched, after_inner) do
    case split_comparison_op(after_inner) do
      {_op, rhs} -> diagnose_comparison(matched, trim_blank(rhs))
      :none -> error("expected ')'", first_char(after_inner))
    end
  end

  defp diagnose_function_args(""), do: error("unterminated function call, expected ')'")

  defp diagnose_function_args("]" <> _),
    do: error("expected ',' or ')' in function arguments", "]")

  defp diagnose_function_args(args_rest) do
    case ABNF.function_argument(args_rest) do
      {:ok, _, after_arg, _, _, _} when byte_size(after_arg) < byte_size(args_rest) ->
        diagnose_after_function_arg(trim_blank(after_arg))

      _ ->
        diagnose_failed_function_arg(args_rest)
    end
  end

  defp diagnose_after_function_arg(""), do: error("unterminated function call, expected ')'")

  defp diagnose_after_function_arg("," <> more) do
    case trim_blank(more) do
      "" -> error("unterminated function call, expected ')'")
      ")" <> _ -> error("trailing comma in function arguments", ",")
      next -> diagnose_function_args(next)
    end
  end

  defp diagnose_after_function_arg(after_arg) do
    if String.contains?(after_arg, "]") do
      error("expected ',' or ')' in function arguments", after_arg)
    else
      error("unterminated function call, expected ')'")
    end
  end

  defp diagnose_failed_function_arg(<<q, _::binary>> = rest) when q in [?", ?'],
    do: diagnose_string(rest)

  defp diagnose_failed_function_arg(rest), do: error("invalid function argument", rest)

  defp diagnose_failed_primary(rest) do
    case ABNF.literal(rest) do
      {:ok, _, after_lit, _, _, _} when byte_size(after_lit) < byte_size(rest) ->
        matched = binary_part(rest, 0, byte_size(rest) - byte_size(after_lit)) |> trim_blank()
        diagnose_after_literal(matched, trim_blank(after_lit))

      _ ->
        diagnose_unrecognized_primary(rest)
    end
  end

  defp diagnose_after_literal(matched, after_lit) do
    case split_comparison_op(after_lit) do
      {_op, rhs} -> diagnose_comparable(trim_blank(rhs))
      :none -> error("value in filter must be used in comparison expression", matched)
    end
  end

  defp diagnose_unrecognized_primary(<<q, _::binary>> = rest) when q in [?", ?'],
    do: diagnose_string(rest)

  defp diagnose_unrecognized_primary(<<c, _::binary>> = rest)
       when c in [?-, ?+, ?.] or c in ?0..?9 do
    chunk = rest |> String.split([",", "]", " ", ")"], parts: 2) |> hd()

    %JSONPath.Error{
      type: :invalid_number,
      expression: chunk,
      message: "invalid number literal"
    }
  end

  defp diagnose_unrecognized_primary(rest) do
    error("expected a literal, a query, a function or '(' in filter", rest)
  end

  defp match_function_call_head(rest) do
    case ABNF.function_name(rest) do
      {:ok, _, "(" <> args_rest, _, _, _} -> {:ok, args_rest}
      _ -> :none
    end
  end

  defp split_comparison_op(str) do
    Enum.find_value(@comparison_ops, :none, fn op ->
      if String.starts_with?(str, op) do
        {op, binary_part(str, byte_size(op), byte_size(str) - byte_size(op))}
      end
    end)
  end

  defp trim_blank(<<ws, rest::binary>>) when ws in @blank, do: trim_blank(rest)
  defp trim_blank(rest), do: rest

  defp first_char(<<c::utf8, _::binary>>), do: <<c::utf8>>
  defp first_char(other), do: other

  defp error(message, expression \\ nil) do
    %JSONPath.Error{
      type: :invalid_expression,
      expression: expression,
      message: message
    }
  end
end
