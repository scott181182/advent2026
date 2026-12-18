import gleam/bool
import gleam/dict.{type Dict}
import gleam/list
import gleam/result.{try}
import gleam/set.{type Set}

import snag.{type Result}

import common/priority_queue.{type Queue}

fn reconstruct_path_r(came_from: Dict(a, a), current: a) -> List(a) {
  case dict.get(came_from, current) {
    Error(_) -> [current]
    Ok(prev) -> [current, ..reconstruct_path(came_from, prev)]
  }
}

fn reconstruct_path(came_from: Dict(a, a), current: a) -> List(a) {
  reconstruct_path_r(came_from, current) |> list.reverse()
}

fn astar_r(
  neighbor_fn: fn(a) -> Set(a),
  open_set: Queue(a),
  came_from: Dict(a, a),
  g_score: Dict(a, Float),
  f_score: Dict(a, Float),
  goal: a,
  h: fn(a) -> Float,
) -> Result(List(a)) {
  use #(current, open_set) <- try(
    priority_queue.pop(open_set) |> snag.replace_error("Goal unreachable"),
  )

  use <- bool.lazy_guard(current == goal, fn() {
    reconstruct_path(came_from, current) |> Ok
  })

  // This can be brought out of the fold since all neighbors should be distinct.
  // (i.e. g_score for a neighbor isn't changed until that neighbor is processed)
  let tentative_g_score = case dict.get(g_score, current) {
    Error(_) -> panic
    // TODO: use distance function.
    Ok(g_current) -> g_current +. 1.0
  }

  let #(open_set, came_from, g_score, f_score) =
    set.fold(
      neighbor_fn(current),
      #(open_set, came_from, g_score, f_score),
      fn(tup, next) {
        let #(open_set, came_from, g_score, f_score) = tup

        let should_update =
          dict.get(g_score, next)
          |> result.map(fn(old_g_score) { tentative_g_score <. old_g_score })
          |> result.unwrap(True)
        case should_update {
          True -> {
            let came_from = dict.insert(came_from, next, current)
            let g_score = dict.insert(g_score, next, tentative_g_score)
            let h_score = h(next)
            let next_f = tentative_g_score +. h_score
            let f_score = dict.insert(f_score, next, next_f)
            let open_set = priority_queue.push(open_set, next, next_f)
            #(open_set, came_from, g_score, f_score)
          }
          False -> tup
        }
      },
    )

  astar_r(neighbor_fn, open_set, came_from, g_score, f_score, goal, h)
}

pub fn astar(
  neighbor_fn: fn(a) -> Set(a),
  start: a,
  goal: a,
  h: fn(a) -> Float,
) -> Result(List(a)) {
  // For node n, f_score[n] := g_score[n] + h(n). f_score[n] represents our current best guess as to
  // how cheap a path could be from start to finish if it goes through n.
  let f_score = dict.new() |> dict.insert(start, h(start))
  // The set of discovered nodes that may need to be (re-)expanded.
  // Initially, only the start node is known.
  // This is usually implemented as a min-heap or priority queue rather than a hash-set.
  let open_set = priority_queue.new() |> priority_queue.push(start, h(start))

  // For node n, came_from[n] is the node immediately preceding it on the cheapest path from the start
  // to n currently known.
  let came_from = dict.new()

  // For node n, g_score[n] is the currently known cost of the cheapest path from start to n.
  let g_score = dict.new() |> dict.insert(start, 0.0)

  astar_r(neighbor_fn, open_set, came_from, g_score, f_score, goal, h)
}
