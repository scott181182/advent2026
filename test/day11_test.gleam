import common/run.{run_problem_on_file}
import common/utils
import day11/input.{load_input}
import day11/part1
import day11/part2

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

pub fn part2_test() {
  assert run_problem_on_file(
      "./src/day11/test.txt",
      load_input,
      utils.ok(part2.run),
    )
    == Ok(40)
  assert run_problem_on_file(
      "./src/day11/input.txt",
      load_input,
      utils.ok(part2.run),
    )
    == Ok(142_616_960_451_768)
}
