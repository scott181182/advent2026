import common/run.{run_problem_on_file}
import common/utils
import day11/input.{load_input}
import day11/part1

pub fn part1_test() {
  assert run_problem_on_file(
      "./src/day11/test.txt",
      load_input,
      utils.ok(part1.run),
    )
    == Ok(3545)

  assert run_problem_on_file(
      "./src/day11/input.txt",
      load_input,
      utils.ok(part1.run),
    )
    == Ok(13_651_832)
}
