import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/order
import gleam/result.{try}
import gleam/set.{type Set}
import gleam/string

import gleamy/priority_queue.{type Queue}
import snag.{type Result}

pub type Graph(a) {
  Graph(nodes: Set(a), edges: Dict(a, Set(a)))
}

pub fn new() -> Graph(a) {
  Graph(set.new(), dict.new())
}

pub fn insert_node(graph: Graph(a), node: a) -> Graph(a) {
  Graph(set.insert(graph.nodes, node), graph.edges)
}

pub fn insert_edge(graph: Graph(a), from: a, to: a) -> Graph(a) {
  let updated_edges = case dict.get(graph.edges, from) {
    Error(_) -> dict.insert(graph.edges, from, set.from_list([to]))
    Ok(existing) -> dict.insert(graph.edges, from, set.insert(existing, to))
  }
  Graph(graph.nodes, updated_edges)
}

pub fn insert_undirected_edge(graph: Graph(a), from: a, to: a) -> Graph(a) {
  graph
  |> insert_edge(from, to)
  |> insert_edge(to, from)
}

pub fn get_neighbors(graph: Graph(a), node: a) -> Set(a) {
  case dict.get(graph.edges, node) {
    Error(_) -> set.new()
    Ok(neighbors) -> neighbors
  }
}

fn reconstruct_path_r(came_from: Dict(a, a), current: a) -> List(a) {
  case dict.get(came_from, current) {
    Error(_) -> [current]
    Ok(prev) -> [current, ..reconstruct_path(came_from, prev)]
  }
}

fn reconstruct_path(came_from: Dict(a, a), current: a) -> List(a) {
  reconstruct_path_r(came_from, current) |> list.reverse()
}

type AStarState(a) {
  AStarState
}

fn pq_compare(f_score: Dict(a, Int)) -> fn(a, a) -> order.Order {
  fn(a, b) {
    case dict.get(f_score, a) {
      Error(_) -> order.Gt
      Ok(fa) ->
        case dict.get(f_score, b) {
          Error(_) -> order.Lt
          Ok(fb) -> int.compare(fa, fb)
        }
    }
  }
}

fn astar_r(
  g: Graph(a),
  open_set: Queue(a),
  came_from: Dict(a, a),
  g_score: Dict(a, Int),
  f_score: Dict(a, Int),
  goal: a,
  h: fn(a) -> Int,
) -> Result(List(a)) {
  use #(current, open_set) <- try(
    priority_queue.pop(open_set) |> snag.replace_error("Goal unreachable"),
  )

  use <- bool.lazy_guard(current == goal, fn() {
    reconstruct_path(came_from, current) |> Ok
  })

  let #(open_set, came_from, g_score, f_score) =
    set.fold(
      get_neighbors(g, current),
      #(open_set, came_from, g_score, f_score),
      fn(tup, next) {
        let #(open_set, came_from, g_score, f_score) = tup
        let tentative_g_score = case dict.get(g_score, current) {
          Error(_) -> panic
          // TODO: use distance function.
          Ok(g_current) -> g_current + 1
        }
        let should_update =
          dict.get(g_score, next)
          |> result.map(fn(old_g_score) { tentative_g_score < old_g_score })
          |> result.unwrap(True)
        case should_update {
          True -> {
            let came_from = dict.insert(came_from, next, current)
            let g_score = dict.insert(g_score, next, tentative_g_score)
            let f_score =
              dict.insert(f_score, next, tentative_g_score + h(next))
            let open_set =
              open_set
              // This may push duplicates!
              |> priority_queue.push(next)
              |> priority_queue.reorder(pq_compare(f_score))
            #(open_set, came_from, g_score, f_score)
          }
          False -> tup
        }
      },
    )

  astar_r(g, open_set, came_from, g_score, f_score, goal, h)
}

pub fn astar(
  g: Graph(a),
  start: a,
  goal: a,
  h: fn(a) -> Int,
) -> Result(List(a)) {
  // For node n, f_score[n] := g_score[n] + h(n). f_score[n] represents our current best guess as to
  // how cheap a path could be from start to finish if it goes through n.
  let f_score = dict.new() |> dict.insert(start, h(start))
  // The set of discovered nodes that may need to be (re-)expanded.
  // Initially, only the start node is known.
  // This is usually implemented as a min-heap or priority queue rather than a hash-set.
  let open_set = priority_queue.from_list([start], pq_compare(f_score))

  // For node n, came_from[n] is the node immediately preceding it on the cheapest path from the start
  // to n currently known.
  let came_from = dict.new()

  // For node n, g_score[n] is the currently known cost of the cheapest path from start to n.
  let g_score = dict.new() |> dict.insert(start, 0)

  astar_r(g, open_set, came_from, g_score, f_score, goal, h)
}
