import gleam/float
import gleam/int
import gleam/result.{try}

import matrix/mat3f.{type Mat3f}
import snag.{type Result}
import vec/vec2.{Vec2}

import common/grid.{type Grid}
import common/run
import day06/common.{build_graph, build_grid}
import day06/input.{type Input, load_input}

type CoordMap =
  #(#(Int, Int), #(Int, Int), #(Int, Int))

fn get_transform_matrix(grid: Grid(Int), coord_map: CoordMap) -> Result(Mat3f) {
  use #(x1, y1) <- try(grid.index_of(grid, 1))
  use #(x2, y2) <- try(grid.index_of(grid, 2))
  use #(x3, y3) <- try(grid.index_of(grid, 3))

  let p_original =
    mat3f.new(
      x1 |> int.to_float,
      y1 |> int.to_float,
      1.0,
      x2 |> int.to_float,
      y2 |> int.to_float,
      1.0,
      x3 |> int.to_float,
      y3 |> int.to_float,
      1.0,
    )
  let p_prime =
    mat3f.new(
      coord_map.0.0 |> int.to_float,
      coord_map.0.1 |> int.to_float,
      1.0,
      coord_map.1.0 |> int.to_float,
      coord_map.1.1 |> int.to_float,
      1.0,
      coord_map.2.0 |> int.to_float,
      coord_map.2.1 |> int.to_float,
      1.0,
    )

  use p_inverse <- try(
    mat3f.inverse(p_original) |> snag.replace_error("Failed to invert matrix"),
  )
  Ok(mat3f.multiply(p_prime, p_inverse))
}

pub fn map_cell_position(
  grid: Grid(Int),
  coord_map: CoordMap,
  cell: Int,
) -> Result(#(Int, Int)) {
  use t <- try(get_transform_matrix(grid, coord_map))
  use #(x, y) <- try(grid.index_of(grid, cell))
  let p = mat3f.transform_point2(t, Vec2(x |> int.to_float, y |> int.to_float))
  Ok(#(p.x |> float.round, p.y |> float.round))
}

pub fn run(connections: Input) -> Result(#(Int, Int)) {
  let graph = build_graph(connections)
  use grid <- try(build_grid(graph))

  map_cell_position(grid, #(#(47, 30), #(29, 59), #(56, 35)), 2026)
}

pub fn main() {
  run.try_run_problem(load_input, run)
}
