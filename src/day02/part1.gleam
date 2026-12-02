import common/run
import day02/common.{calculate_distance}
import day02/input.{load_input}

pub fn run(input: List(Int)) -> Int {
  calculate_distance(input)
}

pub fn main() {
  run.run_problem(load_input, run)
}
