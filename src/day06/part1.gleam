import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/list
import gleam/result.{try}
import gleam/set.{type Set}

import snag.{type Result}

import common/grid.{type Grid}
import common/run
import day06/input.{type Input, load_input}

type Graph {
  Graph(nodes: Set(Int), edges: Dict(Int, Set(Int)))
}

/// Adds bi-directional edges to the graph between nodes `a` and each node in `bs`.
/// This also makes sure `a` and every node in `bs` is in the graph.
fn add_edges(graph: Graph, a: Int, bs: List(Int)) -> Graph {
  let a_set = set.new() |> set.insert(a)
  let edges =
    graph.edges
    |> dict.insert(a, case dict.get(graph.edges, a) {
      Ok(edges) -> set.from_list(bs) |> set.union(edges)
      Error(_) -> set.from_list(bs)
    })
    |> list.fold(bs, _, fn(edges, b) {
      dict.insert(edges, b, case dict.get(edges, b) {
        Ok(edges) -> set.insert(edges, a)
        Error(_) -> a_set
      })
    })
  Graph(graph.nodes |> set.insert(a) |> set.union(set.from_list(bs)), edges)
}

/// Build a bi-directional graph from the given connections.
fn build_graph(connections: Input) -> Graph {
  use g, conn <- list.fold(connections, Graph(set.new(), dict.new()))
  add_edges(g, conn.src, conn.dst)
}

/// When resolving a grid from a connected graph, lookup the neighbors of the given cell (assuming the given cell is
/// already resolved) and put them in the correct place in the grid.
/// 
/// Resolves in a diagonal pattern based on adjacencies from the graph.
fn resolve_neighbors(
  grid: Grid(Int),
  graph: Graph,
  x: Int,
  y: Int,
) -> Result(Grid(Int)) {
  let current_cell = grid.get_cell(grid, x, y, -1)
  use conns <- try(
    dict.get(graph.edges, current_cell)
    |> snag.replace_error(
      "Could not get neighbors for " <> int.to_string(current_cell),
    ),
  )

  // We already have (up to) two neighbors)
  let conns =
    conns
    |> set.delete(grid.get_cell(grid, x - 1, y, -1))
    |> set.delete(grid.get_cell(grid, x, y - 1, -1))

  case x, y {
    // Bottom-right corner; we're done!
    x, y if x == grid.width - 1 && y == grid.height - 1 -> Ok(grid)
    // Right side; resolve down then iterate down-left.
    x, y if x == grid.width - 1 -> {
      use below_value <- try(
        conns
        |> set.delete(grid.get_cell(grid, x - 1, y, -1))
        |> set.delete(grid.get_cell(grid, x, y - 1, -1))
        |> set.to_list()
        |> list.first()
        |> snag.replace_error(
          "Could not get value below " <> int.to_string(current_cell),
        ),
      )
      grid
      |> grid.set_cell(x, y + 1, below_value)
      |> resolve_neighbors(graph, x - 1, y + 1)
    }
    // Bottom side; go back up-right
    x, y if y == grid.height - 1 -> resolve_neighbors(grid, graph, y, x + 1)
    // Top side; resolve right and below, then iterate down-left
    x, y if y == 0 -> {
      let candidates =
        conns
        |> set.delete(grid.get_cell(grid, x - 1, y, -1))
        |> set.delete(grid.get_cell(grid, x, y - 1, -1))
      use right_value <- try(
        candidates
        |> set.to_list()
        |> list.filter(fn(n) {
          {
            dict.get(graph.edges, n)
            |> result.lazy_unwrap(set.new)
            |> set.size()
          }
          <= 3
        })
        |> list.first()
        |> snag.replace_error(
          "Could not get value right of " <> int.to_string(current_cell),
        ),
      )
      use below_value <- try(
        candidates
        |> set.delete(right_value)
        |> set.to_list()
        |> list.first()
        |> snag.replace_error(
          "Could not get value below " <> int.to_string(current_cell),
        ),
      )
      grid
      |> grid.set_cell(x + 1, y, right_value)
      |> grid.set_cell(x, y + 1, below_value)
      |> resolve_neighbors(graph, x - 1, y + 1)
    }
    // Left side; resolve down, then go back up-right
    x, y if x == 0 -> {
      use below_value <- try(
        conns
        |> set.delete(grid.get_cell(grid, x - 1, y, -1))
        |> set.delete(grid.get_cell(grid, x + 1, y, -1))
        |> set.delete(grid.get_cell(grid, x, y - 1, -1))
        |> set.to_list()
        |> list.first()
        |> snag.replace_error(
          "Could not get value below " <> int.to_string(current_cell),
        ),
      )
      grid
      |> grid.set_cell(x, y + 1, below_value)
      |> resolve_neighbors(graph, y + 1, x)
    }
    // In the middle somewhere.
    // Resolve below, then iterate down-left.
    x, y -> {
      use below_value <- try(
        conns
        |> set.delete(grid.get_cell(grid, x - 1, y, -1))
        |> set.delete(grid.get_cell(grid, x + 1, y, -1))
        |> set.delete(grid.get_cell(grid, x, y - 1, -1))
        |> set.to_list()
        |> list.first()
        |> snag.replace_error(
          "Could not get value below " <> int.to_string(current_cell),
        ),
      )
      grid
      |> grid.set_cell(x, y + 1, below_value)
      |> resolve_neighbors(graph, x - 1, y + 1)
    }
  }
}

/// Builds a square grid from a connected graph.
fn build_grid(graph: Graph) -> Result(Grid(Int)) {
  use grid_size <- try(
    int.square_root(set.size(graph.nodes))
    |> result.map(float.truncate)
    |> snag.replace_error("Could not determine grid size"),
  )
  use corner <- try(
    graph.edges
    |> dict.filter(fn(_k, v) { set.size(v) == 2 })
    |> dict.keys()
    |> list.first()
    |> snag.replace_error("Could not find grid corner"),
  )
  use corner_conns <- try(
    case dict.get(graph.edges, corner) |> result.map(set.to_list) {
      Ok([a, b]) -> Ok(#(a, b))
      _ -> snag.error("Could not get corner connections")
    },
  )

  let grid =
    grid.fill(-1, grid_size, grid_size)
    |> grid.set_cell(0, 0, corner)
    |> grid.set_cell(0, 1, corner_conns.0)
    |> grid.set_cell(1, 0, corner_conns.1)

  resolve_neighbors(grid, graph, 1, 0)
}

pub fn run(connections: Input) -> Result(Int) {
  let graph = build_graph(connections)
  use grid <- try(build_grid(graph))

  grid.get_cell(grid, grid.width / 2, grid.height / 2, -1) |> Ok
}

pub fn main() {
  run.try_run_problem(load_input, run)
}
