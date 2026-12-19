defmodule JSONPath.Pattern do
  @moduledoc false

  alias JSONPath.IRegexp

  @type mode :: :match | :search
  @type format :: :rfc9485 | :pcre

  @spec compile(String.t(), mode(), format()) :: {:ok, Regex.t()} | {:error, JSONPath.Error.t()}
  def compile(pattern, mode, :rfc9485) when is_binary(pattern) and mode in [:match, :search] do
    IRegexp.compile(pattern, mode)
  end

  def compile(pattern, :search, :pcre) when is_binary(pattern) do
    compile_pcre("(*ANYCRLF)#{pattern}", pattern)
  end

  def compile(pattern, :match, :pcre) when is_binary(pattern) do
    with {:ok, _} <- compile_pcre("(*ANYCRLF)#{pattern}", pattern) do
      compile_pcre("(*ANYCRLF)\\A(?:#{pattern})\\z", pattern)
    end
  end

  defp compile_pcre(pcre_pattern, original_pattern) do
    case Regex.compile(pcre_pattern, "u") do
      {:ok, compiled} ->
        {:ok, compiled}

      {:error, {reason, _at}} ->
        {:error,
         %JSONPath.Error{
           type: :invalid_pattern,
           message: "invalid regex pattern: #{reason}",
           expression: original_pattern
         }}
    end
  end
end
