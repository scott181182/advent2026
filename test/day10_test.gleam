import common/run.{run_problem_on_file}
import day10/input.{load_input}
import day10/part1
import day10/part2

pub fn part1_test() {
  assert run_problem_on_file("./src/day10/test.txt", load_input, part1.run)
    == Ok(48_384)

  assert run_problem_on_file("./src/day10/input.txt", load_input, part1.run)
    == Ok(47_448_391_680)
}

pub fn part2_test() {
  assert run_problem_on_file("./src/day10/test.txt", load_input, part2.run)
    == Ok(21 * 16 * 34)
  assert run_problem_on_file("./src/day10/input.txt", load_input, part2.run)
    == Ok(872_606_600)
}
