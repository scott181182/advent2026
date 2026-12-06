import day06/common
import gleam/result.{try}

import snag.{type Result}

import common/run.{run_problem_on_file}
import day06/input.{load_input}
import day06/part1
import day06/part2

pub fn part1_test() {
  assert run_problem_on_file("./src/day06/test.txt", load_input, part1.run)
    == Ok(6)

  assert run_problem_on_file("./src/day06/input.txt", load_input, part1.run)
    == Ok(887)
}

pub fn transform_test() -> Result(Nil) {
  use input <- try(load_input("./src/day06/test.txt"))
  let graph = common.build_graph(input)
  use grid <- try(common.build_grid(graph))

  let coord_map = #(#(11, 20), #(10, 22), #(12, 20))
  assert part2.map_cell_position(grid, coord_map, 1) == Ok(#(11, 20))
  assert part2.map_cell_position(grid, coord_map, 2) == Ok(#(10, 22))
  assert part2.map_cell_position(grid, coord_map, 3) == Ok(#(12, 20))

  assert part2.map_cell_position(grid, coord_map, 7) == Ok(#(11, 20))

  Ok(Nil)
}

pub fn part2_test() {
  assert run_problem_on_file("./src/day06/input.txt", load_input, part2.run)
    == Ok(#(30, 53))
}
