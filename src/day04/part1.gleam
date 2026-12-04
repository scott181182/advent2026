import gleam/int
import gleam/list

import common/run
import day04/common.{min_instructions}
import day04/input.{type Input, load_input_part1}

pub fn run(input: Input) -> Int {
  input
  |> list.map(min_instructions)
  |> int.sum()
}

pub fn main() {
  run.run_problem(load_input_part1, run)
}
