import common/run.{run_problem_on_file}
import day10/input.{load_input}
import day10/part1

pub fn part1_test() {
  assert run_problem_on_file("./src/day10/test.txt", load_input, part1.run)
    == Ok(48_384)

  assert run_problem_on_file("./src/day10/input.txt", load_input, part1.run)
    == Ok(47_448_391_680)
}
