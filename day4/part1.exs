defmodule Funcs do
  def is_valid(barcode, program) do
    barcode
    |> Enum.with_index
    |> Enum.all?(fn {c, index} ->
      c == "?" || c == elem(program, rem(index, tuple_size(program)))
    end)
  end
end

barcodes =
  File.read!("input.txt")
  |> String.split
  |> Enum.map(&String.graphemes(&1))
  |> Enum.map(fn barcode ->
    1..length(barcode)
    |> Enum.find(fn prog_length ->
      program = Enum.slice(barcode, 0, prog_length)
      # replace all questionmarks with the next relevant character
      |> Enum.with_index
      |> Enum.map(fn {instruction, index} ->
        if instruction != "?" do
          instruction
        else
          barcode
          |> Enum.drop(index)
          |> Enum.take_every(prog_length)
          |> Enum.find(&(&1 != "?"))
        end
      end
      )
      |> List.to_tuple

      Funcs.is_valid(barcode, program)
    end)
  end)
  |> Enum.sum

IO.puts(inspect(barcodes))
