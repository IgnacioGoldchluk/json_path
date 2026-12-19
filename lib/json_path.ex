defmodule JSONPath do
  @moduledoc """
  [RFC-9535](https://www.rfc-editor.org/rfc/rfc9535) compliant JSON Path evaluator.

  ## On Regular Expressions
  The regular expression flavor of JSON Path is I-RegExp, defined in [RFC-9485](https://www.rfc-editor.org/rfc/rfc9485.html).
  The goal of I-RegExp is to be the simplest possible version of regular expressions, such that
  JSON Path queries can yield the same result in any language implementation, regardless of the
  Regular Expression engine used by the language stdlib.

  The I-RegExp format is **not** a subset of Elixir's PCRE engine. For example, '^' and '$' are
  treated as ordinary characters rather than anchors. This means that we cannot pass patterns
  directly to Elixir's Regex engine for I-RegExp. At the same time, it is understandable that
  Elixir devs might want to make usage of Elixir's Regex syntax and features that cannot be
  expressed using I-RegExp syntax.

  To solve this problem and let developers choose between I-RegExp and Elixir's Regex, this library
  provides developers with a `:regex_format` option:
  The default behavior (`regex_format: :rfc9485`) provides **strict** RFC-9535 compliance, including
  I-RegExp validation.
  If you need RFC-9535 syntax compliance but you want to keep using Elixir's Regex syntax, pass
  `regex_format: :pcre`.
  """

  alias JSONPath.{AST, Eval}

  @type json() :: nil | number() | String.t() | boolean() | [json()] | %{String.t() => json()}
  @type returning() :: :values | :paths | :values_and_paths
  @type regex_format() :: :rfc9485 | :pcre
  @type option() :: {:regex_format, regex_format()}
  @type options() :: [option()]

  @regex_formats [:rfc9485, :pcre]

  @doc """
  Builds a JSON Path query `t:JSONPath.AST.t/0`. Returns `{:ok, ast}` or
  `{:error, JSONPath.Error.t()}`.

  Prefer this function when running the same query multiple times, since building the query
  each time performs potentially expensive semantic checks.

  ## Options

    * `:regex_format` - Regular expression syntax used by `match` and `search` functions.
      One of:
        - `:rfc9485` - Strict [RFC-9485 I-RegExp](https://www.rfc-editor.org/rfc/rfc9485.html) (default)
        - `:pcre` - Elixir/PCRE syntax.
  """
  @spec build(String.t(), options()) :: {:ok, JSONPath.AST.t()} | {:error, JSONPath.Error.t()}
  def build(query, opts \\ []) when is_binary(query) and is_list(opts) do
    AST.parse(query, regex_format: validate_regex_format!(opts))
  end

  @doc """
  Same as `build/2` but raises in case of error
  """
  @spec build!(String.t(), options()) :: JSONPath.AST.t()
  def build!(query, opts \\ []) when is_binary(query) and is_list(opts) do
    case build(query, opts) do
      {:ok, ast} -> ast
      {:error, %JSONPath.Error{} = e} -> raise e
    end
  end

  defp run(document, query, returning, opts) when is_binary(query) and is_list(opts) do
    case build(query, opts) do
      {:ok, ast} -> {:ok, Eval.evaluate(document, ast) |> keep(returning)}
      error -> error
    end
  end

  defp run(document, query, returning, opts) when is_list(opts) do
    if Keyword.has_key?(opts, :regex_format) do
      raise ArgumentError, ":regex_format cannot be specified with a pre-built AST"
    end

    {:ok, Eval.evaluate(document, query) |> keep(returning)}
  end

  defp validate_regex_format!(opts) do
    case Keyword.fetch(opts, :regex_format) do
      :error -> :rfc9485
      {:ok, format} when format in @regex_formats -> format
      {:ok, f} -> raise ArgumentError, "invalid :regex_format #{inspect(f)}"
    end
  end

  @doc """
  Evaluates a JSON value against the given query string or parsed AST. Returns a result
  tuple containing the list of matching node values.

  See `build/2` for supported options.

  ## Examples
      iex> JSONPath.values(["aba", "bbab", "bab"], "$[?match(@, 'b.b')]")
      {:ok, ["bab"]}

      iex> JSONPath.values(%{"foo" => ["a", "b", "c", "d"]}, "$.foo[::-1]")
      {:ok, ["d", "c", "b", "a"]}

      iex> JSONPath.values(%{"foo" => [1,2,3,4]}, "$.foo[?@ > 2]")
      {:ok, [3, 4]}

      iex> JSONPath.values(%{"foo" => %{"bar" => "baz"}}, "$[?length(@)]")
      {:error, %JSONPath.Error{
        type: :invalid_expression,
        expression: "length(@)",
        message: "comparison operator expected"
        }
      }
  """
  @doc since: "0.4.0"
  @spec values(json(), String.t() | AST.t(), options()) ::
          {:ok, [json()]} | {:error, JSONPath.Error.t()}
  def values(document, query, opts \\ []), do: run(document, query, :values, opts)

  @doc """
  Same as `values/3` but returns the list of nodes values or raises an error

  ## Examples

      iex> JSONPath.values!(%{"foo" => [1,2,3,4]}, "$.foo[?@ > 2]")
      [3, 4]
  """
  @doc since: "0.4.0"
  @spec values!(json(), String.t() | AST.t(), options()) :: [json()]
  def values!(document, query, opts \\ []) do
    case values(document, query, opts) do
      {:ok, results} -> results
      {:error, exc} -> raise exc
    end
  end

  @doc """
  Evaluates a JSON value against the given query string or parsed AST. Returns a result
  tuple containing the list of [normalized paths](https://www.rfc-editor.org/info/rfc9535/#name-normalized-paths)

  See `build/2` for supported options.

  ## Examples
      iex> JSONPath.paths(["aba", "bbab", "bab"], "$[?match(@, 'b.b')]")
      {:ok, ["$[2]"]}

      iex> JSONPath.paths(%{"foo" => ["a", "b", "c", "d"]}, "$.foo[::-1]")
      {:ok, ["$['foo'][3]", "$['foo'][2]", "$['foo'][1]", "$['foo'][0]"]}
  """
  @spec paths(json(), String.t() | AST.t(), options()) ::
          {:ok, [String.t()]} | {:error, JSONPath.Error.t()}
  @doc since: "0.4.0"
  def paths(document, query, opts \\ []), do: run(document, query, :paths, opts)

  @doc """
  Same as `paths/3` but returns the list of normalized paths or raises an error

  ## Examples
      iex> JSONPath.paths!(["aba", "bbab", "bab"], "$[?match(@, 'b.b')]")
      ["$[2]"]
  """
  @doc since: "0.4.0"
  @spec paths!(json(), String.t() | AST.t(), options()) :: [String.t()]
  def paths!(document, query, opts \\ []) do
    case paths(document, query, opts) do
      {:ok, results} -> results
      {:error, exc} -> raise exc
    end
  end

  @doc """
  Evaluates a JSON value against the given query string or parsed AST. Returns a
  result tuple containing two-element tuples of `{node_value, normalized_path}`

  See `build/2` for supported options.

  ## Examples
      iex> JSONPath.value_paths(["aba", "bbab", "bab"], "$[?match(@, 'b.b')]")
      {:ok, [{"bab", "$[2]"}]}
  """
  @spec value_paths(json(), String.t() | AST.t(), options()) ::
          {:ok, [{json(), String.t()}]} | {:error, JSONPath.Error.t()}
  @doc since: "0.4.0"
  def value_paths(document, query, opts \\ []), do: run(document, query, :values_and_paths, opts)

  @doc """
  Same as `value_paths/3` but returns the list of two-element tuple `{node_value, normalized_path}`
  or raises an error

  ## Examples
      iex> JSONPath.value_paths!(["aba", "bbab", "bab"], "$[?match(@, 'b.b')]")
      [{"bab", "$[2]"}]
  """
  @doc since: "0.4.0"
  @spec value_paths!(json(), String.t() | AST.t(), options()) :: [{json(), String.t()}]
  def value_paths!(document, query, opts \\ []) do
    case value_paths(document, query, opts) do
      {:ok, results} -> results
      {:error, exc} -> raise exc
    end
  end

  defp keep(results, :values), do: Enum.map(results, &elem(&1, 0))

  defp keep(results, :paths), do: Enum.map(results, fn {_value, path} -> to_result_path(path) end)

  defp keep(results, :values_and_paths) do
    Enum.map(results, fn {value, path} -> {value, to_result_path(path)} end)
  end

  defp to_result_path([]), do: "$"

  defp to_result_path(path) when is_list(path) do
    "$" <>
      Enum.map_join(Enum.reverse(path), fn
        val when is_integer(val) ->
          "[#{val}]"

        val when is_binary(val) ->
          result = "['#{escape_codepoints(val)}']"
          if String.printable?(result), do: result, else: escape_control_characters(result)
      end)
  end

  defp escape_control_characters(result_path) do
    String.replace(result_path, ~r/[\x00-\x1F\x7F]/, fn <<char>> ->
      "\\u" <> (char |> Integer.to_string(16) |> String.pad_leading(4, "0") |> String.downcase())
    end)
  end

  defp escape_codepoints(string) do
    string |> escape_codepoints([]) |> Enum.reverse() |> IO.iodata_to_binary()
  end

  defp escape_codepoints(<<>>, acc), do: acc

  defp escape_codepoints(<<char, rest::binary>>, acc) do
    escape_codepoints(rest, [escape_char(char) | acc])
  end

  @compile {:inline, [escape_char: 1]}

  defp escape_char(?\\), do: "\\\\"
  defp escape_char(?\b), do: "\\b"
  defp escape_char(?\t), do: "\\t"
  defp escape_char(?\n), do: "\\n"
  defp escape_char(?\f), do: "\\f"
  defp escape_char(?\r), do: "\\r"
  defp escape_char(?'), do: "\\'"
  defp escape_char(char), do: <<char>>
end
