import gleam/result.{try}

import vec/vec2.{Vec2}

import common/run.{run_problem_on_file}
import day07/input.{load_input}
import day07/part1
import day07/part2

pub fn part1_test() {
  assert run_problem_on_file("./src/day07/test.txt", load_input, part1.run)
    == Ok(Vec2(10_185, 13_797))

  assert run_problem_on_file("./src/day07/input.txt", load_input, part1.run)
    == Ok(Vec2(14_500, 16_325))
}

pub fn matrix_test() {
  use test_input <- try(load_input("./src/day07/test.txt"))
  assert part2.solve_position(test_input, "SHOVEL") == Ok(Vec2(10_185, 13_797))

  use input <- try(load_input("./src/day07/input.txt"))
  assert part2.solve_position(input, "SHOVEL") == Ok(Vec2(14_500, 16_325))

  Ok(Nil)
}

pub fn part2_test() {
  assert run_problem_on_file("./src/day07/input.txt", load_input, part2.run)
    == Ok(Vec2(19_344, 15_159))
}
