output_dir = Path.join(["test", "json_path", "compliance"])
template_path = Path.join(["priv", "templates", "compliance_test.exs.eex"])

File.rm_rf!(output_dir)
File.mkdir_p!(output_dir)

Path.join(["test", "cts.json"])
|> File.read!()
|> JSON.decode!()
|> Map.fetch!("tests")
|> Enum.group_by(fn %{"name" => name} ->
  name |> String.split(", ", parts: 2) |> hd()
end)
|> Enum.sort_by(&elem(&1, 0))
|> Enum.each(fn {group, tests} ->
  slug = group |> String.downcase() |> String.replace(~r/[^a-z0-9]+/, "_")
  module = "JSONPath.Compliance.#{Macro.camelize(slug)}Test"
  content = EEx.eval_file(template_path, module: module, tests: tests)

  output_dir
  |> Path.join("#{slug}_test.exs")
  |> File.write!(content)
end)
