defmodule Day2 do
  @waypoints_indexes %{
    "r" => 0,
    "o" => 1,
    "y" => 2,
    "g" => 3,
    "b" => 4,
    "v" => 5
  }

  def part1(use_example) do
    parse_input(
      if use_example, do: "inputs/day2/example-input1.txt", else: "inputs/day2/input.txt"
    )
    |> Enum.map(&to_waypoint_indexes/1)
    |> Enum.map(fn program ->
      program
      |> Enum.reduce({0, 0}, fn waypoint, {distance, position} ->
        delta =
          case waypoint - position do
            x when x <= 0 -> x + 6
            delta -> delta
          end

        new_position =
          case position + delta do
            x when x >= 6 -> x - 6
            x -> x
          end

        {distance + delta, new_position}
      end)
      |> elem(0)
    end)
  end

  def part2(use_example) do
    parse_input(
      if use_example, do: "inputs/day2/example-input2.txt", else: "inputs/day2/input.txt"
    )
    |> Enum.map(&to_waypoint_indexes/1)
    |> Enum.map(fn program ->
      # steps_length = length(program)
      waypoints_quota = program |> Enum.frequencies()

      program
      |> Enum.reduce({0, 0, waypoints_quota}, fn _, {distance, position, waypoints_quota} ->
        {delta, waypoint} =
          waypoints_quota
          |> Map.to_list()
          |> Enum.map(fn {waypoint, _} ->
            delta =
              case waypoint - position do
                x when x <= 0 -> x + 6
                delta -> delta
              end

            {delta, waypoint}
          end)
          |> Enum.max_by(fn {delta, _} -> delta end)

        new_position =
          case position + delta do
            x when x >= 6 -> x - 6
            x -> x
          end

        {_, new_waypoints_quota} =
          waypoints_quota
          |> Map.get_and_update(waypoint, fn
            nil -> :pop
            1 -> :pop
            q -> {q, q - 1}
          end)

        {distance + delta, new_position, new_waypoints_quota}
      end)
      |> elem(0)
    end)
  end

  @spec to_waypoint_indexes(String.t()) :: [integer()]
  def to_waypoint_indexes(input) do
    input
    |> String.graphemes()
    |> Enum.map(fn char -> @waypoints_indexes[char] end)
  end

  def parse_input(filename) do
    filename
    |> File.read!()
    |> String.split("\n", trim: true)
  end
end
