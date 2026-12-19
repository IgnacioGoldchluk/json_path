defmodule JSONPath.Compliance.SliceSelectorTest do
  use JSONPath.ComplianceCase, async: true

  test "slice selector, slice selector" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [1, 2],
      "result_paths" => ["$[1]", "$[2]"],
      "selector" => "$[1:3]"
    })
  end

  test "slice selector, slice selector with step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [1, 3, 5],
      "result_paths" => ["$[1]", "$[3]", "$[5]"],
      "selector" => "$[1:6:2]"
    })
  end

  test "slice selector, slice selector with everything omitted, short form" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3],
      "result" => [0, 1, 2, 3],
      "result_paths" => ["$[0]", "$[1]", "$[2]", "$[3]"],
      "selector" => "$[:]"
    })
  end

  test "slice selector, slice selector with everything omitted, long form" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3],
      "result" => [0, 1, 2, 3],
      "result_paths" => ["$[0]", "$[1]", "$[2]", "$[3]"],
      "selector" => "$[::]"
    })
  end

  test "slice selector, slice selector with start omitted" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [0, 1],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[:2]"
    })
  end

  test "slice selector, slice selector with start and end omitted" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [0, 2, 4, 6, 8],
      "result_paths" => ["$[0]", "$[2]", "$[4]", "$[6]", "$[8]"],
      "selector" => "$[::2]"
    })
  end

  test "slice selector, negative step with default start and end" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3],
      "result" => [3, 2, 1, 0],
      "result_paths" => ["$[3]", "$[2]", "$[1]", "$[0]"],
      "selector" => "$[::-1]"
    })
  end

  test "slice selector, negative step with default start" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3],
      "result" => [3, 2, 1],
      "result_paths" => ["$[3]", "$[2]", "$[1]"],
      "selector" => "$[:0:-1]"
    })
  end

  test "slice selector, negative step with default end" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3],
      "result" => [2, 1, 0],
      "result_paths" => ["$[2]", "$[1]", "$[0]"],
      "selector" => "$[2::-1]"
    })
  end

  test "slice selector, larger negative step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3],
      "result" => [3, 1],
      "result_paths" => ["$[3]", "$[1]"],
      "selector" => "$[::-2]"
    })
  end

  test "slice selector, negative range with default step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[-1:-3]"
    })
  end

  test "slice selector, negative range with negative step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => ~c"\t\b",
      "result_paths" => ["$[9]", "$[8]"],
      "selector" => "$[-1:-3:-1]"
    })
  end

  test "slice selector, negative range with larger negative step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [9, 7, 5],
      "result_paths" => ["$[9]", "$[7]", "$[5]"],
      "selector" => "$[-1:-6:-2]"
    })
  end

  test "slice selector, larger negative range with larger negative step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [9, 7, 5],
      "result_paths" => ["$[9]", "$[7]", "$[5]"],
      "selector" => "$[-1:-7:-2]"
    })
  end

  test "slice selector, negative from, positive to" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [5, 6],
      "result_paths" => ["$[5]", "$[6]"],
      "selector" => "$[-5:7]"
    })
  end

  test "slice selector, negative from" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => ~c"\b\t",
      "result_paths" => ["$[8]", "$[9]"],
      "selector" => "$[-2:]"
    })
  end

  test "slice selector, positive from, negative to" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [1, 2, 3, 4, 5, 6, 7, 8],
      "result_paths" => ["$[1]", "$[2]", "$[3]", "$[4]", "$[5]", "$[6]", "$[7]", "$[8]"],
      "selector" => "$[1:-1]"
    })
  end

  test "slice selector, negative from, positive to, negative step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [9, 8, 7, 6, 5, 4, 3, 2],
      "result_paths" => ["$[9]", "$[8]", "$[7]", "$[6]", "$[5]", "$[4]", "$[3]", "$[2]"],
      "selector" => "$[-1:1:-1]"
    })
  end

  test "slice selector, positive from, negative to, negative step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [7, 6],
      "result_paths" => ["$[7]", "$[6]"],
      "selector" => "$[7:-5:-1]"
    })
  end

  test "slice selector, in serial, on nested array" do
    assert_compliance(%{
      "document" => [["a", "b", "c"], ["d", "e", "f"], ["g", "h", "i"]],
      "result" => ["e", "h"],
      "result_paths" => ["$[1][1]", "$[2][1]"],
      "selector" => "$[1:3][1:2]"
    })
  end

  test "slice selector, in serial, on flat array" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[1:3][::]"
    })
  end

  test "slice selector, negative from, negative to, positive step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [5, 6, 7],
      "result_paths" => ["$[5]", "$[6]", "$[7]"],
      "selector" => "$[-5:-2]"
    })
  end

  test "slice selector, too many colons" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[1:2:3:4]"})
  end

  test "slice selector, non-integer array index" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[1:2:a]"})
  end

  test "slice selector, zero step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[1:2:0]"
    })
  end

  test "slice selector, empty range" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[2:2]"
    })
  end

  test "slice selector, slice selector with everything omitted with empty array" do
    assert_compliance(%{
      "document" => [],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[:]"
    })
  end

  test "slice selector, negative step with empty array" do
    assert_compliance(%{
      "document" => [],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[::-1]"
    })
  end

  test "slice selector, maximal range with positive step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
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
        "$[9]"
      ],
      "selector" => "$[0:10]"
    })
  end

  test "slice selector, maximal range with negative step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [9, 8, 7, 6, 5, 4, 3, 2, 1],
      "result_paths" => ["$[9]", "$[8]", "$[7]", "$[6]", "$[5]", "$[4]", "$[3]", "$[2]", "$[1]"],
      "selector" => "$[9:0:-1]"
    })
  end

  test "slice selector, excessively large to value" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [2, 3, 4, 5, 6, 7, 8, 9],
      "result_paths" => ["$[2]", "$[3]", "$[4]", "$[5]", "$[6]", "$[7]", "$[8]", "$[9]"],
      "selector" => "$[2:113667776004]"
    })
  end

  test "slice selector, excessively small from value" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [0],
      "result_paths" => ["$[0]"],
      "selector" => "$[-113667776004:1]"
    })
  end

  test "slice selector, excessively large from value with negative step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [9, 8, 7, 6, 5, 4, 3, 2, 1],
      "result_paths" => ["$[9]", "$[8]", "$[7]", "$[6]", "$[5]", "$[4]", "$[3]", "$[2]", "$[1]"],
      "selector" => "$[113667776004:0:-1]"
    })
  end

  test "slice selector, excessively small to value with negative step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [3, 2, 1, 0],
      "result_paths" => ["$[3]", "$[2]", "$[1]", "$[0]"],
      "selector" => "$[3:-113667776004:-1]"
    })
  end

  test "slice selector, excessively large step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [1],
      "result_paths" => ["$[1]"],
      "selector" => "$[1:10:113667776004]"
    })
  end

  test "slice selector, excessively small step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => ~c"\t",
      "result_paths" => ["$[9]"],
      "selector" => "$[-1:-10:-113667776004]"
    })
  end

  test "slice selector, start, min exact" do
    assert_compliance(%{
      "document" => [],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[-9007199254740991::]"
    })
  end

  test "slice selector, start, max exact" do
    assert_compliance(%{
      "document" => [],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[9007199254740991::]"
    })
  end

  test "slice selector, start, min exact - 1" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[-9007199254740992::]"})
  end

  test "slice selector, start, max exact + 1" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[9007199254740992::]"})
  end

  test "slice selector, end, min exact" do
    assert_compliance(%{
      "document" => [],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[:-9007199254740991:]"
    })
  end

  test "slice selector, end, max exact" do
    assert_compliance(%{
      "document" => [],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[:9007199254740991:]"
    })
  end

  test "slice selector, end, min exact - 1" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[:-9007199254740992:]"})
  end

  test "slice selector, end, max exact + 1" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[:9007199254740992:]"})
  end

  test "slice selector, step, min exact" do
    assert_compliance(%{
      "document" => [],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[::-9007199254740991]"
    })
  end

  test "slice selector, step, max exact" do
    assert_compliance(%{
      "document" => [],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[::9007199254740991]"
    })
  end

  test "slice selector, step, min exact - 1" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[::-9007199254740992]"})
  end

  test "slice selector, step, max exact + 1" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[::9007199254740992]"})
  end

  test "slice selector, overflowing to value" do
    assert_compliance(%{
      "invalid_selector" => true,
      "selector" =>
        "$[2:231584178474632390847141970017375815706539969331281128078915168015826259279872]"
    })
  end

  test "slice selector, underflowing from value" do
    assert_compliance(%{
      "invalid_selector" => true,
      "selector" =>
        "$[-231584178474632390847141970017375815706539969331281128078915168015826259279872:1]"
    })
  end

  test "slice selector, overflowing from value with negative step" do
    assert_compliance(%{
      "invalid_selector" => true,
      "selector" =>
        "$[231584178474632390847141970017375815706539969331281128078915168015826259279872:0:-1]"
    })
  end

  test "slice selector, underflowing to value with negative step" do
    assert_compliance(%{
      "invalid_selector" => true,
      "selector" =>
        "$[3:-231584178474632390847141970017375815706539969331281128078915168015826259279872:-1]"
    })
  end

  test "slice selector, overflowing step" do
    assert_compliance(%{
      "invalid_selector" => true,
      "selector" =>
        "$[1:10:231584178474632390847141970017375815706539969331281128078915168015826259279872]"
    })
  end

  test "slice selector, underflowing step" do
    assert_compliance(%{
      "invalid_selector" => true,
      "selector" =>
        "$[-1:-10:-231584178474632390847141970017375815706539969331281128078915168015826259279872]"
    })
  end

  test "slice selector, start, leading 0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[01::]"})
  end

  test "slice selector, start, decimal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[1.0::]"})
  end

  test "slice selector, start, plus" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[+1::]"})
  end

  test "slice selector, start, minus space" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[- 1::]"})
  end

  test "slice selector, start, -0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[-0::]"})
  end

  test "slice selector, start, leading -0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[-01::]"})
  end

  test "slice selector, end, leading 0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[:01:]"})
  end

  test "slice selector, end, decimal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[:1.0:]"})
  end

  test "slice selector, end, plus" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[:+1:]"})
  end

  test "slice selector, end, minus space" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[:- 1:]"})
  end

  test "slice selector, end, -0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[:-0:]"})
  end

  test "slice selector, end, leading -0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[:-01:]"})
  end

  test "slice selector, step, leading 0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[::01]"})
  end

  test "slice selector, step, decimal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[::1.0]"})
  end

  test "slice selector, step, plus" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[::+1]"})
  end

  test "slice selector, step, minus space" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[::- 1]"})
  end

  test "slice selector, step, -0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[::-0]"})
  end

  test "slice selector, step, leading -0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[::-01]"})
  end

  test "slice selector, explicit start, omitted end and step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => ~c"\t",
      "result_paths" => ["$[9]"],
      "selector" => "$[9::]"
    })
  end

  test "slice selector, explicit start equal to length, omitted end and step" do
    assert_compliance(%{
      "document" => [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[10::]"
    })
  end
end
