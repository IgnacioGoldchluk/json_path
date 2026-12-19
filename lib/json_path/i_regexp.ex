defmodule JSONPath.IRegexp do
  @moduledoc false

  use AbnfParsec,
    abnf_file: "priv/i_regexp.abnf",
    unbox: [
      "i-regexp",
      "branch",
      "piece",
      "quantifier",
      "range-quantifier",
      "QuantExact",
      "atom",
      "NormalChar",
      "charClass",
      "SingleCharEsc",
      "charClassEsc",
      "charClassExpr",
      "CCE1",
      "CCchar",
      "catEsc",
      "complEsc",
      "charProp",
      "IsCategory",
      "Letters",
      "Marks",
      "Numbers",
      "Punctuation",
      "Separators",
      "Symbols",
      "Others"
    ],
    transform: %{
      "NormalChar" => {:map, {JSONPath.IRegexp, :escape_normal_char, []}},
      "SingleCharEsc" => {:reduce, {List, :to_string, []}},
      "charClass" => {:reduce, {JSONPath.IRegexp, :translate_char_class, []}},
      "atom" => {:reduce, {JSONPath.IRegexp, :translate_atom, []}},
      "i-regexp" => {:reduce, {List, :to_string, []}}
    }

  @type mode :: :match | :search

  @doc false
  @spec compile(String.t(), mode()) :: {:ok, Regex.t()} | {:error, JSONPath.Error.t()}
  def compile(pattern, mode) when is_binary(pattern) and mode in [:match, :search] do
    with {:ok, translated} <- translate(pattern) do
      pcre_pattern =
        case mode do
          :match -> "\\A(?:#{translated})\\z"
          :search -> translated
        end

      case Regex.compile(pcre_pattern, "u") do
        {:ok, compiled} ->
          {:ok, compiled}

        {:error, {reason, _at}} ->
          {:error,
           %JSONPath.Error{
             type: :invalid_pattern,
             message: "invalid I-Regexp pattern: #{reason}",
             expression: pattern
           }}
      end
    end
  end

  @doc false
  @spec translate(String.t()) :: {:ok, String.t()} | {:error, JSONPath.Error.t()}
  def translate(pattern) when is_binary(pattern) do
    case i_regexp(pattern) do
      {:ok, [translated], "", _context, _line, _offset} ->
        {:ok, translated}

      {:ok, _partial, leftover, _context, _line, _offset} ->
        {:error,
         %JSONPath.Error{
           type: :invalid_pattern,
           message: "invalid I-Regexp pattern: unexpected '#{leftover}'",
           expression: pattern
         }}

      {:error, _message, rest, _context, _line, _offset} ->
        {:error,
         %JSONPath.Error{
           type: :invalid_pattern,
           message: "invalid I-Regexp pattern: unexpected '#{rest}'",
           expression: pattern
         }}
    end
  end

  @doc false
  def escape_normal_char(?^), do: "\\^"
  def escape_normal_char(?$), do: "\\$"
  def escape_normal_char(char) when is_integer(char), do: <<char::utf8>>
  def escape_normal_char(str) when is_binary(str), do: str

  @doc false
  def translate_char_class(["."]), do: "[^\\n\\r]"
  def translate_char_class(tokens), do: List.to_string(tokens)

  @doc false
  def translate_atom(["(", inner, ")"]), do: "(?:" <> inner <> ")"
  def translate_atom([token]), do: token
end
