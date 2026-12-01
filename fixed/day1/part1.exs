x = File.read!("input.txt")
|> String.split
|> Enum.map(&(elem(Integer.parse(&1), 0)))
|> Enum.frequencies

IO.puts(inspect(x, charlists: :as_lists))

sorted = Enum.sort_by(Map.keys(x), &(x[&1]), :desc)
IO.puts(inspect(sorted, charlists: :as_lists))

answer = Enum.product(Enum.take(sorted, 3))
IO.puts(answer)
