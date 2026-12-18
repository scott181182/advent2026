import common/run.{run_problem_on_file}
import day12/input.{load_input}
import day12/part1

pub fn part1_test() {
  assert run_problem_on_file("./src/day12/test.txt", load_input, part1.run)
    == Ok(19_472_200)

  assert run_problem_on_file("./src/day12/input.txt", load_input, part1.run)
    == Ok(0)
}
