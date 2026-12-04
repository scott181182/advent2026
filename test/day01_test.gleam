import common/run.{run_problem_on_file}
import common/utils.{ok}

import day01/input.{load_input}
import day01/part1
import day01/part2

pub fn part1_test() {
  assert run_problem_on_file("./src/day01/test.txt", load_input, ok(part1.run))
    == Ok(186_276)

  assert run_problem_on_file("./src/day01/input.txt", load_input, ok(part1.run))
    == Ok(126_865_256)
}

pub fn part2_test() {
  assert run_problem_on_file("./src/day01/test.txt", load_input, ok(part2.run))
    == Ok(193_050)
  assert run_problem_on_file("./src/day01/input.txt", load_input, ok(part2.run))
    == Ok(22_929_900)
}
