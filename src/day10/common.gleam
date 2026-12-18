import gleam/list

import common/graph.{type Graph}
import common/grid.{type Grid}
import common/utils
import day10/input.{type Tile}

fn is_accessible(tile: Tile) -> Bool {
  case tile {
    input.Path | input.Robot | input.Shelter -> True
    _ -> False
  }
}

fn add_horizontal_edges(
  g: Graph(#(Int, Int)),
  grid: Grid(Tile),
) -> Graph(#(Int, Int)) {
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
}

fn add_vertical_edges(
  g: Graph(#(Int, Int)),
  grid: Grid(Tile),
) -> Graph(#(Int, Int)) {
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
}

pub fn parse_graph(grid: Grid(Tile)) -> Graph(#(Int, Int)) {
  graph.new()
  |> add_horizontal_edges(grid)
  |> add_vertical_edges(grid)
}
