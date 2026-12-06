import gleam/int
import gleam/set

import common/run
import day05/common.{search_layer}
import day05/input.{type Input, load_input}

const max_depth = 3

pub fn run(buttons: Input) -> Int {
  let all_seen = set.new()
  let last_gen = set.insert(all_seen, 0)

  let #(all_seen, last_seen) =
    int.range(0, max_depth, #(all_seen, last_gen), fn(tup, _) {
      let next_layer = search_layer(tup.1, buttons)
      let all_seen = set.union(tup.0, tup.1)
      #(all_seen, set.difference(next_layer, all_seen))
    })

  all_seen
  |> set.union(last_seen)
  |> set.to_list()
  |> int.sum()
}

pub fn main() {
  run.run_problem(load_input, run)
}
