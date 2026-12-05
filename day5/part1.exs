defmodule Funcs do
  def combinations(enum, 1) do
      Enum.map(enum, &List.wrap(&1))
  end
  def combinations(enum, n) do
    enum
    |> Enum.map(fn current ->
      combinations(enum, n - 1)
      |> Enum.map(&[current | &1])
    end)
    |> Enum.concat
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

answer =
  1..3
  |> Enum.map(fn presses ->
    Funcs.combinations(operations, presses)
    |> Enum.map(fn buttons_real ->
      [0 | buttons_real]
      |> Enum.reduce(fn button, acc ->
        case button do
          {:number, n} ->
            String.to_integer(Integer.to_string(acc) <> Integer.to_string(n))

          {:mult, n} ->
            acc * n

          {:div, n} ->
            div(acc, n)

          {:a_to_b, a, b} ->
            String.to_integer(
              Integer.to_string(acc)
              |> String.replace(Integer.to_string(a), Integer.to_string(b))
            )

          {:oct} ->
            String.to_integer(Integer.to_string(acc, 8))

          {:bksp} ->
            String.to_integer("0" <> String.slice(Integer.to_string(acc), 0..-2//1))
        end
      end)
    end)
#    |> dbg()
  end)
  |> List.flatten
  |> MapSet.new
  |> Enum.sum
#  |> dbg()

IO.puts(inspect(answer))
