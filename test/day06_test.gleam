import common/run.{run_problem_on_file}

import day06/input.{load_input}
import day06/part1

pub fn part1_test() {
  assert run_problem_on_file("./src/day06/test.txt", load_input, part1.run)
    == Ok(6)

  assert run_problem_on_file("./src/day06/input.txt", load_input, part1.run)
    == Ok(887)
}
