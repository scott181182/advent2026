import common/run.{run_problem_on_file, run_problem_on_string}

import common/utils.{ok}
import day02/input.{load_input}
import day02/part1
import day02/part2

pub fn part1_test() {
  assert run_problem_on_file("./src/day02/test.txt", load_input, ok(part1.run))
    == Ok(16)

  assert run_problem_on_string("roygbv", load_input, ok(part1.run)) == Ok(11)
  assert run_problem_on_string("vbgyor", load_input, ok(part1.run)) == Ok(30)
  assert run_problem_on_string("vvvvvv", load_input, ok(part1.run)) == Ok(35)

  assert run_problem_on_file("./src/day02/input.txt", load_input, ok(part1.run))
    == Ok(3600)
}

pub fn part2_test() {
  assert run_problem_on_string("rybryb", load_input, ok(part2.run)) == Ok(32)
  assert run_problem_on_string("vrvbvg", load_input, ok(part2.run)) == Ok(33)
  assert run_problem_on_string("groovyyoyo", load_input, ok(part2.run))
    == Ok(55)
  assert run_problem_on_string("roygbvroygbvroygbv", load_input, ok(part2.run))
    == Ok(103)

  assert run_problem_on_file("./src/day02/input.txt", load_input, ok(part2.run))
    == Ok(5911)
}
