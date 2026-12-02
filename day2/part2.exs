mapping = %{"r" => 0, "o" => 1, "y" => 2, "g" => 3, "b" => 4, "v" => 5}

x = File.read!("input.txt")
|> String.graphemes
|> Enum.map(&(mapping[&1]))
|> Enum.sort_by(&(if &1 == 0 do 6 else &1 end), :desc)
|> List.insert_at(0, 0)
|> Enum.reduce(&(rem((&1 + 6) - rem(&2, 6) - 1, 6) + 1 + &2))
|> dbg()

IO.puts(inspect(x))
