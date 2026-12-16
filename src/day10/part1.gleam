import common/utils
import gleam/int
import gleam/list
import gleam/result.{try}

import snag.{type Result}

import common/graph.{type Graph}
import common/grid.{type Grid}
import common/run
import day10/input.{type Input, type Region, type Tile, load_input}

fn is_accessible(tile: Tile) -> Bool {
  case tile {
    input.Path | input.Robot | input.Shelter -> True
    _ -> False
  }
}

fn parse_graph(grid: Grid(Tile)) -> Graph(#(Int, Int)) {
  let g = graph.new()
  // Fold to parse horizontal edges
  let g =
    grid.windows(grid, 2, 1)
    |> utils.enumerate()
    |> list.fold(g, fn(g, tup) {
      let x = tup.1 % { grid.width - 1 }
      let y = tup.1 / { grid.width - 1 }
      case tup.0.data |> list.flatten() |> list.all(is_accessible) {
        True -> {
          g
          |> graph.insert_node(#(x, y))
          |> graph.insert_node(#(x + 1, y))
          |> graph.insert_undirected_edge(#(x, y), #(x + 1, y))
        }
        False -> g
      }
    })
  // Fold to parse vertical edges
  let g =
    grid.windows(grid, 1, 2)
    |> utils.enumerate()
    |> list.fold(g, fn(g, tup) {
      let x = tup.1 % { grid.width }
      let y = tup.1 / { grid.width }
      case tup.0.data |> list.flatten() |> list.all(is_accessible) {
        True -> {
          g
          |> graph.insert_node(#(x, y))
          |> graph.insert_node(#(x, y + 1))
          |> graph.insert_undirected_edge(#(x, y), #(x, y + 1))
        }
        False -> g
      }
    })

  g
}

fn instruction_cost(grid: Grid(Tile)) -> Result(Int) {
  use start <- try(
    grid.index_of(grid, input.Robot) |> snag.replace_error("Robot not found"),
  )
  use goal <- try(
    grid.index_of(grid, input.Shelter)
    |> snag.replace_error("Shelter not found"),
  )
  let g = parse_graph(grid)
  use path <- try(
    graph.astar(g, start, goal, fn(current) {
      int.absolute_value(goal.0 - current.0)
      + int.absolute_value(goal.1 - current.1)
    }),
  )
  Ok(list.length(path) - 1)
}

fn gather_subregions(
  subregions: List(Grid(Tile)),
  data: List(List(Tile)),
) -> List(Grid(Tile)) {
  case
    list.split_while(data, fn(row) {
      list.any(row, fn(tile) { tile != input.Crystal })
    })
  {
    // Normal end, or last subregion only has one row
    #(head, []) | #(head, [_]) -> [
      grid.from_list(list.transpose(head)),
      ..subregions
    ]
    // Empty first region
    #([], tail) -> gather_subregions(subregions, list.drop(tail, 1))
    #(head, tail) -> [
      grid.from_list(list.transpose(head)),
      ..gather_subregions(subregions, tail)
    ]
  }
}

fn split_region(region: Region) -> Result(List(Grid(Tile))) {
  gather_subregions([], list.transpose(region.data))
  // Make sure every subregion has exactly one robot.
  |> list.map(fn(g) {
    case
      g.data |> list.flatten() |> list.count(fn(tile) { tile == input.Robot })
    {
      0 -> snag.error("Subregion does not have any robots")
      1 -> Ok(g)
      count ->
        snag.error("Found " <> int.to_string(count) <> " robots in subregion")
    }
  })
  |> result.all()
}

fn region_cost(region: Region) -> Result(Int) {
  use subregions <- try(split_region(region))
  subregions
  |> list.map(instruction_cost)
  |> result.all()
  |> result.map(int.sum)
}

pub fn run(input: Input) -> Result(Int) {
  input
  |> list.map(region_cost)
  |> result.all()
  |> result.map(fn(results) { int.product(results) })
}

pub fn main() {
  run.run_problem(load_input, run)
}
