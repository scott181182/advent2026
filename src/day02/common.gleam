import gleam/int
import gleam/list
import gleam/string

import day02/input.{alphabet}

pub fn calculate_distance(waypoints: List(Int)) -> Int {
  let alphabet_length = string.length(alphabet)

  waypoints
  |> list.prepend(0)
  |> list.window_by_2()
  |> list.map(fn(t) { t.1 - t.0 })
  |> list.map(fn(d) {
    case d <= 0 {
      True -> d + alphabet_length
      False -> d
    }
  })
  |> int.sum
}
