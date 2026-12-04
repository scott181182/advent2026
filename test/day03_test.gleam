import common/run.{run_problem_on_file, run_problem_on_string}

import day03/input.{load_input}
import day03/part1
import day03/part2

pub fn part1_test() {
  assert run_problem_on_string(
      "#.#.#
.....
#...#
.....
#.#.#",
      load_input,
      part1.run,
    )
    == Ok(1)

  assert run_problem_on_string(
      "#.#.#
.....
#.#.#
.....
#.#.#",
      load_input,
      part1.run,
    )
    == Ok(5)

  assert run_problem_on_string(
      "#####
#####
#####
#####
#####",
      load_input,
      part1.run,
    )
    == Ok(30)

  assert run_problem_on_file("./src/day03/input.txt", load_input, part1.run)
    == Ok(343)
}

pub fn part2_test() {
  assert run_problem_on_string(
      ".#...
....#
.....
#....
...#.",
      load_input,
      part2.run,
    )
    == Ok(1)

  assert run_problem_on_string(
      "#..#..#
.......
.......
#..#..#
.......
.......
#..#..#",
      load_input,
      part2.run,
    )
    == Ok(6)

  assert run_problem_on_string(
      "#.###
.##.#
##.##
.#.#.
.##.#",
      load_input,
      part2.run,
    )
    == Ok(5)

  assert run_problem_on_string(
      "#######
#######
#######
#######
#######
#######
#######",
      load_input,
      part2.run,
    )
    == Ok(196)

  assert run_problem_on_file("./src/day03/input.txt", load_input, part2.run)
    == Ok(1413)
}
