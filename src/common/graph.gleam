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

import common/pathfinding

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

pub fn has_edge(graph: Graph(a), from: a, to: a) -> Bool {
  case dict.get(graph.edges, from) {
    Error(_) -> False
    Ok(neighbors) -> set.contains(neighbors, to)
  }
}

pub fn get_neighbors(graph: Graph(a), node: a) -> Set(a) {
  case dict.get(graph.edges, node) {
    Error(_) -> set.new()
    Ok(neighbors) -> neighbors
  }
}

pub fn astar(
  g: Graph(a),
  start: a,
  goal: a,
  h: fn(a) -> Float,
) -> Result(List(a)) {
  pathfinding.astar(fn(node: a) { get_neighbors(g, node) }, start, goal, h)
}
