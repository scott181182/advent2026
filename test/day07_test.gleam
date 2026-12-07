import vec/vec2.{Vec2}

import common/run.{run_problem_on_file}
import day07/input.{load_input}
import day07/part1

pub fn part1_test() {
  assert run_problem_on_file("./src/day07/test.txt", load_input, part1.run)
    == Ok(Vec2(10_185, 13_797))

  assert run_problem_on_file("./src/day07/input.txt", load_input, part1.run)
    == Ok(Vec2(14_500, 16_325))
}
