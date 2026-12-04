defmodule Funcs do
  def is_valid(barcode, program) do
    barcode
    |> Enum.with_index()
    |> Enum.all?(fn {c, index} ->
      c == "?" || c == elem(program, rem(index, tuple_size(program)))
    end)
  end
end

barcode =
  File.read!("input.txt")
  |> String.replace(["\r", "\n"], "")
  |> String.graphemes

answer = 1..length(barcode)
|> Enum.find(fn prog_length ->
#  IO.puts(prog_length)
  program =
    Enum.slice(barcode, 0, prog_length)
    # replace all questionmarks with the next relevant character
    |> Enum.with_index()
    |> Enum.map(fn {instruction, index} ->
      if instruction != "?" do
        instruction
      else
        barcode
        |> Enum.drop(index)
        |> Enum.take_every(prog_length)
        |> Enum.find(&(&1 != "?"))
      end
    end)
    |> List.to_tuple()

  Funcs.is_valid(barcode, program)
end)
# |> dbg

IO.puts(answer)
