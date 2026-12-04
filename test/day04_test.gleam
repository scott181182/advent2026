import common/run.{run_problem_on_file, run_problem_on_string}
import common/utils.{ok}

import day04/input.{load_input}
import day04/part1

pub fn part1_test() {
  assert run_problem_on_file("./src/day04/test.txt", load_input, ok(part1.run))
    == Ok(16)

  assert run_problem_on_string("vy??o??", load_input, ok(part1.run)) == Ok(5)
  assert run_problem_on_string("b?ry", load_input, ok(part1.run)) == Ok(4)
  assert run_problem_on_string("y?g??r", load_input, ok(part1.run)) == Ok(4)

  assert run_problem_on_file("./src/day04/input.txt", load_input, ok(part1.run))
    == Ok(7934)
}
