defmodule Day1 do
  def part1(use_example) do
    parse_input(use_example)
    |> Enum.frequencies()
    |> Map.to_list()
    |> Enum.sort_by(fn {_, f} -> f end, :desc)
    |> Enum.map(fn {n, _} -> n end)
    |> Enum.take(3)
    |> Enum.product()
  end

  def part2(use_example) do
    parse_input(use_example)
    |> Enum.frequencies()
    |> Map.to_list()
    |> Enum.sort_by(fn {_, f} -> f end, :asc)
    |> Enum.map(fn {n, _} -> n end)
    |> Enum.take(3)
    |> Enum.product()
  end

  def parse_input(use_example) do
    filename = if use_example, do: "inputs/day1/example-input.txt", else: "inputs/day1/input.txt"

    filename
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Enum.map(&String.to_integer/1)
  end
end
