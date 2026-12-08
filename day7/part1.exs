defmodule Funcs do
  def find(key, lines) do
    case Map.get(lines, key) do
      {:at, {x, y}} ->
        {x, y}

      {:from, {x, y}, other} ->
        {other_x, other_y} = Funcs.find(other, lines)
        {other_x + x, other_y + y}

      {:between, first, second} ->
        {first_x, first_y} = Funcs.find(first, lines)
        {second_x, second_y} = Funcs.find(second, lines)
        {div(first_x + second_x, 2), div(first_y + second_y, 2)}
    end
  end
end

lines =
  File.read!("input.txt")
  |> String.split("\r\n")
  |> Enum.map(&List.to_tuple(String.split(&1, " is ")))
  |> Enum.map(fn {key, location} ->
    {key,
     case location do
       "at " <> coordinates ->
         {:at,
          coordinates
          |> String.split(",")
          |> Enum.map(&String.to_integer(&1))
          |> List.to_tuple()}

       "between " <> a_and_b ->
         a_and_b
         |> String.split(" and ")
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

         {:from, offset, other}
     end}
  end)
  |> Map.new()
  # |> dbg()

IO.inspect(Funcs.find("SHOVEL", lines))
