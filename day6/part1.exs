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

side_length = trunc(:math.sqrt(length(Map.keys(lights))))
center_distance = div(side_length, 2)
# IO.puts("#{side_length} distance #{center_distance}")

ring_0 =
  lights
  |> Map.keys()
  |> Enum.filter(&(length(Map.get(lights, &1)) < 4))

IO.inspect(ring_0)

distances =
  ring_0
  |> Enum.map(&{&1, 0})
  |> Map.new()

# IO.inspect(distances)

distances = 1..center_distance
  |> Enum.reduce(
    distances,
    fn new_distance, distances ->
      new_ring = lights
        |> Map.keys
        |> Enum.filter(&(!Map.has_key?(distances, &1)))
        |> Enum.filter(
          fn unseen_light ->
            length(Map.get(lights, unseen_light)
              |> Enum.filter(&(Map.has_key?(distances, &1)))
            ) > 0
          end)
        |> Enum.map(&({&1, new_distance}))
        |> Map.new()
        # |> dbg()
      Map.merge(distances, new_ring)
    end
  )

IO.inspect(Map.filter(distances, fn {_, v} -> v == center_distance end))
