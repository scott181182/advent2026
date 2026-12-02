import gleam/int
import gleam/list
import gleam/result
import gleam/string

import simplifile
import snag.{type Result}

pub fn load_input(filepath: String) -> Result(List(Int)) {
  use filedata <- result.try(
    simplifile.read(filepath)
    |> result.map_error(simplifile.describe_error)
    |> result.map_error(snag.new),
  )

  let lines = string.split(filedata, "\n")
  result.all(
    list.map(lines, fn(line) {
      int.parse(line)
      |> result.replace_error(snag.new("Failed to parse line: " <> line))
    }),
  )
}
