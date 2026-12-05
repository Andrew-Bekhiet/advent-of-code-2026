defmodule Day4 do
  @spec part1(boolean()) :: number()
  def part1(use_example) do
    parse_input(use_example, "1")
    |> Enum.map(fn barcode ->
      smallest_instruction_size(barcode)
    end)
    |> Enum.sum()
  end

  @spec smallest_instruction_size(list(non_neg_integer() | nil)) :: non_neg_integer()
  defp smallest_instruction_size(barcode) do
    smallest_size = MapSet.new(barcode) |> MapSet.delete(nil) |> MapSet.size()

    if smallest_size == 0 do
      1
    else
      # Take a snapshot from first [smallest_size] chars
      # Try to match remaining barcode to the taken snapshot, updating any ? with the first non ? char
      # If one character mismatches, increase smallest_size and try again
      # return smallest size, or zero if smallest_size > barcode size

      smallest_size..length(barcode)
      |> Enum.reduce_while(0, fn smallest_size, _acc ->
        {pattern, rest} =
          barcode
          |> Enum.split(smallest_size)

        pattern =
          rest
          |> Enum.chunk_every(smallest_size)
          |> Enum.reduce_while(pattern, fn chunk, pattern ->
            new_pattern = maybe_match_and_update_pattern(pattern, chunk)

            if is_nil(new_pattern) do
              {:halt, nil}
            else
              {:cont, new_pattern}
            end
          end)

        if is_nil(pattern) do
          {:cont, smallest_size}
        else
          {:halt, smallest_size}
        end
      end)
    end
  end

  @spec maybe_match_and_update_pattern(
          list(non_neg_integer() | nil),
          list(non_neg_integer() | nil)
        ) :: list(non_neg_integer() | nil) | nil
  defp maybe_match_and_update_pattern(pattern, chunk) do
    new_pattern =
      pattern
      |> Enum.zip(chunk)
      |> Enum.reduce_while(
        [],
        fn
          {nil, nil}, pattern -> {:cont, [nil | pattern]}
          {nil, x}, pattern -> {:cont, [x | pattern]}
          {x, nil}, pattern -> {:cont, [x | pattern]}
          {x, y}, pattern when x == y -> {:cont, [x | pattern]}
          {_x, _y}, _pattern -> {:halt, nil}
        end
      )

    if is_nil(new_pattern) do
      nil
    else
      new_pattern |> Enum.reverse()
    end
  end

  @spec part2(boolean()) :: number()
  def part2(use_example) do
    parse_input(use_example, "2")
    |> Enum.concat()
    |> smallest_instruction_size()
  end

  @spec parse_input(boolean(), String.t()) :: list(non_neg_integer() | nil)
  def parse_input(use_example, example_suffix \\ "") do
    filename =
      if use_example,
        do: "inputs/day4/example-input" <> example_suffix <> ".txt",
        else: "inputs/day4/input.txt"

    filename
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      for <<x <- line>>, into: [] do
        if x == ?? do
          nil
        else
          x
        end
      end
    end)
  end
end
