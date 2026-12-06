import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

import common/run
import day05/input.{type Button, type Input, load_input}

const max_depth = 3

pub fn apply_button(n: Int, b: Button) -> Int {
  case b {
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
}

pub fn search_layer(last_layer: Set(Int), buttons: Input) -> Set(Int) {
  use next_gen, n <- set.fold(last_layer, set.new())
  list.map(buttons, fn(b) { apply_button(n, b) })
  |> set.from_list()
  |> set.union(next_gen)
}

pub fn run(buttons: Input) -> Int {
  let all_seen = set.new()
  let last_gen = set.insert(all_seen, 0)

  let #(all_seen, last_seen) =
    int.range(0, max_depth, #(all_seen, last_gen), fn(tup, _) {
      let next_layer = search_layer(tup.1, buttons)
      #(set.union(tup.0, tup.1), next_layer)
    })

  all_seen
  |> set.union(last_seen)
  |> set.to_list()
  |> int.sum()
}

pub fn main() {
  run.run_problem(load_input, run)
}
