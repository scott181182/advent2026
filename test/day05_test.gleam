import common/run.{run_problem_on_file}
import common/utils.{ok}

import day05/input.{load_input}
import day05/part1

pub fn part1_test() {
  assert run_problem_on_file("./src/day05/test.txt", load_input, ok(part1.run))
    == Ok(4268)

  assert run_problem_on_file("./src/day05/input.txt", load_input, ok(part1.run))
    == Ok(23_691)
}
