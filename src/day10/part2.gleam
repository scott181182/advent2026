import common/pathfinding
import common/utils
import gleam/float
import gleam/int
import gleam/list
import gleam/result.{try}
import gleam/set.{type Set}

import snag.{type Result}

import common/graph
import common/grid
import common/run
import day10/common.{parse_graph}
import day10/input.{type Input, type Region, load_input}

/// A list of Robot locations.
type Node =
  List(#(Int, Int))

pub fn region_cost(region: Region) -> Result(Int) {
  let g = parse_graph(region)
  // This should be ordered by y then x, so the robots and shelters should match up in the following two states.
  let enumeration = grid.enumerate_grid(region)
  let start =
    enumeration
    |> list.filter(fn(cell) { cell.value == input.Robot })
    |> list.map(fn(cell) { #(cell.x, cell.y) })
  let goal =
    enumeration
    |> list.filter(fn(cell) { cell.value == input.Shelter })
    |> list.map(fn(cell) { #(cell.x, cell.y) })

  let steps = set.from_list([#(0, 1), #(1, 0), #(0, -1), #(-1, 0)])
  let resolve_step = fn(from: #(Int, Int), step: #(Int, Int)) -> #(Int, Int) {
    let next_loc = #(from.0 + step.0, from.1 + step.1)
    case graph.has_edge(g, from, next_loc) {
      True -> next_loc
      False -> from
    }
  }
  let next = fn(node: Node) -> Set(Node) {
    set.map(steps, fn(step) {
      list.map(node, fn(loc) { resolve_step(loc, step) })
    })
  }
  // The heuristic function is the furthest shelter-robot distance.
  let h = fn(node: Node) {
    list.zip(node, goal)
    |> list.map(fn(tup) {
      let #(#(x, y), #(gx, gy)) = tup
      int.to_float(int.absolute_value(x - gx) + int.absolute_value(y - gy))
    })
    |> list.fold(0.0, float.max)
  }

  use path <- try(pathfinding.astar(next, start, goal, h))
  let instruction_count = list.length(path) - 1
  Ok(instruction_count)
}

pub fn run(input: Input) -> Result(Int) {
  input
  |> list.map(region_cost)
  |> result.all()
  |> result.map(fn(results) { int.product(results) })
}

pub fn run_parallel(input: Input) -> Result(Int) {
  utils.parallel_fold(
    input,
    Ok(1),
    region_cost,
    fn(acc, res) {
      case acc, res {
        Error(e), _ -> Error(e)
        _, Error(e) -> Error(e)
        Ok(acc), Ok(res) -> Ok(acc * res)
      }
    },
    10_000,
  )
  |> result.flatten()
}

pub fn main() {
  run.run_problem(load_input, run)
}
