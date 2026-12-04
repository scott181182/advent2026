import gleam/list
import gleam/result.{try}
import gleam/string

import snag.{type Result}

import common/grid.{type Grid, Grid}

pub type Input =
  Grid(Bool)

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
