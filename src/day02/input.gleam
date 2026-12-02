import gleam/dict
import gleam/list
import gleam/result
import gleam/string

import snag.{type Result}

pub const alphabet = "roygbv"

pub fn load_input(data: String) -> Result(List(Int)) {
  let alphabet_map =
    dict.from_list(
      string.to_graphemes(alphabet)
      |> list.index_map(fn(c, i) { #(c, i) }),
    )

  string.to_graphemes(data)
  |> list.map(fn(c) {
    dict.get(alphabet_map, c)
    |> result.replace_error(snag.new("Invalid color: " <> c))
  })
  |> result.all()
}
