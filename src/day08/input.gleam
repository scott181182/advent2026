import gleam/int
import gleam/list
import gleam/result.{try}
import gleam/string

import snag.{type Result}

pub type Input {
  Input(seed: String, start: Int, length: Int)
}

pub fn load_input(data: String) -> Result(Input) {
  let assert Ok([seed, start_str, length_str]) =
    data
    |> string.split("\n")
    |> list.map(fn(line) { string.split(line, ": ") |> list.last() })
    |> result.all()
    |> snag.replace_error("Invalid input format")

  use start <- try(
    int.parse(start_str) |> snag.replace_error("Invalid start: " <> start_str),
  )
  use length <- try(
    int.parse(length_str)
    |> snag.replace_error("Invalid length: " <> length_str),
  )

  Ok(Input(seed, start, length))
}
