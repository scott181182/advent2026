import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

import day05/input.{type Button, type Input, load_input}

const max_value = 9999

pub fn apply_button(n: Int, b: Button) -> Int {
  let next = case b {
    input.Append(x) -> n * 10 + x
    input.Multiply(x) -> n * x
    input.Divide(x) -> n / x
    input.Assign(a, b) ->
      int.to_string(n)
      |> string.replace(int.to_string(a), int.to_string(b))
      |> int.parse()
      |> result.unwrap(0)
    input.Octal -> int.to_base8(n) |> int.parse() |> result.unwrap(0)
    input.Backspace -> n / 10
  }
  case next > max_value {
    True -> n
    False -> next
  }
}

pub fn search_layer(last_layer: Set(Int), buttons: Input) -> Set(Int) {
  use next_gen, n <- set.fold(last_layer, set.new())
  list.map(buttons, fn(b) { apply_button(n, b) })
  |> set.from_list()
  |> set.union(next_gen)
}
