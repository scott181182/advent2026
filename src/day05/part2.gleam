import gleam/int
import gleam/set.{type Set}

import common/run
import day05/common.{search_layer}
import day05/input.{type Input, load_input}

pub fn find_all_numbers(
  buttons: Input,
  all_seen: Set(Int),
  last_layer: Set(Int),
) -> Set(Int) {
  let next_layer = search_layer(last_layer, buttons)
  let all_seen = set.union(all_seen, last_layer)
  let next_layer = set.difference(next_layer, all_seen)

  case set.is_empty(next_layer) {
    True -> all_seen
    False -> find_all_numbers(buttons, all_seen, next_layer)
  }
}

pub fn run(buttons: Input) -> Int {
  let all_seen = set.new()
  let last_layer = set.insert(all_seen, 0)

  find_all_numbers(buttons, all_seen, last_layer)
  |> set.to_list()
  |> int.sum()
}

pub fn main() {
  run.run_problem(load_input, run)
}
