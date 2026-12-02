defmodule Funcs do
  def multiply(thing, n) when n > 0 do
    hd(thing) * multiply(tl(thing), n - 1)
  end
  def multiply(_thing, _n) do
    1
  end
end

x = File.read!("input.txt")
|> String.split
|> Enum.map(&(elem(Integer.parse(&1), 0)))
|> Enum.frequencies

IO.puts(inspect(x, charlists: :as_lists))

sorted = Enum.sort_by(Map.keys(x), &(x[&1]), :desc)
IO.puts(inspect(sorted, charlists: :as_lists))
IO.puts(Funcs.multiply(sorted, 3))
