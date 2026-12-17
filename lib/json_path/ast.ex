defmodule JSONPath.AST do
  @moduledoc """
  AST parsing and representation of a JSONPath query expression
  """

  alias JSONPath.ABNF

  @opaque t() :: tuple()

  @comparison_operators [:lt, :lte, :eq, :gte, :gt, :neq]
  @min_safe_int -(2 ** 53 - 1)
  @max_safe_int 2 ** 53 - 1

  @spec parse(String.t()) :: {:ok, t()} | {:error, JSONPath.Error.t()}
  def parse(query) when is_binary(query) do
    case ABNF.parse(query) do
      {:ok, [ast], "", _context, _line, _offset} ->
        with {:ok, ast} <- validate(ast) do
          precompile_regexes(ast)
        end

      {:ok, _partial, leftover, _context, _line, _offset} ->
        {:error,
         %JSONPath.Error{
           type: :invalid_expression,
           expression: leftover,
           message: "unexpected token"
         }}

      {:error, message, rest, _context, _line, _offset} ->
        {:error,
         %JSONPath.Error{
           type: :invalid_expression,
           expression: rest,
           message: message
         }}
    end
  end

  defp precompile_regexes({:function, f, [arg, {:literal, regex}]})
       when f in [:match, :search] and is_binary(regex) do
    with {:ok, compiled_arg} <- precompile_regexes(arg),
         {:ok, pattern} <- compile_regex(regex) do
      {:ok, {:function, f, [compiled_arg, {:literal, pattern}]}}
    end
  end

  defp precompile_regexes(list) when is_list(list) do
    Enum.reduce_while(list, {:ok, []}, fn elem, {:ok, acc} ->
      case precompile_regexes(elem) do
        {:ok, updated} -> {:cont, {:ok, [updated | acc]}}
        {:error, _} = error -> {:halt, error}
      end
    end)
    |> case do
      {:ok, acc} -> {:ok, Enum.reverse(acc)}
      {:error, _} = error -> error
    end
  end

  defp precompile_regexes(tuple) when is_tuple(tuple) do
    case tuple |> Tuple.to_list() |> precompile_regexes() do
      {:ok, list} -> {:ok, List.to_tuple(list)}
      {:error, _} = error -> error
    end
  end

  defp precompile_regexes(other), do: {:ok, other}

  defp compile_regex(regex) do
    case Regex.compile("(*ANYCRLF)#{regex}", "u") do
      {:ok, pattern} ->
        {:ok, pattern}

      {:error, {reason, _at}} ->
        {:error,
         %JSONPath.Error{
           type: :invalid_pattern,
           message: "invalid regex pattern: #{reason}",
           expression: regex
         }}
    end
  end

  defp validate(parsed_ast) do
    validations = [
      &valid_number/1,
      &safe_index/1,
      &known_function/1,
      &function_arity/1,
      &function_comparison/1,
      &function_arguments/1,
      &no_regex_comparison/1
    ]

    Enum.reduce_while(validations, :ok, fn validation_func, :ok ->
      case validation(parsed_ast, validation_func) do
        :ok -> {:cont, :ok}
        {:error, _} = error -> {:halt, error}
      end
    end)
    |> case do
      :ok -> {:ok, parsed_ast}
      {:error, _} = error -> error
    end
  end

  defp validation(ast, func) when is_list(ast) do
    Enum.reduce_while(ast, :ok, fn node, :ok ->
      case validation(node, func) do
        :ok -> {:cont, :ok}
        {:error, _} = error -> {:halt, error}
      end
    end)
  end

  defp validation(ast, func) when is_tuple(ast) do
    case func.(ast) do
      :ok -> validation(Tuple.to_list(ast), func)
      {:error, _} = e -> e
    end
  end

  defp validation(_ast, _func), do: :ok

  defp valid_number({:literal, {:invalid_number, str}}) do
    {:error,
     %JSONPath.Error{
       type: :invalid_number,
       expression: str,
       message: "invalid number"
     }}
  end

  defp valid_number(_), do: :ok

  defp safe_index({:index, val}), do: check_safe_int(val)

  defp safe_index({:slice, start, stop, step}) do
    Enum.find_value([start, stop, step], :ok, fn
      nil ->
        nil

      val ->
        case check_safe_int(val) do
          :ok -> nil
          {:error, _} = error -> error
        end
    end)
  end

  defp safe_index(_), do: :ok

  defp check_safe_int(val) when val >= @min_safe_int and val <= @max_safe_int, do: :ok

  defp check_safe_int(val) do
    {:error,
     %JSONPath.Error{
       type: :invalid_number,
       expression: to_string(val),
       message: "index must be between +- (2**53) - 1"
     }}
  end

  defp known_function({:function, {:unknown_function, name}, _args}) do
    {:error,
     %JSONPath.Error{
       type: :invalid_expression,
       expression: name,
       message: "unknown function '#{name}'"
     }}
  end

  defp known_function(_), do: :ok

  defp function_arity({:function, name, args} = node) when is_atom(name) do
    got = length(args)
    expected = args(name)

    if got == expected do
      :ok
    else
      {:error,
       %JSONPath.Error{
         type: :invalid_expression,
         expression: ast_to_string(node),
         message:
           "got #{got} #{arg_word(got)} but '#{name}' expects #{expected} #{arg_word(expected)}"
       }}
    end
  end

  defp function_arity(_), do: :ok

  defp arg_word(0), do: "argument"
  defp arg_word(1), do: "argument"
  defp arg_word(n) when n > 1, do: "arguments"

  defp args(:match), do: 2
  defp args(:search), do: 2
  defp args(:count), do: 1
  defp args(:length), do: 1
  defp args(:value), do: 1

  defp function_comparison({op, {:function, name, _args} = node})
       when op in [:filter, :not] and name in [:length, :count, :value] do
    {:error,
     %JSONPath.Error{
       type: :invalid_expression,
       expression: ast_to_string(node),
       message: "comparison operator expected"
     }}
  end

  defp function_comparison({op, expr1, expr2} = node) when op in [:and, :or] do
    if comparable_function?(expr1) or comparable_function?(expr2) do
      {:error,
       %JSONPath.Error{
         type: :invalid_expression,
         expression: ast_to_string(node),
         message: "comparison operator expected"
       }}
    else
      :ok
    end
  end

  defp function_comparison(_), do: :ok

  defp comparable_function?({:function, name, _}), do: name in [:length, :count, :value]
  defp comparable_function?(_), do: false

  defp function_arguments({:function, :count, [arg]}) do
    if query?(arg) do
      :ok
    else
      {:error,
       %JSONPath.Error{
         type: :unexpected_argument,
         expression: ast_to_string(arg),
         message: "count function requires query or selector as argument"
       }}
    end
  end

  defp function_arguments({:function, :value, [arg]}) do
    if query?(arg) do
      :ok
    else
      {:error,
       %JSONPath.Error{
         type: :unexpected_argument,
         expression: ast_to_string(arg),
         message: "value function requires query or selector as argument"
       }}
    end
  end

  defp function_arguments({:function, :length, [arg]}) do
    if value_type_expr?(arg) do
      :ok
    else
      {:error,
       %JSONPath.Error{
         type: :unexpected_argument,
         expression: ast_to_string(arg),
         message: "length function takes single-query argument"
       }}
    end
  end

  defp function_arguments({:function, f, [arg1, arg2]}) when f in [:match, :search] do
    cond do
      not value_type_expr?(arg1) ->
        {:error,
         %JSONPath.Error{
           type: :unexpected_argument,
           expression: ast_to_string(arg1),
           message: "#{f} function requires value-type arguments"
         }}

      not value_type_expr?(arg2) ->
        {:error,
         %JSONPath.Error{
           type: :unexpected_argument,
           expression: ast_to_string(arg2),
           message: "#{f} function requires value-type arguments"
         }}

      true ->
        :ok
    end
  end

  defp function_arguments(_), do: :ok

  defp no_regex_comparison({op, expr1, expr2} = node) when op in @comparison_operators do
    if regex_function?(expr1) or regex_function?(expr2) do
      {:error,
       %JSONPath.Error{
         type: :unexpected_comparison,
         expression: ast_to_string(node),
         message: "function cannot be compared"
       }}
    else
      :ok
    end
  end

  defp no_regex_comparison(_), do: :ok

  defp regex_function?({:function, f, _}), do: f in [:match, :search]
  defp regex_function?(_), do: false

  defp query?({:selectors, _, _}), do: true
  defp query?({:descendant_segment, _, _}), do: true
  defp query?(_), do: false

  defp value_type_expr?({:literal, _}), do: true
  defp value_type_expr?({:function, name, _}), do: name in [:length, :count, :value]
  defp value_type_expr?({:selectors, _, _} = node), do: singular_query?(node)
  defp value_type_expr?(_), do: false

  defp singular_query?({:selectors, _, :full}), do: true

  defp singular_query?({:selectors, base, [{type, _}]}) when type in [:property, :index] do
    base in [:root, :current_node] or singular_query?(base)
  end

  defp singular_query?(_), do: false

  defp ast_to_string(:root), do: "$"
  defp ast_to_string(:current_node), do: "@"

  defp ast_to_string({:selectors, node, :full}), do: ast_to_string(node)

  defp ast_to_string({:selectors, node, selectors}) do
    "#{ast_to_string(node)}[#{Enum.map_join(selectors, ", ", &ast_to_string/1)}]"
  end

  defp ast_to_string({:descendant_segment, node, selectors}) do
    "#{ast_to_string(node)}..[#{Enum.map_join(selectors, ", ", &ast_to_string/1)}]"
  end

  defp ast_to_string({:and, l, r}), do: ast_to_string(l) <> " && " <> ast_to_string(r)
  defp ast_to_string({:or, l, r}), do: ast_to_string(l) <> " || " <> ast_to_string(r)
  defp ast_to_string({:not, expr}), do: "!(#{ast_to_string(expr)})"

  defp ast_to_string({op, l, r}) when op in @comparison_operators do
    "#{ast_to_string(l)} #{comp(op)} #{ast_to_string(r)}"
  end

  defp ast_to_string({:index, val}), do: to_string(val)
  defp ast_to_string({:property, name}), do: "'#{name}'"
  defp ast_to_string({:literal, s}) when is_binary(s), do: "'#{s}'"
  defp ast_to_string({:literal, nil}), do: "null"
  defp ast_to_string({:literal, %Regex{} = pattern}), do: "'#{Regex.source(pattern)}'"
  defp ast_to_string({:literal, val}), do: to_string(val)
  defp ast_to_string({:filter, clause}), do: "?(#{ast_to_string(clause)})"
  defp ast_to_string(:wildcard), do: "*"

  defp ast_to_string({:slice, start, stop, step}) do
    "#{to_string(start)}:#{to_string(stop)}:#{to_string(step)}"
  end

  defp ast_to_string({:function, name, args}) do
    "#{name}(#{Enum.map_join(args, ", ", &ast_to_string/1)})"
  end

  defp ast_to_string(node) when is_list(node), do: ""

  defp comp(:lt), do: "<"
  defp comp(:lte), do: "<="
  defp comp(:gt), do: ">"
  defp comp(:gte), do: ">="
  defp comp(:eq), do: "=="
  defp comp(:neq), do: "!="
end
