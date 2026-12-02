import common/run
import gleam/list

import day01/common.{get_counts, multiply_first_3}
import day01/input.{load_input}

pub fn run(input: List(Int)) -> Int {
  input
  |> get_counts()
  |> list.reverse()
  |> multiply_first_3()
}

pub fn main() {
  run.run_problem(load_input, run)
}
