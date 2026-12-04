import gleam/list
import gleam/result.{try}
import gleam/string

import snag.{type Result}

pub type Input {
  Grid(data: List(List(Bool)), width: Int, height: Int)
}

fn parse_line(line: String) -> List(Bool) {
  line
  |> string.to_graphemes()
  |> list.map(fn(c) { c == "#" })
}

pub fn load_input(data: String) -> Result(Input) {
  let data =
    data
    |> string.split("\n")
    |> list.map(parse_line)

  let height = list.length(data)
  use first_row <- try(
    list.first(data) |> snag.replace_error("Input data is empty"),
  )
  let width = list.length(first_row)
  Ok(Grid(data, width, height))
}

pub type EnumeratedCell {
  Cell(value: Bool, x: Int, y: Int)
}

pub fn enumerate_grid(grid: Input) -> List(EnumeratedCell) {
  grid.data
  |> list.index_map(fn(row, row_idx) {
    row
    |> list.index_map(fn(cell, col_idx) { Cell(cell, col_idx, row_idx) })
  })
  |> list.flatten()
}
