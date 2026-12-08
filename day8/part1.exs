defmodule Funcs do
  def take_step(n, seed, start, length) do
    IO.inspect({n, seed, start, length})
    if String.length(seed) > start + length do
      String.slice(seed, start, length)
    else
      take_step(n + 1, seed <> String.reverse(String.slice(seed, n - 1, n)), start, length)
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

password = Funcs.take_step(1, seed, start, length)
IO.puts(password)
