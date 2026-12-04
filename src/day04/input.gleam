import common/utils
import gleam/list
import gleam/result.{try}
import gleam/set.{type Set}
import gleam/string

import snag.{type Result}

pub const alphabet = "roygbv"

pub type Color {
  R
  O
  Y
  G
  B
  V
}

fn parse_color(color: String) -> Result(Color) {
  case color {
    "r" -> Ok(R)
    "o" -> Ok(O)
    "y" -> Ok(Y)
    "g" -> Ok(G)
    "b" -> Ok(B)
    "v" -> Ok(V)
    _ -> snag.error("Invalid color: " <> color)
  }
}

pub type Row {
  Row(data: List(#(Color, Int)), colors: Set(Color))
}

fn add_row_color(row: Row, color: Color, index: Int) -> Row {
  Row([#(color, index), ..row.data], set.insert(row.colors, color))
}

pub type Input =
  List(Row)

fn parse_line(line: String) -> Row {
  line
  |> string.to_graphemes()
  |> utils.enumerate()
  |> list.filter_map(fn(tup) {
    parse_color(tup.0) |> result.map(fn(color) { #(color, tup.1) })
  })
  |> list.fold_right(Row([], set.new()), fn(row, tup) {
    add_row_color(row, tup.0, tup.1)
  })
}

pub fn load_input_part1(data: String) -> Result(Input) {
  data
  |> string.split("\n")
  |> list.map(parse_line)
  |> Ok
}

pub fn load_input_part2(data: String) -> Result(Row) {
  data
  |> string.replace("\n", "")
  |> parse_line
  |> Ok
}
