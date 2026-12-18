defmodule JSONPath.Compliance.BasicTest do
  use JSONPath.ComplianceCase, async: true

  test "basic, root" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => [["first", "second"]],
      "result_paths" => ["$"],
      "selector" => "$"
    })
  end

  test "basic, no leading whitespace" do
    assert_compliance(%{"invalid_selector" => true, "selector" => " $"})
  end

  test "basic, no trailing whitespace" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$ "})
  end

  test "basic, empty query" do
    assert_compliance(%{"invalid_selector" => true, "selector" => ""})
  end

  test "basic, name shorthand" do
    assert_compliance(%{
      "document" => %{"a" => "A", "b" => "B"},
      "result" => ["A"],
      "result_paths" => ["$['a']"],
      "selector" => "$.a"
    })
  end

  test "basic, name shorthand, extended unicode ☺" do
    assert_compliance(%{
      "document" => %{"b" => "B", "☺" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['☺']"],
      "selector" => "$.☺"
    })
  end

  test "basic, name shorthand, supplementary plane character" do
    assert_compliance(%{
      "document" => %{"b" => "B", "😀" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['😀']"],
      "selector" => "$.😀"
    })
  end

  test "basic, name shorthand, underscore" do
    assert_compliance(%{
      "document" => %{"_" => "A", "_foo" => "B"},
      "result" => ["A"],
      "result_paths" => ["$['_']"],
      "selector" => "$._"
    })
  end

  test "basic, name shorthand, symbol" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$.&"})
  end

  test "basic, name shorthand, number" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$.1"})
  end

  test "basic, name shorthand, hyphen" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$.a-b"})
  end

  test "basic, name shorthand, absent data" do
    assert_compliance(%{
      "document" => %{"a" => "A", "b" => "B"},
      "result" => [],
      "result_paths" => [],
      "selector" => "$.c"
    })
  end

  test "basic, name shorthand, array data" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => [],
      "result_paths" => [],
      "selector" => "$.a"
    })
  end

  test "basic, name shorthand, object data, nested" do
    assert_compliance(%{
      "document" => %{"a" => %{"b" => %{"c" => "C"}}},
      "result" => ["C"],
      "result_paths" => ["$['a']['b']['c']"],
      "selector" => "$.a.b.c"
    })
  end

  test "basic, wildcard shorthand, object data" do
    assert_compliance(%{
      "document" => %{"a" => "A", "b" => "B"},
      "results" => [["A", "B"], ["B", "A"]],
      "results_paths" => [["$['a']", "$['b']"], ["$['b']", "$['a']"]],
      "selector" => "$.*"
    })
  end

  test "basic, wildcard shorthand, array data" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => ["first", "second"],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$.*"
    })
  end

  test "basic, wildcard selector, array data" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => ["first", "second"],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[*]"
    })
  end

  test "basic, wildcard shorthand, then name shorthand" do
    assert_compliance(%{
      "document" => %{"x" => %{"a" => "Ax", "b" => "Bx"}, "y" => %{"a" => "Ay", "b" => "By"}},
      "results" => [["Ax", "Ay"], ["Ay", "Ax"]],
      "results_paths" => [["$['x']['a']", "$['y']['a']"], ["$['y']['a']", "$['x']['a']"]],
      "selector" => "$.*.a"
    })
  end

  test "basic, multiple selectors" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [0, 2],
      "result_paths" => ["$[0]", "$[2]"],
      "selector" => "$[0,2]"
    })
  end

  test "basic, multiple selectors, space instead of comma" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[0 2]"})
  end

  test "basic, selector, leading comma" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[,0]"})
  end

  test "basic, selector, trailing comma" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[0,]"})
  end

  test "basic, selector, trailing comma, space" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[0, ]"})
  end

  test "basic, multiple selectors, name and index, array data" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [1],
      "result_paths" => ["$[1]"],
      "selector" => "$['a',1]"
    })
  end

  test "basic, multiple selectors, name and index, object data" do
    assert_compliance(%{
      "document" => %{"a" => 1, "b" => 2},
      "result" => [1],
      "result_paths" => ["$['a']"],
      "selector" => "$['a',1]"
    })
  end

  test "basic, multiple selectors, index and slice" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [1, 5, 6],
      "result_paths" => ["$[1]", "$[5]", "$[6]"],
      "selector" => "$[1,5:7]"
    })
  end

  test "basic, multiple selectors, index and slice, overlapping" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [1, 0, 1, 2],
      "result_paths" => ["$[1]", "$[0]", "$[1]", "$[2]"],
      "selector" => "$[1,0:3]"
    })
  end

  test "basic, multiple selectors, duplicate index" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [1, 1],
      "result_paths" => ["$[1]", "$[1]"],
      "selector" => "$[1,1]"
    })
  end

  test "basic, multiple selectors, wildcard and index" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 1],
      "result_paths" => [
        "$[0]",
        "$[1]",
        "$[2]",
        "$[3]",
        "$[4]",
        "$[5]",
        "$[6]",
        "$[7]",
        "$[8]",
        "$[9]",
        "$[1]"
      ],
      "selector" => "$[*,1]"
    })
  end

  test "basic, multiple selectors, wildcard and name" do
    assert_compliance(%{
      "document" => %{"a" => "A", "b" => "B"},
      "results" => [["A", "B", "A"], ["B", "A", "A"]],
      "results_paths" => [["$['a']", "$['b']", "$['a']"], ["$['b']", "$['a']", "$['a']"]],
      "selector" => "$[*,'a']"
    })
  end

  test "basic, multiple selectors, wildcard and slice" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 0, 1],
      "result_paths" => [
        "$[0]",
        "$[1]",
        "$[2]",
        "$[3]",
        "$[4]",
        "$[5]",
        "$[6]",
        "$[7]",
        "$[8]",
        "$[9]",
        "$[0]",
        "$[1]"
      ],
      "selector" => "$[*,0:2]"
    })
  end

  test "basic, multiple selectors, multiple wildcards" do
    assert_compliance(%{
      "document" => [0, 1, 2],
      "result" => [0, 1, 2, 0, 1, 2],
      "result_paths" => ["$[0]", "$[1]", "$[2]", "$[0]", "$[1]", "$[2]"],
      "selector" => "$[*,*]"
    })
  end

  test "basic, empty segment" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[]"})
  end

  test "basic, descendant segment, index" do
    assert_compliance(%{
      "document" => %{"o" => [0, 1, [2, 3]]},
      "result" => [1, 3],
      "result_paths" => ["$['o'][1]", "$['o'][2][1]"],
      "selector" => "$..[1]"
    })
  end

  test "basic, descendant segment, name shorthand" do
    assert_compliance(%{
      "document" => %{"o" => [%{"a" => "b"}, %{"a" => "c"}]},
      "result" => ["b", "c"],
      "result_paths" => ["$['o'][0]['a']", "$['o'][1]['a']"],
      "selector" => "$..a"
    })
  end

  test "basic, name shorthand, true" do
    assert_compliance(%{
      "document" => %{"_foo" => "B", "true" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['true']"],
      "selector" => "$.true"
    })
  end

  test "basic, name shorthand, false" do
    assert_compliance(%{
      "document" => %{"_foo" => "B", "false" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['false']"],
      "selector" => "$.false"
    })
  end

  test "basic, name shorthand, null" do
    assert_compliance(%{
      "document" => %{"_foo" => "B", "null" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['null']"],
      "selector" => "$.null"
    })
  end

  test "basic, descendant segment, wildcard shorthand, array data" do
    assert_compliance(%{
      "document" => [0, 1],
      "result" => [0, 1],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$..*"
    })
  end

  test "basic, descendant segment, wildcard selector, array data" do
    assert_compliance(%{
      "document" => [0, 1],
      "result" => [0, 1],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$..[*]"
    })
  end

  test "basic, descendant segment, wildcard selector, nested arrays" do
    assert_compliance(%{
      "document" => [[[1]], [2]],
      "results" => [[[[1]], [2], [1], 1, 2], [[[1]], [2], [1], 2, 1]],
      "results_paths" => [
        ["$[0]", "$[1]", "$[0][0]", "$[0][0][0]", "$[1][0]"],
        ["$[0]", "$[1]", "$[0][0]", "$[1][0]", "$[0][0][0]"]
      ],
      "selector" => "$..[*]"
    })
  end

  test "basic, descendant segment, wildcard selector, nested objects" do
    assert_compliance(%{
      "document" => %{"a" => %{"c" => %{"e" => 1}}, "b" => %{"d" => 2}},
      "results" => [
        [%{"c" => %{"e" => 1}}, %{"d" => 2}, %{"e" => 1}, 1, 2],
        [%{"c" => %{"e" => 1}}, %{"d" => 2}, %{"e" => 1}, 2, 1],
        [%{"c" => %{"e" => 1}}, %{"d" => 2}, 2, %{"e" => 1}, 1],
        [%{"d" => 2}, %{"c" => %{"e" => 1}}, %{"e" => 1}, 1, 2],
        [%{"d" => 2}, %{"c" => %{"e" => 1}}, %{"e" => 1}, 2, 1],
        [%{"d" => 2}, %{"c" => %{"e" => 1}}, 2, %{"e" => 1}, 1]
      ],
      "results_paths" => [
        ["$['a']", "$['b']", "$['a']['c']", "$['a']['c']['e']", "$['b']['d']"],
        ["$['a']", "$['b']", "$['a']['c']", "$['b']['d']", "$['a']['c']['e']"],
        ["$['a']", "$['b']", "$['b']['d']", "$['a']['c']", "$['a']['c']['e']"],
        ["$['b']", "$['a']", "$['a']['c']", "$['a']['c']['e']", "$['b']['d']"],
        ["$['b']", "$['a']", "$['a']['c']", "$['b']['d']", "$['a']['c']['e']"],
        ["$['b']", "$['a']", "$['b']['d']", "$['a']['c']", "$['a']['c']['e']"]
      ],
      "selector" => "$..[*]"
    })
  end

  test "basic, descendant segment, wildcard shorthand, object data" do
    assert_compliance(%{
      "document" => %{"a" => "b"},
      "result" => ["b"],
      "result_paths" => ["$['a']"],
      "selector" => "$..*"
    })
  end

  test "basic, descendant segment, wildcard shorthand, nested data" do
    assert_compliance(%{
      "document" => %{"o" => [%{"a" => "b"}]},
      "result" => [[%{"a" => "b"}], %{"a" => "b"}, "b"],
      "result_paths" => ["$['o']", "$['o'][0]", "$['o'][0]['a']"],
      "selector" => "$..*"
    })
  end

  test "basic, descendant segment, multiple selectors" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => ["b", "e", "c", "f"],
      "result_paths" => ["$[0]['a']", "$[0]['d']", "$[1]['a']", "$[1]['d']"],
      "selector" => "$..['a','d']"
    })
  end

  test "basic, descendant segment, object traversal, multiple selectors" do
    assert_compliance(%{
      "document" => %{"x" => %{"a" => "b", "d" => "e"}, "y" => %{"a" => "c", "d" => "f"}},
      "results" => [["b", "e", "c", "f"], ["c", "f", "b", "e"]],
      "results_paths" => [
        ["$['x']['a']", "$['x']['d']", "$['y']['a']", "$['y']['d']"],
        ["$['y']['a']", "$['y']['d']", "$['x']['a']", "$['x']['d']"]
      ],
      "selector" => "$..['a','d']"
    })
  end

  test "basic, bald descendant segment" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$.."})
  end

  test "basic, current node identifier without filter selector" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[@.a]"})
  end

  test "basic, root node identifier in brackets without filter selector" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[$.a]"})
  end

  test "basic, root identifier followed by number" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$1"})
  end

  test "basic, wildcard shorthand without dot" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$*"})
  end

  test "basic, repeated root identifier" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$$"})
  end

  test "basic, unclosed bracketed selection" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[*"})
  end

  test "basic, function call outside filter selector" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$.a.length()"})
  end
end
