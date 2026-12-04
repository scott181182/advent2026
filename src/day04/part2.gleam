import common/run
import day04/common.{min_instructions}
import day04/input.{type Row, load_input_part2}

pub fn run(input: Row) -> Int {
  min_instructions(input)
}

pub fn main() {
  run.run_problem(load_input_part2, run)
}
