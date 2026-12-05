defmodule Day3Test do
  use ExUnit.Case
  doctest Day3

  test "Part 1" do
    assert Day3.part1(true) == [1, 1, 1, 1, 2, 2, 2, 2, 5, 30]
    :timer.tc(Day3, :part1, [false]) |> inspect() |> IO.puts()
  end

  test "Part 2" do
    assert Day3.part2(true) == [1, 1, 1, 1, 6, 6, 5, 196]
    :timer.tc(Day3, :part2, [false]) |> inspect() |> IO.puts()
  end
end
