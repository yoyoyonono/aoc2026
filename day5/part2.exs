defmodule Funcs do
  def try_button(current_total, button, seen, operations) do
#    IO.puts("trying #{inspect(button)}")
    result = case button do
      {:number, n} ->
        String.to_integer(Integer.to_string(current_total) <> Integer.to_string(n))

      {:mult, n} ->
        current_total * n

      {:div, n} ->
        div(current_total, n)

      {:a_to_b, a, b} ->
        String.to_integer(
          Integer.to_string(current_total)
          |> String.replace(Integer.to_string(a), Integer.to_string(b))
        )

      {:oct} ->
        String.to_integer(Integer.to_string(current_total, 8))

      {:bksp} ->
        String.to_integer("0" <> String.slice(Integer.to_string(current_total), 0..-2//1))
    end
    cond do
      # if result is in seen, stop
      MapSet.member?(seen, result) -> seen
      # if result is greater than 9999, insert current_total, then stop
      result > 9999 ->
        # IO.puts("blew up #{result}")
        MapSet.put(seen, current_total)
      # else, try the rest of the buttons
      true ->
        # IO.puts("found #{result}")
        [MapSet.put(seen, result) | operations]
        |> Enum.reduce(
          fn x, acc ->
            try_button(result, x, acc, operations)
          end)
    end
  end
end

operations =
  File.read!("input.txt")
  |> String.split()
  |> Enum.map(&String.slice(&1, 1, String.length(&1) - 2))
  |> Enum.map(fn button ->
    case button do
      "*" <> n ->
        {:mult, String.to_integer(n)}

      "/" <> n ->
        {:div, String.to_integer(n)}

      "oct" ->
        {:oct}

      "bksp" ->
        {:bksp}

      n ->
        if String.contains?(n, "->") do
          n
          |> String.split("->")
          |> Enum.map(&String.to_integer(&1))
          |> List.insert_at(0, :a_to_b)
          |> List.to_tuple()
        else
          {:number, String.to_integer(n)}
        end
    end
  end)

# IO.puts(inspect(operations))
answer = [MapSet.new() | operations]
|> Enum.reduce(
  fn x, acc ->
    Funcs.try_button(0, x, acc, operations)
  end)
|> Enum.sum

IO.puts(inspect(answer))
