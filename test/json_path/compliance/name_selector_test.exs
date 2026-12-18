defmodule JSONPath.Compliance.NameSelectorTest do
  use JSONPath.ComplianceCase, async: true

  test "name selector, double quotes" do
    assert_compliance(%{
      "document" => %{"a" => "A", "b" => "B"},
      "result" => ["A"],
      "result_paths" => ["$['a']"],
      "selector" => "$[\"a\"]"
    })
  end

  test "name selector, double quotes, absent data" do
    assert_compliance(%{
      "document" => %{"a" => "A", "b" => "B"},
      "result" => [],
      "result_paths" => [],
      "selector" => "$[\"c\"]"
    })
  end

  test "name selector, double quotes, array data" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[\"a\"]"
    })
  end

  test "name selector, name, double quotes, contains single quote" do
    assert_compliance(%{
      "document" => %{"a'" => "A", "b" => "B"},
      "result" => ["A"],
      "result_paths" => ["$['a\\'']"],
      "selector" => "$[\"a'\"]"
    })
  end

  test "name selector, name, double quotes, nested" do
    assert_compliance(%{
      "document" => %{"a" => %{"b" => %{"c" => "C"}}},
      "result" => ["C"],
      "result_paths" => ["$['a']['b']['c']"],
      "selector" => "$[\"a\"][\"b\"][\"c\"]"
    })
  end

  test "name selector, double quotes, embedded U+0000" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 0, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0001" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 1, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0002" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 2, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0003" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 3, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0004" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 4, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0005" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 5, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0006" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 6, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0007" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\a\"]"})
  end

  test "name selector, double quotes, embedded U+0008" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\b\"]"})
  end

  test "name selector, double quotes, embedded U+0009" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\t\"]"})
  end

  test "name selector, double quotes, embedded U+000A" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\n\"]"})
  end

  test "name selector, double quotes, embedded U+000B" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\v\"]"})
  end

  test "name selector, double quotes, embedded U+000C" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\f\"]"})
  end

  test "name selector, double quotes, embedded U+000D" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\r\"]"})
  end

  test "name selector, double quotes, embedded U+000E" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 14, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+000F" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 15, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0010" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 16, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0011" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 17, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0012" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 18, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0013" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 19, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0014" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 20, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0015" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 21, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0016" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 22, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0017" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 23, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0018" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 24, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0019" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 25, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+001A" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 26, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+001B" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\e\"]"})
  end

  test "name selector, double quotes, embedded U+001C" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 28, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+001D" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 29, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+001E" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 30, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+001F" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 34, 31, 34, 93>>})
  end

  test "name selector, double quotes, embedded U+0020" do
    assert_compliance(%{
      "document" => %{" " => "A"},
      "result" => ["A"],
      "result_paths" => ["$[' ']"],
      "selector" => "$[\" \"]"
    })
  end

  test "name selector, double quotes, embedded U+007F" do
    assert_compliance(%{
      "document" => %{"\d" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\d']"],
      "selector" => "$[\"\d\"]"
    })
  end

  test "name selector, double quotes, supplementary plane character" do
    assert_compliance(%{
      "document" => %{"𝄞" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['𝄞']"],
      "selector" => "$[\"𝄞\"]"
    })
  end

  test "name selector, double quotes, escaped double quote" do
    assert_compliance(%{
      "document" => %{"\"" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\"']"],
      "selector" => "$[\"\\\"\"]"
    })
  end

  test "name selector, double quotes, escaped reverse solidus" do
    assert_compliance(%{
      "document" => %{"\\" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\\\']"],
      "selector" => "$[\"\\\\\"]"
    })
  end

  test "name selector, double quotes, escaped solidus" do
    assert_compliance(%{
      "document" => %{"/" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['/']"],
      "selector" => "$[\"\\/\"]"
    })
  end

  test "name selector, double quotes, escaped backspace" do
    assert_compliance(%{
      "document" => %{"\b" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\b']"],
      "selector" => "$[\"\\b\"]"
    })
  end

  test "name selector, double quotes, escaped form feed" do
    assert_compliance(%{
      "document" => %{"\f" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\f']"],
      "selector" => "$[\"\\f\"]"
    })
  end

  test "name selector, double quotes, escaped line feed" do
    assert_compliance(%{
      "document" => %{"\n" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\n']"],
      "selector" => "$[\"\\n\"]"
    })
  end

  test "name selector, double quotes, escaped carriage return" do
    assert_compliance(%{
      "document" => %{"\r" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\r']"],
      "selector" => "$[\"\\r\"]"
    })
  end

  test "name selector, double quotes, escaped tab" do
    assert_compliance(%{
      "document" => %{"\t" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\t']"],
      "selector" => "$[\"\\t\"]"
    })
  end

  test "name selector, double quotes, escaped ☺, upper case hex" do
    assert_compliance(%{
      "document" => %{"☺" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['☺']"],
      "selector" => "$[\"\\u263A\"]"
    })
  end

  test "name selector, double quotes, escaped ☺, lower case hex" do
    assert_compliance(%{
      "document" => %{"☺" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['☺']"],
      "selector" => "$[\"\\u263a\"]"
    })
  end

  test "name selector, double quotes, escaped é, lower case hex e" do
    assert_compliance(%{
      "document" => %{"é" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['é']"],
      "selector" => "$[\"\\u00e9\"]"
    })
  end

  test "name selector, double quotes, escaped control character" do
    assert_compliance(%{
      "document" => %{<<31>> => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\u001f']"],
      "selector" => "$[\"\\u001f\"]"
    })
  end

  test "name selector, double quotes, surrogate pair 𝄞" do
    assert_compliance(%{
      "document" => %{"𝄞" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['𝄞']"],
      "selector" => "$[\"\\uD834\\uDD1E\"]"
    })
  end

  test "name selector, double quotes, surrogate pair 😀" do
    assert_compliance(%{
      "document" => %{"😀" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['😀']"],
      "selector" => "$[\"\\uD83D\\uDE00\"]"
    })
  end

  test "name selector, double quotes, before high surrogates" do
    assert_compliance(%{
      "document" => %{"퟿퟿" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['퟿퟿']"],
      "selector" => "$[\"\\uD7FF\\uD7FF\"]"
    })
  end

  test "name selector, double quotes, after low surrogates" do
    assert_compliance(%{
      "document" => %{"" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['']"],
      "selector" => "$[\"\\uE000\\uE000\"]"
    })
  end

  test "name selector, double quotes, invalid escaped single quote" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\'\"]"})
  end

  test "name selector, double quotes, embedded double quote" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\"\"]"})
  end

  test "name selector, double quotes, incomplete escape" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\\"]"})
  end

  test "name selector, double quotes, escape at end of line" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\\n\"]"})
  end

  test "name selector, double quotes, question mark escape" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\?\"]"})
  end

  test "name selector, double quotes, bell escape" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\a\"]"})
  end

  test "name selector, double quotes, vertical tab escape" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\v\"]"})
  end

  test "name selector, double quotes, 0 escape" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\0\"]"})
  end

  test "name selector, double quotes, x escape" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\x12\"]"})
  end

  test "name selector, double quotes, n escape" do
    assert_compliance(%{
      "invalid_selector" => true,
      "selector" => "$[\"\\N{LATIN CAPITAL LETTER A}\"]"
    })
  end

  test "name selector, double quotes, unicode escape no hex" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\u\"]"})
  end

  test "name selector, double quotes, unicode escape too few hex" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\u123\"]"})
  end

  test "name selector, double quotes, unicode escape upper u" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\U1234\"]"})
  end

  test "name selector, double quotes, unicode escape upper u long" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\U0010FFFF\"]"})
  end

  test "name selector, double quotes, unicode escape plus" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\u+1234\"]"})
  end

  test "name selector, double quotes, unicode escape brackets" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\u{1234}\"]"})
  end

  test "name selector, double quotes, unicode escape brackets long" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\u{10ffff}\"]"})
  end

  test "name selector, double quotes, single high surrogate" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\uD800\"]"})
  end

  test "name selector, double quotes, single low surrogate" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\uDC00\"]"})
  end

  test "name selector, double quotes, high high surrogate" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\uD800\\uD800\"]"})
  end

  test "name selector, double quotes, low low surrogate" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\uDC00\\uDC00\"]"})
  end

  test "name selector, double quotes, surrogate non-surrogate" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\uD800\\u1234\"]"})
  end

  test "name selector, double quotes, non-surrogate surrogate" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\u1234\\uDC00\"]"})
  end

  test "name selector, double quotes, surrogate supplementary" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\uD800𝄞\"]"})
  end

  test "name selector, double quotes, supplementary surrogate" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"𝄞\\uDC00\"]"})
  end

  test "name selector, double quotes, surrogate incomplete low" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[\"\\uD800\\uDC0\"]"})
  end

  test "name selector, single quotes" do
    assert_compliance(%{
      "document" => %{"a" => "A", "b" => "B"},
      "result" => ["A"],
      "result_paths" => ["$['a']"],
      "selector" => "$['a']"
    })
  end

  test "name selector, single quotes, absent data" do
    assert_compliance(%{
      "document" => %{"a" => "A", "b" => "B"},
      "result" => [],
      "result_paths" => [],
      "selector" => "$['c']"
    })
  end

  test "name selector, single quotes, array data" do
    assert_compliance(%{
      "document" => ["first", "second"],
      "result" => [],
      "result_paths" => [],
      "selector" => "$['a']"
    })
  end

  test "name selector, single quotes, embedded U+0000" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 0, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0001" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 1, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0002" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 2, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0003" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 3, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0004" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 4, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0005" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 5, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0006" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 6, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0007" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$['\a']"})
  end

  test "name selector, single quotes, embedded U+0008" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$['\b']"})
  end

  test "name selector, single quotes, embedded U+0009" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$['\t']"})
  end

  test "name selector, single quotes, embedded U+000A" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$['\n']"})
  end

  test "name selector, single quotes, embedded U+000B" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$['\v']"})
  end

  test "name selector, single quotes, embedded U+000C" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$['\f']"})
  end

  test "name selector, single quotes, embedded U+000D" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$['\r']"})
  end

  test "name selector, single quotes, embedded U+000E" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 14, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+000F" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 15, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0010" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 16, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0011" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 17, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0012" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 18, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0013" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 19, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0014" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 20, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0015" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 21, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0016" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 22, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0017" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 23, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0018" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 24, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0019" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 25, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+001A" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 26, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+001B" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$['\e']"})
  end

  test "name selector, single quotes, embedded U+001C" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 28, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+001D" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 29, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+001E" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 30, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+001F" do
    assert_compliance(%{"invalid_selector" => true, "selector" => <<36, 91, 39, 31, 39, 93>>})
  end

  test "name selector, single quotes, embedded U+0020" do
    assert_compliance(%{
      "document" => %{" " => "A"},
      "result" => ["A"],
      "result_paths" => ["$[' ']"],
      "selector" => "$[' ']"
    })
  end

  test "name selector, single quotes, escaped single quote" do
    assert_compliance(%{
      "document" => %{"'" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\'']"],
      "selector" => "$['\\'']"
    })
  end

  test "name selector, single quotes, escaped reverse solidus" do
    assert_compliance(%{
      "document" => %{"\\" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\\\']"],
      "selector" => "$['\\\\']"
    })
  end

  test "name selector, single quotes, escaped solidus" do
    assert_compliance(%{
      "document" => %{"/" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['/']"],
      "selector" => "$['\\/']"
    })
  end

  test "name selector, single quotes, escaped backspace" do
    assert_compliance(%{
      "document" => %{"\b" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\b']"],
      "selector" => "$['\\b']"
    })
  end

  test "name selector, single quotes, escaped form feed" do
    assert_compliance(%{
      "document" => %{"\f" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\f']"],
      "selector" => "$['\\f']"
    })
  end

  test "name selector, single quotes, escaped line feed" do
    assert_compliance(%{
      "document" => %{"\n" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\n']"],
      "selector" => "$['\\n']"
    })
  end

  test "name selector, single quotes, escaped carriage return" do
    assert_compliance(%{
      "document" => %{"\r" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\r']"],
      "selector" => "$['\\r']"
    })
  end

  test "name selector, single quotes, escaped tab" do
    assert_compliance(%{
      "document" => %{"\t" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\t']"],
      "selector" => "$['\\t']"
    })
  end

  test "name selector, single quotes, escaped ☺, upper case hex" do
    assert_compliance(%{
      "document" => %{"☺" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['☺']"],
      "selector" => "$['\\u263A']"
    })
  end

  test "name selector, single quotes, escaped ☺, lower case hex" do
    assert_compliance(%{
      "document" => %{"☺" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['☺']"],
      "selector" => "$['\\u263a']"
    })
  end

  test "name selector, single quotes, escaped é, lower case hex e" do
    assert_compliance(%{
      "document" => %{"é" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['é']"],
      "selector" => "$['\\u00e9']"
    })
  end

  test "name selector, single quotes, escaped control character" do
    assert_compliance(%{
      "document" => %{<<31>> => "A"},
      "result" => ["A"],
      "result_paths" => ["$['\\u001f']"],
      "selector" => "$['\\u001f']"
    })
  end

  test "name selector, single quotes, surrogate pair 𝄞" do
    assert_compliance(%{
      "document" => %{"𝄞" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['𝄞']"],
      "selector" => "$['\\uD834\\uDD1E']"
    })
  end

  test "name selector, single quotes, surrogate pair 😀" do
    assert_compliance(%{
      "document" => %{"😀" => "A"},
      "result" => ["A"],
      "result_paths" => ["$['😀']"],
      "selector" => "$['\\uD83D\\uDE00']"
    })
  end

  test "name selector, single quotes, invalid escaped double quote" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$['\\\"']"})
  end

  test "name selector, single quotes, embedded single quote" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[''']"})
  end

  test "name selector, single quotes, incomplete escape" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$['\\']"})
  end

  test "name selector, double quotes, empty" do
    assert_compliance(%{
      "document" => %{"" => "C", "a" => "A", "b" => "B"},
      "result" => ["C"],
      "result_paths" => ["$['']"],
      "selector" => "$[\"\"]"
    })
  end

  test "name selector, single quotes, empty" do
    assert_compliance(%{
      "document" => %{"" => "C", "a" => "A", "b" => "B"},
      "result" => ["C"],
      "result_paths" => ["$['']"],
      "selector" => "$['']"
    })
  end
end
