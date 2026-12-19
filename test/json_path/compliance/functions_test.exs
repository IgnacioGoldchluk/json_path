defmodule JSONPath.Compliance.FunctionsTest do
  use JSONPath.ComplianceCase, async: true

  test "functions, count, count function" do
    assert_compliance(%{
      "document" => [%{"a" => [1, 2, 3]}, %{"a" => [1], "d" => "f"}, %{"a" => 1, "d" => "f"}],
      "result" => [%{"a" => [1, 2, 3]}, %{"a" => [1], "d" => "f"}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?count(@..*)>2]"
    })
  end

  test "functions, count, single-node arg" do
    assert_compliance(%{
      "document" => [%{"a" => [1, 2, 3]}, %{"a" => [1], "d" => "f"}, %{"a" => 1, "d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?count(@.a)>1]"
    })
  end

  test "functions, count, multiple-selector arg" do
    assert_compliance(%{
      "document" => [%{"a" => [1, 2, 3]}, %{"a" => [1], "d" => "f"}, %{"a" => 1, "d" => "f"}],
      "result" => [%{"a" => [1], "d" => "f"}, %{"a" => 1, "d" => "f"}],
      "result_paths" => ["$[1]", "$[2]"],
      "selector" => "$[?count(@['a','d'])>1]"
    })
  end

  test "functions, count, non-query arg, number" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count(1)>2]"})
  end

  test "functions, count, non-query arg, string" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count('string')>2]"})
  end

  test "functions, count, non-query arg, true" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count(true)>2]"})
  end

  test "functions, count, non-query arg, false" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count(false)>2]"})
  end

  test "functions, count, non-query arg, null" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count(null)>2]"})
  end

  test "functions, count, result must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count(@..*)]"})
  end

  test "functions, count, no params" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count()==1]"})
  end

  test "functions, count, too many params" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?count(@.a,@.b)==1]"})
  end

  test "functions, length, string data" do
    assert_compliance(%{
      "document" => [%{"a" => "ab"}, %{"a" => "d"}],
      "result" => [%{"a" => "ab"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?length(@.a)>=2]"
    })
  end

  test "functions, length, string data, unicode" do
    assert_compliance(%{
      "document" => ["☺", "☺☺", "☺☺☺", "ж", "жж", "жжж", "磨", "阿美", "形声字"],
      "result" => ["☺☺", "жж", "阿美"],
      "result_paths" => ["$[1]", "$[4]", "$[7]"],
      "selector" => "$[?length(@)==2]"
    })
  end

  test "functions, length, length counts a supplementary Unicode character once" do
    assert_compliance(%{
      "document" => ["😀"],
      "result" => ["😀"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?length(@) == 1]"
    })
  end

  test "functions, length, array data" do
    assert_compliance(%{
      "document" => [%{"a" => [1, 2, 3]}, %{"a" => [1]}],
      "result" => [%{"a" => [1, 2, 3]}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?length(@.a)>=2]"
    })
  end

  test "functions, length, missing data" do
    assert_compliance(%{
      "document" => [%{"d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?length(@.a)>=2]"
    })
  end

  test "functions, length, number arg" do
    assert_compliance(%{
      "document" => [%{"d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?length(1)>=2]"
    })
  end

  test "functions, length, true arg" do
    assert_compliance(%{
      "document" => [%{"d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?length(true)>=2]"
    })
  end

  test "functions, length, false arg" do
    assert_compliance(%{
      "document" => [%{"d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?length(false)>=2]"
    })
  end

  test "functions, length, null arg" do
    assert_compliance(%{
      "document" => [%{"d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?length(null)>=2]"
    })
  end

  test "functions, length, result must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?length(@.a)]"})
  end

  test "functions, length, no params" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?length()==1]"})
  end

  test "functions, length, too many params" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?length(@.a,@.b)==1]"})
  end

  test "functions, length, non-singular query arg" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?length(@.*)<3]"})
  end

  test "functions, length, arg is a function expression" do
    assert_compliance(%{
      "document" => %{"c" => "cd", "values" => [%{"a" => "ab"}, %{"a" => "d"}]},
      "result" => [%{"a" => "ab"}],
      "result_paths" => ["$['values'][0]"],
      "selector" => "$.values[?length(@.a)==length(value($..c))]"
    })
  end

  test "functions, length, arg is special nothing" do
    assert_compliance(%{
      "document" => [%{"a" => "ab"}, %{"c" => "d"}, %{"a" => nil}],
      "result" => [%{"a" => "ab"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?length(value(@.a))>0]"
    })
  end

  test "functions, length, non-singular query arg, multiple index selectors" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?length(@[1, 2])<3]"})
  end

  test "functions, length, non-singular query arg, multiple name selectors" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?length(@['a', 'b'])<3]"})
  end

  test "functions, match, found match" do
    assert_compliance(%{
      "document" => [%{"a" => "ab"}],
      "result" => [%{"a" => "ab"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?match(@.a, 'a.*')]"
    })
  end

  test "functions, match, double quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "ab"}],
      "result" => [%{"a" => "ab"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?match(@.a, \"a.*\")]"
    })
  end

  test "functions, match, regex from the document" do
    assert_compliance(%{
      "document" => %{
        "regex" => "b.?b",
        "values" => ["abc", "bcd", "bab", "bba", "bbab", "b", true, [], %{}]
      },
      "result" => ["bab"],
      "result_paths" => ["$['values'][2]"],
      "selector" => "$.values[?match(@, $.regex)]"
    })
  end

  test "functions, match, don't select match" do
    assert_compliance(%{
      "document" => [%{"a" => "ab"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?!match(@.a, 'a.*')]"
    })
  end

  test "functions, match, not a match" do
    assert_compliance(%{
      "document" => [%{"a" => "bc"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?match(@.a, 'a.*')]"
    })
  end

  test "functions, match, select non-match" do
    assert_compliance(%{
      "document" => [%{"a" => "bc"}],
      "result" => [%{"a" => "bc"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?!match(@.a, 'a.*')]"
    })
  end

  test "functions, match, non-string first arg" do
    assert_compliance(%{
      "document" => [%{"a" => "bc"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?match(1, 'a.*')]"
    })
  end

  test "functions, match, non-string second arg" do
    assert_compliance(%{
      "document" => [%{"a" => "bc"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?match(@.a, 1)]"
    })
  end

  test "functions, match, filter, match function, unicode char class, uppercase" do
    assert_compliance(%{
      "document" => ["ж", "Ж", "1", "жЖ", true, [], %{}],
      "result" => ["Ж"],
      "result_paths" => ["$[1]"],
      "selector" => "$[?match(@, '\\\\p{Lu}')]"
    })
  end

  test "functions, match, filter, match function, unicode char class negated, uppercase" do
    assert_compliance(%{
      "document" => ["ж", "Ж", "1", true, [], %{}],
      "result" => ["ж", "1"],
      "result_paths" => ["$[0]", "$[2]"],
      "selector" => "$[?match(@, '\\\\P{Lu}')]"
    })
  end

  test "functions, match, filter, match function, unicode, surrogate pair" do
    assert_compliance(%{
      "document" => ["a𐄁b", "ab", "1", true, [], %{}],
      "result" => ["a𐄁b"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?match(@, 'a.b')]"
    })
  end

  test "functions, match, dot matcher on \\u2028" do
    assert_compliance(%{
      "document" => ["\u2028", "\r", "\n", true, [], %{}],
      "result" => ["\u2028"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?match(@, '.')]"
    })
  end

  test "functions, match, dot matcher on \\u2029" do
    assert_compliance(%{
      "document" => ["\u2029", "\r", "\n", true, [], %{}],
      "result" => ["\u2029"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?match(@, '.')]"
    })
  end

  test "functions, match, result cannot be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?match(@.a, 'a.*')==true]"})
  end

  test "functions, match, too few params" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?match(@.a)==1]"})
  end

  test "functions, match, too many params" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?match(@.a,@.b,@.c)==1]"})
  end

  test "functions, match, missing closing parenthesis" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?match(@.a, 'a.*']"})
  end

  test "functions, match, arg is a function expression" do
    assert_compliance(%{
      "document" => %{"regex" => "a.*", "values" => [%{"a" => "ab"}, %{"a" => "ba"}]},
      "result" => [%{"a" => "ab"}],
      "result_paths" => ["$['values'][0]"],
      "selector" => "$.values[?match(@.a, value($..['regex']))]"
    })
  end

  test "functions, match, dot in character class" do
    assert_compliance(%{
      "document" => ["abc", "a.c", "axc"],
      "result" => ["abc", "a.c"],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?match(@, 'a[.b]c')]"
    })
  end

  test "functions, match, escaped dot" do
    assert_compliance(%{
      "document" => ["abc", "a.c", "axc"],
      "result" => ["a.c"],
      "result_paths" => ["$[1]"],
      "selector" => "$[?match(@, 'a\\\\.c')]"
    })
  end

  test "functions, match, escaped backslash before dot" do
    assert_compliance(%{
      "document" => ["abc", "a.c", "axc", "a\\\u2028c"],
      "result" => ["a\\\u2028c"],
      "result_paths" => ["$[3]"],
      "selector" => "$[?match(@, 'a\\\\\\\\.c')]"
    })
  end

  test "functions, match, escaped left square bracket" do
    assert_compliance(%{
      "document" => ["abc", "a.c", "a[\u2028c"],
      "result" => ["a[\u2028c"],
      "result_paths" => ["$[2]"],
      "selector" => "$[?match(@, 'a\\\\[.c')]"
    })
  end

  test "functions, match, escaped right square bracket" do
    assert_compliance(%{
      "document" => ["abc", "a.c", "a\u2028c", "a]c"],
      "result" => ["a.c", "a]c"],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[?match(@, 'a[\\\\].]c')]"
    })
  end

  test "functions, match, anchored at the start" do
    assert_compliance(%{
      "document" => ["abc", "bc"],
      "result" => ["bc"],
      "result_paths" => ["$[1]"],
      "selector" => "$[?match(@, 'bc')]"
    })
  end

  test "functions, match, anchored at the end" do
    assert_compliance(%{
      "document" => ["abc", "ab"],
      "result" => ["ab"],
      "result_paths" => ["$[1]"],
      "selector" => "$[?match(@, 'ab')]"
    })
  end

  test "functions, match, not matched before a trailing newline" do
    assert_compliance(%{
      "document" => ["ab\n", "ab"],
      "result" => ["ab"],
      "result_paths" => ["$[1]"],
      "selector" => "$[?match(@, 'ab')]"
    })
  end

  test "functions, match, alternation" do
    assert_compliance(%{
      "document" => ["ab", "cd", "ac", "abcd"],
      "result" => ["ab", "cd"],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?match(@, 'ab|cd')]"
    })
  end

  test "functions, match, alternation, anchored at the start" do
    assert_compliance(%{
      "document" => ["xcd", "ab"],
      "result" => ["ab"],
      "result_paths" => ["$[1]"],
      "selector" => "$[?match(@, 'ab|cd')]"
    })
  end

  test "functions, match, alternation, anchored at the end" do
    assert_compliance(%{
      "document" => ["abx", "cd"],
      "result" => ["cd"],
      "result_paths" => ["$[1]"],
      "selector" => "$[?match(@, 'ab|cd')]"
    })
  end

  test "functions, match, single-char escapes in character class" do
    assert_compliance(%{
      "document" => ["\n", "\r", "\t", "-", "^", "n", "r", "t", "\\"],
      "result" => ["\n", "\r", "\t", "-", "^"],
      "result_paths" => ["$[0]", "$[1]", "$[2]", "$[3]", "$[4]"],
      "selector" => "$[?match(@, '[\\\\n\\\\r\\\\t\\\\-\\\\^]')]"
    })
  end

  test "functions, match, caret is an ordinary character" do
    assert_compliance(%{
      "document" => ["abc", "axc", "ab", "xab", "^abc", "^ab"],
      "result" => ["^abc", "^ab"],
      "result_paths" => ["$[4]", "$[5]"],
      "selector" => "$[?match(@, '^ab.*')]"
    })
  end

  test "functions, match, dollar is an ordinary character" do
    assert_compliance(%{
      "document" => ["abc", "axc", "ab", "abcx", "abc$", "xbc$"],
      "result" => ["abc$", "xbc$"],
      "result_paths" => ["$[4]", "$[5]"],
      "selector" => "$[?match(@, '.*bc$')]"
    })
  end

  test "functions, match, caret in the middle" do
    assert_compliance(%{
      "document" => ["a^b", "ab", "b"],
      "result" => ["a^b"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?match(@, 'a^b')]"
    })
  end

  test "functions, match, dollar in the middle" do
    assert_compliance(%{
      "document" => ["a$b", "ab", "a"],
      "result" => ["a$b"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?match(@, 'a$b')]"
    })
  end

  test "functions, search, at the end" do
    assert_compliance(%{
      "document" => [%{"a" => "the end is ab"}],
      "result" => [%{"a" => "the end is ab"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@.a, 'a.*')]"
    })
  end

  test "functions, search, double quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "the end is ab"}],
      "result" => [%{"a" => "the end is ab"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@.a, \"a.*\")]"
    })
  end

  test "functions, search, at the start" do
    assert_compliance(%{
      "document" => [%{"a" => "ab is at the start"}],
      "result" => [%{"a" => "ab is at the start"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@.a, 'a.*')]"
    })
  end

  test "functions, search, in the middle" do
    assert_compliance(%{
      "document" => [%{"a" => "contains two matches"}],
      "result" => [%{"a" => "contains two matches"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@.a, 'a.*')]"
    })
  end

  test "functions, search, regex from the document" do
    assert_compliance(%{
      "document" => %{
        "regex" => "b.?b",
        "values" => ["abc", "bcd", "bab", "bba", "bbab", "b", true, [], %{}]
      },
      "result" => ["bab", "bba", "bbab"],
      "result_paths" => ["$['values'][2]", "$['values'][3]", "$['values'][4]"],
      "selector" => "$.values[?search(@, $.regex)]"
    })
  end

  test "functions, search, don't select match" do
    assert_compliance(%{
      "document" => [%{"a" => "contains two matches"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?!search(@.a, 'a.*')]"
    })
  end

  test "functions, search, not a match" do
    assert_compliance(%{
      "document" => [%{"a" => "bc"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?search(@.a, 'a.*')]"
    })
  end

  test "functions, search, select non-match" do
    assert_compliance(%{
      "document" => [%{"a" => "bc"}],
      "result" => [%{"a" => "bc"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?!search(@.a, 'a.*')]"
    })
  end

  test "functions, search, non-string first arg" do
    assert_compliance(%{
      "document" => [%{"a" => "bc"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?search(1, 'a.*')]"
    })
  end

  test "functions, search, non-string second arg" do
    assert_compliance(%{
      "document" => [%{"a" => "bc"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?search(@.a, 1)]"
    })
  end

  test "functions, search, filter, search function, unicode char class, uppercase" do
    assert_compliance(%{
      "document" => ["ж", "Ж", "1", "жЖ", true, [], %{}],
      "result" => ["Ж", "жЖ"],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[?search(@, '\\\\p{Lu}')]"
    })
  end

  test "functions, search, filter, search function, unicode char class negated, uppercase" do
    assert_compliance(%{
      "document" => ["ж", "Ж", "1", true, [], %{}],
      "result" => ["ж", "1"],
      "result_paths" => ["$[0]", "$[2]"],
      "selector" => "$[?search(@, '\\\\P{Lu}')]"
    })
  end

  test "functions, search, filter, search function, unicode, surrogate pair" do
    assert_compliance(%{
      "document" => ["a𐄁bc", "abc", "1", true, [], %{}],
      "result" => ["a𐄁bc"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?search(@, 'a.b')]"
    })
  end

  test "functions, search, dot matcher on \\u2028" do
    assert_compliance(%{
      "document" => ["\u2028", "\r\u2028\n", "\r", "\n", true, [], %{}],
      "result" => ["\u2028", "\r\u2028\n"],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?search(@, '.')]"
    })
  end

  test "functions, search, dot matcher on \\u2029" do
    assert_compliance(%{
      "document" => ["\u2029", "\r\u2029\n", "\r", "\n", true, [], %{}],
      "result" => ["\u2029", "\r\u2029\n"],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?search(@, '.')]"
    })
  end

  test "functions, search, result cannot be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?search(@.a, 'a.*')==true]"})
  end

  test "functions, search, too few params" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?search(@.a)]"})
  end

  test "functions, search, too many params" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?search(@.a,@.b,@.c)]"})
  end

  test "functions, search, arg is a function expression" do
    assert_compliance(%{
      "document" => %{
        "regex" => "b.?b",
        "values" => ["abc", "bcd", "bab", "bba", "bbab", "b", true, [], %{}]
      },
      "result" => ["bab", "bba", "bbab"],
      "result_paths" => ["$['values'][2]", "$['values'][3]", "$['values'][4]"],
      "selector" => "$.values[?search(@, value($..['regex']))]"
    })
  end

  test "functions, search, dot in character class" do
    assert_compliance(%{
      "document" => ["x abc y", "x a.c y", "x axc y"],
      "result" => ["x abc y", "x a.c y"],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?search(@, 'a[.b]c')]"
    })
  end

  test "functions, search, escaped dot" do
    assert_compliance(%{
      "document" => ["x abc y", "x a.c y", "x axc y"],
      "result" => ["x a.c y"],
      "result_paths" => ["$[1]"],
      "selector" => "$[?search(@, 'a\\\\.c')]"
    })
  end

  test "functions, search, escaped backslash before dot" do
    assert_compliance(%{
      "document" => ["x abc y", "x a.c y", "x axc y", "x a\\\u2028c y"],
      "result" => ["x a\\\u2028c y"],
      "result_paths" => ["$[3]"],
      "selector" => "$[?search(@, 'a\\\\\\\\.c')]"
    })
  end

  test "functions, search, escaped left square bracket" do
    assert_compliance(%{
      "document" => ["x abc y", "x a.c y", "x a[\u2028c y"],
      "result" => ["x a[\u2028c y"],
      "result_paths" => ["$[2]"],
      "selector" => "$[?search(@, 'a\\\\[.c')]"
    })
  end

  test "functions, search, escaped right square bracket" do
    assert_compliance(%{
      "document" => ["x abc y", "x a.c y", "x a\u2028c y", "x a]c y"],
      "result" => ["x a.c y", "x a]c y"],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[?search(@, 'a[\\\\].]c')]"
    })
  end

  test "functions, search, caret is an ordinary character" do
    assert_compliance(%{
      "document" => ["abc", "bc", "a^bc"],
      "result" => ["a^bc"],
      "result_paths" => ["$[2]"],
      "selector" => "$[?search(@, '^b')]"
    })
  end

  test "functions, search, dollar is an ordinary character" do
    assert_compliance(%{
      "document" => ["ab", "ab$c", "b"],
      "result" => ["ab$c"],
      "result_paths" => ["$[1]"],
      "selector" => "$[?search(@, 'b$')]"
    })
  end

  test "functions, search, alternation" do
    assert_compliance(%{
      "document" => ["xabx", "xcdx", "xacx"],
      "result" => ["xabx", "xcdx"],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?search(@, 'ab|cd')]"
    })
  end

  test "functions, search, single-char escapes in character class" do
    assert_compliance(%{
      "document" => ["a\nb", "a\rb", "a\tb", "a-b", "a^b", "anrtb", "a\\b"],
      "result" => ["a\nb", "a\rb", "a\tb", "a-b", "a^b"],
      "result_paths" => ["$[0]", "$[1]", "$[2]", "$[3]", "$[4]"],
      "selector" => "$[?search(@, '[\\\\n\\\\r\\\\t\\\\-\\\\^]')]"
    })
  end

  test "functions, value, single-value nodelist" do
    assert_compliance(%{
      "document" => [[4], %{"foo" => 4}, [5], %{"foo" => 5}, 4],
      "result" => [[4], %{"foo" => 4}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?value(@.*)==4]"
    })
  end

  test "functions, value, multi-value nodelist" do
    assert_compliance(%{
      "document" => [[4, 4], %{"bar" => 4, "foo" => 4}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?value(@.*)==4]"
    })
  end

  test "functions, value, too few params" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?value()==4]"})
  end

  test "functions, value, too many params" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?value(@.a,@.b)==4]"})
  end

  test "functions, value, result must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?value(@.a)]"})
  end
end
