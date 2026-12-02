import gleam/int
import gleam/list
import gleam/result
import gleam/string

import snag.{type Result}

pub fn load_input(data: String) -> Result(List(Int)) {
  let lines = string.split(data, "\n")
  result.all(
    list.map(lines, fn(line) {
      int.parse(line)
      |> result.replace_error(snag.new("Failed to parse line: " <> line))
    }),
  )
}
