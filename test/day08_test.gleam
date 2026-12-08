import common/run.{run_problem_on_file}
import common/utils
import day08/input.{load_input}
import day08/part1
import day08/part2

pub fn generate_test() {
  assert part1.generate_password_source("abcde", 68, 0)
    == "abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc"
}

pub fn part1_test() {
  assert run_problem_on_file(
      "./src/day08/test.txt",
      load_input,
      utils.ok(part1.run),
    )
    == Ok("dceacbed")

  assert run_problem_on_file(
      "./src/day08/input.txt",
      load_input,
      utils.ok(part1.run),
    )
    == Ok("kqrbhfpvqrpfkqrb")
}

pub fn part2_test() {
  assert part2.get_password_string("abcde", 59, 8) == "dceacbed"

  assert run_problem_on_file(
      "./src/day08/test.txt",
      load_input,
      utils.ok(part2.run),
    )
    == Ok("edebcaac")

  assert run_problem_on_file(
      "./src/day08/input.txt",
      load_input,
      utils.ok(part2.run),
    )
    == Ok("bhffprqvpbhqkfqv")
}
