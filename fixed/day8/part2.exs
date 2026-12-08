defmodule Funcs do
  def double_step(n, seed, length) do
    if String.length(seed) > length do
      seed
    else
      double_step(n + 1, seed <> String.reverse(String.slice(seed, n - 1, n)), length)
    end
  end

  def triangle(x) do
    div(x * (x + 1), 2)
  end

  def window(x) do
    trunc((-1 + :math.sqrt(1 + 8 * x)) / 2)
  end

  def window_part_reverse(x) do
    Funcs.window(x) - (x - Funcs.triangle(Funcs.window(x)))
  end

  def original_reversed(x) do
    Funcs.window(x) + Funcs.window_part_reverse(x)
  end

  def original_reversed_recursive(x, seed_double, double_length, original_length) do
    # IO.write(inspect(x) <> " ")

    if x < double_length do
      String.at(seed_double, x)
    else
      Funcs.original_reversed_recursive(
        Funcs.original_reversed(x - original_length),
        seed_double,
        double_length,
        original_length
      )
    end
  end
end

{seed, start, length} =
  File.read!("input.txt")
  |> String.split("\r\n")
  |> Enum.map(fn line ->
    case line do
      "Seed: " <> seed ->
        seed

      "Password start: " <> password_start ->
        String.to_integer(password_start) - 1

      "Password length: " <> password_length ->
        String.to_integer(password_length)
    end
  end)
  |> List.to_tuple()

start = start + trunc(1.0e14)
# IO.puts(String.length(seed))
double_seed = Funcs.double_step(1, seed, String.length(seed) * 2)
# IO.puts(double_seed)

password =
  start..(start + length - 1)
  |> Enum.map(
    &Funcs.original_reversed_recursive(
      &1,
      double_seed,
      String.length(seed) * 1,
      String.length(seed)
    )
  )
  |> Enum.reduce(fn x, acc -> acc <> x end)

IO.puts(password)
# IO.puts(String.length(password))

# test = 0..64
#   |> Enum.map(&(Funcs.original_reversed_recursive(&1, double_seed, String.length(seed) * 2, String.length(seed))))
#   |> Enum.reduce(fn x, acc -> acc <> x end)

# IO.puts(test)
