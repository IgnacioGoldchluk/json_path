defmodule JSONPath.IRegexpTest do
  use ExUnit.Case, async: true

  alias JSONPath.IRegexp

  describe "translate/1" do
    test "escapes caret and dollar outside character classes" do
      assert {:ok, "\\^abc\\$"} == IRegexp.translate("^abc$")
      assert {:ok, "a\\^b\\$c"} == IRegexp.translate("a^b$c")
      assert {:ok, "\\^*\\$+"} == IRegexp.translate("^*$+")
      assert {:ok, "(?:\\^a|\\$b)"} == IRegexp.translate("(^a|$b)")
      assert {:ok, "a\\\\\\^b"} == IRegexp.translate("a\\\\^b")
    end

    test "replaces unescaped dot outside character classes with [^\\n\\r]" do
      assert {:ok, "[^\\n\\r]"} == IRegexp.translate(".")
      assert {:ok, "a[^\\n\\r]*b"} == IRegexp.translate("a.*b")
      assert {:ok, "a\\.b"} == IRegexp.translate("a\\.b")
      assert {:ok, "a[.b]c"} == IRegexp.translate("a[.b]c")
      assert {:ok, "a\\\\[^\\n\\r]c"} == IRegexp.translate("a\\\\.c")
    end

    test "preserves caret and dollar semantics inside character classes" do
      assert {:ok, "[^a]"} == IRegexp.translate("[^a]")
      assert {:ok, "[a^]"} == IRegexp.translate("[a^]")
      assert {:ok, "[\\^]"} == IRegexp.translate("[\\^]")
      assert {:ok, "[^^]"} == IRegexp.translate("[^^]")
      assert {:ok, "[$]"} == IRegexp.translate("[$]")
      assert {:ok, "[^$]"} == IRegexp.translate("[^$]")
    end

    test "accepts empty pattern and empty alternation branches" do
      assert {:ok, ""} == IRegexp.translate("")
      assert {:ok, "|"} == IRegexp.translate("|")
      assert {:ok, "a|"} == IRegexp.translate("a|")
      assert {:ok, "|a"} == IRegexp.translate("|a")
      assert {:ok, "(?:)"} == IRegexp.translate("()")
    end

    test "accepts all valid single-character escapes" do
      escapes = [
        "\\(",
        "\\)",
        "\\*",
        "\\+",
        "\\-",
        "\\.",
        "\\?",
        "\\[",
        "\\\\",
        "\\]",
        "\\^",
        "\\n",
        "\\r",
        "\\t",
        "\\{",
        "\\|",
        "\\}"
      ]

      for esc <- escapes do
        assert {:ok, ^esc} = IRegexp.translate(esc)
      end
    end

    test "accepts all RFC-9485 Unicode categories" do
      categories =
        ~w(L Ll Lm Lo Lt Lu M Mc Me Mn N Nd Nl No P Pc Pd Pe Pf Pi Po Ps Z Zl Zp Zs S Sc Sk Sm So C Cc Cf Cn Co)

      for cat <- categories do
        assert {:ok, "\\p{#{cat}}"} == IRegexp.translate("\\p{#{cat}}")
        assert {:ok, "\\P{#{cat}}"} == IRegexp.translate("\\P{#{cat}}")
      end
    end

    test "accepts valid character class edge cases" do
      for pattern <- [
            "[-]",
            "[^-]",
            "[--]",
            "[^--]",
            "[a-]",
            "[-a]",
            "[^-a]",
            "[a-z-]",
            "[-a-z]",
            "[\\--a]",
            "[!-\\-]",
            "[\\p{L}-]",
            "[-\\p{L}]",
            "[\\n\\r\\t\\-\\^]"
          ] do
        assert {:ok, ^pattern} = IRegexp.translate(pattern)
      end
    end

    test "accepts valid range quantifiers" do
      for pattern <- ["a{2}", "a{2,}", "a{2,4}", "a{0,0}", "(a{2}){3}"] do
        assert {:ok, _} = IRegexp.translate(pattern)
      end
    end

    test "rejects [^] per RFC-9485 Section 3" do
      assert {:error, %JSONPath.Error{type: :invalid_pattern, expression: "[^]"}} =
               IRegexp.translate("[^]")
    end

    test "rejects PCRE-only escapes, flags, lookarounds, and quantifiers" do
      invalid_patterns = [
        # Multi-character escapes and anchors
        "\\d",
        "\\D",
        "\\w",
        "\\W",
        "\\s",
        "\\S",
        "\\b",
        "\\B",
        "\\A",
        "\\z",
        "\\Z",
        "\\1",
        "\\$",
        "\\/",
        "\\x41",
        "\\u0041",
        # Groups & assertions
        "(?i)a",
        "(?:a)",
        "(?=a)",
        "(?!a)",
        "(?<=a)",
        "(?<!a)",
        "(?<name>a)",
        # Lazy / possessive / stacked quantifiers
        "a*?",
        "a+?",
        "a??",
        "a++",
        "a*+",
        "a**",
        "a{1,2}?",
        # Invalid Unicode categories
        "\\p{Cs}",
        "\\p{IsBasicLatin}",
        "\\p{lu}",
        "\\P{LU}",
        "\\p{}",
        # Invalid character classes
        "[]",
        "[^]",
        "[a",
        "[a-z-[b]]",
        "[[:alpha:]]",
        "[a[b]",
        "[a-b-c]",
        "[--a]",
        "[a--]",
        "[a-\\p{L}]",
        "[\\p{L}-a]",
        # Unmatched metacharacters & invalid quantifiers
        "*a",
        "+a",
        "?a",
        "{2}",
        "a{}",
        "a{,2}",
        "a{1,2,3}",
        "(a",
        "a)",
        "]",
        "\\"
      ]

      for pattern <- invalid_patterns do
        assert {:error, %JSONPath.Error{type: :invalid_pattern, expression: ^pattern}} =
                 IRegexp.translate(pattern),
               "expected #{inspect(pattern)} to be rejected"
      end
    end
  end

  describe "compile/2" do
    test "matches full string for :match including alternation backtracking" do
      {:ok, regex} = IRegexp.compile("a|ab", :match)
      assert Regex.match?(regex, "a")
      assert Regex.match?(regex, "ab")
      refute Regex.match?(regex, "abc")
      refute Regex.match?(regex, "ab\n")
    end

    test "matches substrings for :search" do
      {:ok, regex} = IRegexp.compile("^b$", :search)
      assert Regex.match?(regex, "x^b$y")
      refute Regex.match?(regex, "b")
    end

    test "dot matches unicode line separators but not CR or LF" do
      {:ok, regex} = IRegexp.compile(".", :match)
      assert Regex.match?(regex, "\u2028")
      assert Regex.match?(regex, "\u2029")
      assert Regex.match?(regex, "𐄁")
      refute Regex.match?(regex, "\n")
      refute Regex.match?(regex, "\r")
    end

    test "rejects out-of-order ranges and quantifiers" do
      assert {:error, %JSONPath.Error{type: :invalid_pattern, expression: "[z-a]"}} =
               IRegexp.compile("[z-a]", :match)

      assert {:error, %JSONPath.Error{type: :invalid_pattern, expression: "a{5,2}"}} =
               IRegexp.compile("a{5,2}", :match)
    end
  end

  describe "JSONPath runtime evaluation with invalid I-Regexp from document" do
    test "returns LogicalFalse instead of error when dynamic regex is invalid I-Regexp" do
      root = %{"regex" => "\\d+", "values" => ["123", "abc"]}
      assert {:ok, []} == JSONPath.values(root, "$.values[?match(@, $.regex)]")
      assert {:ok, []} == JSONPath.values(root, "$.values[?search(@, $.regex)]")
    end

    test "treats caret and dollar as ordinary characters in dynamic regex" do
      root = %{"regex" => "^a$", "values" => ["a", "^a$", "x^a$y"]}
      assert {:ok, ["^a$"]} == JSONPath.values(root, "$.values[?match(@, $.regex)]")
      assert {:ok, ["^a$", "x^a$y"]} == JSONPath.values(root, "$.values[?search(@, $.regex)]")
    end
  end
end
