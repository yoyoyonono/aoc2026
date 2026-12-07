defmodule Funcs do
  def fill_in_ring_0(node, direction, grid, distances, lights) do
    # IO.puts("node #{node}")

    neighbors =
      Map.get(lights, node)

    critical =
      neighbors
      |> Enum.filter(&(Map.get(distances, &1) == 0))

    parent =
      critical
      |> Enum.filter(&Map.has_key?(grid, &1))
      |> hd

    next =
      critical
      |> Enum.filter(&(!Map.has_key?(grid, &1)))

    parent_coords = Map.get(grid, parent)
    {parent_row, parent_col} = parent_coords

    new_coords =
      cond do
        direction == :right ->
          {parent_row, parent_col + 1}

        direction == :down ->
          {parent_row + 1, parent_col}

        direction == :left ->
          {parent_row, parent_col - 1}

        direction == :up ->
          {parent_row - 1, parent_col}
      end

    # IO.puts(
    #   "node #{node} parent at #{inspect(parent_coords)} with new coords #{inspect(new_coords)}"
    # )

    grid = Map.put(grid, node, new_coords)

    if length(next) == 0 do
      grid
    else
      next = hd(next)

      direction =
        if length(neighbors) == 2 do
          cond do
            direction == :right ->
              :down

            direction == :down ->
              :left

            direction == :left ->
              :up

            true ->
              direction
          end
        else
          direction
        end

      fill_in_ring_0(next, direction, grid, distances, lights)
    end
  end
end

lights =
  File.read!("input.txt")
  |> String.split()
  |> Enum.map(&List.to_tuple(String.split(&1, "-")))
  |> Enum.map(fn {a, b} ->
    {String.to_integer(a), String.split(b, ",") |> Enum.map(&String.to_integer(&1))}
  end)
  |> Enum.map(fn {a, b} ->
    Enum.map(b, &[{a, &1}, {&1, a}])
  end)
  |> List.flatten()
  |> List.insert_at(0, Map.new())
  |> Enum.reduce(fn {a, b}, acc ->
    Map.update(acc, a, [b], &[b | &1])
  end)

side_length = trunc(:math.sqrt(length(Map.keys(lights))))
center_distance = div(side_length, 2)
# IO.puts("#{side_length} distance #{center_distance}")

ring_0 =
  lights
  |> Map.keys()
  |> Enum.filter(&(length(Map.get(lights, &1)) < 4))

distances =
  ring_0
  |> Enum.map(&{&1, 0})
  |> Map.new()

corner =
  lights
  |> Map.keys()
  |> Enum.find(&(length(Map.get(lights, &1)) == 2))

IO.inspect(corner)

grid =
  Map.new([{corner, {0, 0}}])

#  |> dbg()

grid = Funcs.fill_in_ring_0(hd(Map.get(lights, corner)), :right, grid, distances, lights)
grid_by_coords = Map.new(grid, fn {k, v} -> {v, k} end)

# IO.inspect(grid, limit: :infinity)
# IO.inspect(grid_by_coords, limit: :infinity)

{grid, grid_by_coords} =
  for row <- 1..(side_length - 2), col <- 1..(side_length - 2) do
    {row, col}
  end
  |> Enum.reduce({grid, grid_by_coords}, fn {row, col}, {current_grid, current_grid_by_coords} ->
    # IO.inspect({row, col})
    # get up and left
    up = Map.get(lights, Map.get(current_grid_by_coords, {row - 1, col}))
    left = Map.get(lights, Map.get(current_grid_by_coords, {row, col - 1}))
    # IO.inspect({up, left})

    new =
      up
      |> Enum.filter(&Enum.member?(left, &1))
      |> Enum.filter(&(!Map.has_key?(current_grid, &1)))
      |> hd()

    # IO.inspect(new)
    # IO.puts("inserting #{inspect(new)} #{inspect({row, col})}")
    new_grid = Map.put(current_grid, new, {row, col})
    new_grid_by_coords = Map.put(current_grid_by_coords, {row, col}, new)

    # IO.inspect(new_grid, limit: :infinity)
    # IO.inspect(new_grid_by_coords, limit: :infinity)
    # IO.inspect({map_size(new_grid), map_size(new_grid_by_coords)})
    {new_grid, new_grid_by_coords}
  end)

pos_1 = Map.get(grid, 1)
pos_2 = Map.get(grid, 2)
pos_3 = Map.get(grid, 3)

IO.puts("ID 1: #{inspect(pos_1)}")
IO.puts("ID 2: #{inspect(pos_2)}")
IO.puts("ID 3: #{inspect(pos_3)}")

target_1 = {47, 30}
target_2 = {29, 59}
target_3 = {56, 35}

# transformation is flip row and move
flip_row = round((elem(pos_1, 0) - elem(pos_2, 0)) / (elem(target_1, 0) - elem(target_2, 0)))
move_row = elem(target_1, 0) - flip_row * elem(pos_1, 0)

# transformation is flip col and move
flip_col = round((elem(pos_1, 1) - elem(pos_2, 1)) / (elem(target_1, 1) - elem(target_2, 1)))
move_col = elem(target_1, 1) - flip_col * elem(pos_1, 1)

current_2026 = Map.get(grid, 2026)

new_2026 =
  {elem(current_2026, 0) * flip_row + move_row, elem(current_2026, 1) * flip_col + move_col}

IO.inspect(current_2026)
IO.inspect(new_2026)
