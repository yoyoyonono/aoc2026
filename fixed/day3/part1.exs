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
  end
)
|> List.flatten()
|> MapSet.new()

count = trees
|> Enum.map(
  fn {top_left_row, top_left_col} -> # choose top left
    # find potential top right
    Enum.filter(trees, fn {row, col} -> row == top_left_row && col > top_left_col end)
    |> Enum.map(
      fn {_top_right_row, top_right_col} ->
        # find potential bottom left
        Enum.filter(trees, fn {row, col} -> col == top_left_col && row > top_left_row && (row - top_left_row == top_right_col - top_left_col) end)
        |> Enum.map(
          fn {bottom_left_row, _bottom_left_col} ->
            # find potential bottom right
            Enum.filter(trees, fn {row, col} -> row == bottom_left_row && col == top_right_col end)
            |> Enum.count
          end
        )
        |> Enum.sum
      end
    )
    |> Enum.sum
    # find potential bottom left

  end
)
|> Enum.sum

IO.puts(count)
