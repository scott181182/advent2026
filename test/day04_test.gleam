import common/run.{run_problem_on_file, run_problem_on_string}
import common/utils.{ok}

import day04/input.{load_input_part1, load_input_part2}
import day04/part1
import day04/part2

pub fn part1_test() {
  assert run_problem_on_file(
      "./src/day04/test1.txt",
      load_input_part1,
      ok(part1.run),
    )
    == Ok(16)

  assert run_problem_on_string("vy??o??", load_input_part1, ok(part1.run))
    == Ok(5)
  assert run_problem_on_string("b?ry", load_input_part1, ok(part1.run)) == Ok(4)
  assert run_problem_on_string("y?g??r", load_input_part1, ok(part1.run))
    == Ok(4)

  assert run_problem_on_file(
      "./src/day04/input.txt",
      load_input_part1,
      ok(part1.run),
    )
    == Ok(7934)
}

pub fn part2_test() {
  assert run_problem_on_file(
      "./src/day04/test2.txt",
      load_input_part2,
      ok(part2.run),
    )
    == Ok(16)

  assert run_problem_on_file(
      "./src/day04/input.txt",
      load_input_part2,
      ok(part2.run),
    )
    == Ok(1684)
}
