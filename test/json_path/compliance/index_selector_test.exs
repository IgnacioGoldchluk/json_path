defmodule JSONPath.Compliance.IndexSelectorTest do
  use JSONPath.ComplianceCase, async: true

  test "index selector, first element" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => ["first"],
      "result_paths" => ["$[0]"],
      "selector" => "$[0]"
    })
  end

  test "index selector, second element" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => ["second"],
      "result_paths" => ["$[1]"],
      "selector" => "$[1]"
    })
  end

  test "index selector, out of bound" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[2]"
    })
  end

  test "index selector, min exact index" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[-9007199254740991]"
    })
  end

  test "index selector, max exact index" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[9007199254740991]"
    })
  end

  test "index selector, min exact index - 1" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[-9007199254740992]"})
  end

  test "index selector, max exact index + 1" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[9007199254740992]"})
  end

  test "index selector, overflowing index" do
    assert_compliance(%{
      "invalid_selector" => true,
      "selector" =>
        "$[231584178474632390847141970017375815706539969331281128078915168015826259279872]"
    })
  end

  test "index selector, not actually an index, overflowing index leads into general text" do
    assert_compliance(%{
      "invalid_selector" => true,
      "selector" =>
        "$[231584178474632390847141970017375815706539969331281128078915168SomeRandomText]"
    })
  end

  test "index selector, negative" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => ["second"],
      "result_paths" => ["$[1]"],
      "selector" => "$[-1]"
    })
  end

  test "index selector, more negative" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => ["first"],
      "result_paths" => ["$[0]"],
      "selector" => "$[-2]"
    })
  end

  test "index selector, negative out of bound" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[-3]"
    })
  end

  test "index selector, on object" do
    assert_compliance(%{
      "document" => %{"foo" => 1},
      "result" => [],
      "result_paths" => [],
      "selector" => "$[0]"
    })
  end

  test "index selector, leading 0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[01]"})
  end

  test "index selector, decimal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[1.0]"})
  end

  test "index selector, plus" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[+1]"})
  end

  test "index selector, minus space" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[- 1]"})
  end

  test "index selector, -0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[-0]"})
  end

  test "index selector, leading -0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[-01]"})
  end

  test "index selector, null element" do
    assert_compliance(%{
      "document" => ["first", nil, "third"],
      "result" => [nil],
      "result_paths" => ["$[1]"],
      "selector" => "$[1]"
    })
  end
end
