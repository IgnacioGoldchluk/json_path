defmodule JSONPath.ComplianceCase do
  @moduledoc false

  use ExUnit.CaseTemplate

  using do
    quote do
      import JSONPath.ComplianceCase
    end
  end

  def assert_compliance(%{"invalid_selector" => true, "selector" => selector} = testcase) do
    assert {:error, %JSONPath.Error{}} = JSONPath.values(testcase["document"], selector)
  end

  def assert_compliance(%{
        "selector" => selector,
        "document" => root,
        "result" => result,
        "result_paths" => result_paths
      })
      when not is_nil(result) do
    {:ok, value} = JSONPath.values(root, selector)

    assert value == result,
           "for query #{selector} and root #{inspect(root)}, expected: #{inspect(result)}, got: #{inspect(value)}"

    {:ok, paths} = JSONPath.paths(root, selector)

    assert paths == result_paths,
           "for query #{selector} and root #{inspect(root)}, expected paths: #{inspect(result_paths)}, got: #{inspect(paths)}"
  end

  def assert_compliance(%{
        "selector" => selector,
        "document" => root,
        "results" => results,
        "results_paths" => results_paths
      })
      when not is_nil(results) do
    {:ok, value} = JSONPath.values(root, selector)
    assert value in results, "no match for query #{selector} and root #{inspect(root)}"

    {:ok, paths} = JSONPath.paths(root, selector)
    assert paths in results_paths, "no path match for query #{selector} and root #{inspect(root)}"
  end

  def assert_compliance(testcase) do
    raise "Unexpected testcase format: #{inspect(testcase)}"
  end
end
