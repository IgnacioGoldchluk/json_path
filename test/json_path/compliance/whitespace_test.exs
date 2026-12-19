defmodule JSONPath.Compliance.WhitespaceTest do
  use JSONPath.ComplianceCase, async: true

  test "whitespace, filter, nonbreaking space before a segment is invalid" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$\u00A0.a"})
  end

  test "whitespace, filter, space between question mark and expression" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[? @.a]"
    })
  end

  test "whitespace, filter, newline between question mark and expression" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?\n@.a]"
    })
  end

  test "whitespace, filter, tab between question mark and expression" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?\t@.a]"
    })
  end

  test "whitespace, filter, return between question mark and expression" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?\r@.a]"
    })
  end

  test "whitespace, filter, space between question mark and parenthesized expression" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[? (@.a)]"
    })
  end

  test "whitespace, filter, newline between question mark and parenthesized expression" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?\n(@.a)]"
    })
  end

  test "whitespace, filter, tab between question mark and parenthesized expression" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?\t(@.a)]"
    })
  end

  test "whitespace, filter, return between question mark and parenthesized expression" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?\r(@.a)]"
    })
  end

  test "whitespace, filter, space between parenthesized expression and bracket" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?(@.a) ]"
    })
  end

  test "whitespace, filter, newline between parenthesized expression and bracket" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?(@.a)\n]"
    })
  end

  test "whitespace, filter, tab between parenthesized expression and bracket" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?(@.a)\t]"
    })
  end

  test "whitespace, filter, return between parenthesized expression and bracket" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?(@.a)\r]"
    })
  end

  test "whitespace, filter, space between bracket and question mark" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[ ?@.a]"
    })
  end

  test "whitespace, filter, newline between bracket and question mark" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[\n?@.a]"
    })
  end

  test "whitespace, filter, tab between bracket and question mark" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[\t?@.a]"
    })
  end

  test "whitespace, filter, return between bracket and question mark" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[\r?@.a]"
    })
  end

  test "whitespace, filter, space before the closing parenthesis of a comparison" do
    assert_compliance(%{
      "document" => [0],
      "result" => [0],
      "result_paths" => ["$[0]"],
      "selector" => "$[?(1 == 1 )]"
    })
  end

  test "whitespace, filter, trailing space after the final segment is invalid" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$.a "})
  end

  test "whitespace, filter, space inside a singular index segment is invalid" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@[ 0 ] == 1]"})
  end

  test "whitespace, filter, space inside a singular name segment is invalid" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@['a' ] == 1]"})
  end

  test "whitespace, functions, space between function name and parenthesis" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count (@.*)==1]"})
  end

  test "whitespace, functions, newline between function name and parenthesis" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count\n(@.*)==1]"})
  end

  test "whitespace, functions, tab between function name and parenthesis" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count\t(@.*)==1]"})
  end

  test "whitespace, functions, return between function name and parenthesis" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count\r(@.*)==1]"})
  end

  test "whitespace, functions, space between parenthesis and arg" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?count( @.*)==1]"
    })
  end

  test "whitespace, functions, newline between parenthesis and arg" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?count(\n@.*)==1]"
    })
  end

  test "whitespace, functions, tab between parenthesis and arg" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?count(\t@.*)==1]"
    })
  end

  test "whitespace, functions, return between parenthesis and arg" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?count(\r@.*)==1]"
    })
  end

  test "whitespace, functions, space between arg and comma" do
    assert_compliance(%{
      "document" => ["foo", "123"],
      "result" => ["foo"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@ ,'[a-z]+')]"
    })
  end

  test "whitespace, functions, newline between arg and comma" do
    assert_compliance(%{
      "document" => ["foo", "123"],
      "result" => ["foo"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@\n,'[a-z]+')]"
    })
  end

  test "whitespace, functions, tab between arg and comma" do
    assert_compliance(%{
      "document" => ["foo", "123"],
      "result" => ["foo"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@\t,'[a-z]+')]"
    })
  end

  test "whitespace, functions, return between arg and comma" do
    assert_compliance(%{
      "document" => ["foo", "123"],
      "result" => ["foo"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@\r,'[a-z]+')]"
    })
  end

  test "whitespace, functions, space between comma and arg" do
    assert_compliance(%{
      "document" => ["foo", "123"],
      "result" => ["foo"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@, '[a-z]+')]"
    })
  end

  test "whitespace, functions, newline between comma and arg" do
    assert_compliance(%{
      "document" => ["foo", "123"],
      "result" => ["foo"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@,\n'[a-z]+')]"
    })
  end

  test "whitespace, functions, tab between comma and arg" do
    assert_compliance(%{
      "document" => ["foo", "123"],
      "result" => ["foo"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@,\t'[a-z]+')]"
    })
  end

  test "whitespace, functions, return between comma and arg" do
    assert_compliance(%{
      "document" => ["foo", "123"],
      "result" => ["foo"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@,\r'[a-z]+')]"
    })
  end

  test "whitespace, functions, space between arg and parenthesis" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?count(@.* )==1]"
    })
  end

  test "whitespace, functions, newline between arg and parenthesis" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?count(@.*\n)==1]"
    })
  end

  test "whitespace, functions, tab between arg and parenthesis" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?count(@.*\t)==1]"
    })
  end

  test "whitespace, functions, return between arg and parenthesis" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?count(@.*\r)==1]"
    })
  end

  test "whitespace, functions, spaces in a relative singular selector" do
    assert_compliance(%{
      "document" => [%{"a" => %{"b" => "foo"}}, %{}],
      "result" => [%{"a" => %{"b" => "foo"}}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?length(@ .a .b) == 3]"
    })
  end

  test "whitespace, functions, newlines in a relative singular selector" do
    assert_compliance(%{
      "document" => [%{"a" => %{"b" => "foo"}}, %{}],
      "result" => [%{"a" => %{"b" => "foo"}}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?length(@\n.a\n.b) == 3]"
    })
  end

  test "whitespace, functions, tabs in a relative singular selector" do
    assert_compliance(%{
      "document" => [%{"a" => %{"b" => "foo"}}, %{}],
      "result" => [%{"a" => %{"b" => "foo"}}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?length(@\t.a\t.b) == 3]"
    })
  end

  test "whitespace, functions, returns in a relative singular selector" do
    assert_compliance(%{
      "document" => [%{"a" => %{"b" => "foo"}}, %{}],
      "result" => [%{"a" => %{"b" => "foo"}}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?length(@\r.a\r.b) == 3]"
    })
  end

  test "whitespace, functions, spaces in an absolute singular selector" do
    assert_compliance(%{
      "document" => [%{"a" => "foo"}, %{}],
      "result" => ["foo"],
      "result_paths" => ["$[0]['a']"],
      "selector" => "$..[?length(@)==length($ [0] .a)]"
    })
  end

  test "whitespace, functions, newlines in an absolute singular selector" do
    assert_compliance(%{
      "document" => [%{"a" => "foo"}, %{}],
      "result" => ["foo"],
      "result_paths" => ["$[0]['a']"],
      "selector" => "$..[?length(@)==length($\n[0]\n.a)]"
    })
  end

  test "whitespace, functions, tabs in an absolute singular selector" do
    assert_compliance(%{
      "document" => [%{"a" => "foo"}, %{}],
      "result" => ["foo"],
      "result_paths" => ["$[0]['a']"],
      "selector" => "$..[?length(@)==length($\t[0]\t.a)]"
    })
  end

  test "whitespace, functions, returns in an absolute singular selector" do
    assert_compliance(%{
      "document" => [%{"a" => "foo"}, %{}],
      "result" => ["foo"],
      "result_paths" => ["$[0]['a']"],
      "selector" => "$..[?length(@)==length($\r[0]\r.a)]"
    })
  end

  test "whitespace, operators, space before ||" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"c" => 3}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a ||@.b]"
    })
  end

  test "whitespace, operators, newline before ||" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"c" => 3}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a\n||@.b]"
    })
  end

  test "whitespace, operators, tab before ||" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"c" => 3}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a\t||@.b]"
    })
  end

  test "whitespace, operators, return before ||" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"c" => 3}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a\r||@.b]"
    })
  end

  test "whitespace, operators, space after ||" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"c" => 3}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a|| @.b]"
    })
  end

  test "whitespace, operators, newline after ||" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"c" => 3}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a||\n@.b]"
    })
  end

  test "whitespace, operators, tab after ||" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"c" => 3}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a||\t@.b]"
    })
  end

  test "whitespace, operators, return after ||" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"c" => 3}],
      "result" => [%{"a" => 1}, %{"b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a||\r@.b]"
    })
  end

  test "whitespace, operators, space before &&" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[2]"],
      "selector" => "$[?@.a &&@.b]"
    })
  end

  test "whitespace, operators, newline before &&" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[2]"],
      "selector" => "$[?@.a\n&&@.b]"
    })
  end

  test "whitespace, operators, tab before &&" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[2]"],
      "selector" => "$[?@.a\t&&@.b]"
    })
  end

  test "whitespace, operators, return before &&" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[2]"],
      "selector" => "$[?@.a\r&&@.b]"
    })
  end

  test "whitespace, operators, space after &&" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[2]"],
      "selector" => "$[?@.a&& @.b]"
    })
  end

  test "whitespace, operators, newline after &&" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[2]"],
      "selector" => "$[?@.a&& @.b]"
    })
  end

  test "whitespace, operators, tab after &&" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[2]"],
      "selector" => "$[?@.a&& @.b]"
    })
  end

  test "whitespace, operators, return after &&" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[2]"],
      "selector" => "$[?@.a&& @.b]"
    })
  end

  test "whitespace, operators, space before ==" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 1}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a ==@.b]"
    })
  end

  test "whitespace, operators, newline before ==" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 1}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a\n==@.b]"
    })
  end

  test "whitespace, operators, tab before ==" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 1}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a\t==@.b]"
    })
  end

  test "whitespace, operators, return before ==" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 1}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a\r==@.b]"
    })
  end

  test "whitespace, operators, space after ==" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 1}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a== @.b]"
    })
  end

  test "whitespace, operators, newline after ==" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 1}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==\n@.b]"
    })
  end

  test "whitespace, operators, tab after ==" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 1}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==\t@.b]"
    })
  end

  test "whitespace, operators, return after ==" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 1}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==\r@.b]"
    })
  end

  test "whitespace, operators, space before !=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a !=@.b]"
    })
  end

  test "whitespace, operators, newline before !=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a\n!=@.b]"
    })
  end

  test "whitespace, operators, tab before !=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a\t!=@.b]"
    })
  end

  test "whitespace, operators, return before !=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a\r!=@.b]"
    })
  end

  test "whitespace, operators, space after !=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!= @.b]"
    })
  end

  test "whitespace, operators, newline after !=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!=\n@.b]"
    })
  end

  test "whitespace, operators, tab after !=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!=\t@.b]"
    })
  end

  test "whitespace, operators, return after !=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!=\r@.b]"
    })
  end

  test "whitespace, operators, space before <" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a <@.b]"
    })
  end

  test "whitespace, operators, newline before <" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a\n<@.b]"
    })
  end

  test "whitespace, operators, tab before <" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a\t<@.b]"
    })
  end

  test "whitespace, operators, return before <" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a\r<@.b]"
    })
  end

  test "whitespace, operators, space after <" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a< @.b]"
    })
  end

  test "whitespace, operators, newline after <" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a<\n@.b]"
    })
  end

  test "whitespace, operators, tab after <" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a<\t@.b]"
    })
  end

  test "whitespace, operators, return after <" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a<\r@.b]"
    })
  end

  test "whitespace, operators, space before >" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.b >@.a]"
    })
  end

  test "whitespace, operators, newline before >" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.b\n>@.a]"
    })
  end

  test "whitespace, operators, tab before >" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.b\t>@.a]"
    })
  end

  test "whitespace, operators, return before >" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.b\r>@.a]"
    })
  end

  test "whitespace, operators, space after >" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.b> @.a]"
    })
  end

  test "whitespace, operators, newline after >" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.b>\n@.a]"
    })
  end

  test "whitespace, operators, tab after >" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.b>\t@.a]"
    })
  end

  test "whitespace, operators, return after >" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result" => [%{"a" => 1, "b" => 2}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.b>\r@.a]"
    })
  end

  test "whitespace, operators, space before <=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a <=@.b]"
    })
  end

  test "whitespace, operators, newline before <=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a\n<=@.b]"
    })
  end

  test "whitespace, operators, tab before <=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a\t<=@.b]"
    })
  end

  test "whitespace, operators, return before <=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a\r<=@.b]"
    })
  end

  test "whitespace, operators, space after <=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a<= @.b]"
    })
  end

  test "whitespace, operators, newline after <=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a<=\n@.b]"
    })
  end

  test "whitespace, operators, tab after <=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a<=\t@.b]"
    })
  end

  test "whitespace, operators, return after <=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a<=\r@.b]"
    })
  end

  test "whitespace, operators, space before >=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.b >=@.a]"
    })
  end

  test "whitespace, operators, newline before >=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.b\n>=@.a]"
    })
  end

  test "whitespace, operators, tab before >=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.b\t>=@.a]"
    })
  end

  test "whitespace, operators, return before >=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.b\r>=@.a]"
    })
  end

  test "whitespace, operators, space after >=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.b>= @.a]"
    })
  end

  test "whitespace, operators, newline after >=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.b>=\n@.a]"
    })
  end

  test "whitespace, operators, tab after >=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.b>=\t@.a]"
    })
  end

  test "whitespace, operators, return after >=" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}, %{"a" => 2, "b" => 1}],
      "result" => [%{"a" => 1, "b" => 1}, %{"a" => 1, "b" => 2}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.b>=\r@.a]"
    })
  end

  test "whitespace, operators, space between logical not and test expression" do
    assert_compliance(%{
      "document" => [%{"a" => "a", "d" => "e"}, %{"d" => "f"}, %{"a" => "d", "d" => "f"}],
      "result" => [%{"d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?! @.a]"
    })
  end

  test "whitespace, operators, newline between logical not and test expression" do
    assert_compliance(%{
      "document" => [%{"a" => "a", "d" => "e"}, %{"d" => "f"}, %{"a" => "d", "d" => "f"}],
      "result" => [%{"d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?!\n@.a]"
    })
  end

  test "whitespace, operators, tab between logical not and test expression" do
    assert_compliance(%{
      "document" => [%{"a" => "a", "d" => "e"}, %{"d" => "f"}, %{"a" => "d", "d" => "f"}],
      "result" => [%{"d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?!\t@.a]"
    })
  end

  test "whitespace, operators, return between logical not and test expression" do
    assert_compliance(%{
      "document" => [%{"a" => "a", "d" => "e"}, %{"d" => "f"}, %{"a" => "d", "d" => "f"}],
      "result" => [%{"d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?!\r@.a]"
    })
  end

  test "whitespace, operators, space between logical not and parenthesized expression" do
    assert_compliance(%{
      "document" => [
        %{"a" => "a", "d" => "e"},
        %{"a" => "b", "d" => "f"},
        %{"a" => "d", "d" => "f"}
      ],
      "result" => [%{"a" => "a", "d" => "e"}, %{"a" => "d", "d" => "f"}],
      "result_paths" => ["$[0]", "$[2]"],
      "selector" => "$[?! (@.a=='b')]"
    })
  end

  test "whitespace, operators, newline between logical not and parenthesized expression" do
    assert_compliance(%{
      "document" => [
        %{"a" => "a", "d" => "e"},
        %{"a" => "b", "d" => "f"},
        %{"a" => "d", "d" => "f"}
      ],
      "result" => [%{"a" => "a", "d" => "e"}, %{"a" => "d", "d" => "f"}],
      "result_paths" => ["$[0]", "$[2]"],
      "selector" => "$[?!\n(@.a=='b')]"
    })
  end

  test "whitespace, operators, tab between logical not and parenthesized expression" do
    assert_compliance(%{
      "document" => [
        %{"a" => "a", "d" => "e"},
        %{"a" => "b", "d" => "f"},
        %{"a" => "d", "d" => "f"}
      ],
      "result" => [%{"a" => "a", "d" => "e"}, %{"a" => "d", "d" => "f"}],
      "result_paths" => ["$[0]", "$[2]"],
      "selector" => "$[?!\t(@.a=='b')]"
    })
  end

  test "whitespace, operators, return between logical not and parenthesized expression" do
    assert_compliance(%{
      "document" => [
        %{"a" => "a", "d" => "e"},
        %{"a" => "b", "d" => "f"},
        %{"a" => "d", "d" => "f"}
      ],
      "result" => [%{"a" => "a", "d" => "e"}, %{"a" => "d", "d" => "f"}],
      "result_paths" => ["$[0]", "$[2]"],
      "selector" => "$[?!\r(@.a=='b')]"
    })
  end

  test "whitespace, selectors, space between root and bracket" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$ ['a']"
    })
  end

  test "whitespace, selectors, newline between root and bracket" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$\n['a']"
    })
  end

  test "whitespace, selectors, tab between root and bracket" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$\t['a']"
    })
  end

  test "whitespace, selectors, return between root and bracket" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$\r['a']"
    })
  end

  test "whitespace, selectors, space between bracket and bracket" do
    assert_compliance(%{
      "document" => %{"a" => %{"b" => "ab"}},
      "result" => ["ab"],
      "result_paths" => ["$['a']['b']"],
      "selector" => "$['a'] ['b']"
    })
  end

  test "whitespace, selectors, newline between bracket and bracket" do
    assert_compliance(%{
      "document" => %{"a" => %{"b" => "ab"}},
      "result" => ["ab"],
      "result_paths" => ["$['a']['b']"],
      "selector" => "$['a'] \n['b']"
    })
  end

  test "whitespace, selectors, tab between bracket and bracket" do
    assert_compliance(%{
      "document" => %{"a" => %{"b" => "ab"}},
      "result" => ["ab"],
      "result_paths" => ["$['a']['b']"],
      "selector" => "$['a'] \t['b']"
    })
  end

  test "whitespace, selectors, return between bracket and bracket" do
    assert_compliance(%{
      "document" => %{"a" => %{"b" => "ab"}},
      "result" => ["ab"],
      "result_paths" => ["$['a']['b']"],
      "selector" => "$['a'] \r['b']"
    })
  end

  test "whitespace, selectors, space between root and dot" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$ .a"
    })
  end

  test "whitespace, selectors, newline between root and dot" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$\n.a"
    })
  end

  test "whitespace, selectors, tab between root and dot" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$\t.a"
    })
  end

  test "whitespace, selectors, return between root and dot" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$\r.a"
    })
  end

  test "whitespace, selectors, space between dot and name" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$. a"})
  end

  test "whitespace, selectors, newline between dot and name" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$.\na"})
  end

  test "whitespace, selectors, tab between dot and name" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$.\ta"})
  end

  test "whitespace, selectors, return between dot and name" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$.\ra"})
  end

  test "whitespace, selectors, space between recursive descent and name" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$.. a"})
  end

  test "whitespace, selectors, newline between recursive descent and name" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$..\na"})
  end

  test "whitespace, selectors, tab between recursive descent and name" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$..\ta"})
  end

  test "whitespace, selectors, return between recursive descent and name" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$..\ra"})
  end

  test "whitespace, selectors, space between bracket and selector" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$[ 'a']"
    })
  end

  test "whitespace, selectors, newline between bracket and selector" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$[\n'a']"
    })
  end

  test "whitespace, selectors, tab between bracket and selector" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$[\t'a']"
    })
  end

  test "whitespace, selectors, return between bracket and selector" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$[\r'a']"
    })
  end

  test "whitespace, selectors, space between selector and bracket" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$['a' ]"
    })
  end

  test "whitespace, selectors, newline between selector and bracket" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$['a'\n]"
    })
  end

  test "whitespace, selectors, tab between selector and bracket" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$['a'\t]"
    })
  end

  test "whitespace, selectors, return between selector and bracket" do
    assert_compliance(%{
      "document" => %{"a" => "ab"},
      "result" => ["ab"],
      "result_paths" => ["$['a']"],
      "selector" => "$['a'\r]"
    })
  end

  test "whitespace, selectors, space between selector and comma" do
    assert_compliance(%{
      "document" => %{"a" => "ab", "b" => "bc"},
      "result" => ["ab", "bc"],
      "result_paths" => ["$['a']", "$['b']"],
      "selector" => "$['a' ,'b']"
    })
  end

  test "whitespace, selectors, newline between selector and comma" do
    assert_compliance(%{
      "document" => %{"a" => "ab", "b" => "bc"},
      "result" => ["ab", "bc"],
      "result_paths" => ["$['a']", "$['b']"],
      "selector" => "$['a'\n,'b']"
    })
  end

  test "whitespace, selectors, tab between selector and comma" do
    assert_compliance(%{
      "document" => %{"a" => "ab", "b" => "bc"},
      "result" => ["ab", "bc"],
      "result_paths" => ["$['a']", "$['b']"],
      "selector" => "$['a'\t,'b']"
    })
  end

  test "whitespace, selectors, return between selector and comma" do
    assert_compliance(%{
      "document" => %{"a" => "ab", "b" => "bc"},
      "result" => ["ab", "bc"],
      "result_paths" => ["$['a']", "$['b']"],
      "selector" => "$['a'\r,'b']"
    })
  end

  test "whitespace, selectors, space between comma and selector" do
    assert_compliance(%{
      "document" => %{"a" => "ab", "b" => "bc"},
      "result" => ["ab", "bc"],
      "result_paths" => ["$['a']", "$['b']"],
      "selector" => "$['a', 'b']"
    })
  end

  test "whitespace, selectors, newline between comma and selector" do
    assert_compliance(%{
      "document" => %{"a" => "ab", "b" => "bc"},
      "result" => ["ab", "bc"],
      "result_paths" => ["$['a']", "$['b']"],
      "selector" => "$['a',\n'b']"
    })
  end

  test "whitespace, selectors, tab between comma and selector" do
    assert_compliance(%{
      "document" => %{"a" => "ab", "b" => "bc"},
      "result" => ["ab", "bc"],
      "result_paths" => ["$['a']", "$['b']"],
      "selector" => "$['a',\t'b']"
    })
  end

  test "whitespace, selectors, return between comma and selector" do
    assert_compliance(%{
      "document" => %{"a" => "ab", "b" => "bc"},
      "result" => ["ab", "bc"],
      "result_paths" => ["$['a']", "$['b']"],
      "selector" => "$['a',\r'b']"
    })
  end

  test "whitespace, slice, space between start and colon" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1 :5:2]"
    })
  end

  test "whitespace, slice, newline between start and colon" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1\n:5:2]"
    })
  end

  test "whitespace, slice, tab between start and colon" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1\t:5:2]"
    })
  end

  test "whitespace, slice, return between start and colon" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1\r:5:2]"
    })
  end

  test "whitespace, slice, space between colon and end" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1: 5:2]"
    })
  end

  test "whitespace, slice, newline between colon and end" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1:\n5:2]"
    })
  end

  test "whitespace, slice, tab between colon and end" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1:\t5:2]"
    })
  end

  test "whitespace, slice, return between colon and end" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1:\r5:2]"
    })
  end

  test "whitespace, slice, space between end and colon" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1:5 :2]"
    })
  end

  test "whitespace, slice, newline between end and colon" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1:5\n:2]"
    })
  end

  test "whitespace, slice, tab between end and colon" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1:5\t:2]"
    })
  end

  test "whitespace, slice, return between end and colon" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1:5\r:2]"
    })
  end

  test "whitespace, slice, space between colon and step" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1:5: 2]"
    })
  end

  test "whitespace, slice, newline between colon and step" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1:5:\n2]"
    })
  end

  test "whitespace, slice, tab between colon and step" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1:5:\t2]"
    })
  end

  test "whitespace, slice, return between colon and step" do
    assert_compliance(%{
      "document" => [1, 2, 3, 4, 5, 6],
      "result" => [2, 4],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[1:5:\r2]"
    })
  end
end
