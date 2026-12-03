trees = File.read!("input.txt")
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

#IO.puts(inspect(trees))

count = trees
|> Enum.map(
  fn {top_left_row, top_left_col} -> # choose top left
    # find potential top right
    trees
    |> Enum.filter(fn {row, col} -> col > top_left_col && row >= top_left_row end)
    |> Enum.map(
      fn {top_right_row, top_right_col} ->
        tl_tr_vector = {top_right_row - top_left_row, top_right_col - top_left_col}
#        IO.puts("Trying top_right #{top_right_row} #{top_right_col}, #{inspect(tl_tr_vector)}")
        # bottom left position
        bottom_left = {top_left_row + elem(tl_tr_vector, 1), top_left_col + elem(tl_tr_vector, 0) * -1}
#        IO.puts(inspect(bottom_left))
        # bottom right position
        bottom_right = {top_right_row + elem(tl_tr_vector, 1), top_right_col + elem(tl_tr_vector, 0) * -1}
#        IO.puts(inspect(bottom_right))
        # does it have bottom left and bottom_right
        if MapSet.member?(trees, bottom_left) && MapSet.member?(trees, bottom_right) do
#          IO.puts("found")
          1
        else
          0
        end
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
