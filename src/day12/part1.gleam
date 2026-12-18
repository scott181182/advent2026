import snag.{type Result}

import common/run
import day12/input.{type Input, load_input}

pub fn run_with(input: Input, start: String, levels: Int) -> Result(Int) {
  echo input
  todo
}

pub fn run(input: Input) -> Result(Int) {
  run_with(input, "T", 8)
}

pub fn main() {
  run.run_problem(load_input, run)
}
