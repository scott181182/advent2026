import common/run.{run_problem_on_file, run_problem_on_string}

import day02/input.{load_input}
import day02/part1

pub fn part1_test() {
  assert run_problem_on_file("./src/day02/test.txt", load_input, part1.run)
    == Ok(16)

  assert run_problem_on_string("roygbv", load_input, part1.run) == Ok(11)
  assert run_problem_on_string("vbgyor", load_input, part1.run) == Ok(30)
  assert run_problem_on_string("vvvvvv", load_input, part1.run) == Ok(35)

  assert run_problem_on_file("./src/day02/input.txt", load_input, part1.run)
    == Ok(3600)
}
