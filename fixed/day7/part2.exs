Mix.install([
  {:elixir_linear_algebra, "~> 1.0.0", hex: :ela}
])

defmodule Funcs do
  def line_keys(line) do
    case line do
      {:at, key, _} -> [key]
      {:between, key1, key2, key3} -> [key1, key2, key3]
      {:from, key1, _, key2} -> [key1, key2]
    end
  end
end

lines =
  File.read!("input.txt")
  |> String.split("\r\n")
  |> Enum.map(&List.to_tuple(String.split(&1, " is ")))
  |> Enum.map(fn {key, location} ->
    case location do
      "at " <> coordinates ->
        {:at, key,
         coordinates
         |> String.split(",")
         |> Enum.map(&String.to_integer(&1))
         |> List.to_tuple()}

      "between " <> a_and_b ->
        a_and_b
        |> String.split(" and ")
        |> List.insert_at(0, key)
        |> List.insert_at(0, :between)
        |> List.to_tuple()

      _ ->
        {offset, other} =
          location
          |> String.split(" from ")
          |> List.to_tuple()

        offset =
          offset
          |> String.split(",")
          |> Enum.map(&String.to_integer(&1))
          |> List.to_tuple()

        {:from, key, offset, other}
    end
  end)

all_keys =
  lines
  |> Enum.map(fn x ->
    Funcs.line_keys(x)
  end)
  |> List.flatten()
  |> MapSet.new()
  |> MapSet.to_list()
  |> Enum.sort(:desc)

all_keys_map =
  all_keys
  |> Enum.with_index()
  |> Map.new()

# IO.inspect(all_keys, limit: :infinity)
IO.inspect(all_keys_map, limit: :infinity)

matrix_cols = length(all_keys) + 1
last_col = matrix_cols - 1
# IO.puts("#{matrix_cols} columns")

x_matrix =
  lines
  |> Enum.map(fn line ->
    case line do
      {:at, key, {x, _}} ->
        List.duplicate(0, matrix_cols)
        |> List.replace_at(Map.get(all_keys_map, key), 1)
        |> List.replace_at(last_col, x)
      {:between, key1, key2, key3} -> [key1, key2, key3]
        List.duplicate(0, matrix_cols)
        |> List.replace_at(Map.get(all_keys_map, key1), 1)
        |> List.replace_at(Map.get(all_keys_map, key2), -0.5)
        |> List.replace_at(Map.get(all_keys_map, key3), -0.5)
      {:from, key1, {x_offset, _}, key2} -> [key1, key2]
        List.duplicate(0, matrix_cols)
        |> List.replace_at(Map.get(all_keys_map, key1), 1)
        |> List.replace_at(Map.get(all_keys_map, key2), -1)
        |> List.replace_at(last_col, x_offset)
    end
  end)
  # |> dbg(limit: :infinity)
IO.puts(length(all_keys))
IO.puts(length(hd(x_matrix)))
IO.puts(length(x_matrix))

x_matrix_solution = ELA.Matrix.reduce(x_matrix)
  |> Enum.sort_by(fn line -> Enum.find_index(line, &(&1 == 1.0))end)

# IO.inspect(x_matrix_solution, limit: :infinity)

locations_x =
  x_matrix_solution
  |> Enum.map(fn line -> {Enum.find_index(line, &(&1 == 1.0)), Enum.at(line, last_col)} end)
  |> Enum.map(fn {index, value} -> {Enum.at(all_keys, index), value} end)
  |> Map.new()

IO.inspect(locations_x, limit: :infinity)

y_matrix =
  lines
  |> Enum.map(fn line ->
    case line do
      {:at, key, {_, y}} ->
        List.duplicate(0, matrix_cols)
        |> List.replace_at(Map.get(all_keys_map, key), 1)
        |> List.replace_at(last_col, y)
      {:between, key1, key2, key3} -> [key1, key2, key3]
        List.duplicate(0, matrix_cols)
        |> List.replace_at(Map.get(all_keys_map, key1), 1)
        |> List.replace_at(Map.get(all_keys_map, key2), -0.5)
        |> List.replace_at(Map.get(all_keys_map, key3), -0.5)
      {:from, key1, {_, y_offset}, key2} -> [key1, key2]
        List.duplicate(0, matrix_cols)
        |> List.replace_at(Map.get(all_keys_map, key1), 1)
        |> List.replace_at(Map.get(all_keys_map, key2), -1)
        |> List.replace_at(last_col, y_offset)
    end
  end)
  # |> dbg(limit: :infinity)
IO.puts(length(all_keys))
IO.puts(length(hd(y_matrix)))
IO.puts(length(y_matrix))

y_matrix_solution = ELA.Matrix.reduce(y_matrix)
  |> Enum.sort_by(fn line -> Enum.find_index(line, &(&1 == 1.0))end)

# IO.inspect(y_matrix_solution, limit: :infinity)

locations_y =
  y_matrix_solution
  |> Enum.map(fn line -> {Enum.find_index(line, &(&1 == 1.0)), Enum.at(line, last_col)} end)
  |> Enum.map(fn {index, value} -> {Enum.at(all_keys, index), value} end)
  |> Map.new()

IO.inspect(locations_y, limit: :infinity)

locations =
  Map.keys(locations_x)
  |> Enum.map(&({&1, {Map.get(locations_x, &1), Map.get(locations_y, &1)}}))
  |> Map.new()

IO.inspect(locations, limit: :infinity)

IO.inspect(Map.get(locations, "X"))
