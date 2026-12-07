defmodule Funcs do
  def distance_closest_edge(node, stack, lights, cache) do
    # IO.puts("#{node} #{inspect(stack)}")
    cond do
      # skip if already being looked at
      MapSet.member?(stack, node) ->
        {:no, cache}

      Map.has_key?(cache, node) ->
        {:yes, Map.get(cache, node), cache}

      # edge found
      length(Map.get(lights, node)) < 4 ->
        IO.puts("cache update #{node} 0")
        cache = Map.put(cache, node, 0)
        {:yes, 0, cache}

      true ->
        new_stack = MapSet.put(stack, node)

        {closest, cache} =
          Map.get(lights, node)
          |> Enum.reduce_while({999999, cache}, fn current_node, {old_closest, new_cache} ->
            check = Funcs.distance_closest_edge(current_node, new_stack, lights, new_cache)
            # |> dbg()
            case check do
              {:no, new_cache} ->
                {:cont, {old_closest, new_cache}}
              {:yes, try_closest, new_cache} ->
                cond do
                  try_closest == 0 ->
                    {:halt, {try_closest, new_cache}}
                  try_closest < old_closest ->
                    {:cont, {try_closest, new_cache}}
                  true ->
                    {:cont, {old_closest, new_cache}}
                end
            end
          end)
          # |> dbg()
        if closest == 999999 do
          IO.puts("Cornered #{node}")
          System.halt()
          {:no, cache}
        else
          IO.puts("cache update #{node} #{closest + 1}")
          cache = Map.put(cache, node, closest + 1)
          {:yes, closest + 1, cache}
        end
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

#  |> dbg(charlists: :as_lists)

center =
  lights
  |> Map.keys
  |> Enum.sort_by(&(length(Map.get(lights, &1))))
  |> Enum.reduce({-1, 0, Map.new()}, fn node, {furthest_node, furthest_distance, cache} ->
    {_, closest, new_cache} = Funcs.distance_closest_edge(node, MapSet.new([]), lights, cache)
    if closest > furthest_distance do
      {node, closest, new_cache}
    else
      {furthest_node, furthest_distance, new_cache}
    end
  end)
 |> dbg(charlists: :as_lists)

IO.puts(inspect(center, charlists: :as_lists))
