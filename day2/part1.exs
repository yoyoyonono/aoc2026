mapping = %{"r" => 0, "o" => 1, "y" => 2, "g" => 3, "b" => 4, "v" => 5}

x = File.read!("input.txt")
|> String.graphemes
|> Enum.map(&(mapping[&1]))
|> List.insert_at(0, 0)
|> Enum.reduce(&(elem({rem((&1 + 6) - rem(&2, 6) - 1, 6) + 1 + &2 , IO.puts("#{&1} #{&2}")}, 0)))
|> dbg()

IO.puts(inspect(x))
