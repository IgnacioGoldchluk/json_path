defmodule JSONPath.Compliance.FilterTest do
  use JSONPath.ComplianceCase, async: true

  test "filter, existence, without segments" do
    assert_compliance(%{
      "document" => %{"a" => 1, "b" => nil},
      "results" => [[1, nil], [nil, 1]],
      "results_paths" => [["$['a']", "$['b']"], ["$['b']", "$['a']"]],
      "selector" => "$[?@]"
    })
  end

  test "filter, existence" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a]"
    })
  end

  test "filter, existence, present with null" do
    assert_compliance(%{
      "document" => [%{"a" => nil, "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => nil, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a]"
    })
  end

  test "filter, absolute existence, without segments" do
    assert_compliance(%{
      "document" => %{"a" => 1, "b" => nil},
      "results" => [[1, nil], [nil, 1]],
      "results_paths" => [["$['a']", "$['b']"], ["$['b']", "$['a']"]],
      "selector" => "$[?$]"
    })
  end

  test "filter, absolute existence, with segments" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?$.*.a]"
    })
  end

  test "filter, equals string, single quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a=='b']"
    })
  end

  test "filter, equals numeric string, single quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "1", "d" => "e"}, %{"a" => 1, "d" => "f"}],
      "result" => [%{"a" => "1", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a=='1']"
    })
  end

  test "filter, equals string, double quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==\"b\"]"
    })
  end

  test "filter, equals numeric string, double quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "1", "d" => "e"}, %{"a" => 1, "d" => "f"}],
      "result" => [%{"a" => "1", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==\"1\"]"
    })
  end

  test "filter, equals number" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1, "d" => "e"},
        %{"a" => "c", "d" => "f"},
        %{"a" => 2, "d" => "f"},
        %{"a" => "1", "d" => "f"}
      ],
      "result" => [%{"a" => 1, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1]"
    })
  end

  test "filter, equals null" do
    assert_compliance(%{
      "document" => [%{"a" => nil, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => nil, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==null]"
    })
  end

  test "filter, equals null, absent from data" do
    assert_compliance(%{
      "document" => [%{"d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@.a==null]"
    })
  end

  test "filter, equals true" do
    assert_compliance(%{
      "document" => [%{"a" => true, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => true, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==true]"
    })
  end

  test "filter, equals false" do
    assert_compliance(%{
      "document" => [%{"a" => false, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => false, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==false]"
    })
  end

  test "filter, equals self" do
    assert_compliance(%{
      "document" => [1, nil, true, %{"a" => "b"}, [false]],
      "result" => [1, nil, true, %{"a" => "b"}, [false]],
      "result_paths" => ["$[0]", "$[1]", "$[2]", "$[3]", "$[4]"],
      "selector" => "$[?@==@]"
    })
  end

  test "filter, absolute, equals self" do
    assert_compliance(%{
      "document" => [1, nil, true, %{"a" => "b"}, [false]],
      "result" => [1, nil, true, %{"a" => "b"}, [false]],
      "result_paths" => ["$[0]", "$[1]", "$[2]", "$[3]", "$[4]"],
      "selector" => "$[?$==$]"
    })
  end

  test "filter, equals, absent from index selector equals absent from name selector" do
    assert_compliance(%{
      "document" => [%{"list" => [1]}],
      "result" => [%{"list" => [1]}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.absent==@.list[9]]"
    })
  end

  test "filter, deep equality, arrays" do
    assert_compliance(%{
      "document" => [
        %{"a" => false, "b" => [1, 2]},
        %{"a" => [[1, [2]]], "b" => [[1, [2]]]},
        %{"a" => [[1, [2]]], "b" => [[[2], 1]]},
        %{"a" => [[1, [2]]], "b" => [[1, 2]]}
      ],
      "result" => [%{"a" => [[1, [2]]], "b" => [[1, [2]]]}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a==@.b]"
    })
  end

  test "filter, deep equality, objects" do
    assert_compliance(%{
      "document" => [
        %{"a" => false, "b" => %{"x" => 1, "y" => %{"z" => 1}}},
        %{"a" => %{"x" => 1, "y" => %{"z" => 1}}, "b" => %{"x" => 1, "y" => %{"z" => 1}}},
        %{"a" => %{"x" => 1, "y" => %{"z" => 1}}, "b" => %{"x" => 1, "y" => %{"z" => 1}}},
        %{"a" => %{"x" => 1, "y" => %{"z" => 1}}, "b" => %{"x" => 1}},
        %{"a" => %{"x" => 1, "y" => %{"z" => 1}}, "b" => %{"x" => 1, "y" => %{"z" => 2}}}
      ],
      "result" => [
        %{"a" => %{"x" => 1, "y" => %{"z" => 1}}, "b" => %{"x" => 1, "y" => %{"z" => 1}}},
        %{"a" => %{"x" => 1, "y" => %{"z" => 1}}, "b" => %{"x" => 1, "y" => %{"z" => 1}}}
      ],
      "result_paths" => ["$[1]", "$[2]"],
      "selector" => "$[?@.a==@.b]"
    })
  end

  test "filter, not-equals string, single quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "c", "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!='b']"
    })
  end

  test "filter, not-equals numeric string, single quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "1", "d" => "e"}, %{"a" => 1, "d" => "f"}],
      "result" => [%{"a" => 1, "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!='1']"
    })
  end

  test "filter, not-equals string, single quotes, different type" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"a" => 1, "d" => "f"}],
      "result" => [%{"a" => 1, "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!='b']"
    })
  end

  test "filter, not-equals string, double quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "c", "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!=\"b\"]"
    })
  end

  test "filter, not-equals numeric string, double quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "1", "d" => "e"}, %{"a" => 1, "d" => "f"}],
      "result" => [%{"a" => 1, "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!=\"1\"]"
    })
  end

  test "filter, not-equals string, double quotes, different types" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"a" => 1, "d" => "f"}],
      "result" => [%{"a" => 1, "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!=\"b\"]"
    })
  end

  test "filter, not-equals number" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "d" => "e"}, %{"a" => 2, "d" => "f"}, %{"a" => "1", "d" => "f"}],
      "result" => [%{"a" => 2, "d" => "f"}, %{"a" => "1", "d" => "f"}],
      "result_paths" => ["$[1]", "$[2]"],
      "selector" => "$[?@.a!=1]"
    })
  end

  test "filter, not-equals number, different types" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "c", "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!=1]"
    })
  end

  test "filter, not-equals null" do
    assert_compliance(%{
      "document" => [%{"a" => nil, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "c", "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!=null]"
    })
  end

  test "filter, not-equals null, absent from data" do
    assert_compliance(%{
      "document" => [%{"d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a!=null]"
    })
  end

  test "filter, not-equals true" do
    assert_compliance(%{
      "document" => [%{"a" => true, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "c", "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!=true]"
    })
  end

  test "filter, not-equals false" do
    assert_compliance(%{
      "document" => [%{"a" => false, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "c", "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a!=false]"
    })
  end

  test "filter, less than string, single quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a<'c']"
    })
  end

  test "filter, less than string, double quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a<\"c\"]"
    })
  end

  test "filter, less than number" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1, "d" => "e"},
        %{"a" => 10, "d" => "e"},
        %{"a" => "c", "d" => "f"},
        %{"a" => 20, "d" => "f"}
      ],
      "result" => [%{"a" => 1, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a<10]"
    })
  end

  test "filter, less than null" do
    assert_compliance(%{
      "document" => [%{"a" => nil, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@.a<null]"
    })
  end

  test "filter, less than true" do
    assert_compliance(%{
      "document" => [%{"a" => true, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@.a<true]"
    })
  end

  test "filter, less than false" do
    assert_compliance(%{
      "document" => [%{"a" => false, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@.a<false]"
    })
  end

  test "filter, less than or equal to string, single quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a<='c']"
    })
  end

  test "filter, less than or equal to string, double quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a<=\"c\"]"
    })
  end

  test "filter, less than or equal to number" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1, "d" => "e"},
        %{"a" => 10, "d" => "e"},
        %{"a" => "c", "d" => "f"},
        %{"a" => 20, "d" => "f"}
      ],
      "result" => [%{"a" => 1, "d" => "e"}, %{"a" => 10, "d" => "e"}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a<=10]"
    })
  end

  test "filter, less than or equal to null" do
    assert_compliance(%{
      "document" => [%{"a" => nil, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => nil, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a<=null]"
    })
  end

  test "filter, less than or equal to true" do
    assert_compliance(%{
      "document" => [%{"a" => true, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => true, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a<=true]"
    })
  end

  test "filter, less than or equal to true, number" do
    assert_compliance(%{
      "document" => [%{"a" => 0, "d" => "e"}, %{"a" => 1, "d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@.a<=true]"
    })
  end

  test "filter, less than or equal to false" do
    assert_compliance(%{
      "document" => [%{"a" => false, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => false, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a<=false]"
    })
  end

  test "filter, greater than string, single quotes" do
    assert_compliance(%{
      "document" => [
        %{"a" => "b", "d" => "e"},
        %{"a" => "c", "d" => "f"},
        %{"a" => "d", "d" => "f"}
      ],
      "result" => [%{"a" => "d", "d" => "f"}],
      "result_paths" => ["$[2]"],
      "selector" => "$[?@.a>'c']"
    })
  end

  test "filter, greater than string, double quotes" do
    assert_compliance(%{
      "document" => [
        %{"a" => "b", "d" => "e"},
        %{"a" => "c", "d" => "f"},
        %{"a" => "d", "d" => "f"}
      ],
      "result" => [%{"a" => "d", "d" => "f"}],
      "result_paths" => ["$[2]"],
      "selector" => "$[?@.a>\"c\"]"
    })
  end

  test "filter, greater than number" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1, "d" => "e"},
        %{"a" => 10, "d" => "e"},
        %{"a" => "c", "d" => "f"},
        %{"a" => 20, "d" => "f"}
      ],
      "result" => [%{"a" => 20, "d" => "f"}],
      "result_paths" => ["$[3]"],
      "selector" => "$[?@.a>10]"
    })
  end

  test "filter, greater than null" do
    assert_compliance(%{
      "document" => [%{"a" => nil, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@.a>null]"
    })
  end

  test "filter, greater than true" do
    assert_compliance(%{
      "document" => [%{"a" => true, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@.a>true]"
    })
  end

  test "filter, greater than false" do
    assert_compliance(%{
      "document" => [%{"a" => false, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@.a>false]"
    })
  end

  test "filter, greater than false, number" do
    assert_compliance(%{
      "document" => [%{"a" => 0, "d" => "e"}, %{"a" => 1, "d" => "f"}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@.a>false]"
    })
  end

  test "filter, greater than or equal to string, single quotes" do
    assert_compliance(%{
      "document" => [
        %{"a" => "b", "d" => "e"},
        %{"a" => "c", "d" => "f"},
        %{"a" => "d", "d" => "f"}
      ],
      "result" => [%{"a" => "c", "d" => "f"}, %{"a" => "d", "d" => "f"}],
      "result_paths" => ["$[1]", "$[2]"],
      "selector" => "$[?@.a>='c']"
    })
  end

  test "filter, greater than or equal to string, double quotes" do
    assert_compliance(%{
      "document" => [
        %{"a" => "b", "d" => "e"},
        %{"a" => "c", "d" => "f"},
        %{"a" => "d", "d" => "f"}
      ],
      "result" => [%{"a" => "c", "d" => "f"}, %{"a" => "d", "d" => "f"}],
      "result_paths" => ["$[1]", "$[2]"],
      "selector" => "$[?@.a>=\"c\"]"
    })
  end

  test "filter, greater than or equal to number" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1, "d" => "e"},
        %{"a" => 10, "d" => "e"},
        %{"a" => "c", "d" => "f"},
        %{"a" => 20, "d" => "f"}
      ],
      "result" => [%{"a" => 10, "d" => "e"}, %{"a" => 20, "d" => "f"}],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[?@.a>=10]"
    })
  end

  test "filter, greater than or equal to null" do
    assert_compliance(%{
      "document" => [%{"a" => nil, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => nil, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a>=null]"
    })
  end

  test "filter, greater than or equal to true" do
    assert_compliance(%{
      "document" => [%{"a" => true, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => true, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a>=true]"
    })
  end

  test "filter, greater than or equal to false" do
    assert_compliance(%{
      "document" => [%{"a" => false, "d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => false, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a>=false]"
    })
  end

  test "filter, exists and not-equals null, absent from data" do
    assert_compliance(%{
      "document" => [%{"d" => "e"}, %{"a" => "c", "d" => "f"}],
      "result" => [%{"a" => "c", "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a&&@.a!=null]"
    })
  end

  test "filter, exists and exists, data false" do
    assert_compliance(%{
      "document" => [%{"a" => false, "b" => false}, %{"b" => false}, %{"c" => false}],
      "result" => [%{"a" => false, "b" => false}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a&&@.b]"
    })
  end

  test "filter, exists or exists, data false" do
    assert_compliance(%{
      "document" => [%{"a" => false, "b" => false}, %{"b" => false}, %{"c" => false}],
      "result" => [%{"a" => false, "b" => false}, %{"b" => false}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a||@.b]"
    })
  end

  test "filter, and" do
    assert_compliance(%{
      "document" => [%{"a" => -10, "d" => "e"}, %{"a" => 5, "d" => "f"}, %{"a" => 20, "d" => "f"}],
      "result" => [%{"a" => 5, "d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?@.a>0&&@.a<10]"
    })
  end

  test "filter, or" do
    assert_compliance(%{
      "document" => [
        %{"a" => "a", "d" => "e"},
        %{"a" => "b", "d" => "f"},
        %{"a" => "c", "d" => "f"},
        %{"a" => "d", "d" => "f"}
      ],
      "result" => [%{"a" => "b", "d" => "f"}, %{"a" => "d", "d" => "f"}],
      "result_paths" => ["$[1]", "$[3]"],
      "selector" => "$[?@.a=='b'||@.a=='d']"
    })
  end

  test "filter, not expression" do
    assert_compliance(%{
      "document" => [
        %{"a" => "a", "d" => "e"},
        %{"a" => "b", "d" => "f"},
        %{"a" => "d", "d" => "f"}
      ],
      "result" => [%{"a" => "a", "d" => "e"}, %{"a" => "d", "d" => "f"}],
      "result_paths" => ["$[0]", "$[2]"],
      "selector" => "$[?!(@.a=='b')]"
    })
  end

  test "filter, not exists" do
    assert_compliance(%{
      "document" => [%{"a" => "a", "d" => "e"}, %{"d" => "f"}, %{"a" => "d", "d" => "f"}],
      "result" => [%{"d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?!@.a]"
    })
  end

  test "filter, not exists, data null" do
    assert_compliance(%{
      "document" => [%{"a" => nil, "d" => "e"}, %{"d" => "f"}, %{"a" => "d", "d" => "f"}],
      "result" => [%{"d" => "f"}],
      "result_paths" => ["$[1]"],
      "selector" => "$[?!@.a]"
    })
  end

  test "filter, non-singular existence, wildcard" do
    assert_compliance(%{
      "document" => [1, [], [2], %{}, %{"a" => 3}],
      "result" => [[2], %{"a" => 3}],
      "result_paths" => ["$[2]", "$[4]"],
      "selector" => "$[?@.*]"
    })
  end

  test "filter, non-singular existence, multiple" do
    assert_compliance(%{
      "document" => [1, [], [2], [2, 3], %{"a" => 3}, %{"b" => 4}, %{"a" => 3, "b" => 4}],
      "result" => [[2], [2, 3], %{"a" => 3}, %{"a" => 3, "b" => 4}],
      "result_paths" => ["$[2]", "$[3]", "$[4]", "$[6]"],
      "selector" => "$[?@[0, 0, 'a']]"
    })
  end

  test "filter, non-singular existence, slice" do
    assert_compliance(%{
      "document" => [1, [], [2], [2, 3, 4], %{}, %{"a" => 3}],
      "result" => [[2], [2, 3, 4]],
      "result_paths" => ["$[2]", "$[3]"],
      "selector" => "$[?@[0:2]]"
    })
  end

  test "filter, non-singular existence, negated" do
    assert_compliance(%{
      "document" => [1, [], [2], %{}, %{"a" => 3}],
      "result" => [1, [], %{}],
      "result_paths" => ["$[0]", "$[1]", "$[3]"],
      "selector" => "$[?!@.*]"
    })
  end

  test "filter, non-singular query in comparison, slice" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@[0:0]==0]"})
  end

  test "filter, non-singular query in comparison, all children" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@[*]==0]"})
  end

  test "filter, non-singular query in comparison, descendants" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@..a==0]"})
  end

  test "filter, non-singular query in comparison, combined" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a[*].a==0]"})
  end

  test "filter, nested" do
    assert_compliance(%{
      "document" => [[0], [0, 1], [0, 1, 2], ~c"*"],
      "result" => [[0, 1, 2], ~c"*"],
      "result_paths" => ["$[2]", "$[3]"],
      "selector" => "$[?@[?@>1]]"
    })
  end

  test "filter, name segment on primitive, selects nothing" do
    assert_compliance(%{
      "document" => %{"a" => 1},
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@.a == 1]"
    })
  end

  test "filter, name segment on array, selects nothing" do
    assert_compliance(%{
      "document" => [[5, 6]],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@['0'] == 5]"
    })
  end

  test "filter, index segment on object, selects nothing" do
    assert_compliance(%{
      "document" => [%{"0" => 5}],
      "result" => [],
      "result_paths" => [],
      "selector" => "$[?@[0] == 5]"
    })
  end

  test "filter, followed by name selector" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "b" => %{"x" => 2}}],
      "result" => [2],
      "result_paths" => ["$[0]['b']['x']"],
      "selector" => "$[?@.a==1].b.x"
    })
  end

  test "filter, followed by child segment that selects multiple elements" do
    assert_compliance(%{
      "document" => [%{"x" => 1, "y" => nil, "z" => "_"}],
      "result" => [1, nil],
      "result_paths" => ["$[0]['x']", "$[0]['y']"],
      "selector" => "$[?@.z=='_']['x','y']"
    })
  end

  test "filter, relative non-singular query, index, equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@[0, 0]==42)]"})
  end

  test "filter, relative non-singular query, index, not equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@[0, 0]!=42)]"})
  end

  test "filter, relative non-singular query, index, less-or-equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@[0, 0]<=42)]"})
  end

  test "filter, relative non-singular query, name, equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@['a', 'a']==42)]"})
  end

  test "filter, relative non-singular query, name, not equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@['a', 'a']!=42)]"})
  end

  test "filter, relative non-singular query, name, less-or-equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@['a', 'a']<=42)]"})
  end

  test "filter, relative non-singular query, combined, equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@[0, '0']==42)]"})
  end

  test "filter, relative non-singular query, combined, not equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@[0, '0']!=42)]"})
  end

  test "filter, relative non-singular query, combined, less-or-equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@[0, '0']<=42)]"})
  end

  test "filter, relative non-singular query, wildcard, equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@.*==42)]"})
  end

  test "filter, relative non-singular query, wildcard, not equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@.*!=42)]"})
  end

  test "filter, relative non-singular query, wildcard, less-or-equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@.*<=42)]"})
  end

  test "filter, relative non-singular query, slice, equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@[0:0]==42)]"})
  end

  test "filter, relative non-singular query, slice, not equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@[0:0]!=42)]"})
  end

  test "filter, relative non-singular query, slice, less-or-equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@[0:0]<=42)]"})
  end

  test "filter, absolute non-singular query, index, equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($[0, 0]==42)]"})
  end

  test "filter, absolute non-singular query, index, not equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($[0, 0]!=42)]"})
  end

  test "filter, absolute non-singular query, index, less-or-equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($[0, 0]<=42)]"})
  end

  test "filter, absolute non-singular query, name, equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($['a', 'a']==42)]"})
  end

  test "filter, absolute non-singular query, name, not equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($['a', 'a']!=42)]"})
  end

  test "filter, absolute non-singular query, name, less-or-equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($['a', 'a']<=42)]"})
  end

  test "filter, absolute non-singular query, combined, equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($[0, '0']==42)]"})
  end

  test "filter, absolute non-singular query, combined, not equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($[0, '0']!=42)]"})
  end

  test "filter, absolute non-singular query, combined, less-or-equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($[0, '0']<=42)]"})
  end

  test "filter, absolute non-singular query, wildcard, equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($.*==42)]"})
  end

  test "filter, absolute non-singular query, wildcard, not equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($.*!=42)]"})
  end

  test "filter, absolute non-singular query, wildcard, less-or-equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($.*<=42)]"})
  end

  test "filter, absolute non-singular query, slice, equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($[0:0]==42)]"})
  end

  test "filter, absolute non-singular query, slice, not equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($[0:0]!=42)]"})
  end

  test "filter, absolute non-singular query, slice, less-or-equal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?($[0:0]<=42)]"})
  end

  test "filter, multiple selectors" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a,?@.b]"
    })
  end

  test "filter, multiple selectors, comparison" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a=='b',?@.b=='x']"
    })
  end

  test "filter, multiple selectors, overlapping" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [
        %{"a" => "b", "d" => "e"},
        %{"a" => "b", "d" => "e"},
        %{"b" => "c", "d" => "f"}
      ],
      "result_paths" => ["$[0]", "$[0]", "$[1]"],
      "selector" => "$[?@.a,?@.d]"
    })
  end

  test "filter, multiple selectors, filter and index" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result_paths" => ["$[0]", "$[1]"],
      "selector" => "$[?@.a,1]"
    })
  end

  test "filter, multiple selectors, filter and wildcard" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [
        %{"a" => "b", "d" => "e"},
        %{"a" => "b", "d" => "e"},
        %{"b" => "c", "d" => "f"}
      ],
      "result_paths" => ["$[0]", "$[0]", "$[1]"],
      "selector" => "$[?@.a,*]"
    })
  end

  test "filter, multiple selectors, filter and slice" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}, %{"g" => "h"}],
      "result" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}, %{"g" => "h"}],
      "result_paths" => ["$[0]", "$[1]", "$[2]"],
      "selector" => "$[?@.a,1:]"
    })
  end

  test "filter, multiple selectors, comparison filter, index and slice" do
    assert_compliance(%{
      "document" => [%{"a" => "b", "d" => "e"}, %{"b" => "c", "d" => "f"}],
      "result" => [
        %{"b" => "c", "d" => "f"},
        %{"a" => "b", "d" => "e"},
        %{"b" => "c", "d" => "f"}
      ],
      "result_paths" => ["$[1]", "$[0]", "$[1]"],
      "selector" => "$[1, ?@.a=='b', 1:]"
    })
  end

  test "filter, equals number, zero and negative zero" do
    assert_compliance(%{
      "document" => [
        %{"a" => 0, "d" => "e"},
        %{"a" => 0.1, "d" => "f"},
        %{"a" => "0", "d" => "g"}
      ],
      "result" => [%{"a" => 0, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==0]"
    })
  end

  test "filter, equals number, negative zero and zero" do
    assert_compliance(%{
      "document" => [
        %{"a" => 0, "d" => "e"},
        %{"a" => 0.1, "d" => "f"},
        %{"a" => "0", "d" => "g"}
      ],
      "result" => [%{"a" => 0, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==-0]"
    })
  end

  test "filter, equals number, with and without decimal fraction" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "d" => "e"}, %{"a" => 2, "d" => "f"}, %{"a" => "1", "d" => "g"}],
      "result" => [%{"a" => 1, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1.0]"
    })
  end

  test "filter, equals number, exponent" do
    assert_compliance(%{
      "document" => [
        %{"a" => 100, "d" => "e"},
        %{"a" => 100.1, "d" => "f"},
        %{"a" => "100", "d" => "g"}
      ],
      "result" => [%{"a" => 100, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1e2]"
    })
  end

  test "filter, equals number, exponent upper e" do
    assert_compliance(%{
      "document" => [
        %{"a" => 100, "d" => "e"},
        %{"a" => 100.1, "d" => "f"},
        %{"a" => "100", "d" => "g"}
      ],
      "result" => [%{"a" => 100, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1E2]"
    })
  end

  test "filter, equals number, positive exponent" do
    assert_compliance(%{
      "document" => [
        %{"a" => 100, "d" => "e"},
        %{"a" => 100.1, "d" => "f"},
        %{"a" => "100", "d" => "g"}
      ],
      "result" => [%{"a" => 100, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1e+2]"
    })
  end

  test "filter, equals number, negative exponent" do
    assert_compliance(%{
      "document" => [
        %{"a" => 0.01, "d" => "e"},
        %{"a" => 0.02, "d" => "f"},
        %{"a" => "0.01", "d" => "g"}
      ],
      "result" => [%{"a" => 0.01, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1e-2]"
    })
  end

  test "filter, equals number, exponent 0" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "d" => "e"}, %{"a" => 2, "d" => "f"}, %{"a" => "1", "d" => "g"}],
      "result" => [%{"a" => 1, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1e0]"
    })
  end

  test "filter, equals number, exponent -0" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "d" => "e"}, %{"a" => 2, "d" => "f"}, %{"a" => "1", "d" => "g"}],
      "result" => [%{"a" => 1, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1e-0]"
    })
  end

  test "filter, equals number, exponent +0" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "d" => "e"}, %{"a" => 2, "d" => "f"}, %{"a" => "1", "d" => "g"}],
      "result" => [%{"a" => 1, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1e+0]"
    })
  end

  test "filter, equals number, exponent leading -0" do
    assert_compliance(%{
      "document" => [
        %{"a" => 0.01, "d" => "e"},
        %{"a" => 0.02, "d" => "f"},
        %{"a" => "0.01", "d" => "g"}
      ],
      "result" => [%{"a" => 0.01, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1e-02]"
    })
  end

  test "filter, equals number, exponent +00" do
    assert_compliance(%{
      "document" => [%{"a" => 1, "d" => "e"}, %{"a" => 2, "d" => "f"}, %{"a" => "1", "d" => "g"}],
      "result" => [%{"a" => 1, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1e+00]"
    })
  end

  test "filter, equals number, decimal fraction" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1.1, "d" => "e"},
        %{"a" => 1, "d" => "f"},
        %{"a" => "1.1", "d" => "g"}
      ],
      "result" => [%{"a" => 1.1, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1.1]"
    })
  end

  test "filter, equals number, decimal fraction, trailing 0" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1.1, "d" => "e"},
        %{"a" => 1, "d" => "f"},
        %{"a" => "1.1", "d" => "g"}
      ],
      "result" => [%{"a" => 1.1, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1.10]"
    })
  end

  test "filter, equals number, decimal fraction, exponent" do
    assert_compliance(%{
      "document" => [
        %{"a" => 110, "d" => "e"},
        %{"a" => 110.1, "d" => "f"},
        %{"a" => "110", "d" => "g"}
      ],
      "result" => [%{"a" => 110, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1.1e2]"
    })
  end

  test "filter, equals number, decimal fraction, positive exponent" do
    assert_compliance(%{
      "document" => [
        %{"a" => 110, "d" => "e"},
        %{"a" => 110.1, "d" => "f"},
        %{"a" => "110", "d" => "g"}
      ],
      "result" => [%{"a" => 110, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1.1e+2]"
    })
  end

  test "filter, equals number, decimal fraction, negative exponent" do
    assert_compliance(%{
      "document" => [
        %{"a" => 0.011, "d" => "e"},
        %{"a" => 0.012, "d" => "f"},
        %{"a" => "0.011", "d" => "g"}
      ],
      "result" => [%{"a" => 0.011, "d" => "e"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==1.1e-2]"
    })
  end

  test "filter, equals number, invalid plus" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==+1]"})
  end

  test "filter, equals number, invalid minus space" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==- 1]"})
  end

  test "filter, equals number, invalid double minus" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==--1]"})
  end

  test "filter, decimal literal with two minus signs is invalid" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@ == --1.5]"})
  end

  test "filter, equals number, invalid no int digit" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==.1]"})
  end

  test "filter, equals number, invalid minus no int digit" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==-.1]"})
  end

  test "filter, equals number, invalid 00" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==00]"})
  end

  test "filter, equals number, invalid leading 0" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==01]"})
  end

  test "filter, decimal literal with a leading zero is invalid" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@ == 01.5]"})
  end

  test "filter, equals number, invalid no fractional digit" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==1.]"})
  end

  test "filter, equals number, invalid middle minus" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==1.-1]"})
  end

  test "filter, equals number, invalid no fractional digit e" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==1.e1]"})
  end

  test "filter, equals number, invalid no e digit" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==1e]"})
  end

  test "filter, equals number, invalid no e digit minus" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==1e-]"})
  end

  test "filter, equals number, invalid double e" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==1eE1]"})
  end

  test "filter, equals number, invalid e digit double minus" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==1e--1]"})
  end

  test "filter, equals number, invalid e digit plus minus" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==1e+-1]"})
  end

  test "filter, equals number, invalid e decimal" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==1e2.3]"})
  end

  test "filter, equals number, invalid multi e" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==1e2e3]"})
  end

  test "filter, equals, special nothing" do
    assert_compliance(%{
      "document" => %{"c" => "cd", "values" => [%{"a" => "ab"}, %{"c" => "d"}, %{"a" => nil}]},
      "result" => [%{"c" => "d"}, %{"a" => nil}],
      "result_paths" => ["$['values'][1]", "$['values'][2]"],
      "selector" => "$.values[?length(@.a) == value($..c)]"
    })
  end

  test "filter, equals, empty node list and empty node list" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"c" => 3}],
      "result" => [%{"c" => 3}],
      "result_paths" => ["$[2]"],
      "selector" => "$[?@.a == @.b]"
    })
  end

  test "filter, equals, empty node list and special nothing" do
    assert_compliance(%{
      "document" => [%{"a" => 1}, %{"b" => 2}, %{"c" => 3}],
      "result" => [%{"b" => 2}, %{"c" => 3}],
      "result_paths" => ["$[1]", "$[2]"],
      "selector" => "$[?@.a == length(@.b)]"
    })
  end

  test "filter, object data" do
    assert_compliance(%{
      "document" => %{"a" => 1, "b" => 2, "c" => 3},
      "results" => [[1, 2], [2, 1]],
      "results_paths" => [["$['a']", "$['b']"], ["$['b']", "$['a']"]],
      "selector" => "$[?@<3]"
    })
  end

  test "filter, two consecutive ands" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1, "b" => 2},
        %{"a" => 1, "c" => 3},
        %{"b" => 2, "c" => 3},
        %{"a" => 1, "b" => 2, "c" => 3}
      ],
      "result" => [%{"a" => 1, "b" => 2, "c" => 3}],
      "result_paths" => ["$[3]"],
      "selector" => "$[?@.a && @.b && @.c]"
    })
  end

  test "filter, two consecutive ors" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1, "b" => 2},
        %{"a" => 1, "c" => 3},
        %{"b" => 2, "c" => 3},
        %{"a" => 1, "b" => 2, "c" => 3}
      ],
      "result" => [
        %{"a" => 1, "b" => 2},
        %{"a" => 1, "c" => 3},
        %{"b" => 2, "c" => 3},
        %{"a" => 1, "b" => 2, "c" => 3}
      ],
      "result_paths" => ["$[0]", "$[1]", "$[2]", "$[3]"],
      "selector" => "$[?@.a || @.b || @.c]"
    })
  end

  test "filter, multiple consecutive ands" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1, "b" => 2, "c" => 3, "d" => 4},
        %{"b" => 2, "c" => 3, "d" => 4, "e" => 5},
        %{"a" => 1, "c" => 3, "e" => 5},
        %{"a" => 1, "b" => 2, "c" => 3, "d" => 4, "e" => 5}
      ],
      "result" => [%{"a" => 1, "b" => 2, "c" => 3, "d" => 4, "e" => 5}],
      "result_paths" => ["$[3]"],
      "selector" => "$[?@.a && @.b && @.c && @.d && @.e]"
    })
  end

  test "filter, multiple consecutive ors" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1, "b" => 2, "c" => 3, "d" => 4},
        %{"b" => 2, "c" => 3, "d" => 4, "e" => 5},
        %{"a" => 1, "c" => 3, "e" => 5},
        %{"a" => 1, "b" => 2, "c" => 3, "d" => 4, "e" => 5}
      ],
      "result" => [
        %{"a" => 1, "b" => 2, "c" => 3, "d" => 4},
        %{"b" => 2, "c" => 3, "d" => 4, "e" => 5},
        %{"a" => 1, "c" => 3, "e" => 5},
        %{"a" => 1, "b" => 2, "c" => 3, "d" => 4, "e" => 5}
      ],
      "result_paths" => ["$[0]", "$[1]", "$[2]", "$[3]"],
      "selector" => "$[?@.a || @.b || @.c || @.d || @.e]"
    })
  end

  test "filter, multiple consecutive ors and ands" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1},
        %{"e" => 5},
        %{"a" => 1, "b" => 2},
        %{"d" => 4, "e" => 5},
        %{"a" => 1, "b" => 2, "c" => 3},
        %{"c" => 3, "d" => 4, "e" => 5},
        %{"a" => 1, "c" => 3, "e" => 5},
        %{"a" => 1, "b" => 2, "c" => 3, "d" => 4, "e" => 5}
      ],
      "result" => [
        %{"e" => 5},
        %{"d" => 4, "e" => 5},
        %{"a" => 1, "b" => 2, "c" => 3},
        %{"c" => 3, "d" => 4, "e" => 5},
        %{"a" => 1, "c" => 3, "e" => 5},
        %{"a" => 1, "b" => 2, "c" => 3, "d" => 4, "e" => 5}
      ],
      "result_paths" => ["$[1]", "$[3]", "$[4]", "$[5]", "$[6]", "$[7]"],
      "selector" => "$[?@.a && @.b && @.c || @.d || @.e]"
    })
  end

  test "filter, and binds more tightly than or" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1},
        %{"b" => 2, "c" => 3},
        %{"c" => 3},
        %{"b" => 2},
        %{"a" => 1, "b" => 2, "c" => 3}
      ],
      "result" => [%{"a" => 1}, %{"b" => 2, "c" => 3}, %{"a" => 1, "b" => 2, "c" => 3}],
      "result_paths" => ["$[0]", "$[1]", "$[4]"],
      "selector" => "$[?@.a || @.b && @.c]"
    })
  end

  test "filter, left to right evaluation" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1},
        %{"b" => 2},
        %{"a" => 1, "b" => 2},
        %{"a" => 1, "c" => 3},
        %{"b" => 1, "c" => 3},
        %{"c" => 3},
        %{"a" => 1, "b" => 2, "c" => 3}
      ],
      "result" => [
        %{"a" => 1, "b" => 2},
        %{"a" => 1, "c" => 3},
        %{"b" => 1, "c" => 3},
        %{"c" => 3},
        %{"a" => 1, "b" => 2, "c" => 3}
      ],
      "result_paths" => ["$[2]", "$[3]", "$[4]", "$[5]", "$[6]"],
      "selector" => "$[?@.a && @.b || @.c]"
    })
  end

  test "filter, group terms, left" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1, "b" => 2},
        %{"a" => 1, "c" => 3},
        %{"b" => 2, "c" => 3},
        %{"a" => 1},
        %{"b" => 2},
        %{"c" => 3},
        %{"a" => 1, "b" => 2, "c" => 3}
      ],
      "result" => [%{"a" => 1, "c" => 3}, %{"b" => 2, "c" => 3}, %{"a" => 1, "b" => 2, "c" => 3}],
      "result_paths" => ["$[1]", "$[2]", "$[6]"],
      "selector" => "$[?(@.a || @.b) && @.c]"
    })
  end

  test "filter, group terms, right" do
    assert_compliance(%{
      "document" => [
        %{"a" => 1},
        %{"a" => 1, "b" => 2},
        %{"a" => 1, "c" => 2},
        %{"b" => 2},
        %{"c" => 2},
        %{"a" => 1, "b" => 2, "c" => 3}
      ],
      "result" => [%{"a" => 1, "b" => 2}, %{"a" => 1, "c" => 2}, %{"a" => 1, "b" => 2, "c" => 3}],
      "result_paths" => ["$[1]", "$[2]", "$[5]"],
      "selector" => "$[?@.a && (@.b || @.c)]"
    })
  end

  test "filter, string literal, single quote in double quotes" do
    assert_compliance(%{
      "document" => ["quoted' literal", "a", "quoted\\' literal"],
      "result" => ["quoted' literal"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@ == \"quoted' literal\"]"
    })
  end

  test "filter, string literal, double quote in single quotes" do
    assert_compliance(%{
      "document" => ["quoted\" literal", "a", "quoted\\\" literal", "'quoted\" literal'"],
      "result" => ["quoted\" literal"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@ == 'quoted\" literal']"
    })
  end

  test "filter, string literal, escaped single quote in single quotes" do
    assert_compliance(%{
      "document" => ["quoted' literal", "a", "quoted\\' literal", "'quoted\" literal'"],
      "result" => ["quoted' literal"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@ == 'quoted\\' literal']"
    })
  end

  test "filter, string literal, escaped double quote in double quotes" do
    assert_compliance(%{
      "document" => ["quoted\" literal", "a", "quoted\\\" literal", "'quoted\" literal'"],
      "result" => ["quoted\" literal"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@ == \"quoted\\\" literal\"]"
    })
  end

  test "filter, literal true must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?true]"})
  end

  test "filter, literal false must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?false]"})
  end

  test "filter, literal string must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?'abc']"})
  end

  test "filter, literal int must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?2]"})
  end

  test "filter, literal float must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?2.2]"})
  end

  test "filter, literal null must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?null]"})
  end

  test "filter, and, literals must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?true && false]"})
  end

  test "filter, or, literals must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?true || false]"})
  end

  test "filter, and, right hand literal must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?true == false && false]"})
  end

  test "filter, or, right hand literal must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?true == false || false]"})
  end

  test "filter, and, left hand literal must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?false && true == false]"})
  end

  test "filter, or, left hand literal must be compared" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?false || true == false]"})
  end

  test "filter, unclosed filter selector, no expression" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?"})
  end

  test "filter, unclosed filter selector" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@.a==1"})
  end

  test "filter, empty filter expression" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?]"})
  end

  test "filter, unclosed parenthesized expression" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@.a==1]"})
  end

  test "filter, true, incorrectly capitalized" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@==True]"})
  end

  test "filter, quoted True, double quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "True"}, %{"a" => true}, %{"a" => "SomethingElse"}],
      "result" => [%{"a" => "True"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==\"True\"]"
    })
  end

  test "filter, quoted True, single quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "True"}, %{"a" => true}, %{"a" => "SomethingElse"}],
      "result" => [%{"a" => "True"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a=='True']"
    })
  end

  test "filter, false, incorrectly capitalized" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@==False]"})
  end

  test "filter, quoted False, double quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "False"}, %{"a" => false}, %{"a" => "SomethingElse"}],
      "result" => [%{"a" => "False"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==\"False\"]"
    })
  end

  test "filter, quoted False, single quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "False"}, %{"a" => false}, %{"a" => "SomethingElse"}],
      "result" => [%{"a" => "False"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a=='False']"
    })
  end

  test "filter, null, incorrectly capitalized" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?@==Null]"})
  end

  test "filter, quoted Null, double quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "Null"}, %{"a" => nil}, %{"a" => "SomethingElse"}],
      "result" => [%{"a" => "Null"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a==\"Null\"]"
    })
  end

  test "filter, quoted Null, single quotes" do
    assert_compliance(%{
      "document" => [%{"a" => "Null"}, %{"a" => nil}, %{"a" => "SomethingElse"}],
      "result" => [%{"a" => "Null"}],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@.a=='Null']"
    })
  end

  test "filter, parenthesized expression is not comparable, left" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?(@.a)==1]"})
  end

  test "filter, parenthesized expression is not comparable, right" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?1==(@.a)]"})
  end

  test "filter, not not exists" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?!!@.a]"})
  end

  test "filter, unpaired high surrogate escape in a filter literal is invalid" do
    assert_compliance(%{"invalid_selector" => true, "selector" => "$[?'\\uD800' == '\\uD800']"})
  end

  test "filter, strings are ordered by Unicode scalar value" do
    assert_compliance(%{
      "document" => ["😀"],
      "result" => ["😀"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@ > '\\uE000']"
    })
  end

  test "filter, filter literals accept a raw supplementary character" do
    assert_compliance(%{
      "document" => ["😀"],
      "result" => ["😀"],
      "result_paths" => ["$[0]"],
      "selector" => "$[?@ == '😀']"
    })
  end
end
