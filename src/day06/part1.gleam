import gleam/result.{try}

import snag.{type Result}

import common/grid
import common/run
import day06/common.{build_graph, build_grid}
import day06/input.{type Input, load_input}

pub fn run(connections: Input) -> Result(Int) {
  let graph = build_graph(connections)
  use grid <- try(build_grid(graph))

  grid.get_cell(grid, grid.width / 2, grid.height / 2, -1) |> Ok
}

pub fn main() {
  run.try_run_problem(load_input, run)
}
