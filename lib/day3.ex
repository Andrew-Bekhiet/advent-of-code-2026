defmodule Day3 do
  @spec part1(boolean()) :: list(number())
  def part1(use_example) do
    parse_input(use_example, "1")
    |> Enum.map(fn %Grid{} = grid ->
      {rows, all_vertices} = grid |> Grid.points_where("#")

      rows
      |> Enum.map(fn points ->
        points
        |> pairs()
        |> Enum.count(fn {p1, p2} ->
          {p1_mirror, p2_mirror} = v_mirror({p1, p2}, h_distance(p1, p2))

          all_vertices |> MapSet.member?(p1_mirror) and all_vertices |> MapSet.member?(p2_mirror)
        end)
      end)
      |> Enum.sum()
    end)
  end

  defp pairs([]), do: []
  defp pairs([_]), do: []
  defp pairs([p1, p2]), do: [{p1, p2}]
  defp pairs([p1, p2, p3]), do: [{p1, p2}, {p1, p3}, {p2, p3}]

  defp pairs([p | tail]) do
    Enum.map(tail, fn p2 -> {p, p2} end) ++
      pairs(tail)
  end

  defp h_distance({x1, _y1}, {x2, _y2}), do: abs(x2 - x1)
  defp v_distance({_x1, y1}, {_x2, y2}), do: abs(y2 - y1)
  defp distance({x1, y1}, {x2, y2}), do: :math.sqrt(:math.pow(x2 - x1, 2) + :math.pow(y2 - y1, 2))

  defp v_mirror(points, distance), do: mirror(points, {0, distance})

  @spec part2(boolean()) :: list(number())
  def part2(use_example) do
    parse_input(use_example, "2")
    |> Enum.map(fn %Grid{} = grid ->
      {rows, all_vertices} = grid |> Grid.points_where("#")

      rows
      |> List.flatten()
      |> pairs()
      |> Enum.map(fn {p1, p2} ->
        h_distance = h_distance(p1, p2)
        v_distance = v_distance(p1, p2)

        {p3, p4} = mirror({p1, p2}, {v_distance, h_distance})

        is_square =
          p1 != p2 and
            p2 != p3 and
            p3 != p4 and
            distance(p1, p4) == distance(p2, p3)

        if is_square and all_vertices |> MapSet.member?(p3) and
             all_vertices |> MapSet.member?(p4) do
          {p1, p2, p3, p4}
        else
          nil
        end
      end)
      |> Enum.filter(fn
        square -> square
      end)
      |> Enum.uniq_by(fn square ->
        Tuple.to_list(square) |> Enum.sort() |> List.to_tuple()
      end)
      |> Enum.count()
    end)
  end

  defp mirror({{x1, y1}, {x2, y2}}, {h_distance, v_distance}) do
    {{x1 + h_distance, y1 + v_distance}, {x2 + h_distance, y2 + v_distance}}
  end

  @spec parse_input(boolean(), String.t()) :: [Grid.t()]
  def parse_input(use_example, example_suffix) do
    filename =
      if use_example,
        do: "inputs/day3/example-input" <> example_suffix <> ".txt",
        else: "inputs/day3/input.txt"

    filename
    |> File.read!()
    |> String.split("\n\n", trim: true)
    |> Enum.map(&Grid.from_input/1)
  end
end

defmodule Grid do
  @enforce_keys :rows
  defstruct [:rows]

  @type t() :: %Grid{rows: tuple()}

  @spec from_input(String.t()) :: Grid.t()
  def from_input(input) do
    %Grid{
      rows:
        input
        |> String.split("\n")
        |> Enum.map(fn line ->
          line
          |> String.graphemes()
          |> List.to_tuple()
        end)
        |> List.to_tuple()
    }
  end

  @spec at(Grid.t(), {non_neg_integer(), non_neg_integer()}) :: String.grapheme() | nil
  def at(%Grid{} = grid, {x, y}), do: at(grid, x, y)

  @spec at(Grid.t(), non_neg_integer(), non_neg_integer()) :: String.grapheme() | nil
  def at(%Grid{rows: rows}, x, y) do
    try do
      rows |> elem(y) |> elem(x)
    rescue
      ArgumentError -> nil
    end
  end

  @spec points_where(Grid.t(), String.grapheme()) :: {list(), MapSet.t()}
  def points_where(%Grid{rows: rows} = grid, match_char) do
    height = tuple_size(rows)
    width = tuple_size(rows |> elem(0))

    {rows, set} =
      for y <- 0..(height - 1),
          x <- 0..(width - 1),
          at(grid, x, y) == match_char,
          reduce: {%{}, MapSet.new()} do
        {rows, set} ->
          {
            rows |> Map.update(y, [{x, y}], fn points -> [{x, y} | points] end),
            set |> MapSet.put({x, y})
          }
      end

    {
      rows |> Map.values(),
      set
    }
  end
end
