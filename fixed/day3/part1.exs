trees = File.read!("test_input.txt")
|> String.split
|> Enum.with_index()
|> Enum.map(
  fn {line, row} ->
    line
    |> String.graphemes
    |> Enum.with_index()
    |> Enum.filter(fn {c, _} -> c == "#" end)
    |> Enum.map(fn {_, col} -> {row, col} end)
#    |> dbg()
  end
)
|> List.flatten()
|> MapSet.new()
# |> dbg()

# IO.puts(inspect(trees))

count = trees
|> Enum.map(
  fn {top_left_row, top_left_col} -> # choose top left
    # find potential top right
    Enum.filter(trees, fn {row, col} -> row == top_left_row && col > top_left_col end)
    |> Enum.map(
      fn {_top_right_row, top_right_col} ->
#        IO.puts("Trying top_right #{top_right_row} #{top_right_col}")
        # find potential bottom left
        Enum.filter(trees, fn {row, col} -> col == top_left_col && row > top_left_row && (row - top_left_row == top_right_col - top_left_col) end)
        |> Enum.map(
          fn {bottom_left_row, _bottom_left_col} ->
            # find potential bottom right
            Enum.filter(trees, fn {row, col} -> row == bottom_left_row && col == top_right_col end)
#            |> Enum.map(&(IO.puts("found #{inspect(&1)}")))
            |> Enum.count
#            |> dbg()
          end
        )
        |> Enum.sum
#        |> dbg()
      end
    )
    |> Enum.sum
#    |> dbg()
    # find potential bottom left

  end
)
|> Enum.sum
#|> dbg()

IO.puts(count)
