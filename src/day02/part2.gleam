import gleam/int
import gleam/list
import gleam/order

import common/run
import day02/common.{calculate_distance}
import day02/input.{load_input}

/// 0 is the highest-value waypoints to lead with, everything else is normal order.
fn optimal_ordering(a: Int, b: Int) -> order.Order {
  case a, b {
    _, _ if a == b -> order.Eq
    0, _ -> order.Gt
    _, 0 -> order.Lt
    _, _ -> int.compare(a, b)
  }
}

pub fn run(input: List(Int)) -> Int {
  input
  |> list.sort(optimal_ordering)
  |> list.reverse()
  |> calculate_distance()
}

pub fn main() {
  run.run_problem(load_input, run)
}
